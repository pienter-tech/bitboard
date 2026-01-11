// ============================================
// BitBoard - Shared Utilities
// ============================================
//
// This file contains reusable modules and functions used across
// multiple BitBoard components. Import with 'use' to access modules
// or 'include' to also execute functions/variables.
//
// Contents:
//   FUNCTIONS:
//     - shaft_positions_1d()  : Calculate 1D shaft placement
//     - shaft_positions()     : Calculate 2D grid of shaft positions
//     - corner_positions()    : Get corner positions for multi-cell components
//     - bump_position()       : Calculate snap-fit bump Z position
//     - sum()                 : Sum array values (for layout calculations)
//     - component_width()     : Generic component width calculation
//     - component_depth()     : Generic component depth calculation
//
//   MODULES:
//     - snap_bump()           : Snap-fit retention bump on shafts
//     - rounded_rectangle()   : 2D rounded rectangle shape
//     - pin_shaft()           : Complete pin shaft with taper and bump
//     - quarter_torus()       : Quarter torus for rounded edges
//     - component_plate()     : Generic print plate arrangement
//
// ============================================

include <parameters.scad>

// ============================================
// FUNCTIONS
// ============================================

// ----- SHAFT POSITION CALCULATION -----

// Calculate shaft positions along one axis.
// Ensures no gap between shafts exceeds max_shaft_gap cells.
// For single-cell, returns center [0]. For multi-cell, spreads
// shafts evenly to cover the span.
//
// Parameters:
//   size    = number of cells along this axis
//   max_gap = maximum allowed gap between shafts (default from parameters)
//
// Returns: Array of cell indices where shafts should be placed
//
// Examples:
//   shaft_positions_1d(1)  -> [0]           (single cell)
//   shaft_positions_1d(2)  -> [0, 1]        (both ends)
//   shaft_positions_1d(5)  -> [0, 4]        (ends only, gap=4 is ok)
//   shaft_positions_1d(6)  -> [0, 3, 5]     (intermediate needed)
//
function shaft_positions_1d(size, max_gap = max_shaft_gap) =
    size == 1 ? [0] :
    let(
        span = size - 1,                    // Distance between first and last
        num_segments = ceil(span / max_gap), // Minimum segments needed
        step = span / num_segments           // Even spacing
    )
    [for (i = [0:num_segments]) round(i * step)];

// Calculate all shaft positions for a cols x rows grid.
// Returns cross-product of X and Y positions from shaft_positions_1d().
//
// Parameters:
//   cols = cells in X direction
//   rows = cells in Y direction
//
// Returns: Array of [x, y] cell positions for shafts
//
// Example: shaft_positions(3, 2) might return [[0,0], [0,1], [2,0], [2,1]]
//
function shaft_positions(cols, rows) =
    let(
        x_pos = shaft_positions_1d(cols),
        y_pos = shaft_positions_1d(rows)
    )
    [for (x = x_pos, y = y_pos) [x, y]];

// ----- CORNER POSITION CALCULATION -----

// Get corner cell positions for multi-cell components.
// Used when only corners need shafts (connectors) rather than
// the full shaft grid (pins).
//
// Parameters:
//   cols = cells in X direction
//   rows = cells in Y direction
//
// Returns: Array of [x, y] corner positions
//   - 1x1: [[0,0]]
//   - Nx1: [[0,0], [N-1,0]]
//   - 1xM: [[0,0], [0,M-1]]
//   - NxM: [[0,0], [N-1,0], [0,M-1], [N-1,M-1]]
//
function corner_positions(cols, rows) =
    cols == 1 && rows == 1 ? [[0, 0]] :
    cols == 1 ? [[0, 0], [0, rows - 1]] :
    rows == 1 ? [[0, 0], [cols - 1, 0]] :
    [[0, 0], [cols - 1, 0], [0, rows - 1], [cols - 1, rows - 1]];

// ----- SNAP BUMP POSITION -----

// Calculate Z position for snap-fit retention bumps.
// Standard placement is at 60% of shaft length from base.
//
// Parameters:
//   shaft_length = total length of the shaft
//
// Returns: Z position for bump center
//
function bump_position(shaft_length) = shaft_length * 0.6;

// ----- ARRAY UTILITIES -----

// Recursively sum all values in an array.
// Used for calculating cumulative offsets in layout.
//
// Parameters:
//   v = array of numbers
//   i = starting index (default 0)
//
// Returns: Sum of all elements from index i to end
//
function sum(v, i = 0) = i < len(v) ? v[i] + sum(v, i + 1) : 0;

// ----- DIMENSION CALCULATIONS -----

// Calculate component width for layout spacing.
// Most components follow: (cells-1) * cell_size + head_size
//
// Parameters:
//   cols      = cells in X direction
//   head_size = component head/base width
//
// Returns: Total component width in mm
//
function component_width(cols, head_size) =
    (cols - 1) * cell_size + head_size;

// Calculate component depth for layout spacing.
//
// Parameters:
//   rows      = cells in Y direction
//   head_size = component head/base depth
//
// Returns: Total component depth in mm
//
function component_depth(rows, head_size) =
    (rows - 1) * cell_size + head_size;

// ============================================
// MODULES
// ============================================

// ----- SNAP-FIT RETENTION BUMP -----

// Creates an elliptical bump around a shaft for snap-fit retention.
// The bump is a torus with elliptical cross-section (1:1.5 ratio)
// that provides grip when inserted into holes.
//
// Parameters:
//   diameter = shaft diameter (bump is placed at outer edge)
//   bump_z   = Z position for bump center
//   bump_r   = bump radius (default from parameters)
//
// Note: Does nothing if pin_snap_bump is 0 (disabled)
//
module snap_bump(diameter, bump_z, bump_r = pin_snap_bump) {
    if (bump_r > 0) {
        translate([0, 0, bump_z])
            rotate_extrude()
                translate([diameter / 2, 0, 0])
                    scale([1, 1.5])  // Elliptical profile
                        circle(r = bump_r);
    }
}

// ----- ROUNDED RECTANGLE (2D) -----

// Creates a 2D rounded rectangle using the offset technique.
// offset(+r) then offset(-r) on a square produces rounded corners.
//
// Parameters:
//   width  = rectangle width
//   depth  = rectangle depth
//   radius = corner radius
//
// Usage: linear_extrude(h) rounded_rectangle(w, d, r);
//
module rounded_rectangle(width, depth, radius) {
    offset(r = radius)
        offset(r = -radius)
            square([width, depth], center = true);
}

// ----- PIN SHAFT WITH TAPER -----

// Creates a complete pin shaft with tapered tip and snap bump.
// Structure from bottom to top:
//   1. Tapered cone tip for easy insertion
//   2. Main cylindrical shaft
//   3. Snap-fit retention bump (if enabled)
//
// Parameters:
//   length    = total shaft length
//   diameter  = shaft diameter
//   taper_len = length of tapered tip
//
module pin_shaft(length, diameter, taper_len = pin_taper_length) {
    bump_z = bump_position(length);

    // Tapered tip - cone for easy insertion
    cylinder(h = taper_len, d1 = diameter * 0.5, d2 = diameter);

    // Main cylindrical shaft
    translate([0, 0, taper_len])
        cylinder(h = length - taper_len, d = diameter);

    // Snap-fit retention bump
    snap_bump(diameter, bump_z);
}

// ----- QUARTER TORUS -----

// Creates a quarter-section of a torus (90-degree arc).
// Used for rounded ridge/recess corners on rectangular components.
//
// Parameters:
//   major_r   = torus major radius (center to tube center)
//   minor_r   = tube radius
//   scale_z   = Z-axis scale factor for elliptical profile (default 1.5)
//   angle     = arc angle in degrees (default 90)
//
module quarter_torus(major_r, minor_r, scale_z = 1.5, angle = 90) {
    rotate_extrude(angle = angle)
        translate([major_r, 0, 0])
            scale([1, scale_z])
                circle(r = minor_r);
}

// ----- GRIP RIDGE AROUND RECTANGLE -----

// Creates a continuous grip ridge around a rectangular perimeter.
// Consists of straight cylinders along edges and quarter-tori at corners.
//
// Parameters:
//   width       = rectangle width (outer edge to outer edge)
//   depth       = rectangle height (outer edge to outer edge)
//   corner_r    = corner radius of the rectangle
//   ridge_r     = radius of the ridge profile
//   ridge_scale = Z-scale for elliptical profile (default 1.5)
//
module rectangular_ridge(width, depth, corner_r, ridge_r, ridge_scale = 1.5) {
    // Straight section lengths (excluding corners)
    straight_w = width - 2 * corner_r;
    straight_d = depth - 2 * corner_r;

    // Edge offset from center (where ridge attaches)
    edge_w = width / 2;
    edge_d = depth / 2;
    corner_offset_w = edge_w - corner_r;
    corner_offset_d = edge_d - corner_r;

    // Top and bottom edges (X-direction)
    for (y_sign = [-1, 1]) {
        translate([0, y_sign * edge_d, 0])
            rotate([0, 90, 0])
                scale([ridge_scale, 1, 1])
                    cylinder(h = straight_w, r = ridge_r, center = true);
    }

    // Left and right edges (Y-direction)
    for (x_sign = [-1, 1]) {
        translate([x_sign * edge_w, 0, 0])
            rotate([90, 0, 0])
                scale([1, ridge_scale, 1])
                    cylinder(h = straight_d, r = ridge_r, center = true);
    }

    // Corner quarter-tori
    for (x_sign = [-1, 1]) {
        for (y_sign = [-1, 1]) {
            translate([x_sign * corner_offset_w, y_sign * corner_offset_d, 0])
                rotate([0, 0, x_sign * y_sign > 0 ?
                              (x_sign > 0 ? 0 : 180) :
                              (x_sign > 0 ? -90 : 90)])
                    quarter_torus(corner_r, ridge_r, ridge_scale);
        }
    }
}

// ----- GRID LINE RECESSES -----

// Creates recesses on the bottom of a component head to clear grid lines.
// Cuts channels where the head would otherwise sit on raised grid lines.
//
// Parameters:
//   cols       = cells spanned in X direction
//   rows       = cells spanned in Y direction
//   head_width = total head width
//   head_depth = total head depth
//
module grid_line_recesses(cols, rows, head_width, head_depth) {
    // Vertical recesses (for Y-direction grid lines)
    for (i = [1:cols - 1]) {
        translate([(i - cols / 2) * cell_size, 0, -0.01])
            cube([grid_recess_width, head_depth + 1, grid_recess_depth],
                 center = true);
    }

    // Horizontal recesses (for X-direction grid lines)
    for (i = [1:rows - 1]) {
        translate([0, (i - rows / 2) * cell_size, -0.01])
            cube([head_width + 1, grid_recess_width, grid_recess_depth],
                 center = true);
    }
}

// ----- PRINT PLATE ARRANGEMENT -----

// Arranges components in a grid layout for printing.
// Calculates optimal square-ish grid and spaces components evenly.
//
// Parameters:
//   count     = number of components
//   width     = component width (for X spacing)
//   depth     = component depth (for Y spacing)
//   spacing   = gap between components (default 4mm)
//
// Children: The component module to replicate
//
// Usage:
//   component_plate(5, 20, 20) my_component();
//
module component_plate(count, width, depth, spacing = 4) {
    spacing_x = width + spacing;
    spacing_y = depth + spacing;

    // Arrange in approximately square grid
    grid_cols = ceil(sqrt(count));

    for (i = [0:count - 1]) {
        grid_col = i % grid_cols;
        grid_row = floor(i / grid_cols);
        translate([grid_col * spacing_x, grid_row * spacing_y, 0])
            children();
    }
}
