// ============================================
// BitBoard - Magnetic Connector Module
// ============================================
//
// Creates connectors with magnet recesses on the bottom.
// Based on the standard connector but with cylindrical pockets
// to hold magnets for attaching boards to metal surfaces.
//
// Magnet placement:
//   - One magnet recess per shaft position
//   - Recessed into bottom of base plate
//   - Sized for press-fit or glue-in magnets
//
// Usage:
//   magnet_connector();                    // Default 2x1 connector
//   magnet_connector(cols=2, rows=2);      // 2x2 corner connector
//   magnet_connector_plate(4, 2, 1);       // Plate of 4 2x1 connectors
//
// ============================================

include <parameters.scad>
use <utilities.scad>

// ============================================
// MAGNET PARAMETERS
// ============================================

// Adjust these for your specific magnets
magnet_diameter = 5;         // Diameter of magnets (mm)
magnet_height = 2;           // Height/thickness of magnets (mm)
magnet_tolerance = 0.2;      // Extra diameter for fit (0 = tight press-fit)
magnet_recess_depth = 0.1;   // Extra depth below magnet (0 = flush bottom)

// ============================================
// SINGLE MAGNETIC CONNECTOR
// ============================================

// Creates a connector with magnet recesses.
//
// Parameters:
//   cols = cells in X direction (minimum 1)
//   rows = cells in Y direction (minimum 1)
//
module magnet_connector(cols = 2, rows = 1) {
    // Base plate dimensions
    base_length = component_width(cols, connector_base_width);
    base_width = component_depth(rows, connector_base_width);

    // Shaft positions - connectors only use corners
    corners = corner_positions(cols, rows);

    // Snap bump Z position
    bump_z = bump_position(connector_shaft_length);

    // Recess dimensions for accepting pin tapers
    recess_depth = pin_taper_length + 0.2;
    recess_diameter = pin_diameter + 0.3;

    // Magnet pocket dimensions
    pocket_diameter = magnet_diameter + magnet_tolerance;
    pocket_depth = magnet_height + magnet_recess_depth;

    difference() {
        union() {
            // ----- BASE PLATE -----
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
                    // Main cylindrical shaft
                    cylinder(h = connector_shaft_length, d = pin_diameter);

                    // Snap-fit retention bump
                    snap_bump(pin_diameter, bump_z);
                }
            }
        }

        // ----- SHAFT TOP RECESSES -----
        // Cut conical recesses to accept pin tapers
        for (pos = corners) {
            translate([pos[0] * cell_size,
                       pos[1] * cell_size,
                       connector_base_height + connector_shaft_length - recess_depth])
                cylinder(h = recess_depth + 0.01,
                         d1 = recess_diameter * 0.5,
                         d2 = recess_diameter);
        }

        // ----- MAGNET POCKETS -----
        // Cylindrical recesses on bottom for magnets
        for (pos = corners) {
            translate([pos[0] * cell_size,
                       pos[1] * cell_size,
                       -0.01])
                cylinder(h = pocket_depth + 0.01, d = pocket_diameter);
        }
    }
}

// ============================================
// PRINT PLATE
// ============================================

// Arranges multiple magnetic connectors in a grid for printing.
//
// Parameters:
//   count = number of connectors
//   cols  = cells per connector in X direction
//   rows  = cells per connector in Y direction
//
module magnet_connector_plate(count, cols = 2, rows = 1) {
    conn_width = component_width(cols, connector_base_width);
    conn_depth = component_depth(rows, connector_base_width);

    component_plate(count, conn_width, conn_depth)
        magnet_connector(cols, rows);
}
