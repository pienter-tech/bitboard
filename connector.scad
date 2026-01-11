// ============================================
// BitBoard - Board Connector Module
// ============================================
//
// Creates connectors that join multiple boards from underneath.
// Connectors insert into holes from below and have a recess on top
// to accept pins from above, allowing infinite grid expansion.
//
// Structure (bottom to top):
//   1. Flat base plate with rounded corners
//   2. Cylindrical shafts pointing up (insert into board holes)
//   3. Conical recess on top of each shaft (accepts pin tapers)
//
// How it works:
//   - Place connector under the seam between boards
//   - Shafts go up into holes at board edges
//   - Pins can still be inserted from above into same holes
//   - Base plate sits flush against bottom of boards
//
// Shaft placement uses corner_positions() from utilities.scad:
//   - 1x1: single shaft
//   - 2x1: two shafts spanning board gap
//   - 2x2: four shafts at corners
//
// Usage:
//   board_connector();               // Default 2x1 connector
//   board_connector(cols=2, rows=2); // 2x2 corner connector
//   connector_plate(4, 2, 1);        // Plate of 4 2x1 connectors
//
// ============================================

include <parameters.scad>
use <utilities.scad>

// ============================================
// SINGLE CONNECTOR
// ============================================

// Creates a connector spanning multiple cells.
//
// Parameters:
//   cols = cells in X direction (minimum 1)
//   rows = cells in Y direction (minimum 1)
//
module board_connector(cols = 2, rows = 1) {
    // Base plate dimensions
    base_length = component_width(cols, connector_base_width);
    base_width = component_depth(rows, connector_base_width);

    // Shaft positions - connectors only use corners
    corners = corner_positions(cols, rows);

    // Snap bump Z position on shaft
    bump_z = bump_position(connector_shaft_length);

    // Recess dimensions for accepting pin tapers
    recess_depth = pin_taper_length + 0.2;
    recess_diameter = pin_diameter + 0.3;

    // ----- BASE PLATE -----
    // Rounded rectangle base
    translate([(cols - 1) * cell_size / 2,
               (rows - 1) * cell_size / 2,
               0])
        linear_extrude(height = connector_base_height)
            rounded_rectangle(base_length, base_width, connector_corner_radius);

    // ----- SHAFTS -----
    for (pos = corners) {
        translate([pos[0] * cell_size,
                   pos[1] * cell_size,
                   connector_base_height]) {
            difference() {
                union() {
                    // Main cylindrical shaft
                    cylinder(h = connector_shaft_length, d = pin_diameter);

                    // Snap-fit retention bump
                    snap_bump(pin_diameter, bump_z);
                }

                // Conical recess on top to accept pin taper
                translate([0, 0, connector_shaft_length - recess_depth])
                    cylinder(h = recess_depth + 0.01,
                             d1 = recess_diameter * 0.5,
                             d2 = recess_diameter);
            }
        }
    }
}

// ============================================
// PRINT PLATE
// ============================================

// Arranges multiple connectors in a grid for printing.
//
// Parameters:
//   count = number of connectors
//   cols  = cells per connector in X direction
//   rows  = cells per connector in Y direction
//
module connector_plate(count, cols = 2, rows = 1) {
    conn_width = component_width(cols, connector_base_width);
    conn_depth = component_depth(rows, connector_base_width);

    component_plate(count, conn_width, conn_depth)
        board_connector(cols, rows);
}
