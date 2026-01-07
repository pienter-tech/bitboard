// ============================================
// BitBoard - Pin Storage Box Module
// ============================================
//
// Creates configurable storage boxes for pins that attach
// directly to boards via full-depth pins at the corners.
//
// Features:
//   - Configurable size (cols x rows x height)
//   - Full-depth pins at corners for strong board attachment
//   - Two rows of pins (top and bottom) for stability
//   - Rounded interior corners for better printability
//   - Optional grid dividers for organized storage
//   - Rounded exterior corners matching other components
//
// Mounting:
//   - Pins protrude from the back wall (Y+ side) at corners
//   - Push directly onto board edge holes
//   - Full pin depth (6mm) for strong connection
//
// Dimensions:
//   - Exterior follows grid: cols*10mm x rows*10mm x height_cells*10mm
//   - Walls (2mm) eat into interior space
//   - Box edges align with board cell boundaries when mounted
//
// Usage:
//   box();                              // Default 2x2 box, 2 cells tall (20x20x20mm)
//   box(cols=3, rows=3, height_cells=3);  // 3x3x3 box (30x30x30mm)
//   box(cols=2, rows=2, with_dividers=true);  // With grid dividers
//   box_plate(4, 2, 2, 2);              // Plate of 4 2x2x2 boxes
//
// ============================================

include <parameters.scad>

// ----- SINGLE BOX -----

// Creates a storage box with full-depth corner pins for board attachment
// Parameters:
//   cols = interior cells in X direction (minimum 1)
//   rows = interior cells in Y direction (minimum 1)
//   height_cells = interior height in cell units (default 2 = 20mm)
//   with_dividers = if true, adds grid dividers inside
module box(cols = 2, rows = 2, height_cells = 2, with_dividers = false) {
    // Exterior dimensions follow the grid exactly
    // This ensures the box aligns with board cells when mounted
    exterior_width = cols * cell_size;
    exterior_depth = rows * cell_size;
    total_height = height_cells * cell_size;

    // Interior dimensions (walls eat into the space)
    interior_width = exterior_width - 2 * box_wall_thickness;
    interior_depth = exterior_depth - 2 * box_wall_thickness;
    interior_height = total_height - box_bottom_thickness;

    // Corner positions for pins (same logic as connectors)
    corners = cols == 1 ? [[0, 0]] : [[0, 0], [cols-1, 0]];

    // Pin X positions - aligned with board hole grid so box left edge = board left edge
    // Board holes are at cell_size/2, cell_size*1.5, etc. from board edge
    pin_positions_x = [for (c = corners) c[0] * cell_size + cell_size/2];

    // Two rows of pins vertically (Z direction)
    // Pins must align with board row grid (at cell_size/2, cell_size*1.5, etc.)
    // Bottom row at row 0, top row at row (height_cells-1)
    pin_z_bottom = cell_size / 2;
    pin_z_top = (height_cells - 0.5) * cell_size;

    // Snap bump position on shaft
    bump_position = base_height * 0.6;

    // --- BOX BODY ---
    difference() {
        // --- OUTER SHELL (rounded corners, concentric with interior) ---
        translate([exterior_width/2, exterior_depth/2, 0])
            linear_extrude(height = total_height)
                offset(r = box_exterior_radius)
                    offset(r = -box_exterior_radius)
                        square([exterior_width, exterior_depth], center = true);

        // --- INTERIOR CAVITY (rounded corners for printability) ---
        translate([exterior_width/2, exterior_depth/2, box_bottom_thickness])
            linear_extrude(height = interior_height + 1)
                offset(r = box_interior_radius)
                    offset(r = -box_interior_radius)
                        square([interior_width, interior_depth], center = true);

        // --- LID SNAP RECESS (groove around interior perimeter) ---
        // Matches the ridge on the lid lip for snap-fit closure
        if (lid_snap_ridge > 0) {
            snap_recess_z = total_height - lid_snap_position;
            snap_recess_size = lid_snap_ridge + 0.2;  // Slightly larger for clearance

            translate([exterior_width/2, exterior_depth/2, snap_recess_z]) {
                // Recess dimensions match interior
                recess_inner_w = interior_width / 2;
                recess_inner_d = interior_depth / 2;

                // Straight section lengths (stop at corner radius)
                straight_w = interior_width - 2 * box_interior_radius;
                straight_d = interior_depth - 2 * box_interior_radius;

                // Four sides of the recess groove (shortened to not overlap corners)
                // Front and back walls
                for (y_sign = [-1, 1]) {
                    translate([0, y_sign * recess_inner_d, 0])
                        rotate([0, 90, 0])
                            cylinder(h = straight_w, r = snap_recess_size, center = true);
                }
                // Left and right walls
                for (x_sign = [-1, 1]) {
                    translate([x_sign * recess_inner_w, 0, 0])
                        rotate([90, 0, 0])
                            cylinder(h = straight_d, r = snap_recess_size, center = true);
                }
                // Corner quarter-tori (clean rounded corners)
                for (x_sign = [-1, 1]) {
                    for (y_sign = [-1, 1]) {
                        translate([x_sign * (recess_inner_w - box_interior_radius),
                                   y_sign * (recess_inner_d - box_interior_radius), 0])
                            rotate([0, 0, x_sign * y_sign > 0 ? (x_sign > 0 ? 0 : 180) : (x_sign > 0 ? -90 : 90)])
                                rotate_extrude(angle = 90)
                                    translate([box_interior_radius, 0, 0])
                                        circle(r = snap_recess_size);
                    }
                }
            }
        }

        // --- GRID LINE RECESSES (on back wall) ---
        // Cut grooves into the back wall to sit flush over board's raised grid lines
        // Box left edge aligns with board left edge, so grid lines at i*cell_size
        // Extend slightly beyond surfaces (-1/+1) for clean boolean cuts

        // Vertical recesses (for board's Y-direction grid lines)
        // Board grid lines at x = cell_size, 2*cell_size, etc.
        for (i = [1:cols]) {
            if (i * cell_size < exterior_width) {
                translate([i * cell_size - grid_recess_width/2,
                           exterior_depth - grid_recess_depth + 0.01,
                           -1])
                    cube([grid_recess_width, grid_recess_depth, total_height + 2], center = false);
            }
        }

        // Horizontal recesses (for board's X-direction grid lines)
        // Board grid lines at z = cell_size, 2*cell_size, etc. (when mounted)
        for (j = [1:height_cells]) {
            if (j * cell_size < total_height) {
                translate([-1,
                           exterior_depth - grid_recess_depth + 0.01,
                           j * cell_size - grid_recess_width/2])
                    cube([exterior_width + 2, grid_recess_depth, grid_recess_width], center = false);
            }
        }
    }

    // --- MOUNTING PINS (back wall corners, full depth) ---
    for (x = pin_positions_x) {
        for (z = [pin_z_bottom, pin_z_top]) {
            translate([x, exterior_depth, z])
                rotate([-90, 0, 0]) {
                    // Tapered tip for easy insertion
                    cylinder(h = pin_taper_length,
                             d1 = pin_diameter * 0.5,
                             d2 = pin_diameter);

                    // Main cylindrical shaft (full board depth)
                    translate([0, 0, pin_taper_length])
                        cylinder(h = base_height - pin_taper_length,
                                 d = pin_diameter);

                    // Snap-fit retention bump
                    if (pin_snap_bump > 0) {
                        translate([0, 0, bump_position])
                            rotate_extrude()
                                translate([pin_diameter/2, 0, 0])
                                    scale([1, 1.5])
                                        circle(r = pin_snap_bump);
                    }
                }
        }
    }

    // --- GRID DIVIDERS (optional) ---
    if (with_dividers) {
        // Vertical dividers (Y-direction walls)
        // Dividers align with cell boundaries inside the box
        for (i = [1:cols-1]) {
            translate([i * cell_size - box_divider_thickness/2,
                       box_wall_thickness,
                       box_bottom_thickness])
                cube([box_divider_thickness, interior_depth, interior_height]);
        }

        // Horizontal dividers (X-direction walls)
        for (j = [1:rows-1]) {
            translate([box_wall_thickness,
                       j * cell_size - box_divider_thickness/2,
                       box_bottom_thickness])
                cube([interior_width, box_divider_thickness, interior_height]);
        }
    }
}

// ----- PRINT PLATE -----

// Arranges multiple boxes in a grid for printing
// Parameters:
//   count = number of boxes
//   cols  = cells per box in X direction
//   rows  = cells per box in Y direction
//   height_cells = interior height in cell units
//   with_dividers = if true, adds grid dividers inside boxes
module box_plate(count, cols = 2, rows = 2, height_cells = 2, with_dividers = false) {
    // Calculate box dimensions for spacing (include pin length)
    exterior_width = cols * cell_size;
    exterior_depth = rows * cell_size + base_height;  // Add pin length for clearance
    spacing_x = exterior_width + 4;
    spacing_y = exterior_depth + 4;

    // Arrange in square-ish grid
    grid_cols = ceil(sqrt(count));
    for (i = [0:count-1]) {
        grid_col = i % grid_cols;
        grid_row = floor(i / grid_cols);
        translate([grid_col * spacing_x, grid_row * spacing_y, 0])
            box(cols, rows, height_cells, with_dividers);
    }
}
