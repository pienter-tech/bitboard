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
//   multi_pin.scad  - Square pins (1x1, 2x1, 2x2, etc.)
//   connector.scad  - Board connectors
//   magnet_connector.scad - Connectors with magnet pockets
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
use <multi_pin.scad>       // Multi-pin modules
use <connector.scad>       // Connector modules
use <magnet_connector.scad> // Magnetic connector modules

// ----- RENDER TOGGLES -----
// Set to false to hide components in preview

render_board = true;
render_round_pins = true;
render_multi_pins = true;
render_connectors = true;
render_magnet_connectors = true;

// ----- SINGLE SIZE OVERRIDE -----
// Used by Makefile to export individual sizes
// Default [-1,...] means "render all sizes from sizes.scad"
// Set to specific values like [7,7] to render only that size

board_single = [-1, -1];            // [cols, rows]
round_pin_single = [-1, -1, -1];    // [cols, rows, count]
multi_pin_single = [-1, -1, -1];    // [cols, rows, count]
connector_single = [-1, -1, -1];    // [cols, rows, count]
magnet_connector_single = [-1, -1, -1]; // [cols, rows, count]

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
function round_pin_plate_width(cols, rows, count) =
    let(grid_cols = ceil(sqrt(count)),
        pin_width = (cols - 1) * cell_size + pin_head_diameter)
    grid_cols * (pin_width + 4);

function round_pin_plate_depth(cols, rows, count) =
    let(grid_cols = ceil(sqrt(count)),
        grid_rows = ceil(count / grid_cols),
        pin_depth = (rows - 1) * cell_size + pin_head_diameter)
    grid_rows * (pin_depth + 4);

// Total width of all round pin plates
function total_round_pin_width(sizes, idx = 0) =
    idx >= len(sizes) ? 0 :
    round_pin_plate_width(sizes[idx][0], sizes[idx][1], sizes[idx][2]) + 10 +
    total_round_pin_width(sizes, idx + 1);

// Multi-pin plate dimensions
function multi_pin_plate_width(cols, rows, count) =
    let(grid_cols = ceil(sqrt(count)),
        pin_width = (cols - 1) * cell_size + square_head_size)
    grid_cols * (pin_width + 4);

function multi_pin_plate_depth(cols, rows, count) =
    let(grid_cols = ceil(sqrt(count)),
        grid_rows = ceil(count / grid_cols),
        pin_depth = (rows - 1) * cell_size + square_head_size)
    grid_rows * (pin_depth + 4);

// Total width of all multi-pin plates
function total_multi_pin_width(sizes, idx = 0) =
    idx >= len(sizes) ? 0 :
    multi_pin_plate_width(sizes[idx][0], sizes[idx][1], sizes[idx][2]) + 10 +
    total_multi_pin_width(sizes, idx + 1);

// Connector plate dimensions
function connector_plate_width(cols, rows, count) =
    let(grid_cols = ceil(sqrt(count)),
        conn_width = (cols - 1) * cell_size + connector_base_width)
    grid_cols * (conn_width + 4);

function connector_plate_depth(cols, rows, count) =
    let(grid_cols = ceil(sqrt(count)),
        grid_rows = ceil(count / grid_cols),
        conn_depth = (rows - 1) * cell_size + connector_base_width)
    grid_rows * (conn_depth + 4);

// Total width of all connector plates
function total_connector_width(sizes, idx = 0) =
    idx >= len(sizes) ? 0 :
    connector_plate_width(sizes[idx][0], sizes[idx][1], sizes[idx][2]) + 10 +
    total_connector_width(sizes, idx + 1);

// Magnet connector plate dimensions (same as connector)
function magnet_connector_plate_width(cols, rows, count) =
    connector_plate_width(cols, rows, count);

function magnet_connector_plate_depth(cols, rows, count) =
    connector_plate_depth(cols, rows, count);

// Total width of all magnet connector plates
function total_magnet_connector_width(sizes, idx = 0) =
    idx >= len(sizes) ? 0 :
    magnet_connector_plate_width(sizes[idx][0], sizes[idx][1], sizes[idx][2]) + 10 +
    total_magnet_connector_width(sizes, idx + 1);

// ============================================
// RENDER LAYOUT
// ============================================
// Components are arranged left to right:
// [Boards] [Round Pins] [Multi Pins] [Connectors] [Magnet Connectors]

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
            round_pin_plate(round_pin_single[2],
                           round_pin_single[0],
                           round_pin_single[1]);
    } else {
        // Preview mode: all sizes side by side
        for (i = [0:len(round_pin_sizes)-1]) {
            prev_width = i == 0 ? 0 :
                sum([for (j = [0:i-1])
                    round_pin_plate_width(round_pin_sizes[j][0],
                                         round_pin_sizes[j][1],
                                         round_pin_sizes[j][2]) + 10]);
            translate([round_pin_offset + prev_width, 0, 0])
                round_pin_plate(round_pin_sizes[i][2],
                               round_pin_sizes[i][0],
                               round_pin_sizes[i][1]);
        }
    }
}

// Calculate where round pins end
multi_pin_offset = round_pin_offset +
    (render_round_pins ?
        (round_pin_single[0] > 0 ?
            round_pin_plate_width(round_pin_single[0],
                                 round_pin_single[1],
                                 round_pin_single[2]) + 10 :
            total_round_pin_width(round_pin_sizes)) : 0);

// ----- MULTI PINS -----
if (render_multi_pins) {
    if (multi_pin_single[0] > 0) {
        // Export mode: single size
        translate([multi_pin_offset, 0, 0])
            multi_pin_plate(multi_pin_single[2],
                           multi_pin_single[0],
                           multi_pin_single[1]);
    } else {
        // Preview mode: all sizes side by side
        for (i = [0:len(multi_pin_sizes)-1]) {
            prev_width = i == 0 ? 0 :
                sum([for (j = [0:i-1])
                    multi_pin_plate_width(multi_pin_sizes[j][0],
                                         multi_pin_sizes[j][1],
                                         multi_pin_sizes[j][2]) + 10]);
            translate([multi_pin_offset + prev_width, 0, 0])
                multi_pin_plate(multi_pin_sizes[i][2],
                               multi_pin_sizes[i][0],
                               multi_pin_sizes[i][1]);
        }
    }
}

// Calculate where multi pins end
connector_offset = multi_pin_offset +
    (render_multi_pins ?
        (multi_pin_single[0] > 0 ?
            multi_pin_plate_width(multi_pin_single[0],
                                 multi_pin_single[1],
                                 multi_pin_single[2]) + 10 :
            total_multi_pin_width(multi_pin_sizes)) : 0);

// ----- CONNECTORS -----
if (render_connectors) {
    if (connector_single[0] > 0) {
        // Export mode: single size
        translate([connector_offset, 0, 0])
            connector_plate(connector_single[2],
                           connector_single[0],
                           connector_single[1]);
    } else {
        // Preview mode: all sizes side by side
        for (i = [0:len(connector_sizes)-1]) {
            prev_width = i == 0 ? 0 :
                sum([for (j = [0:i-1])
                    connector_plate_width(connector_sizes[j][0],
                                         connector_sizes[j][1],
                                         connector_sizes[j][2]) + 10]);
            translate([connector_offset + prev_width, 0, 0])
                connector_plate(connector_sizes[i][2],
                               connector_sizes[i][0],
                               connector_sizes[i][1]);
        }
    }
}

// Calculate where connectors end
magnet_connector_offset = connector_offset +
    (render_connectors ?
        (connector_single[0] > 0 ?
            connector_plate_width(connector_single[0],
                                 connector_single[1],
                                 connector_single[2]) + 10 :
            total_connector_width(connector_sizes)) : 0);

// ----- MAGNET CONNECTORS -----
if (render_magnet_connectors) {
    if (magnet_connector_single[0] > 0) {
        // Export mode: single size
        translate([magnet_connector_offset, 0, 0])
            magnet_connector_plate(magnet_connector_single[2],
                                  magnet_connector_single[0],
                                  magnet_connector_single[1]);
    } else {
        // Preview mode: all sizes side by side
        for (i = [0:len(magnet_connector_sizes)-1]) {
            prev_width = i == 0 ? 0 :
                sum([for (j = [0:i-1])
                    magnet_connector_plate_width(magnet_connector_sizes[j][0],
                                                magnet_connector_sizes[j][1],
                                                magnet_connector_sizes[j][2]) + 10]);
            translate([magnet_connector_offset + prev_width, 0, 0])
                magnet_connector_plate(magnet_connector_sizes[i][2],
                                      magnet_connector_sizes[i][0],
                                      magnet_connector_sizes[i][1]);
        }
    }
}
