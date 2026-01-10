// ============================================
// BitBoard - Shared Parameters
// ============================================
//
// This file contains all configurable parameters used across components.
// Edit these values to customize your BitBoard for your printer and preferences.
//
// Relationship between key parameters:
//
//   hole_diameter + hole_compensation = actual hole size in board
//   pin_diameter = hole size - pin_clearance (ensures fit)
//
//   base_height must be > connector_shaft_length + connector_base_height
//   to allow connectors from below AND pins from above
//
// ============================================

// ----- GRID PARAMETERS -----
// These define the board dimensions and hole layout

grid_cols = 10;              // Number of columns (default board)
grid_rows = 12;              // Number of rows (default board)
cell_size = 10;              // Distance between hole centers (mm)
line_width = 1.2;            // Width of raised grid lines (mm)
line_height = 0.6;           // Height of grid lines above base surface (mm)
hole_diameter = 5;           // Base hole diameter before compensation (mm)
hole_compensation = 0.4;     // Added to hole_diameter to compensate for printer shrinkage
chamfer_size = 0.8;          // 45-degree chamfer at top of holes for easy pin insertion
base_height = 6;             // Total board thickness (mm)
bottom_chamfer = 0.5;        // Chamfer on bottom edge of board (improves print quality)
margin = 0;                  // Space between grid and board edge (0 = holes at corners)
corner_radius = cell_size / 2;  // Board corner radius (matches hole spacing for concentric look)

// ----- PIN PARAMETERS -----
// Shared parameters for all pin types

pin_clearance = 0.3;         // Gap between pin shaft and hole wall (mm) - adjust for fit
pin_shaft_length = 3;        // Length of pin shaft that goes into hole (mm)
pin_taper_length = 1;        // Tapered tip length for easy insertion (mm)
pin_snap_bump = 0.15;        // Retention bump radius on shaft (0 = disabled)
hole_recess = false;         // If true, adds matching groove in holes for snap bump

// ----- ROUND PIN PARAMETERS -----
pin_head_diameter = 8;       // Diameter of round pin head (mm)
pin_head_height = 2;         // Height/thickness of round pin head (mm)
pin_head_ridge = 0.3;        // Grip ridge size on head edge (0 = disabled)

// ----- MULTI-PIN PARAMETERS -----
// Multi-pins use square heads that can span multiple cells

square_head_size = 8;        // Width/depth of square pin head (mm)
square_head_height = 2;      // Height/thickness of square pin head (mm)
square_corner_radius = 1;    // Fillet radius on square head corners (mm)
max_shaft_gap = 4;           // Maximum cells between shafts (adds intermediate pins for large spans)

// ----- CONNECTOR PARAMETERS -----
// Connectors join boards from underneath

connector_base_height = 2.5;   // Thickness of connector base plate (mm)
connector_base_width = 8;    // Width of connector base plate (mm)
connector_shaft_length = 3;  // Length of connector shafts (must fit in board holes)
connector_corner_radius = 3;    // Fillet radius on square head corners (mm)

// ----- BOX PARAMETERS -----
// Storage boxes that attach to boards via pins

box_wall_thickness = 2;      // Wall thickness (mm)
box_bottom_thickness = 2;    // Bottom thickness (mm)
box_divider_thickness = 1;   // Grid divider wall thickness (mm)
box_interior_radius = 0.75;  // Interior corner radius for printability (mm)
box_exterior_radius = box_interior_radius + box_wall_thickness;  // Concentric with interior
box_back_radius = 1;         // Small radius on back corners for plate attachment (mm)

// Grid line recess dimensions (slightly larger than actual lines for clearance)
grid_recess_width = line_width + 0.4;
grid_recess_depth = line_height + 0.4;

// ----- BOX LID PARAMETERS -----
// Snap-fit lids for storage boxes

lid_thickness = 4;           // Top plate thickness (mm) - allows pin holes
lid_lip_height = 3;          // Height of inner lip (mm)
lid_clearance = 0.15;        // Gap between lid lip and box interior (mm) - tighter fit
lid_overhang = 0;            // How much lid extends beyond box (mm)

// Snap-fit ridge/recess for lid
lid_snap_ridge = 0.5;        // Ridge height on lid lip (mm) - slightly larger for sturdier snap
lid_snap_position = 1.5;     // Distance from lip bottom to ridge center (mm)

// Finger recess for lid removal
lid_recess_width = 8;        // Width of finger recess (mm)
lid_recess_depth = 1.5;      // How deep the recess cuts into the lid edge (mm)
lid_recess_height = 2;       // Height of recess from bottom of lid (mm)

// ----- RENDER SETTINGS -----
$fn = 50;                    // Circle smoothness (segments per 360 degrees)

// ============================================
// CALCULATED VALUES - Do not edit directly
// ============================================

// Board dimensions based on grid
grid_width = grid_cols * cell_size;
grid_depth = grid_rows * cell_size;
box_width = grid_width + 2 * margin;
box_depth = grid_depth + 2 * margin;

// Pin shaft diameter - calculated to fit in holes with clearance
// Formula: (hole size with compensation) - clearance
pin_diameter = hole_diameter + hole_compensation - pin_clearance;
