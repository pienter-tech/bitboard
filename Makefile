# BitBoard Makefile
# Generates 3MF files for all components
#
# Edit sizes.conf to configure sizes, then run:
#   make sizes.scad   (regenerate OpenSCAD config)
#   make              (build all 3MF files)

OPENSCAD = openscad
BASE_DIR = 3mf
SRC = bitboard.scad

# Source dependencies
DEPS = parameters.scad sizes.scad board.scad round_pin.scad square_pin.scad connector.scad magnet_connector.scad box.scad box_lid.scad icon_pin.scad

# ----- SIZE CONFIGURATIONS -----
# Read from sizes.conf (single source of truth)
include sizes.conf

# Output directory with version
OUT_DIR = $(BASE_DIR)/v$(VERSION)

# ----- GENERATED FILE LISTS -----
BOARDS = $(foreach size,$(BOARD_SIZES),$(OUT_DIR)/board_$(size).3mf)
ROUND_PINS = $(foreach size,$(ROUND_PIN_SIZES),$(OUT_DIR)/round_pin_$(size).3mf)
SQUARE_PINS = $(foreach size,$(SQUARE_PIN_SIZES),$(OUT_DIR)/square_pin_$(size).3mf)
CONNECTORS = $(foreach size,$(CONNECTOR_SIZES),$(OUT_DIR)/connector_$(size).3mf)
MAGNET_CONNECTORS = $(foreach size,$(MAGNET_CONNECTOR_SIZES),$(OUT_DIR)/magnet_connector_$(size).3mf)
BOXES = $(foreach size,$(BOX_SIZES),$(OUT_DIR)/box_$(size).3mf)
BOX_LIDS = $(foreach size,$(BOX_LID_SIZES),$(OUT_DIR)/box_lid_$(size).3mf)
ICON_PIN_DIR = $(OUT_DIR)/icon_pins
ICON_PINS = $(foreach size,$(ICON_PIN_SIZES),$(ICON_PIN_DIR)/icon_pin_$(size).3mf)
PREVIEW = $(OUT_DIR)/bitboard.3mf

ALL_3MF = $(BOARDS) $(ROUND_PINS) $(SQUARE_PINS) $(CONNECTORS) $(MAGNET_CONNECTORS) $(BOXES) $(BOX_LIDS) $(ICON_PINS) $(PREVIEW)

# ----- COMMON FLAGS -----
RENDER_NONE = -D 'render_board=false' \
              -D 'render_round_pins=false' \
              -D 'render_square_pins=false' \
              -D 'render_connectors=false' \
              -D 'render_magnet_connectors=false' \
              -D 'render_boxes=false' \
              -D 'render_box_lids=false' \
              -D 'render_icon_pins=false'

.PHONY: all clean cleanall boards round_pins square_pins connectors magnet_connectors boxes box_lids icon_pins preview list sizes.scad

all: sizes.scad $(ALL_3MF)

preview: $(PREVIEW)

list:
	@echo "Version:     v$(VERSION)"
	@echo "Output dir:  $(OUT_DIR)"
	@echo "Boards:      $(BOARDS)"
	@echo "Round pins:  $(ROUND_PINS)"
	@echo "Square pins: $(SQUARE_PINS)"
	@echo "Connectors:  $(CONNECTORS)"
	@echo "Magnet conn: $(MAGNET_CONNECTORS)"
	@echo "Boxes:       $(BOXES)"
	@echo "Box lids:    $(BOX_LIDS)"
	@echo "Icon pins:   $(ICON_PINS)"
	@echo "Preview:     $(PREVIEW)"

$(OUT_DIR):
	mkdir -p $(OUT_DIR)

# ----- PREVIEW (all components) -----

$(PREVIEW): $(SRC) $(DEPS) | $(OUT_DIR)
	$(OPENSCAD) -o $@ $(SRC)

# ----- GENERATE sizes.scad FROM sizes.conf -----
sizes.scad: sizes.conf
	@echo "// Auto-generated from sizes.conf - do not edit manually" > $@
	@echo "" >> $@
	@echo "// Board sizes: [cols, rows]" >> $@
	@printf "board_sizes = [" >> $@
	@first=1; for size in $(BOARD_SIZES); do \
		cols=$$(echo $$size | cut -d_ -f1); \
		rows=$$(echo $$size | cut -d_ -f2); \
		if [ $$first -eq 1 ]; then first=0; else printf ", " >> $@; fi; \
		printf "[$$cols, $$rows]" >> $@; \
	done; echo "];" >> $@
	@echo "" >> $@
	@echo "// Round pin sizes: [cols, rows]" >> $@
	@printf "round_pin_sizes = [" >> $@
	@first=1; for size in $(ROUND_PIN_SIZES); do \
		cols=$$(echo $$size | cut -d_ -f1); \
		rows=$$(echo $$size | cut -d_ -f2); \
		if [ $$first -eq 1 ]; then first=0; else printf ", " >> $@; fi; \
		printf "[$$cols, $$rows]" >> $@; \
	done; echo "];" >> $@
	@echo "" >> $@
	@echo "// Multi-pin sizes: [cols, rows]" >> $@
	@printf "square_pin_sizes = [" >> $@
	@first=1; for size in $(MULTI_PIN_SIZES); do \
		cols=$$(echo $$size | cut -d_ -f1); \
		rows=$$(echo $$size | cut -d_ -f2); \
		if [ $$first -eq 1 ]; then first=0; else printf ", " >> $@; fi; \
		printf "[$$cols, $$rows]" >> $@; \
	done; echo "];" >> $@
	@echo "" >> $@
	@echo "// Connector sizes: [cols, rows]" >> $@
	@printf "connector_sizes = [" >> $@
	@first=1; for size in $(CONNECTOR_SIZES); do \
		cols=$$(echo $$size | cut -d_ -f1); \
		rows=$$(echo $$size | cut -d_ -f2); \
		if [ $$first -eq 1 ]; then first=0; else printf ", " >> $@; fi; \
		printf "[$$cols, $$rows]" >> $@; \
	done; echo "];" >> $@
	@echo "" >> $@
	@echo "// Magnet connector sizes: [cols, rows]" >> $@
	@printf "magnet_connector_sizes = [" >> $@
	@first=1; for size in $(MAGNET_CONNECTOR_SIZES); do \
		cols=$$(echo $$size | cut -d_ -f1); \
		rows=$$(echo $$size | cut -d_ -f2); \
		if [ $$first -eq 1 ]; then first=0; else printf ", " >> $@; fi; \
		printf "[$$cols, $$rows]" >> $@; \
	done; echo "];" >> $@
	@echo "" >> $@
	@echo "// Box sizes: [cols, rows, height_cells]" >> $@
	@printf "box_sizes = [" >> $@
	@first=1; for size in $(BOX_SIZES); do \
		cols=$$(echo $$size | cut -d_ -f1); \
		rows=$$(echo $$size | cut -d_ -f2); \
		height=$$(echo $$size | cut -d_ -f3); \
		if [ $$first -eq 1 ]; then first=0; else printf ", " >> $@; fi; \
		printf "[$$cols, $$rows, $$height]" >> $@; \
	done; echo "];" >> $@
	@echo "" >> $@
	@echo "// Box lid sizes: [cols, rows]" >> $@
	@printf "box_lid_sizes = [" >> $@
	@first=1; for size in $(BOX_LID_SIZES); do \
		cols=$$(echo $$size | cut -d_ -f1); \
		rows=$$(echo $$size | cut -d_ -f2); \
		if [ $$first -eq 1 ]; then first=0; else printf ", " >> $@; fi; \
		printf "[$$cols, $$rows]" >> $@; \
	done; echo "];" >> $@
	@echo "" >> $@
	@echo "// Icon pin sizes: [cols, rows, icon]" >> $@
	@echo "// Use ~ for spaces in icon text (e.g., 2_1_HI~THERE)" >> $@
	@printf "icon_pin_sizes = [" >> $@
	@first=1; for size in $(ICON_PIN_SIZES); do \
		cols=$$(echo $$size | cut -d_ -f1); \
		rows=$$(echo $$size | cut -d_ -f2); \
		icon=$$(echo $$size | cut -d_ -f3- | tr '~' ' '); \
		if [ $$first -eq 1 ]; then first=0; else printf ", " >> $@; fi; \
		printf "[$$cols, $$rows, \"$$icon\"]" >> $@; \
	done; echo "];" >> $@
	@echo "Generated $@ from sizes.conf"

# ----- BOARD SIZES (pattern rule) -----

$(OUT_DIR)/board_%.3mf: $(SRC) $(DEPS) | $(OUT_DIR)
	$(eval COLS := $(word 1,$(subst _, ,$*)))
	$(eval ROWS := $(word 2,$(subst _, ,$*)))
	$(OPENSCAD) -o $@ $(RENDER_NONE) \
		-D 'render_board=true' \
		-D 'board_single=[$(COLS),$(ROWS)]' \
		$(SRC)

# ----- ROUND PIN SIZES (pattern rule) -----

$(OUT_DIR)/round_pin_%.3mf: $(SRC) $(DEPS) | $(OUT_DIR)
	$(eval COLS := $(word 1,$(subst _, ,$*)))
	$(eval ROWS := $(word 2,$(subst _, ,$*)))
	$(OPENSCAD) -o $@ $(RENDER_NONE) \
		-D 'render_round_pins=true' \
		-D 'round_pin_single=[$(COLS),$(ROWS)]' \
		$(SRC)

# ----- MULTI-PIN SIZES (pattern rule) -----

$(OUT_DIR)/square_pin_%.3mf: $(SRC) $(DEPS) | $(OUT_DIR)
	$(eval COLS := $(word 1,$(subst _, ,$*)))
	$(eval ROWS := $(word 2,$(subst _, ,$*)))
	$(OPENSCAD) -o $@ $(RENDER_NONE) \
		-D 'render_square_pins=true' \
		-D 'square_pin_single=[$(COLS),$(ROWS)]' \
		$(SRC)

# ----- CONNECTOR SIZES (pattern rule) -----

$(OUT_DIR)/connector_%.3mf: $(SRC) $(DEPS) | $(OUT_DIR)
	$(eval COLS := $(word 1,$(subst _, ,$*)))
	$(eval ROWS := $(word 2,$(subst _, ,$*)))
	$(OPENSCAD) -o $@ $(RENDER_NONE) \
		-D 'render_connectors=true' \
		-D 'connector_single=[$(COLS),$(ROWS)]' \
		$(SRC)

# ----- MAGNET CONNECTOR SIZES (pattern rule) -----

$(OUT_DIR)/magnet_connector_%.3mf: $(SRC) $(DEPS) | $(OUT_DIR)
	$(eval COLS := $(word 1,$(subst _, ,$*)))
	$(eval ROWS := $(word 2,$(subst _, ,$*)))
	$(OPENSCAD) -o $@ $(RENDER_NONE) \
		-D 'render_magnet_connectors=true' \
		-D 'magnet_connector_single=[$(COLS),$(ROWS)]' \
		$(SRC)

# ----- BOX LID SIZES (pattern rule) -----
# NOTE: Must come before box_% rule to avoid matching box_lid_* as box_*

$(OUT_DIR)/box_lid_%.3mf: $(SRC) $(DEPS) | $(OUT_DIR)
	$(eval COLS := $(word 1,$(subst _, ,$*)))
	$(eval ROWS := $(word 2,$(subst _, ,$*)))
	$(OPENSCAD) -o $@ $(RENDER_NONE) \
		-D 'render_box_lids=true' \
		-D 'box_lid_single=[$(COLS),$(ROWS)]' \
		$(SRC)

# ----- BOX SIZES (pattern rule) -----

$(OUT_DIR)/box_%.3mf: $(SRC) $(DEPS) | $(OUT_DIR)
	$(eval COLS := $(word 1,$(subst _, ,$*)))
	$(eval ROWS := $(word 2,$(subst _, ,$*)))
	$(eval HEIGHT := $(word 3,$(subst _, ,$*)))
	$(OPENSCAD) -o $@ $(RENDER_NONE) \
		-D 'render_boxes=true' \
		-D 'box_single=[$(COLS),$(ROWS),$(HEIGHT)]' \
		$(SRC)

# ----- ICON PIN SIZES (pattern rule) -----
# Format: cols_rows_icon (icon can be multi-character like "OK" or Unicode)

$(ICON_PIN_DIR):
	mkdir -p $(ICON_PIN_DIR)

$(ICON_PIN_DIR)/icon_pin_%.3mf: $(SRC) $(DEPS) | $(ICON_PIN_DIR)
	$(eval COLS := $(word 1,$(subst _, ,$*)))
	$(eval ROWS := $(word 2,$(subst _, ,$*)))
	$(eval ICON := $(shell echo "$*" | cut -d_ -f3- | tr '~' ' '))
	$(OPENSCAD) -o $@ $(RENDER_NONE) \
		-D 'render_icon_pins=true' \
		-D 'icon_pin_single=[$(COLS),$(ROWS),"$(ICON)"]' \
		$(SRC)

# ----- CONVENIENCE TARGETS -----

boards: $(BOARDS)
round_pins: $(ROUND_PINS)
square_pins: $(SQUARE_PINS)
connectors: $(CONNECTORS)
magnet_connectors: $(MAGNET_CONNECTORS)
boxes: $(BOXES)
box_lids: $(BOX_LIDS)
icon_pins: $(ICON_PINS)

clean:
	rm -rf $(OUT_DIR)

cleanall:
	rm -rf $(BASE_DIR)
