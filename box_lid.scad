// ============================================
// BitBoard - Box Lid Module
// ============================================
//
// Creates snap-fit lids for pin storage boxes.
// The lid has a lip that fits inside the box opening with
// a snap-fit ridge for secure closure.
//
// Features:
//   - Configurable size (matches box cols x rows)
//   - Inner lip for secure fit with snap-fit ridge
//   - Pin holes in grid pattern for storing pins in lid
//   - Finger recesses for easy lid removal
//   - Rounded corners matching box exterior
//   - Chamfered bottom edge for print quality
//
// Usage:
//   box_lid();                    // Default 2x2 lid
//   box_lid(cols=3, rows=3);      // 3x3 lid
//   box_lid_plate(4, 2, 2);       // Plate of 4 2x2 lids
//
// ============================================

include <parameters.scad>
use <utilities.scad>

// ============================================
// FINGER RECESS
// ============================================

// Creates a curved recess for easy lid removal.
// Used on the sides of the lid where fingers can grip.
//
// Parameters:
//   width = width of the recess
//
module finger_recess(width) {
    // Pill-shaped scoop using hull of two spheres
    hull() {
        translate([-width / 2 + lid_recess_depth, 0, 0])
            sphere(r = lid_recess_depth);
        translate([width / 2 - lid_recess_depth, 0, 0])
            sphere(r = lid_recess_depth);
    }
}

// ============================================
// SINGLE LID
// ============================================

// Creates a lid for a storage box.
//
// Parameters:
//   cols = interior cells in X direction (must match box)
//   rows = interior cells in Y direction (must match box)
//
module box_lid(cols = 2, rows = 2) {
    // ----- BOX DIMENSIONS (same as box.scad) -----
    box_ext_width = cols * cell_size;
    box_ext_depth = rows * cell_size;
    box_int_width = box_ext_width - 2 * box_wall_thickness;
    box_int_depth = box_ext_depth - 2 * box_wall_thickness;

    // ----- LID DIMENSIONS -----
    lid_width = box_ext_width + 2 * lid_overhang;
    lid_depth = box_ext_depth + 2 * lid_overhang;

    // ----- LIP DIMENSIONS -----
    // Lip fits inside box opening with clearance
    lip_width = box_int_width - 2 * lid_clearance;
    lip_depth = box_int_depth - 2 * lid_clearance;
    lip_radius = max(0.1, box_interior_radius - lid_clearance);

    // ----- HOLE DIMENSIONS -----
    hole_size = hole_diameter + hole_compensation;

    // ----- TOP PLATE -----
    difference() {
        union() {
            // Main plate with chamfered bottom
            translate([0, 0, bottom_chamfer])
                linear_extrude(height = lid_thickness - bottom_chamfer)
                    hull() {
                        // Front left (rounded)
                        translate([box_exterior_radius, box_exterior_radius])
                            circle(r = box_exterior_radius);
                        // Front right (rounded)
                        translate([lid_width - box_exterior_radius, box_exterior_radius])
                            circle(r = box_exterior_radius);
                        // Back left (small radius)
                        translate([box_back_radius, lid_depth - box_back_radius])
                            circle(r = box_back_radius);
                        // Back right (small radius)
                        translate([lid_width - box_back_radius, lid_depth - box_back_radius])
                            circle(r = box_back_radius);
                    }

            // Bottom chamfer using hull transition
            hull() {
                // Bottom layer (inset by chamfer)
                linear_extrude(height = 0.01)
                    hull() {
                        translate([box_exterior_radius + bottom_chamfer,
                                   box_exterior_radius + bottom_chamfer])
                            circle(r = box_exterior_radius);
                        translate([lid_width - box_exterior_radius - bottom_chamfer,
                                   box_exterior_radius + bottom_chamfer])
                            circle(r = box_exterior_radius);
                        translate([box_back_radius + bottom_chamfer,
                                   lid_depth - box_back_radius - bottom_chamfer])
                            circle(r = box_back_radius);
                        translate([lid_width - box_back_radius - bottom_chamfer,
                                   lid_depth - box_back_radius - bottom_chamfer])
                            circle(r = box_back_radius);
                    }
                // Top of chamfer (full size)
                translate([0, 0, bottom_chamfer])
                    linear_extrude(height = 0.01)
                        hull() {
                            translate([box_exterior_radius, box_exterior_radius])
                                circle(r = box_exterior_radius);
                            translate([lid_width - box_exterior_radius, box_exterior_radius])
                                circle(r = box_exterior_radius);
                            translate([box_back_radius, lid_depth - box_back_radius])
                                circle(r = box_back_radius);
                            translate([lid_width - box_back_radius, lid_depth - box_back_radius])
                                circle(r = box_back_radius);
                        }
            }
        }

        // ----- FINGER RECESSES -----
        // On left and right sides (X edges)
        for (x_pos = [0, lid_width]) {
            translate([x_pos, lid_depth / 2, lid_thickness + 0.1])
                rotate([0, 0, 90])
                    finger_recess(min(lid_recess_width, lid_depth - 4));
        }

        // ----- PIN HOLES -----
        // Grid pattern for storing pins in the lid
        hole_margin = 0.2;
        for (col = [0:cols - 1]) {
            for (row = [0:rows - 1]) {
                translate([cell_size / 2 + col * cell_size,
                           cell_size / 2 + row * cell_size,
                           0]) {
                    // Entry chamfer for easy insertion
                    translate([0, 0, -0.01])
                        cylinder(h = chamfer_size + 0.01,
                                 d1 = hole_size + 2 * chamfer_size,
                                 d2 = hole_size);
                    // Straight section
                    translate([0, 0, chamfer_size])
                        cylinder(h = pin_shaft_length + hole_margin -
                                     chamfer_size - pin_taper_length,
                                 d = hole_size);
                    // Tapered bottom matching pin tip
                    translate([0, 0, pin_shaft_length + hole_margin - pin_taper_length])
                        cylinder(h = pin_taper_length,
                                 d1 = hole_size,
                                 d2 = hole_size * 0.5);
                }
            }
        }
    }

    // ----- INNER LIP -----
    // Fits inside box opening
    translate([lid_width / 2, lid_depth / 2, lid_thickness])
        linear_extrude(height = lid_lip_height)
            rounded_rectangle(lip_width, lip_depth, lip_radius);

    // ----- SNAP RIDGE -----
    // Small ridge around lip perimeter that clicks into box recess
    if (lid_snap_ridge > 0) {
        ridge_z = lid_thickness + lid_snap_position;
        ridge_inner_w = lip_width / 2;
        ridge_inner_d = lip_depth / 2;
        straight_w = lip_width - 2 * lip_radius;
        straight_d = lip_depth - 2 * lip_radius;

        translate([lid_width / 2, lid_depth / 2, ridge_z]) {
            // Front and back ridges
            for (y_sign = [-1, 1]) {
                translate([0, y_sign * ridge_inner_d, 0])
                    rotate([0, 90, 0])
                        cylinder(h = straight_w, r = lid_snap_ridge, center = true);
            }
            // Left and right ridges
            for (x_sign = [-1, 1]) {
                translate([x_sign * ridge_inner_w, 0, 0])
                    rotate([90, 0, 0])
                        cylinder(h = straight_d, r = lid_snap_ridge, center = true);
            }
            // Corner quarter-tori
            for (x_sign = [-1, 1]) {
                for (y_sign = [-1, 1]) {
                    translate([x_sign * (ridge_inner_w - lip_radius),
                               y_sign * (ridge_inner_d - lip_radius), 0])
                        rotate([0, 0, x_sign * y_sign > 0 ?
                                      (x_sign > 0 ? 0 : 180) :
                                      (x_sign > 0 ? -90 : 90)])
                            quarter_torus(lip_radius, lid_snap_ridge, 1);
                }
            }
        }
    }
}

// ============================================
// PRINT PLATE
// ============================================

// Arranges multiple lids in a grid for printing.
//
// Parameters:
//   count = number of lids
//   cols  = cells per lid in X direction
//   rows  = cells per lid in Y direction
//
module box_lid_plate(count, cols = 2, rows = 2) {
    lid_w = cols * cell_size + 2 * lid_overhang;
    lid_d = rows * cell_size + 2 * lid_overhang;

    component_plate(count, lid_w, lid_d)
        box_lid(cols, rows);
}
