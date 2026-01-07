# BitBoard

A modular, 3D-printable habit tracking system with customizable grid boards and pins.

## File Structure

```
bitboard/
├── bitboard.scad      # Main file - renders all components
├── parameters.scad    # Shared parameters (edit this to customize)
├── sizes.conf         # Size configurations (single source of truth)
├── sizes.scad         # Auto-generated from sizes.conf
├── board.scad         # Board with grid and holes
├── round_pin.scad     # Round pins with grip ridges
├── multi_pin.scad     # Multi-cell pins (1x1, 2x1, 2x2, etc.)
├── connector.scad     # Board connectors (1x1, 2x1, 2x2, etc.)
├── box.scad           # Pin storage boxes
├── box_lid.scad       # Snap-fit lids for boxes
├── Makefile           # Build system for 3MF export
├── 3mf/               # Generated 3MF files
└── CLAUDE.md          # This documentation
```

## Usage

Open `bitboard.scad` in OpenSCAD to render all components. Toggle what to render using the render flags at the top of the file.

To customize dimensions, edit `parameters.scad`.

To modify a specific component, edit its dedicated file.

## Build System

The project uses a Makefile to generate 3MF files for 3D printing.

### Quick Start

```bash
make              # Build all 3MF files
make list         # Show what will be built
make clean        # Remove all generated files
```

### Size Configuration

Edit `sizes.conf` to define which sizes to generate:

```makefile
# Format: cols_rows for boards
BOARD_SIZES = 2_2 7_7 10_12

# Format: cols_rows_count for pins and connectors
MULTI_PIN_SIZES = 1_1_1 2_1_1 2_2_1
CONNECTOR_SIZES = 1_1_1 2_1_1 2_2_1
```

After editing, regenerate the OpenSCAD config:

```bash
make sizes.scad   # Regenerate from sizes.conf
make              # Build all 3MF files
```

### Convenience Targets

```bash
make boards       # Build only boards
make round_pin    # Build round pin plate
make multi_pins   # Build only multi-pins
make connectors   # Build only connectors
make boxes        # Build only boxes
make box_lids     # Build only box lids
```

## Components

### Board (`board.scad`)
- Configurable grid size (cols x rows)
- 10mm cell spacing
- Rounded corners concentric with corner holes
- Chamfered bottom edge (improves print quality)
- Through-holes with chamfered tops
- Raised grid lines on top surface (inner lines only)
- Optional snap-fit recess grooves in holes

**Modules:**
- `board(cols, rows)` - Complete board assembly
- `rounded_box(w, d, h, r)` - Base shape with rounded corners
- `grid(cols, rows)` - Raised grid lines
- `holes(cols, rows)` - Hole array with chamfers

### Round Pin (`round_pin.scad`)
- Supports any NxM cell configuration (1x1, 2x1, 2x2, etc.)
- Circular head for 1x1, stadium/oval for larger sizes
- Grip ridge around head edge
- Shafts at corners only (same as multi_pin)
- Grid line recesses on bottom of head
- Chamfered transitions from shafts to head

**Modules:**
- `round_pin(cols, rows)` - Single round pin (default 1x1)
- `round_pin_plate(count, cols, rows)` - Grid array for printing

### Multi-Pin (`multi_pin.scad`)
- Supports any NxM cell configuration (1x1, 2x1, 2x2, 3x2, etc.)
- Flat rectangular head with rounded corners and grip ridge
- Shafts at corners only (not every cell)
- Grid line recesses on bottom of head for flat seating
- 1x1 creates a single square-headed pin

**Shaft Placement:**
- 1x1: single shaft at center
- Nx1: two shafts at ends
- 1xM: two shafts at ends
- NxM: four shafts at corners

**Modules:**
- `multi_pin(cols, rows)` - Single multi-cell pin
- `multi_pin_plate(count, cols, rows)` - Grid array for printing
- `double_pin()` - Legacy alias for `multi_pin(2, 1)`
- `double_pin_plate(count)` - Legacy alias

### Connector (`connector.scad`)
- Connects multiple boards from underneath
- Supports any NxM configuration (1x1, 2x1, 2x2, etc.)
- Cylindrical shafts pointing up (insert into board holes)
- Conical recess on top of each shaft (accepts pin tapers)
- Enables infinite grid expansion

**Modules:**
- `board_connector(cols, rows)` - Single connector
- `connector_plate(count, cols, rows)` - Grid array for printing

### Box (`box.scad`)
- Pin storage boxes that attach directly to boards
- Full-depth pins at corners for strong wall-mount attachment
- Exterior dimensions follow grid (cols×rows×height in cell units)
- Grid line recesses on back wall for flush mounting
- Concentric interior/exterior corner radii
- Optional grid dividers inside

**Modules:**
- `box(cols, rows, height_cells, with_dividers)` - Single box
- `box_plate(count, cols, rows, height_cells, with_dividers)` - Grid array for printing

### Box Lid (`box_lid.scad`)
- Snap-fit lids for storage boxes
- Inner lip fits inside box opening
- Matching exterior dimensions

**Modules:**
- `box_lid(cols, rows)` - Single lid
- `box_lid_plate(count, cols, rows)` - Grid array for printing

## Key Parameters (`parameters.scad`)

### Grid
| Parameter | Default | Description |
|-----------|---------|-------------|
| `grid_cols` | 10 | Default number of columns |
| `grid_rows` | 12 | Default number of rows |
| `cell_size` | 10mm | Cell spacing |
| `base_height` | 6mm | Board thickness |
| `bottom_chamfer` | 0.5mm | Chamfer on bottom edge |
| `margin` | 5mm | Edge margin (half cell) |

### Holes
| Parameter | Default | Description |
|-----------|---------|-------------|
| `hole_diameter` | 5mm | Base hole size |
| `hole_compensation` | 0.4mm | Printer shrinkage compensation |
| `chamfer_size` | 0.8mm | Top chamfer depth |
| `hole_recess` | false | Groove in holes for snap fit |

### Pins
| Parameter | Default | Description |
|-----------|---------|-------------|
| `pin_clearance` | 0.3mm | Gap between pin and hole |
| `pin_shaft_length` | 3mm | Depth into hole |
| `pin_taper_length` | 1mm | Tapered tip length |
| `pin_snap_bump` | 0.15mm | Retention bump size |
| `pin_head_diameter` | 8mm | Round pin head size |
| `pin_head_height` | 2mm | Head thickness |
| `pin_head_ridge` | 0.3mm | Grip ridge on head edge |

### Multi-Pins
| Parameter | Default | Description |
|-----------|---------|-------------|
| `square_head_size` | 9mm | Square pin head dimension |
| `square_head_height` | 2mm | Head thickness |
| `square_corner_radius` | 1.5mm | Corner rounding |

### Connectors
| Parameter | Default | Description |
|-----------|---------|-------------|
| `connector_base_height` | 2mm | Base plate thickness |
| `connector_base_width` | 9mm | Base plate width per cell |
| `connector_shaft_length` | 3mm | Shaft length |

### Boxes
| Parameter | Default | Description |
|-----------|---------|-------------|
| `box_wall_thickness` | 2mm | Wall thickness |
| `box_bottom_thickness` | 2mm | Bottom thickness |
| `box_divider_thickness` | 1mm | Grid divider thickness |
| `box_interior_radius` | 0.75mm | Interior corner radius |
| `box_exterior_radius` | 2.75mm | Exterior radius (concentric) |
| `grid_recess_width` | 1.6mm | Grid line recess width |
| `grid_recess_depth` | 0.8mm | Grid line recess depth |

### Box Lids
| Parameter | Default | Description |
|-----------|---------|-------------|
| `lid_thickness` | 2mm | Top plate thickness |
| `lid_lip_height` | 5mm | Inner lip height |
| `lid_clearance` | 0.3mm | Gap for easy fit |
| `lid_overhang` | 1mm | Overhang beyond box |
| `lid_snap_ridge` | 0.4mm | Snap ridge size |
| `lid_snap_position` | 3mm | Ridge distance from lip bottom |

## OpenSCAD Import System

- `include <file.scad>` - Imports AND executes (used for parameters)
- `use <file.scad>` - Imports modules only (used for components)

## 3D Printing Notes

- Print boards flat (top side up)
- Print pins with head on build plate
- Print connectors with base on build plate
- Recommended layer height: 0.2mm
- Adjust `hole_compensation` and `pin_clearance` based on printer calibration

## Design Decisions

- Board thickness (6mm) allows connectors from below AND pins from above
- Connector shafts have recessed tops to accept pin tapers
- No edge lines on grid for cleaner rounded corners
- Corner radius = half cell size for concentric alignment with holes
- Snap bumps provide retention without tight tolerances
- Multi-pins have shafts at corners only (not every cell) for material efficiency
- Grid line recesses on pin heads ensure flat seating over raised lines
