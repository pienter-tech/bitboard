// ============================================
// BitBoard - Box Lid Module
// ============================================
//
// Creates snap-fit lids for pin storage boxes.
// The lid has a lip that fits inside the box opening.
//
// Features:
//   - Configurable size (matches box cols x rows)
//   - Inner lip for secure fit
//   - Rounded corners matching box
//   - Small clearance for easy on/off
//
// Usage:
//   box_lid();                    // Default 2x2 lid
//   box_lid(cols=3, rows=3);      // 3x3 lid
//   box_lid_plate(4, 2, 2);       // Plate of 4 2x2 lids
//
// ============================================

include <parameters.scad>

// ----- SINGLE LID -----

// Creates a lid for a storage box
// Parameters:
//   cols = interior cells in X direction (must match box)
//   rows = interior cells in Y direction (must match box)
module box_lid(cols = 2, rows = 2) {
    // Box exterior dimensions (grid-aligned, same as box.scad)
    box_ext_width = cols * cell_size;
    box_ext_depth = rows * cell_size;

    // Box interior dimensions
    box_int_width = box_ext_width - 2 * box_wall_thickness;
    box_int_depth = box_ext_depth - 2 * box_wall_thickness;

    // Lid exterior dimensions (with overhang)
    lid_width = box_ext_width + 2 * lid_overhang;
    lid_depth = box_ext_depth + 2 * lid_overhang;

    // Lip dimensions (fits inside box opening with clearance)
    lip_width = box_int_width - 2 * lid_clearance;
    lip_depth = box_int_depth - 2 * lid_clearance;

    // Lip corner radius (concentric with box interior, minus clearance)
    lip_radius = max(0.1, box_interior_radius - lid_clearance);

    // --- TOP PLATE ---
    translate([lid_width/2, lid_depth/2, 0])
        linear_extrude(height = lid_thickness)
            offset(r = box_exterior_radius)
                offset(r = -box_exterior_radius)
                    square([lid_width, lid_depth], center = true);

    // --- INNER LIP ---
    translate([lid_width/2, lid_depth/2, lid_thickness])
        linear_extrude(height = lid_lip_height)
            offset(r = lip_radius)
                offset(r = -lip_radius)
                    square([lip_width, lip_depth], center = true);

    // --- SNAP RIDGE (around the lip perimeter) ---
    // Creates a small ridge that clicks into the box recess
    if (lid_snap_ridge > 0) {
        ridge_z = lid_thickness + lid_snap_position;

        // Ridge profile dimensions
        ridge_inner_w = lip_width / 2;
        ridge_inner_d = lip_depth / 2;

        translate([lid_width/2, lid_depth/2, ridge_z]) {
            // Four sides of the ridge
            // Front and back (X-direction ridges)
            for (y_sign = [-1, 1]) {
                translate([0, y_sign * ridge_inner_d, 0])
                    rotate([0, 90, 0])
                        cylinder(h = lip_width - 2 * lip_radius, r = lid_snap_ridge, center = true);
            }
            // Left and right (Y-direction ridges)
            for (x_sign = [-1, 1]) {
                translate([x_sign * ridge_inner_w, 0, 0])
                    rotate([90, 0, 0])
                        cylinder(h = lip_depth - 2 * lip_radius, r = lid_snap_ridge, center = true);
            }
            // Corner quarter-tori
            for (x_sign = [-1, 1]) {
                for (y_sign = [-1, 1]) {
                    translate([x_sign * (ridge_inner_w - lip_radius),
                               y_sign * (ridge_inner_d - lip_radius), 0])
                        rotate([0, 0, x_sign * y_sign > 0 ? (x_sign > 0 ? 0 : 180) : (x_sign > 0 ? -90 : 90)])
                            rotate_extrude(angle = 90)
                                translate([lip_radius, 0, 0])
                                    circle(r = lid_snap_ridge);
                }
            }
        }
    }
}

// ----- PRINT PLATE -----

// Arranges multiple lids in a grid for printing
// Parameters:
//   count = number of lids
//   cols  = cells per lid in X direction
//   rows  = cells per lid in Y direction
module box_lid_plate(count, cols = 2, rows = 2) {
    // Calculate lid dimensions for spacing (box exterior is grid-aligned)
    lid_width = cols * cell_size + 2 * lid_overhang;
    lid_depth = rows * cell_size + 2 * lid_overhang;
    spacing_x = lid_width + 4;
    spacing_y = lid_depth + 4;

    // Arrange in square-ish grid
    grid_cols = ceil(sqrt(count));
    for (i = [0:count-1]) {
        grid_col = i % grid_cols;
        grid_row = floor(i / grid_cols);
        translate([grid_col * spacing_x, grid_row * spacing_y, 0])
            box_lid(cols, rows);
    }
}
