// ============================================
// BitBoard - Icon Pin Module
// ============================================
//
// Creates multi-cell pins with text or icons engraved into the top surface.
// Uses the existing square_pin as a base and adds engraved text/icons.
//
// Font Support:
//   - Uses any font installed on your system
//   - Nerd Fonts work if installed (use Unicode: "\uE0A0")
//   - Check available fonts: Help > Font List in OpenSCAD
//
// Usage:
//   icon_pin("A");                           // Single letter
//   icon_pin("OK", cols=2);                  // Two letters on 2x1 pin
//   icon_pin("\uF015", font="JetBrainsMono Nerd Font");  // Nerd Font icon
//   icon_pin("1", font="Arial:style=Bold");  // Custom font
//
// ============================================

include <parameters.scad>
use <utilities.scad>
use <square_pin.scad>

// ============================================
// ICON PIN PARAMETERS
// ============================================

icon_depth = 0.8;            // How deep to engrave text/icons (mm)
icon_size_ratio = 0.55;      // Icon size relative to head size (0.0-1.0)
default_font = "JetBrainsMono Nerd Font:style=ExtraBold";

// ============================================
// SINGLE ICON PIN
// ============================================

// Creates a pin with engraved text/icon on top.
// Uses textmetrics() for accurate visual centering of icons.
//
// Parameters:
//   text_str = text or icon to engrave (use Unicode for icons)
//   cols     = cells in X direction (minimum 1)
//   rows     = cells in Y direction (minimum 1)
//   font     = font name (check Help > Font List for available)
//   size     = text size in mm (0 = auto-calculate from head size)
//   depth    = engraving depth in mm
//
module icon_pin(text_str = "A", cols = 1, rows = 1, font = default_font,
                size = 0, depth = icon_depth) {

    // Head dimensions (same as square_pin)
    head_width = component_width(cols, square_head_size);
    head_depth = component_depth(rows, square_head_size);

    // Auto-calculate text size based on smaller head dimension
    min_head_dim = min(head_width, head_depth);
    text_size = size > 0 ? size : min_head_dim * icon_size_ratio;

    // Get actual text metrics for precise centering
    metrics = textmetrics(text_str, size = text_size, font = font);

    // Calculate offset to center the actual glyph bounds
    offset_x = -(metrics.position.x + metrics.size.x / 2);
    offset_y = -(metrics.position.y + metrics.size.y / 2);

    // Head top surface Z position
    head_top_z = pin_shaft_length + square_head_height;

    difference() {
        // Base square_pin
        square_pin(cols, rows);

        // Engrave text/icon into top surface
        translate([(cols - 1) * cell_size / 2,
                   (rows - 1) * cell_size / 2,
                   head_top_z - depth + 0.01])
            linear_extrude(height = depth + 0.1)
                translate([offset_x, offset_y])
                    text(text_str,
                         size = text_size,
                         font = font);
    }
}

// ============================================
// ICON PIN WITH BORDER
// ============================================

// Creates an icon pin with a circular or rounded border around the icon.
//
// Parameters:
//   text_str     = text or icon to engrave
//   cols, rows   = pin dimensions
//   font         = font name
//   size         = text size (0 = auto)
//   depth        = engraving depth
//   border       = border style: "none", "circle", "rounded"
//   border_width = width of the border line
//
module icon_pin_bordered(text_str = "A", cols = 1, rows = 1, font = default_font,
                         size = 0, depth = icon_depth,
                         border = "circle", border_width = 0.6) {

    head_width = component_width(cols, square_head_size);
    head_depth = component_depth(rows, square_head_size);
    min_head_dim = min(head_width, head_depth);

    // Smaller text for bordered version
    text_size = size > 0 ? size : min_head_dim * icon_size_ratio * 0.7;
    head_top_z = pin_shaft_length + square_head_height;
    border_radius = min_head_dim / 2 - 1;

    // Get text metrics for centering
    metrics = textmetrics(text_str, size = text_size, font = font);
    offset_x = -(metrics.position.x + metrics.size.x / 2);
    offset_y = -(metrics.position.y + metrics.size.y / 2);

    difference() {
        square_pin(cols, rows);

        translate([(cols - 1) * cell_size / 2,
                   (rows - 1) * cell_size / 2,
                   head_top_z - depth + 0.01]) {

            linear_extrude(height = depth + 0.1) {
                // Centered text/icon
                translate([offset_x, offset_y])
                    text(text_str,
                         size = text_size,
                         font = font);

                // Border
                if (border == "circle") {
                    difference() {
                        circle(r = border_radius);
                        circle(r = border_radius - border_width);
                    }
                } else if (border == "rounded") {
                    difference() {
                        offset(r = 1) offset(r = -1)
                            square([head_width - 2, head_depth - 2], center = true);
                        offset(r = 1) offset(r = -1)
                            square([head_width - 2 - border_width * 2,
                                    head_depth - 2 - border_width * 2], center = true);
                    }
                }
            }
        }
    }
}

// ============================================
// PRINT PLATE
// ============================================

// Arranges multiple icon pins in a grid for printing.
//
// Parameters:
//   labels    = array of text strings to create
//   cols, rows = pin dimensions for all pins
//   font      = font name
//   size      = text size (0 = auto)
//
module icon_pin_plate(labels, cols = 1, rows = 1, font = default_font, size = 0) {
    pin_width = component_width(cols, square_head_size);
    pin_depth = component_depth(rows, square_head_size);

    count = len(labels);
    grid_cols = ceil(sqrt(count));

    for (i = [0:count - 1]) {
        grid_col = i % grid_cols;
        grid_row = floor(i / grid_cols);
        translate([grid_col * (pin_width + 4), grid_row * (pin_depth + 4), 0])
            icon_pin(labels[i], cols, rows, font, size);
    }
}

// ============================================
// PRESET PLATES
// ============================================

// Creates a plate with A-Z letters.
module alphabet_plate(cols = 1, rows = 1, font = default_font) {
    labels = [for (i = [0:25]) chr(65 + i)];  // A-Z
    icon_pin_plate(labels, cols, rows, font);
}

// Creates a plate with 0-9 numbers.
module number_plate(cols = 1, rows = 1, font = default_font) {
    labels = [for (i = [0:9]) str(i)];  // 0-9
    icon_pin_plate(labels, cols, rows, font);
}
