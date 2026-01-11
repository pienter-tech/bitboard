// ============================================
// BitBoard - Multi Round Pin Module
// ============================================
//
// Creates round pins with circular/oval heads that span multiple cells.
// Use 1x1 for single round pins, 2x1 for oval pins, etc.
//
// Structure (bottom to top):
//   1. Tapered tips at each shaft position for easy insertion
//   2. Cylindrical shafts with snap-fit bumps
//   3. Chamfered transitions to head
//   4. Rounded head (circle for 1x1, stadium/oval for larger)
//   5. Grip ridge around head edge
//   6. Grid line recesses on bottom of head
//
// Shaft placement uses shaft_positions() from utilities.scad:
//   - 1x1: single shaft at center
//   - 2x1 to 5x1: shafts at ends only
//   - 6x1+: intermediate shafts added (max 4 cell gap)
//   - 2D grids: shafts at grid intersections
//
// Usage:
//   round_pin();                    // Default 1x1 pin
//   round_pin(cols=2, rows=1);      // Oval 2x1 pin
//   round_pin(cols=2, rows=2);      // 2x2 rounded rectangle pin
//   round_pin_plate(5, 2, 1);       // Plate of 5 2x1 pins
//
// ============================================

include <parameters.scad>
use <utilities.scad>

// ============================================
// SINGLE ROUND PIN
// ============================================

// Creates a round pin spanning multiple cells.
// Head shape adapts to dimensions:
//   - 1x1: circle
//   - Nx1 or 1xM: stadium (pill shape)
//   - NxM: rounded rectangle
//
// Parameters:
//   cols = cells in X direction (minimum 1)
//   rows = cells in Y direction (minimum 1)
//
module round_pin(cols = 1, rows = 1) {
    // Shaft positions - uses utility function for even distribution
    shaft_pos = shaft_positions(cols, rows);

    // Corner positions for head shape (hull needs only corners)
    head_corners = corner_positions(cols, rows);

    // Head dimensions
    head_radius = pin_head_diameter / 2;
    head_width = (cols - 1) * cell_size + pin_head_diameter;
    head_depth = (rows - 1) * cell_size + pin_head_diameter;

    // Snap bump Z position
    bump_z = bump_position(pin_shaft_length);

    // ----- SHAFTS -----
    for (pos = shaft_pos) {
        translate([pos[0] * cell_size, pos[1] * cell_size, 0]) {
            // Tapered tip for easy insertion
            cylinder(h = pin_taper_length,
                     d1 = pin_diameter * 0.5,
                     d2 = pin_diameter);

            // Main cylindrical shaft
            translate([0, 0, pin_taper_length])
                cylinder(h = pin_shaft_length - pin_taper_length,
                         d = pin_diameter);

            // Snap-fit retention bump
            snap_bump(pin_diameter, bump_z);

            // Chamfered transition from shaft to head
            translate([0, 0, pin_shaft_length - 0.5])
                cylinder(h = 0.5,
                         d1 = pin_diameter,
                         d2 = pin_head_diameter);
        }
    }

    // ----- HEAD -----
    // Rounded head using hull of circles at corner positions
    translate([(cols - 1) * cell_size / 2,
               (rows - 1) * cell_size / 2,
               pin_shaft_length])
        difference() {
            // Hull of circles creates stadium/oval shape for multi-cell
            hull() {
                for (pos = head_corners) {
                    translate([pos[0] * cell_size - (cols - 1) * cell_size / 2,
                               pos[1] * cell_size - (rows - 1) * cell_size / 2,
                               0])
                        cylinder(h = pin_head_height, r = head_radius);
                }
            }

            // Grid line recesses so head sits flat over raised lines
            grid_line_recesses(cols, rows, head_width, head_depth);
        }

    // ----- GRIP RIDGE -----
    // Rounded ridge around head edge for better grip
    if (pin_head_ridge > 0) {
        ridge_r = pin_head_ridge;
        ridge_z = pin_shaft_length + line_height + ridge_r;

        if (cols == 1 && rows == 1) {
            // Simple full torus for 1x1 circular head
            translate([0, 0, ridge_z])
                rotate_extrude()
                    translate([head_radius, 0, 0])
                        scale([1, 1.5])
                            circle(r = ridge_r);
        } else {
            // Multi-cell: use stadium or rounded rectangle ridge
            span_x = (cols - 1) * cell_size;
            span_y = (rows - 1) * cell_size;

            translate([(cols - 1) * cell_size / 2,
                       (rows - 1) * cell_size / 2,
                       ridge_z]) {

                // Straight edges
                if (cols > 1) {
                    for (y = [-1, 1]) {
                        translate([0, y * (span_y / 2 + head_radius), 0])
                            rotate([0, 90, 0])
                                scale([1.5, 1, 1])
                                    cylinder(h = span_x, r = ridge_r, center = true);
                    }
                }
                if (rows > 1) {
                    for (x = [-1, 1]) {
                        translate([x * (span_x / 2 + head_radius), 0, 0])
                            rotate([90, 0, 0])
                                scale([1, 1.5, 1])
                                    cylinder(h = span_y, r = ridge_r, center = true);
                    }
                }

                // Corner arcs (adapted to shape)
                if (cols == 1) {
                    // Vertical stadium: semicircles at top and bottom
                    for (sy = [-1, 1]) {
                        translate([0, sy * span_y / 2, 0])
                            rotate([0, 0, sy > 0 ? 0 : 180])
                                rotate_extrude(angle = 180)
                                    translate([head_radius, 0, 0])
                                        scale([1, 1.5])
                                            circle(r = ridge_r);
                    }
                } else if (rows == 1) {
                    // Horizontal stadium: semicircles at left and right
                    for (sx = [-1, 1]) {
                        translate([sx * span_x / 2, 0, 0])
                            rotate([0, 0, sx > 0 ? -90 : 90])
                                rotate_extrude(angle = 180)
                                    translate([head_radius, 0, 0])
                                        scale([1, 1.5])
                                            circle(r = ridge_r);
                    }
                } else {
                    // Full rounded rectangle: quarter-tori at corners
                    for (sx = [-1, 1]) {
                        for (sy = [-1, 1]) {
                            translate([sx * span_x / 2, sy * span_y / 2, 0])
                                rotate([0, 0, sx * sy > 0 ?
                                              (sx > 0 ? 0 : 180) :
                                              (sx > 0 ? -90 : 90)])
                                    quarter_torus(head_radius, ridge_r);
                        }
                    }
                }
            }
        }
    }
}

// ============================================
// PRINT PLATE
// ============================================

// Arranges multiple round pins in a grid for printing.
//
// Parameters:
//   count = number of pins
//   cols  = cells per pin in X direction
//   rows  = cells per pin in Y direction
//
module round_pin_plate(count, cols = 1, rows = 1) {
    pin_width = component_width(cols, pin_head_diameter);
    pin_depth = component_depth(rows, pin_head_diameter);

    component_plate(count, pin_width, pin_depth)
        round_pin(cols, rows);
}

// ============================================
// LEGACY ALIAS
// ============================================

// For backwards compatibility with old code
module single_round_pin_plate(count) {
    round_pin_plate(count, cols = 1, rows = 1);
}
