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
//   - Pin grid distributed using shaft_positions() for stability
//   - Rounded interior corners for better printability
//   - Optional grid dividers for organized storage
//   - Rounded exterior corners matching other components
//   - Snap-fit lid support
//
// Mounting:
//   - Pins protrude from the back wall (Y+ side)
//   - Push directly onto board edge holes
//   - Full pin depth (base_height) for strong connection
//
// Dimensions:
//   - Exterior follows grid: cols*10mm x rows*10mm x height_cells*10mm
//   - Walls (2mm) eat into interior space
//   - Box edges align with board cell boundaries when mounted
//
// Usage:
//   box();                                 // Default 2x2 box, 2 cells tall
//   box(cols=3, rows=3, height_cells=3);   // 3x3x3 box (30x30x30mm)
//   box(cols=2, rows=2, with_dividers=true); // With grid dividers
//   box_plate(4, 2, 2, 2);                 // Plate of 4 2x2x2 boxes
//
// ============================================

include <parameters.scad>
use <utilities.scad>

// ============================================
// SINGLE BOX
// ============================================

// Creates a storage box with full-depth corner pins for board attachment.
//
// Parameters:
//   cols          = interior cells in X direction (minimum 1)
//   rows          = interior cells in Y direction (minimum 1)
//   height_cells  = interior height in cell units (default 2 = 20mm)
//   with_dividers = if true, adds grid dividers inside
//
module box(cols = 2, rows = 2, height_cells = 2, with_dividers = false) {
    // ----- EXTERIOR DIMENSIONS -----
    // Grid-aligned for board cell matching
    exterior_width = cols * cell_size;
    exterior_depth = rows * cell_size;
    total_height = height_cells * cell_size;

    // ----- INTERIOR DIMENSIONS -----
    interior_width = exterior_width - 2 * box_wall_thickness;
    interior_depth = exterior_depth - 2 * box_wall_thickness;
    interior_height = total_height - box_bottom_thickness;

    // ----- PIN POSITIONS -----
    // Distributed using shaft_positions for even coverage
    x_indices = shaft_positions_1d(cols);
    z_indices = shaft_positions_1d(height_cells);

    // Convert to actual coordinates
    pin_positions = [for (xi = x_indices)
                     for (zi = z_indices)
                     [xi * cell_size + cell_size / 2,   // X at cell center
                      (zi + 0.5) * cell_size]];         // Z at cell center

    // Snap bump position
    bump_z = bump_position(base_height);

    // ----- BOX BODY -----
    difference() {
        // Outer shell with asymmetric corners:
        // - Front corners: rounded for aesthetics
        // - Back corners: small radius for plate attachment
        linear_extrude(height = total_height)
            hull() {
                // Front left (rounded)
                translate([box_exterior_radius, box_exterior_radius])
                    circle(r = box_exterior_radius);
                // Front right (rounded)
                translate([exterior_width - box_exterior_radius, box_exterior_radius])
                    circle(r = box_exterior_radius);
                // Back left (small radius)
                translate([box_back_radius, exterior_depth - box_back_radius])
                    circle(r = box_back_radius);
                // Back right (small radius)
                translate([exterior_width - box_back_radius, exterior_depth - box_back_radius])
                    circle(r = box_back_radius);
            }

        // Interior cavity with rounded corners
        translate([exterior_width / 2, exterior_depth / 2, box_bottom_thickness])
            linear_extrude(height = interior_height + 1)
                rounded_rectangle(interior_width, interior_depth, box_interior_radius);

        // ----- LID SNAP RECESS -----
        // Groove around interior perimeter for snap-fit lid
        if (lid_snap_ridge > 0) {
            snap_recess_z = total_height - lid_snap_position;
            snap_recess_size = lid_snap_ridge + 0.2;  // Clearance

            translate([exterior_width / 2, exterior_depth / 2, snap_recess_z]) {
                // Recess dimensions
                recess_inner_w = interior_width / 2;
                recess_inner_d = interior_depth / 2;
                straight_w = interior_width - 2 * box_interior_radius;
                straight_d = interior_depth - 2 * box_interior_radius;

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
                // Corner quarter-tori
                for (x_sign = [-1, 1]) {
                    for (y_sign = [-1, 1]) {
                        translate([x_sign * (recess_inner_w - box_interior_radius),
                                   y_sign * (recess_inner_d - box_interior_radius), 0])
                            rotate([0, 0, x_sign * y_sign > 0 ?
                                          (x_sign > 0 ? 0 : 180) :
                                          (x_sign > 0 ? -90 : 90)])
                                quarter_torus(box_interior_radius, snap_recess_size, 1);
                    }
                }
            }
        }
    }

    // ----- STANDOFF PLATES -----
    // Small plates at each pin position to clear raised grid lines
    for (pos = pin_positions) {
        translate([pos[0], exterior_depth, pos[1]])
            rotate([-90, 0, 0])
                linear_extrude(height = line_height)
                    rounded_rectangle(square_head_size, square_head_size,
                                     square_corner_radius);
    }

    // ----- MOUNTING PINS -----
    // Full-depth pins for strong board attachment
    for (pos = pin_positions) {
        translate([pos[0], exterior_depth + line_height, pos[1]])
            rotate([-90, 0, 0]) {
                // Main shaft (stopping before taper)
                cylinder(h = base_height - pin_taper_length, d = pin_diameter);

                // Tapered tip at far end
                translate([0, 0, base_height - pin_taper_length])
                    cylinder(h = pin_taper_length,
                             d1 = pin_diameter,
                             d2 = pin_diameter * 0.5);

                // Snap-fit retention bump
                snap_bump(pin_diameter, bump_z);
            }
    }

    // ----- GRID DIVIDERS -----
    if (with_dividers) {
        // Vertical dividers (Y-direction walls)
        for (i = [1:cols - 1]) {
            translate([i * cell_size - box_divider_thickness / 2,
                       box_wall_thickness,
                       box_bottom_thickness])
                cube([box_divider_thickness, interior_depth, interior_height]);
        }

        // Horizontal dividers (X-direction walls)
        for (j = [1:rows - 1]) {
            translate([box_wall_thickness,
                       j * cell_size - box_divider_thickness / 2,
                       box_bottom_thickness])
                cube([interior_width, box_divider_thickness, interior_height]);
        }
    }
}

// ============================================
// PRINT PLATE
// ============================================

// Arranges multiple boxes in a grid for printing.
//
// Parameters:
//   count         = number of boxes
//   cols          = cells per box in X direction
//   rows          = cells per box in Y direction
//   height_cells  = interior height in cell units
//   with_dividers = if true, adds grid dividers inside boxes
//
module box_plate(count, cols = 2, rows = 2, height_cells = 2, with_dividers = false) {
    // Include pin length for Y spacing
    box_width = cols * cell_size;
    box_depth = rows * cell_size + base_height;

    component_plate(count, box_width, box_depth)
        box(cols, rows, height_cells, with_dividers);
}
