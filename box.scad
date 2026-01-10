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
    // Box height reduced by lid thickness so box + lid = grid height
    total_height = height_cells * cell_size;

    // Interior dimensions (walls eat into the space)
    interior_width = exterior_width - 2 * box_wall_thickness;
    interior_depth = exterior_depth - 2 * box_wall_thickness;
    interior_height = total_height - box_bottom_thickness;

    // Generate shaft positions along one axis
    // Calculates minimum pins needed, then spreads them evenly
    function shaft_positions_1d(size, max_gap=max_shaft_gap) =
        size == 1 ? [0] :
        let(
            span = size - 1,
            num_segments = ceil(span / max_gap),
            step = span / num_segments
        )
        [for (i = [0:num_segments]) round(i * step)];

    // Pin positions on back wall (X × Z grid)
    // Spread evenly ensuring no gap > max_shaft_gap
    x_indices = shaft_positions_1d(cols);
    z_indices = shaft_positions_1d(height_cells);

    // Convert indices to actual positions
    // X aligned with board hole grid, Z at cell centers
    pin_positions = [for (xi = x_indices)
                     for (zi = z_indices)
                     [xi * cell_size + cell_size/2,        // X position
                      (zi + 0.5) * cell_size]];            // Z position

    // Snap bump position on shaft
    bump_position = base_height * 0.6;

    // --- BOX BODY ---
    difference() {
        // --- OUTER SHELL (rounded front corners, small radius back for plate attachment) ---
        linear_extrude(height = total_height)
            hull() {
                // Front left corner (rounded)
                translate([box_exterior_radius, box_exterior_radius])
                    circle(r = box_exterior_radius);
                // Front right corner (rounded)
                translate([exterior_width - box_exterior_radius, box_exterior_radius])
                    circle(r = box_exterior_radius);
                // Back left corner (small radius)
                translate([box_back_radius, exterior_depth - box_back_radius])
                    circle(r = box_back_radius);
                // Back right corner (small radius)
                translate([exterior_width - box_back_radius, exterior_depth - box_back_radius])
                    circle(r = box_back_radius);
            }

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

    }

    // --- STANDOFF PLATES (clears grid lines) ---
    // Small plates at each pin position to clear the raised grid lines
    // Rounded corners matching square pin heads
    for (pos = pin_positions) {
        translate([pos[0], exterior_depth, pos[1]])
            rotate([-90, 0, 0])
                linear_extrude(height = line_height)
                    offset(r = square_corner_radius)
                        offset(r = -square_corner_radius)
                            square([square_head_size, square_head_size], center = true);
    }

    // --- MOUNTING PINS (back wall corners, full depth) ---
    // Pins start after the standoff plate
    for (pos = pin_positions) {
        translate([pos[0], exterior_depth + line_height, pos[1]])
            rotate([-90, 0, 0]) {
                // Main cylindrical shaft (full board depth)
                cylinder(h = base_height - pin_taper_length,
                         d = pin_diameter);

                // Tapered tip for easy insertion (at the far end)
                translate([0, 0, base_height - pin_taper_length])
                    cylinder(h = pin_taper_length,
                             d1 = pin_diameter,
                             d2 = pin_diameter * 0.5);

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
