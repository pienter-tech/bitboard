// ============================================
// BitBoard - Main Assembly File
// ============================================
//
// This is the main file for rendering all BitBoard components.
// Open this in OpenSCAD to preview all components side by side.
//
// How this file works:
//   1. PREVIEW MODE (default): Renders all sizes from sizes.scad
//      side by side for visual inspection
//   2. EXPORT MODE: When *_single variables are set (via Makefile),
//      renders only one specific size for 3MF export
//
// Files:
//   parameters.scad - All dimension parameters (edit to customize)
//   sizes.scad      - Size configurations (auto-generated from sizes.conf)
//   board.scad      - Board with grid and holes
//   round_pin.scad  - Round pins (1x1, 2x1, 2x2, etc.)
//   square_pin.scad - Square pins (1x1, 2x1, 2x2, etc.)
//   connector.scad  - Board connectors
//   magnet_connector.scad - Connectors with magnet pockets
//   box.scad           - Pin storage boxes
//
// Build system:
//   Edit sizes.conf, then run:
//     make sizes.scad   - Regenerate OpenSCAD config
//     make              - Build all 3MF files
//
// ============================================

// ----- IMPORTS -----

include <parameters.scad>  // Dimension parameters (executes code)
include <sizes.scad>       // Size lists (executes code)

use <board.scad>           // Board modules (imports only)
use <round_pin.scad>       // Round pin modules
use <square_pin.scad>      // Square pin modules
use <connector.scad>       // Connector modules
use <magnet_connector.scad> // Magnetic connector modules
use <box.scad>             // Pin storage box modules
use <box_lid.scad>         // Box lid modules
use <icon_pin.scad>        // Icon pin modules

// ----- RENDER TOGGLES -----
// Set to false to hide components in preview

render_board = false;
render_round_pins = false;
render_square_pins = false;
render_connectors = false;
render_magnet_connectors = false;
render_boxes = false;
render_box_lids = false;
render_icon_pins = true;

// ----- SINGLE SIZE OVERRIDE -----
// Used by Makefile to export individual sizes
// Default [-1,...] means "render all sizes from sizes.scad"
// Set to specific values like [7,7] to render only that size

board_single = [-1, -1];            // [cols, rows]
round_pin_single = [-1, -1];        // [cols, rows]
square_pin_single = [-1, -1];        // [cols, rows]
connector_single = [-1, -1];        // [cols, rows]
magnet_connector_single = [-1, -1]; // [cols, rows]
box_single = [-1, -1, -1];          // [cols, rows, height]
box_lid_single = [-1, -1];          // [cols, rows]
icon_pin_single = [-1, -1, ""];     // [cols, rows, icon]

// ============================================
// HELPER FUNCTIONS
// ============================================
// These calculate dimensions for layout spacing

// Sum all values in an array (recursive)
function sum(v, i = 0) = i < len(v) ? v[i] + sum(v, i + 1) : 0;

// Board dimensions
function board_width(cols) = cols * cell_size + 2 * margin;
function board_depth(rows) = rows * cell_size + 2 * margin;

// Total width of all board sizes (for layout)
function total_board_width(sizes, idx = 0) =
    idx >= len(sizes) ? 0 :
    board_width(sizes[idx][0]) + 10 + total_board_width(sizes, idx + 1);

// Round pin plate dimensions
function round_pin_plate_width(cols, rows) =
    (cols - 1) * cell_size + pin_head_diameter;

function round_pin_plate_depth(cols, rows) =
    (rows - 1) * cell_size + pin_head_diameter;

// Total width of all round pin plates
function total_round_pin_width(sizes, idx = 0) =
    idx >= len(sizes) ? 0 :
    round_pin_plate_width(sizes[idx][0], sizes[idx][1]) + 10 +
    total_round_pin_width(sizes, idx + 1);

// Multi-pin plate dimensions
function square_pin_plate_width(cols, rows) =
    (cols - 1) * cell_size + square_head_size;

function square_pin_plate_depth(cols, rows) =
    (rows - 1) * cell_size + square_head_size;

// Total width of all multi-pin plates
function total_square_pin_width(sizes, idx = 0) =
    idx >= len(sizes) ? 0 :
    square_pin_plate_width(sizes[idx][0], sizes[idx][1]) + 10 +
    total_square_pin_width(sizes, idx + 1);

// Connector plate dimensions
function connector_plate_width(cols, rows) =
    (cols - 1) * cell_size + connector_base_width;

function connector_plate_depth(cols, rows) =
    (rows - 1) * cell_size + connector_base_width;

// Total width of all connector plates
function total_connector_width(sizes, idx = 0) =
    idx >= len(sizes) ? 0 :
    connector_plate_width(sizes[idx][0], sizes[idx][1]) + 10 +
    total_connector_width(sizes, idx + 1);

// Magnet connector plate dimensions (same as connector)
function magnet_connector_plate_width(cols, rows) =
    connector_plate_width(cols, rows);

function magnet_connector_plate_depth(cols, rows) =
    connector_plate_depth(cols, rows);

// Total width of all magnet connector plates
function total_magnet_connector_width(sizes, idx = 0) =
    idx >= len(sizes) ? 0 :
    magnet_connector_plate_width(sizes[idx][0], sizes[idx][1]) + 10 +
    total_magnet_connector_width(sizes, idx + 1);

// Box dimensions (wall thickness = 2mm)
function box_exterior_width(cols) = cols * cell_size + 4;
function box_exterior_depth(rows) = rows * cell_size + 4;

// Total width of all box sizes
function total_box_width(sizes, idx = 0) =
    idx >= len(sizes) ? 0 :
    box_exterior_width(sizes[idx][0]) + 10 + total_box_width(sizes, idx + 1);

// Box lid dimensions (wall thickness = 2mm, overhang = 1mm)
function box_lid_width(cols) = cols * cell_size + 4 + 2;  // interior + walls + overhang
function box_lid_depth(rows) = rows * cell_size + 4 + 2;

// Total width of all box lid sizes
function total_box_lid_width(sizes, idx = 0) =
    idx >= len(sizes) ? 0 :
    box_lid_width(sizes[idx][0]) + 10 + total_box_lid_width(sizes, idx + 1);

// Icon pin dimensions (same as multi-pin)
function icon_pin_width(cols, rows) = square_pin_plate_width(cols, rows);
function icon_pin_depth(cols, rows) = square_pin_plate_depth(cols, rows);

// Total width of all icon pin sizes
function total_icon_pin_width(sizes, idx = 0) =
    idx >= len(sizes) ? 0 :
    icon_pin_width(sizes[idx][0], sizes[idx][1]) + 10 +
    total_icon_pin_width(sizes, idx + 1);

// ============================================
// RENDER LAYOUT
// ============================================
// Components are arranged left to right:
// [Boards] [Round Pins] [Multi Pins] [Connectors] [Magnet Connectors] [Boxes] [Box Lids]

// ----- BOARDS -----
if (render_board) {
    if (board_single[0] > 0) {
        // Export mode: single size
        board(board_single[0], board_single[1]);
    } else {
        // Preview mode: all sizes side by side
        for (i = [0:len(board_sizes)-1]) {
            // Calculate X offset (sum of previous board widths + gaps)
            prev_width = i == 0 ? 0 :
                sum([for (j = [0:i-1]) board_width(board_sizes[j][0]) + 10]);
            translate([prev_width, 0, 0])
                board(board_sizes[i][0], board_sizes[i][1]);
        }
    }
}

// Calculate where boards end (for next component offset)
board_offset = render_board ?
    (board_single[0] > 0 ?
        board_width(board_single[0]) + 10 :
        total_board_width(board_sizes)) : 0;

// ----- ROUND PINS -----
round_pin_offset = board_offset;

if (render_round_pins) {
    if (round_pin_single[0] > 0) {
        // Export mode: single size
        translate([round_pin_offset, 0, 0])
            round_pin(round_pin_single[0], round_pin_single[1]);
    } else {
        // Preview mode: all sizes side by side
        for (i = [0:len(round_pin_sizes)-1]) {
            prev_width = i == 0 ? 0 :
                sum([for (j = [0:i-1])
                    round_pin_plate_width(round_pin_sizes[j][0],
                                         round_pin_sizes[j][1]) + 10]);
            translate([round_pin_offset + prev_width, 0, 0])
                round_pin(round_pin_sizes[i][0], round_pin_sizes[i][1]);
        }
    }
}

// Calculate where round pins end
square_pin_offset = round_pin_offset +
    (render_round_pins ?
        (round_pin_single[0] > 0 ?
            round_pin_plate_width(round_pin_single[0],
                                 round_pin_single[1]) + 10 :
            total_round_pin_width(round_pin_sizes)) : 0);

// ----- MULTI PINS -----
if (render_square_pins) {
    if (square_pin_single[0] > 0) {
        // Export mode: single size
        translate([square_pin_offset, 0, 0])
            square_pin(square_pin_single[0], square_pin_single[1]);
    } else {
        // Preview mode: all sizes side by side
        for (i = [0:len(square_pin_sizes)-1]) {
            prev_width = i == 0 ? 0 :
                sum([for (j = [0:i-1])
                    square_pin_plate_width(square_pin_sizes[j][0],
                                         square_pin_sizes[j][1]) + 10]);
            translate([square_pin_offset + prev_width, 0, 0])
                square_pin(square_pin_sizes[i][0], square_pin_sizes[i][1]);
        }
    }
}

// Calculate where multi pins end
connector_offset = square_pin_offset +
    (render_square_pins ?
        (square_pin_single[0] > 0 ?
            square_pin_plate_width(square_pin_single[0],
                                 square_pin_single[1]) + 10 :
            total_square_pin_width(square_pin_sizes)) : 0);

// ----- CONNECTORS -----
if (render_connectors) {
    if (connector_single[0] > 0) {
        // Export mode: single size
        translate([connector_offset, 0, 0])
            board_connector(connector_single[0], connector_single[1]);
    } else {
        // Preview mode: all sizes side by side
        for (i = [0:len(connector_sizes)-1]) {
            prev_width = i == 0 ? 0 :
                sum([for (j = [0:i-1])
                    connector_plate_width(connector_sizes[j][0],
                                         connector_sizes[j][1]) + 10]);
            translate([connector_offset + prev_width, 0, 0])
                board_connector(connector_sizes[i][0], connector_sizes[i][1]);
        }
    }
}

// Calculate where connectors end
magnet_connector_offset = connector_offset +
    (render_connectors ?
        (connector_single[0] > 0 ?
            connector_plate_width(connector_single[0],
                                 connector_single[1]) + 10 :
            total_connector_width(connector_sizes)) : 0);

// ----- MAGNET CONNECTORS -----
if (render_magnet_connectors) {
    if (magnet_connector_single[0] > 0) {
        // Export mode: single size
        translate([magnet_connector_offset, 0, 0])
            magnet_connector(magnet_connector_single[0],
                            magnet_connector_single[1]);
    } else {
        // Preview mode: all sizes side by side
        for (i = [0:len(magnet_connector_sizes)-1]) {
            prev_width = i == 0 ? 0 :
                sum([for (j = [0:i-1])
                    magnet_connector_plate_width(magnet_connector_sizes[j][0],
                                                magnet_connector_sizes[j][1]) + 10]);
            translate([magnet_connector_offset + prev_width, 0, 0])
                magnet_connector(magnet_connector_sizes[i][0],
                                magnet_connector_sizes[i][1]);
        }
    }
}

// Calculate where magnet connectors end
box_offset = magnet_connector_offset +
    (render_magnet_connectors ?
        (magnet_connector_single[0] > 0 ?
            magnet_connector_plate_width(magnet_connector_single[0],
                                        magnet_connector_single[1]) + 10 :
            total_magnet_connector_width(magnet_connector_sizes)) : 0);

// ----- BOXES -----
if (render_boxes) {
    if (box_single[0] > 0) {
        // Export mode: single size
        translate([box_offset, 0, 0])
            box(box_single[0], box_single[1], box_single[2]);
    } else {
        // Preview mode: all sizes side by side
        for (i = [0:len(box_sizes)-1]) {
            prev_width = i == 0 ? 0 :
                sum([for (j = [0:i-1]) box_exterior_width(box_sizes[j][0]) + 10]);
            translate([box_offset + prev_width, 0, 0])
                box(box_sizes[i][0], box_sizes[i][1], box_sizes[i][2]);
        }
    }
}

// Calculate where boxes end
box_lid_offset = box_offset +
    (render_boxes ?
        (box_single[0] > 0 ?
            box_exterior_width(box_single[0]) + 10 :
            total_box_width(box_sizes)) : 0);

// ----- BOX LIDS -----
if (render_box_lids) {
    if (box_lid_single[0] > 0) {
        // Export mode: single size
        translate([box_lid_offset, 0, 0])
            box_lid(box_lid_single[0], box_lid_single[1]);
    } else {
        // Preview mode: all sizes side by side
        for (i = [0:len(box_lid_sizes)-1]) {
            prev_width = i == 0 ? 0 :
                sum([for (j = [0:i-1]) box_lid_width(box_lid_sizes[j][0]) + 10]);
            translate([box_lid_offset + prev_width, 0, 0])
                box_lid(box_lid_sizes[i][0], box_lid_sizes[i][1]);
        }
    }
}

// Calculate where box lids end
icon_pin_offset = box_lid_offset +
    (render_box_lids ?
        (box_lid_single[0] > 0 ?
            box_lid_width(box_lid_single[0]) + 10 :
            total_box_lid_width(box_lid_sizes)) : 0);

// ----- ICON PINS -----
if (render_icon_pins) {
    if (icon_pin_single[0] > 0) {
        // Export mode: single size
        translate([icon_pin_offset, 0, 0])
            icon_pin(icon_pin_single[2],
                    icon_pin_single[0],
                    icon_pin_single[1]);
    } else {
        // Preview mode: all sizes side by side
        for (i = [0:len(icon_pin_sizes)-1]) {
            prev_width = i == 0 ? 0 :
                sum([for (j = [0:i-1])
                    icon_pin_width(icon_pin_sizes[j][0],
                                  icon_pin_sizes[j][1]) + 10]);
            translate([icon_pin_offset + prev_width, 0, 0])
                icon_pin(icon_pin_sizes[i][2],
                        icon_pin_sizes[i][0],
                        icon_pin_sizes[i][1]);
        }
    }
}
