// ============================================
// BitBoard - Straightening & Push-out Tool
// ============================================
//
// Dual-purpose tool:
// - One end: downward U-channel to slip over pin heads and straighten them
// - Other end: pin to push stuck pieces out of holes
//
// Prints flat on its side - no supports needed.
//
// ============================================

include <parameters.scad>

// ----- TOOL PARAMETERS -----

// Socket dimensions (U-channel that slips over pin head)
// Must fit within cell_size (10mm) grid spacing
socket_clearance = 0.3;
socket_wall = 0.8;  // Thin walls to fit between grid

// Handle dimensions
handle_length = 35;
handle_thickness = 5;

// Push pin dimensions
push_pin_diameter = hole_diameter + hole_compensation - 0.5;
push_pin_length = pin_shaft_length + 2;
push_pin_taper = 1.5;

// Calculated
socket_inner = cell_size + socket_clearance;  // Fits around a 1x1 cell (10mm)
socket_depth = 1.2;  // Thin bottom of the U
socket_reach = line_height + 1;  // Just enough to clear grid lines (~1.6mm)

// ----- TOOL MODULE -----

module tool() {
    // Socket end (U-channel pointing down)
    socket_end();

    // Handle connecting both ends
    handle();

    // Push pin end
    translate([handle_length, 0, handle_thickness/2])
        rotate([0, 90, 0])
            push_pin();
}

// U-channel socket - opens downward to slip over pin head
module socket_end() {
    outer_width = socket_inner + socket_wall * 2;

    difference() {
        // Solid block
        translate([-socket_depth, -outer_width/2, -socket_reach])
            cube([socket_depth + socket_wall, outer_width, socket_reach + handle_thickness]);

        // Cut out the U-channel (opens outward, away from handle)
        translate([-socket_depth - 0.1, -socket_inner/2, -socket_reach - 0.1])
            cube([socket_depth + 0.1, socket_inner, socket_reach + 0.1]);
    }
}

// Handle bar
module handle() {
    outer_width = socket_inner + socket_wall * 2;

    hull() {
        // Socket end - connect at the socket wall
        translate([socket_wall, 0, handle_thickness/2])
            rotate([90, 0, 0])
                cylinder(d=handle_thickness, h=outer_width, center=true);

        // Pin end
        translate([handle_length, 0, handle_thickness/2])
            rotate([90, 0, 0])
                cylinder(d=handle_thickness, h=8, center=true);
    }
}

// Push pin
module push_pin() {
    cylinder(d=push_pin_diameter, h=push_pin_length - push_pin_taper);
    translate([0, 0, push_pin_length - push_pin_taper])
        cylinder(d1=push_pin_diameter, d2=push_pin_diameter * 0.3, h=push_pin_taper);
}

// ----- RENDER -----

tool();
