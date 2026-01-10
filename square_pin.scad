// ============================================
// BitBoard - Square Pin Module
// ============================================
//
// Creates pins with square/rectangular heads that span multiple cells.
// Use 1x1 for single square pins, 2x1 for double pins, etc.
//
// Structure (bottom to top):
//   1. Tapered tips at each corner for easy insertion
//   2. Cylindrical shafts with snap-fit bumps
//   3. Flat rectangular head with rounded corners and grip ridge
//   4. Grid line recesses on bottom of head
//
// Shaft placement:
//   - 1x1: single shaft at center
//   - 2x1 to 5x1: shafts at ends only
//   - 6x1+: intermediate shafts added (max 4 cell gap)
//   - 2D grids: shafts at grid intersections of X/Y positions
//
// Usage:
//   square_pin();                    // Default 2x1 pin
//   square_pin(cols=1, rows=1);      // Single square pin
//   square_pin(cols=3, rows=2);      // 3x2 large pin
//   square_pin_plate(5, 2, 1);       // Plate of 5 2x1 pins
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

// ----- SINGLE SQUARE PIN -----

// Creates a pin spanning multiple cells
// Parameters:
//   cols = cells in X direction (minimum 1)
//   rows = cells in Y direction (minimum 1)
module square_pin(cols = 2, rows = 1) {
    bump_position = pin_shaft_length * 0.6;

    // --- SHAFT POSITIONS ---
    // Generate positions ensuring no gap > max_shaft_gap
    shaft_pos = shaft_positions(cols, rows);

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
        }
    }

    // --- HEAD ---
    // Rectangular head with rounded corners, spanning all cells
    head_width = (cols - 1) * cell_size + square_head_size;
    head_depth = (rows - 1) * cell_size + square_head_size;

    // Grid line recess dimensions (slightly larger than actual lines)
    grid_recess_width = line_width + 0.4;
    grid_recess_depth = line_height + 0.4;

    // Position head centered over all shafts
    translate([(cols - 1) * cell_size / 2,
               (rows - 1) * cell_size / 2,
               pin_shaft_length])
        difference() {
            // Rounded rectangle head using offset technique:
            // offset(+r) then offset(-r) on a square creates rounded corners
            linear_extrude(height = square_head_height)
                offset(r = square_corner_radius)
                    offset(r = -square_corner_radius)
                        square([head_width, head_depth], center = true);

            // --- GRID LINE RECESSES ---
            // Cut channels on bottom of head so it sits flat over grid lines
            // Grid lines are at cell boundaries (cell_size/2 from first hole)

            // Vertical recesses (for grid lines running in Y direction)
            // Only needed between cells, not at edges
            for (i = [1:cols-1]) {
                translate([(i - cols/2) * cell_size, 0, -0.01])
                    cube([grid_recess_width, head_depth + 1, grid_recess_depth],
                         center = true);
            }

            // Horizontal recesses (for grid lines running in X direction)
            for (i = [1:rows-1]) {
                translate([0, (i - rows/2) * cell_size, -0.01])
                    cube([head_width + 1, grid_recess_width, grid_recess_depth],
                         center = true);
            }
        }

    // Grip ridge around edge - positioned above grid lines
    // Uses quarter-tori at corners and cylinders for straight edges
    if (pin_head_ridge > 0) {
        // Ridge profile (same as shaft bump - elongated circle)
        ridge_r = pin_head_ridge;

        // Inner rectangle dimensions (where ridge attaches to head)
        inner_w = head_width / 2 - square_corner_radius;
        inner_d = head_depth / 2 - square_corner_radius;
        corner_r = square_corner_radius;  // Radius of head corners

        translate([(cols - 1) * cell_size / 2,
                   (rows - 1) * cell_size / 2,
                   pin_shaft_length + line_height + ridge_r]) {

            // Straight edges (cylinders at outer edge of head)
            // Top and bottom edges (at y = ±head_depth/2)
            for (y = [-1, 1]) {
                translate([0, y * head_depth / 2, 0])
                    rotate([0, 90, 0])
                        scale([1.5, 1, 1])
                            cylinder(h = inner_w * 2, r = ridge_r, center = true);
            }
            // Left and right edges (at x = ±head_width/2)
            for (x = [-1, 1]) {
                translate([x * head_width / 2, 0, 0])
                    rotate([90, 0, 0])
                        scale([1, 1.5, 1])
                            cylinder(h = inner_d * 2, r = ridge_r, center = true);
            }

            // Corner quarter-tori
            for (sx = [-1, 1]) {
                for (sy = [-1, 1]) {
                    translate([sx * inner_w, sy * inner_d, 0])
                        rotate([0, 0, sx * sy > 0 ? (sx > 0 ? 0 : 180) : (sx > 0 ? -90 : 90)])
                            rotate_extrude(angle = 90)
                                translate([corner_r, 0, 0])
                                    scale([1, 1.5])
                                        circle(r = ridge_r);
                }
            }
        }
    }
}

// ----- PRINT PLATE -----

// Arranges multiple square pins in a grid for printing
// Parameters:
//   count = number of pins
//   cols  = cells per pin in X direction
//   rows  = cells per pin in Y direction
module square_pin_plate(count, cols = 2, rows = 1) {
    // Calculate pin dimensions for spacing
    pin_width = (cols - 1) * cell_size + square_head_size;
    pin_depth = (rows - 1) * cell_size + square_head_size;
    spacing_x = pin_width + 4;
    spacing_y = pin_depth + 4;

    // Arrange in square-ish grid
    grid_cols = ceil(sqrt(count));
    for (i = [0:count-1]) {
        grid_col = i % grid_cols;
        grid_row = floor(i / grid_cols);
        translate([grid_col * spacing_x, grid_row * spacing_y, 0])
            square_pin(cols, rows);
    }
}

// ----- LEGACY ALIASES -----
// For backwards compatibility with old code

module double_pin() {
    square_pin(cols = 2, rows = 1);
}

module double_pin_plate(count) {
    square_pin_plate(count, cols = 2, rows = 1);
}
