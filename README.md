# BitBoard

A modular, 3D-printable pegboard system with customizable grid boards, pins, and storage boxes.

## Features

- **Modular boards** - Any size grid (10mm spacing)
- **Multiple pin types** - Round, square, and icon pins
- **Icon pins** - Engrave text, letters, or Nerd Font icons
- **Storage boxes** - Wall-mountable boxes with snap-fit lids
- **Connectors** - Join multiple boards into larger grids
- **Fully parametric** - Customize all dimensions

## Quick Start

1. Install [OpenSCAD](https://openscad.org/)
2. Open `bitboard.scad` to preview components
3. Edit `sizes.conf` to configure what to build
4. Run `make` to generate 3MF files

```bash
make              # Build all 3MF files
make list         # Show what will be built
make clean        # Remove generated files
```

## Components

| Component | Description |
|-----------|-------------|
| **Board** | Base grid with holes and raised grid lines |
| **Round Pin** | Circular head, good for color coding |
| **Square Pin** | Flat head for labels or stickers |
| **Icon Pin** | Square pin with engraved text/icons |
| **Connector** | Joins boards from underneath |
| **Box** | Storage box that mounts to board |
| **Box Lid** | Snap-fit lid for boxes |

## Configuration

Edit `sizes.conf` to define which sizes to generate:

```makefile
# Boards: cols_rows
BOARD_SIZES = 7_7 10_12

# Pins: cols_rows
ROUND_PIN_SIZES = 1_1 2_1
SQUARE_PIN_SIZES = 1_1 2_1

# Icon pins: cols_rows_text (use ~ for spaces)
ICON_PIN_SIZES = 1_1_A 1_1_B 2_1_OK 3_1_YES~NO

# Boxes: cols_rows_height
BOX_SIZES = 3_3_2 4_4_3

# Connectors: cols_rows
CONNECTOR_SIZES = 1_1 2_1
```

After editing:
```bash
make sizes.scad   # Regenerate config
make              # Build 3MF files
```

## Icon Pins

Icon pins support any text, including Nerd Font icons:

```makefile
# Letters and numbers
ICON_PIN_SIZES = 1_1_A 1_1_B 1_1_1 1_1_2

# Multi-character text
ICON_PIN_SIZES = 2_1_OK 3_1_YES

# Spaces (use ~ as space)
ICON_PIN_SIZES = 4_1_HELLO~WORLD

# Nerd Font icons (paste Unicode directly)
ICON_PIN_SIZES = 1_1_󰹆 2_1_󰂾~10
```

Requires a Nerd Font installed (default: JetBrainsMono Nerd Font).

## Customization

Edit `parameters.scad` to adjust dimensions:

| Parameter | Default | Description |
|-----------|---------|-------------|
| `cell_size` | 10mm | Grid spacing |
| `hole_diameter` | 5mm | Hole size |
| `pin_clearance` | 0.3mm | Fit adjustment |
| `hole_compensation` | 0.4mm | Printer shrinkage |

## 3D Printing

- **Boards**: Print flat, top side up
- **Pins**: Print with head on build plate
- **Boxes**: Print opening up
- **Layer height**: 0.2mm recommended

Adjust `hole_compensation` and `pin_clearance` based on your printer.

## File Structure

```
bitboard/
├── bitboard.scad       # Main preview file
├── parameters.scad     # All dimensions
├── sizes.conf          # Build configuration
├── board.scad          # Board module
├── round_pin.scad      # Round pin module
├── square_pin.scad     # Square pin module
├── icon_pin.scad       # Icon pin module
├── connector.scad      # Connector module
├── box.scad            # Box module
├── box_lid.scad        # Box lid module
├── Makefile            # Build system
└── 3mf/                # Generated files
```

## License

MIT
