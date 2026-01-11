// ============================================
// BitBoard - Square Pin Module
// ============================================
//
// Creates pins with square/rectangular heads that span multiple cells.
// Use 1x1 for single square pins, 2x1 for double pins, etc.
//
// Structure (bottom to top):
//   1. Tapered tips at each shaft position for easy insertion
//   2. Cylindrical shafts with snap-fit bumps
//   3. Flat rectangular head with rounded corners
//   4. Grip ridge around head edge
//   5. Grid line recesses on bottom of head
//
// Shaft placement uses shaft_positions() from utilities.scad:
//   - 1x1: single shaft at center
//   - 2x1 to 5x1: shafts at ends only
//   - 6x1+: intermediate shafts added (max 4 cell gap)
//   - 2D grids: shafts at grid intersections
//
// Usage:
//   square_pin();                    // Default 2x1 pin
//   square_pin(cols=1, rows=1);      // Single square pin
//   square_pin(cols=3, rows=2);      // 3x2 large pin
//   square_pin_plate(5, 2, 1);       // Plate of 5 2x1 pins
//
// ============================================

include <parameters.scad>
use <utilities.scad>

// ============================================
// SINGLE SQUARE PIN
// ============================================

// Creates a pin spanning multiple cells with a rectangular head.
//
// Parameters:
//   cols = cells in X direction (minimum 1)
//   rows = cells in Y direction (minimum 1)
//
module square_pin(cols = 2, rows = 1) {
    // Shaft positions - uses utility function for even distribution
    shaft_pos = shaft_positions(cols, rows);

    // Head dimensions
    head_width = component_width(cols, square_head_size);
    head_depth = component_depth(rows, square_head_size);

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
        }
    }

    // ----- HEAD -----
    // Rectangular head with rounded corners
    translate([(cols - 1) * cell_size / 2,
               (rows - 1) * cell_size / 2,
               pin_shaft_length])
        difference() {
            // Rounded rectangle using offset technique
            linear_extrude(height = square_head_height)
                rounded_rectangle(head_width, head_depth, square_corner_radius);

            // Grid line recesses so head sits flat over raised lines
            grid_line_recesses(cols, rows, head_width, head_depth);
        }

    // ----- GRIP RIDGE -----
    // Rounded ridge around head edge for better grip
    if (pin_head_ridge > 0) {
        ridge_r = pin_head_ridge;
        ridge_z = pin_shaft_length + line_height + ridge_r;

        translate([(cols - 1) * cell_size / 2,
                   (rows - 1) * cell_size / 2,
                   ridge_z])
            rectangular_ridge(head_width, head_depth,
                             square_corner_radius, ridge_r);
    }
}

// ============================================
// PRINT PLATE
// ============================================

// Arranges multiple square pins in a grid for printing.
//
// Parameters:
//   count = number of pins
//   cols  = cells per pin in X direction
//   rows  = cells per pin in Y direction
//
module square_pin_plate(count, cols = 2, rows = 1) {
    pin_width = component_width(cols, square_head_size);
    pin_depth = component_depth(rows, square_head_size);

    component_plate(count, pin_width, pin_depth)
        square_pin(cols, rows);
}

// ============================================
// LEGACY ALIASES
// ============================================

// For backwards compatibility with old code

module double_pin() {
    square_pin(cols = 2, rows = 1);
}

module double_pin_plate(count) {
    square_pin_plate(count, cols = 2, rows = 1);
}
