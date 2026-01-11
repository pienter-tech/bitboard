// ============================================
// BitBoard - Board Module
// ============================================
//
// Creates a grid board with holes for pins.
// The board is the foundation of the BitBoard system.
//
// Structure (bottom to top):
//   1. Rounded base plate with chamfered bottom edge
//   2. Through-holes at each grid intersection
//   3. Chamfer at top of each hole for easy insertion
//   4. Optional recess grooves for snap-fit bumps
//   5. Raised grid lines on top surface
//
// Usage:
//   board();              // Default size from parameters.scad
//   board(cols=7, rows=7) // Custom 7x7 board
//
// ============================================

include <parameters.scad>
use <utilities.scad>

// ============================================
// HELPER MODULES
// ============================================

// Creates a box with rounded corners and chamfered bottom edge.
// Uses hull of 4 corner profiles for smooth edges.
//
// Parameters:
//   w       = width (X dimension)
//   d       = depth (Y dimension)
//   h       = height (Z dimension)
//   r       = corner radius
//   chamfer = bottom edge chamfer size (default from parameters)
//
module rounded_box(w, d, h, r, chamfer = bottom_chamfer) {
    hull() {
        // Place a chamfered cylinder at each corner
        for (pos = [[r, r], [w - r, r], [r, d - r], [w - r, d - r]]) {
            translate([pos[0], pos[1], 0]) {
                // Bottom chamfer cone
                cylinder(h = chamfer, r1 = r - chamfer, r2 = r);
                // Main cylinder body above chamfer
                translate([0, 0, chamfer])
                    cylinder(h = h - chamfer, r = r);
            }
        }
    }
}

// ============================================
// GRID LINES
// ============================================

// Creates raised grid lines on top of board.
// Only draws INNER lines (not at edges) for cleaner corners.
//
// Parameters:
//   cols = number of columns
//   rows = number of rows
//
module grid(cols = grid_cols, rows = grid_rows) {
    g_width = cols * cell_size;
    g_depth = rows * cell_size;

    // Vertical lines (Y direction) - skip edges
    for (i = [1:cols - 1]) {
        translate([margin + i * cell_size - line_width / 2, margin, base_height])
            cube([line_width, g_depth, line_height]);
    }

    // Horizontal lines (X direction) - skip edges
    for (j = [1:rows - 1]) {
        translate([margin, margin + j * cell_size - line_width / 2, base_height])
            cube([g_width, line_width, line_height]);
    }
}

// ============================================
// HOLES
// ============================================

// Creates through-holes at center of each grid cell.
// Each hole has:
//   - Main cylindrical through-hole
//   - Chamfer at top for easy pin insertion
//   - Optional recess groove for snap-fit bumps
//
// Parameters:
//   cols = number of columns
//   rows = number of rows
//
module holes(cols = grid_cols, rows = grid_rows) {
    actual_diameter = hole_diameter + hole_compensation;

    // Calculate recess position to match pin snap bump location
    bump_z = bump_position(pin_shaft_length);
    recess_z = base_height - (pin_shaft_length - bump_z);

    for (i = [0:cols - 1]) {
        for (j = [0:rows - 1]) {
            // Position at center of each cell
            translate([margin + i * cell_size + cell_size / 2,
                       margin + j * cell_size + cell_size / 2,
                       0]) {

                // Main through-hole (extends past top/bottom for clean cut)
                translate([0, 0, -1])
                    cylinder(h = base_height + 2, d = actual_diameter);

                // Chamfer at top for easy pin insertion
                translate([0, 0, base_height - chamfer_size])
                    cylinder(h = chamfer_size + 0.01,
                             d1 = actual_diameter,
                             d2 = actual_diameter + chamfer_size * 2);

                // Optional recess groove for snap-fit retention
                // Creates a ring groove that matches the pin's snap bump
                if (hole_recess && pin_snap_bump > 0) {
                    translate([0, 0, recess_z])
                        rotate_extrude()
                            translate([actual_diameter / 2, 0, 0])
                                scale([1, 1.5])
                                    circle(r = pin_snap_bump + 0.1);
                }
            }
        }
    }
}

// ============================================
// MAIN BOARD MODULE
// ============================================

// Creates a complete board with holes and grid lines.
//
// Parameters:
//   cols = number of columns (grid cells in X)
//   rows = number of rows (grid cells in Y)
//
module board(cols = grid_cols, rows = grid_rows) {
    b_width = cols * cell_size + 2 * margin;
    b_depth = rows * cell_size + 2 * margin;
    c_radius = cell_size / 2;  // Corner radius = half cell for concentric look

    // Base plate with holes cut out
    difference() {
        rounded_box(b_width, b_depth, base_height, c_radius);
        holes(cols, rows);
    }

    // Add raised grid lines on top
    grid(cols, rows);
}
