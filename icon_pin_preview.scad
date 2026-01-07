// ============================================
// BitBoard - Icon Pin Preview
// ============================================
//
// Preview file for icon_pin module - not part of main bitboard.scad
// Shows various examples of text and icon pins.
//
// Usage:
//   Open in OpenSCAD and render to see examples.
//   Toggle sections below to preview different pin types.
//
// ============================================

use <icon_pin.scad>
include <parameters.scad>

// ----- PREVIEW TOGGLES -----
show_single_letters = true;
show_numbers = true;
show_bordered = true;
show_multi_cell = true;
show_alphabet_plate = false;  // Large - disable others when viewing

// ----- LAYOUT SPACING -----
section_spacing = 40;

// ----- SINGLE LETTER PINS -----
if (show_single_letters) {
    // Row of single letter pins
    for (i = [0:4]) {
        translate([i * 12, 0, 0])
            icon_pin(chr(65 + i));  // A, B, C, D, E
    }
}

// ----- NUMBER PINS -----
if (show_numbers) {
    translate([0, section_spacing, 0]) {
        for (i = [0:9]) {
            translate([i * 12, 0, 0])
                icon_pin(str(i));
        }
    }
}

// ----- BORDERED PINS -----
if (show_bordered) {
    translate([0, section_spacing * 2, 0]) {
        // Circle border
        icon_pin_bordered("1", border = "circle");

        // Rounded border
        translate([15, 0, 0])
            icon_pin_bordered("2", border = "rounded");

        // No border for comparison
        translate([30, 0, 0])
            icon_pin("3");
    }
}

// ----- MULTI-CELL PINS -----
if (show_multi_cell) {
    translate([0, section_spacing * 3, 0]) {
        // 2x1 with two letters
        icon_pin("OK", cols = 2);

        // 3x1 with three letters
        translate([30, 0, 0])
            icon_pin("YES", cols = 3);

        // 2x2 large single letter
        translate([65, 0, 0])
            icon_pin("X", cols = 2, rows = 2);
    }
}

// ----- FULL ALPHABET PLATE -----
if (show_alphabet_plate) {
    translate([0, section_spacing * 4, 0])
        alphabet_plate();
}
