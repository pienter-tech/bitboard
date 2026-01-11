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
//   utilities.scad  - Shared modules and functions
//   board.scad      - Board with grid and holes
//   round_pin.scad  - Round pins (1x1, 2x1, 2x2, etc.)
//   square_pin.scad - Square pins (1x1, 2x1, 2x2, etc.)
//   connector.scad  - Board connectors
//   magnet_connector.scad - Connectors with magnet pockets
//   box.scad        - Pin storage boxes
//   box_lid.scad    - Box lids
//   icon_pin.scad   - Pins with text/icons
//
// Build system:
//   Edit sizes.conf, then run:
//     make sizes.scad   - Regenerate OpenSCAD config
//     make              - Build all 3MF files
//
// ============================================

// ----- IMPORTS -----

include <parameters.scad>  // Dimension parameters
include <sizes.scad>       // Size lists
use <utilities.scad>       // Shared utilities

use <board.scad>           // Board modules
use <round_pin.scad>       // Round pin modules
use <square_pin.scad>      // Square pin modules
use <connector.scad>       // Connector modules
use <magnet_connector.scad> // Magnetic connector modules
use <box.scad>             // Pin storage box modules
use <box_lid.scad>         // Box lid modules
use <icon_pin.scad>        // Icon pin modules

// ============================================
// RENDER TOGGLES
// ============================================
// Set to false to hide components in preview

render_board = false;
render_round_pins = true;
render_square_pins = true;
render_connectors = false;
render_magnet_connectors = false;
render_boxes = true;
render_box_lids = true;
render_icon_pins = false;

// ============================================
// SINGLE SIZE OVERRIDE
// ============================================
// Used by Makefile to export individual sizes.
// Default [-1,...] means "render all sizes from sizes.scad"
// Set to specific values like [7,7] to render only that size

board_single = [-1, -1];            // [cols, rows]
round_pin_single = [-1, -1];        // [cols, rows]
square_pin_single = [-1, -1];       // [cols, rows]
connector_single = [-1, -1];        // [cols, rows]
magnet_connector_single = [-1, -1]; // [cols, rows]
box_single = [-1, -1, -1];          // [cols, rows, height]
box_lid_single = [-1, -1];          // [cols, rows]
icon_pin_single = [-1, -1, ""];     // [cols, rows, icon]

// ============================================
// DIMENSION FUNCTIONS
// ============================================
// Calculate component dimensions for layout spacing

// Board dimensions (grid + margin on all sides)
function board_width(cols) = cols * cell_size + 2 * margin;
function board_depth(rows) = rows * cell_size + 2 * margin;

// Pin/connector plate dimensions using generic formula
function round_pin_width(cols) = component_width(cols, pin_head_diameter);
function round_pin_depth(rows) = component_depth(rows, pin_head_diameter);
function square_pin_width(cols) = component_width(cols, square_head_size);
function square_pin_depth(rows) = component_depth(rows, square_head_size);
function connector_width(cols) = component_width(cols, connector_base_width);
function connector_depth(rows) = component_depth(rows, connector_base_width);

// Box dimensions (grid-aligned exterior)
function box_ext_width(cols) = cols * cell_size;
function box_ext_depth(rows) = rows * cell_size;

// Lid dimensions (box + overhang)
function lid_ext_width(cols) = cols * cell_size + 2 * lid_overhang;
function lid_ext_depth(rows) = rows * cell_size + 2 * lid_overhang;

// ============================================
// LAYOUT HELPERS
// ============================================

// Calculate total width of multiple sizes laid out horizontally
function total_width(sizes, width_fn, idx = 0) =
    idx >= len(sizes) ? 0 :
    width_fn(sizes[idx][0]) + 10 + total_width(sizes, width_fn, idx + 1);

// Calculate cumulative offset for item at index i
function cumulative_offset(sizes, width_fn, i) =
    i == 0 ? 0 :
    sum([for (j = [0:i - 1]) width_fn(sizes[j][0]) + 10]);

// ============================================
// COMPONENT LAYOUT MODULE
// ============================================

// Renders a set of components in a horizontal row.
// Handles both single-size export mode and multi-size preview mode.
//
// Parameters:
//   render_flag = whether this component type is enabled
//   single      = single override [cols, rows, ...]
//   sizes       = array of sizes from sizes.scad
//   width_fn    = function to calculate component width from cols
//   offset      = X offset for this component group
//
// Children: Called with (cols, rows) or (cols, rows, extra) for each item
//
module layout_components(render_flag, single, sizes, width_fn, offset) {
    if (render_flag) {
        if (single[0] > 0) {
            // Export mode: single size at offset
            translate([offset, 0, 0])
                children();
        } else {
            // Preview mode: all sizes side by side
            for (i = [0:len(sizes) - 1]) {
                translate([offset + cumulative_offset(sizes, width_fn, i), 0, 0])
                    children(i);
            }
        }
    }
}

// ============================================
// RENDER LAYOUT
// ============================================
// Components arranged left to right:
// [Boards] [Round Pins] [Square Pins] [Connectors] [Magnet Connectors]
//          [Boxes] [Box Lids] [Icon Pins]

// ----- BOARDS -----
if (render_board) {
    if (board_single[0] > 0) {
        board(board_single[0], board_single[1]);
    } else {
        for (i = [0:len(board_sizes) - 1]) {
            translate([cumulative_offset(board_sizes,
                        function(c) board_width(c), i), 0, 0])
                board(board_sizes[i][0], board_sizes[i][1]);
        }
    }
}

// Running offset tracking
board_offset = render_board ?
    (board_single[0] > 0 ?
        board_width(board_single[0]) + 10 :
        total_width(board_sizes, function(c) board_width(c))) : 0;

// ----- ROUND PINS -----
round_pin_offset = board_offset;

if (render_round_pins) {
    if (round_pin_single[0] > 0) {
        translate([round_pin_offset, 0, 0])
            round_pin(round_pin_single[0], round_pin_single[1]);
    } else {
        for (i = [0:len(round_pin_sizes) - 1]) {
            translate([round_pin_offset + cumulative_offset(round_pin_sizes,
                        function(c) round_pin_width(c), i), 0, 0])
                round_pin(round_pin_sizes[i][0], round_pin_sizes[i][1]);
        }
    }
}

square_pin_offset = round_pin_offset +
    (render_round_pins ?
        (round_pin_single[0] > 0 ?
            round_pin_width(round_pin_single[0]) + 10 :
            total_width(round_pin_sizes, function(c) round_pin_width(c))) : 0);

// ----- SQUARE PINS -----
if (render_square_pins) {
    if (square_pin_single[0] > 0) {
        translate([square_pin_offset, 0, 0])
            square_pin(square_pin_single[0], square_pin_single[1]);
    } else {
        for (i = [0:len(square_pin_sizes) - 1]) {
            translate([square_pin_offset + cumulative_offset(square_pin_sizes,
                        function(c) square_pin_width(c), i), 0, 0])
                square_pin(square_pin_sizes[i][0], square_pin_sizes[i][1]);
        }
    }
}

connector_offset = square_pin_offset +
    (render_square_pins ?
        (square_pin_single[0] > 0 ?
            square_pin_width(square_pin_single[0]) + 10 :
            total_width(square_pin_sizes, function(c) square_pin_width(c))) : 0);

// ----- CONNECTORS -----
if (render_connectors) {
    if (connector_single[0] > 0) {
        translate([connector_offset, 0, 0])
            board_connector(connector_single[0], connector_single[1]);
    } else {
        for (i = [0:len(connector_sizes) - 1]) {
            translate([connector_offset + cumulative_offset(connector_sizes,
                        function(c) connector_width(c), i), 0, 0])
                board_connector(connector_sizes[i][0], connector_sizes[i][1]);
        }
    }
}

magnet_connector_offset = connector_offset +
    (render_connectors ?
        (connector_single[0] > 0 ?
            connector_width(connector_single[0]) + 10 :
            total_width(connector_sizes, function(c) connector_width(c))) : 0);

// ----- MAGNET CONNECTORS -----
if (render_magnet_connectors) {
    if (magnet_connector_single[0] > 0) {
        translate([magnet_connector_offset, 0, 0])
            magnet_connector(magnet_connector_single[0],
                            magnet_connector_single[1]);
    } else {
        for (i = [0:len(magnet_connector_sizes) - 1]) {
            translate([magnet_connector_offset +
                       cumulative_offset(magnet_connector_sizes,
                        function(c) connector_width(c), i), 0, 0])
                magnet_connector(magnet_connector_sizes[i][0],
                                magnet_connector_sizes[i][1]);
        }
    }
}

box_offset = magnet_connector_offset +
    (render_magnet_connectors ?
        (magnet_connector_single[0] > 0 ?
            connector_width(magnet_connector_single[0]) + 10 :
            total_width(magnet_connector_sizes,
                        function(c) connector_width(c))) : 0);

// ----- BOXES -----
if (render_boxes) {
    if (box_single[0] > 0) {
        translate([box_offset, 0, 0])
            box(box_single[0], box_single[1], box_single[2]);
    } else {
        for (i = [0:len(box_sizes) - 1]) {
            translate([box_offset + cumulative_offset(box_sizes,
                        function(c) box_ext_width(c), i), 0, 0])
                box(box_sizes[i][0], box_sizes[i][1], box_sizes[i][2]);
        }
    }
}

box_lid_offset = box_offset +
    (render_boxes ?
        (box_single[0] > 0 ?
            box_ext_width(box_single[0]) + 10 :
            total_width(box_sizes, function(c) box_ext_width(c))) : 0);

// ----- BOX LIDS -----
if (render_box_lids) {
    if (box_lid_single[0] > 0) {
        translate([box_lid_offset, 0, 0])
            box_lid(box_lid_single[0], box_lid_single[1]);
    } else {
        for (i = [0:len(box_lid_sizes) - 1]) {
            translate([box_lid_offset + cumulative_offset(box_lid_sizes,
                        function(c) lid_ext_width(c), i), 0, 0])
                box_lid(box_lid_sizes[i][0], box_lid_sizes[i][1]);
        }
    }
}

icon_pin_offset = box_lid_offset +
    (render_box_lids ?
        (box_lid_single[0] > 0 ?
            lid_ext_width(box_lid_single[0]) + 10 :
            total_width(box_lid_sizes, function(c) lid_ext_width(c))) : 0);

// ----- ICON PINS -----
if (render_icon_pins) {
    if (icon_pin_single[0] > 0) {
        translate([icon_pin_offset, 0, 0])
            icon_pin(icon_pin_single[2],
                    icon_pin_single[0],
                    icon_pin_single[1]);
    } else {
        for (i = [0:len(icon_pin_sizes) - 1]) {
            translate([icon_pin_offset + cumulative_offset(icon_pin_sizes,
                        function(c) square_pin_width(c), i), 0, 0])
                icon_pin(icon_pin_sizes[i][2],
                        icon_pin_sizes[i][0],
                        icon_pin_sizes[i][1]);
        }
    }
}
