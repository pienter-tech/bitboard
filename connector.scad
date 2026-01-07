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
// Shaft placement (same as multi-pin):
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

// ----- SINGLE CONNECTOR -----

// Creates a connector spanning multiple cells
// Parameters:
//   cols = cells in X direction (minimum 1)
//   rows = cells in Y direction (minimum 1)
module board_connector(cols = 2, rows = 1) {
    bump_position = connector_shaft_length * 0.6;

    // Base plate dimensions
    base_length = (cols - 1) * cell_size + connector_base_width;
    base_width = (rows - 1) * cell_size + connector_base_width;

    // Recess on top of shafts - sized to accept pin tapers
    recess_depth = pin_taper_length + 0.2;
    recess_diameter = pin_diameter + 0.3;

    // --- BASE PLATE ---
    // Flat plate with rounded corners using offset technique
    translate([(cols - 1) * cell_size / 2,
               (rows - 1) * cell_size / 2,
               0])
        linear_extrude(height = connector_base_height)
            offset(r = connector_corner_radius)
                offset(r = -connector_corner_radius)
                    square([base_length, base_width], center = true);

    // --- SHAFT POSITIONS ---
    // Calculate corner positions (same logic as multi-pin)
    corners = cols == 1 && rows == 1 ? [[0, 0]] :
              cols == 1 ? [[0, 0], [0, rows-1]] :
              rows == 1 ? [[0, 0], [cols-1, 0]] :
              [[0, 0], [cols-1, 0], [0, rows-1], [cols-1, rows-1]];

    // --- SHAFTS ---
    // Create shafts at each corner, with recess cut into top
    for (pos = corners) {
        translate([pos[0] * cell_size,
                   pos[1] * cell_size,
                   connector_base_height]) {
            difference() {
                union() {
                    // Main cylindrical shaft
                    cylinder(h = connector_shaft_length, d = pin_diameter);

                    // Snap-fit retention bump (same as pins)
                    if (pin_snap_bump > 0) {
                        translate([0, 0, bump_position])
                            rotate_extrude()
                                translate([pin_diameter/2, 0, 0])
                                    scale([1, 1.5])
                                        circle(r = pin_snap_bump);
                    }
                }

                // Conical recess on top to accept pin taper
                // Allows pins to be inserted from above
                translate([0, 0, connector_shaft_length - recess_depth])
                    cylinder(h = recess_depth + 0.01,
                             d1 = recess_diameter * 0.5,
                             d2 = recess_diameter);
            }
        }
    }
}

// ----- PRINT PLATE -----

// Arranges multiple connectors in a grid for printing
// Parameters:
//   count = number of connectors
//   cols  = cells per connector in X direction
//   rows  = cells per connector in Y direction
module connector_plate(count, cols = 2, rows = 1) {
    // Calculate connector dimensions for spacing
    connector_length = (cols - 1) * cell_size + connector_base_width;
    connector_width = (rows - 1) * cell_size + connector_base_width;
    spacing_x = connector_length + 4;
    spacing_y = connector_width + 4;

    // Arrange in square-ish grid
    grid_cols = ceil(sqrt(count));
    for (i = [0:count-1]) {
        grid_col = i % grid_cols;
        grid_row = floor(i / grid_cols);
        translate([grid_col * spacing_x, grid_row * spacing_y, 0])
            board_connector(cols, rows);
    }
}
