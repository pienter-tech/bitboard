// ============================================
// BitBoard - Multi Round Pin Module
// ============================================
//
// Creates round pins with circular/oval heads that span multiple cells.
// Use 1x1 for single round pins, 2x1 for oval pins, etc.
//
// Structure (bottom to top):
//   1. Tapered tips at each corner for easy insertion
//   2. Cylindrical shafts with snap-fit bumps
//   3. Chamfered transitions to head
//   4. Rounded head (circle for 1x1, stadium/oval for larger)
//   5. Grip ridge around head edge
//   6. Grid line recesses on bottom of head
//
// Shaft placement (same as square_pin):
//   - 1x1: single shaft at center
//   - 2x1 to 5x1: shafts at ends only
//   - 6x1+: intermediate shafts added (max 4 cell gap)
//   - 2D grids: shafts at grid intersections of X/Y positions
//
// Usage:
//   round_pin();                    // Default 1x1 pin
//   round_pin(cols=2, rows=1);      // Oval 2x1 pin
//   round_pin(cols=2, rows=2);      // 2x2 rounded rectangle pin
//   round_pin_plate(5, 2, 1);       // Plate of 5 2x1 pins
//
// ============================================

include <parameters.scad>

// ----- SHAFT POSITION HELPERS -----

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

// Generate all shaft positions for a cols x rows grid
function shaft_positions(cols, rows) =
    let(
        x_pos = shaft_positions_1d(cols),
        y_pos = shaft_positions_1d(rows)
    )
    [for (x = x_pos, y = y_pos) [x, y]];

// ----- SINGLE ROUND PIN -----

// Creates a round pin spanning multiple cells
// Parameters:
//   cols = cells in X direction (minimum 1)
//   rows = cells in Y direction (minimum 1)
module round_pin(cols = 1, rows = 1) {
    bump_position = pin_shaft_length * 0.6;

    // --- SHAFT POSITIONS ---
    // Generate positions ensuring no gap > max_shaft_gap
    shaft_pos = shaft_positions(cols, rows);

    // Corner positions for head shape (hull needs only corners)
    head_corners = cols == 1 && rows == 1 ? [[0, 0]] :
                   cols == 1 ? [[0, 0], [0, rows-1]] :
                   rows == 1 ? [[0, 0], [cols-1, 0]] :
                   [[0, 0], [cols-1, 0], [0, rows-1], [cols-1, rows-1]];

    // --- SHAFTS ---
    // Create a shaft at each position
    for (pos = shaft_pos) {
        translate([pos[0] * cell_size, pos[1] * cell_size, 0]) {

            // Tapered tip - cone for easy insertion
            cylinder(h = pin_taper_length,
                     d1 = pin_diameter * 0.5,
                     d2 = pin_diameter);

            // Main cylindrical shaft
            translate([0, 0, pin_taper_length])
                cylinder(h = pin_shaft_length - pin_taper_length,
                         d = pin_diameter);

            // Snap-fit retention bump
            if (pin_snap_bump > 0) {
                translate([0, 0, bump_position])
                    rotate_extrude()
                        translate([pin_diameter/2, 0, 0])
                            scale([1, 1.5])
                                circle(r = pin_snap_bump);
            }

            // Chamfered transition from shaft to head
            translate([0, 0, pin_shaft_length - 0.5])
                cylinder(h = 0.5,
                         d1 = pin_diameter,
                         d2 = pin_head_diameter);
        }
    }

    // --- HEAD ---
    // Rounded head using hull of circles at corner positions
    head_radius = pin_head_diameter / 2;

    // Grid line recess dimensions (slightly larger than actual lines)
    grid_recess_width = line_width + 0.4;
    grid_recess_depth = line_height + 0.4;

    // Position head centered over all shafts
    translate([(cols - 1) * cell_size / 2,
               (rows - 1) * cell_size / 2,
               pin_shaft_length])
        difference() {
            // Hull of circles creates stadium/oval shape for multi-cell
            // Single circle for 1x1
            hull() {
                for (pos = head_corners) {
                    translate([pos[0] * cell_size - (cols - 1) * cell_size / 2,
                               pos[1] * cell_size - (rows - 1) * cell_size / 2,
                               0])
                        cylinder(h = pin_head_height, r = head_radius);
                }
            }

            // --- GRID LINE RECESSES ---
            // Cut channels on bottom of head so it sits flat over grid lines
            // Grid lines are at cell boundaries (cell_size/2 from first hole)

            // Vertical recesses (for grid lines running in Y direction)
            for (i = [1:cols-1]) {
                translate([(i - cols/2) * cell_size, 0, -0.01])
                    cube([grid_recess_width,
                          (rows - 1) * cell_size + pin_head_diameter + 1,
                          grid_recess_depth],
                         center = true);
            }

            // Horizontal recesses (for grid lines running in X direction)
            for (i = [1:rows-1]) {
                translate([0, (i - rows/2) * cell_size, -0.01])
                    cube([(cols - 1) * cell_size + pin_head_diameter + 1,
                          grid_recess_width,
                          grid_recess_depth],
                         center = true);
            }
        }

    // --- GRIP RIDGE ---
    // Rounded ridge around head edge, positioned above grid lines
    if (pin_head_ridge > 0) {
        ridge_r = pin_head_ridge;

        if (cols == 1 && rows == 1) {
            // Simple full torus for 1x1
            translate([0, 0, pin_shaft_length + line_height + ridge_r])
                rotate_extrude()
                    translate([head_radius, 0, 0])
                        scale([1, 1.5])
                            circle(r = ridge_r);
        } else {
            // Multi-cell: semicircles/quarter-tori at corners + straight edges
            // Dimensions for positioning
            span_x = (cols - 1) * cell_size;  // Distance between corner centers in X
            span_y = (rows - 1) * cell_size;  // Distance between corner centers in Y

            translate([(cols - 1) * cell_size / 2,
                       (rows - 1) * cell_size / 2,
                       pin_shaft_length + line_height + ridge_r]) {

                // Straight edges (cylinders)
                if (cols > 1) {
                    // Top and bottom edges
                    for (y = [-1, 1]) {
                        translate([0, y * (span_y / 2 + head_radius), 0])
                            rotate([0, 90, 0])
                                scale([1.5, 1, 1])
                                    cylinder(h = span_x, r = ridge_r, center = true);
                    }
                }
                if (rows > 1) {
                    // Left and right edges
                    for (x = [-1, 1]) {
                        translate([x * (span_x / 2 + head_radius), 0, 0])
                            rotate([90, 0, 0])
                                scale([1, 1.5, 1])
                                    cylinder(h = span_y, r = ridge_r, center = true);
                    }
                }

                // Corner arcs (semicircles or quarter-tori depending on shape)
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
                                rotate([0, 0, sx * sy > 0 ? (sx > 0 ? 0 : 180) : (sx > 0 ? -90 : 90)])
                                    rotate_extrude(angle = 90)
                                        translate([head_radius, 0, 0])
                                            scale([1, 1.5])
                                                circle(r = ridge_r);
                        }
                    }
                }
            }
        }
    }
}

// ----- PRINT PLATE -----

// Arranges multiple round pins in a grid for printing
// Parameters:
//   count = number of pins
//   cols  = cells per pin in X direction
//   rows  = cells per pin in Y direction
module round_pin_plate(count, cols = 1, rows = 1) {
    // Calculate pin dimensions for spacing
    pin_width = (cols - 1) * cell_size + pin_head_diameter;
    pin_depth = (rows - 1) * cell_size + pin_head_diameter;
    spacing_x = pin_width + 4;
    spacing_y = pin_depth + 4;

    // Arrange in square-ish grid
    grid_cols = ceil(sqrt(count));
    for (i = [0:count-1]) {
        grid_col = i % grid_cols;
        grid_row = floor(i / grid_cols);
        translate([grid_col * spacing_x, grid_row * spacing_y, 0])
            round_pin(cols, rows);
    }
}

// ----- LEGACY ALIAS -----
// For backwards compatibility - single pin plate
module single_round_pin_plate(count) {
    round_pin_plate(count, cols = 1, rows = 1);
}
