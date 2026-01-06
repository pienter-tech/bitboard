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
DEPS = parameters.scad sizes.scad board.scad round_pin.scad multi_pin.scad connector.scad magnet_connector.scad

# ----- SIZE CONFIGURATIONS -----
# Read from sizes.conf (single source of truth)
include sizes.conf

# Output directory with version
OUT_DIR = $(BASE_DIR)/v$(VERSION)

# ----- GENERATED FILE LISTS -----
BOARDS = $(foreach size,$(BOARD_SIZES),$(OUT_DIR)/board_$(size).3mf)
ROUND_PINS = $(foreach size,$(ROUND_PIN_SIZES),$(OUT_DIR)/round_pin_$(size).3mf)
MULTI_PINS = $(foreach size,$(MULTI_PIN_SIZES),$(OUT_DIR)/multi_pin_$(size).3mf)
CONNECTORS = $(foreach size,$(CONNECTOR_SIZES),$(OUT_DIR)/connector_$(size).3mf)
MAGNET_CONNECTORS = $(foreach size,$(MAGNET_CONNECTOR_SIZES),$(OUT_DIR)/magnet_connector_$(size).3mf)
PREVIEW = $(OUT_DIR)/bitboard.3mf

ALL_3MF = $(BOARDS) $(ROUND_PINS) $(MULTI_PINS) $(CONNECTORS) $(MAGNET_CONNECTORS) $(PREVIEW)

# ----- COMMON FLAGS -----
RENDER_NONE = -D 'render_board=false' \
              -D 'render_round_pins=false' \
              -D 'render_multi_pins=false' \
              -D 'render_connectors=false' \
              -D 'render_magnet_connectors=false'

.PHONY: all clean cleanall boards round_pins multi_pins connectors magnet_connectors preview list sizes.scad

all: sizes.scad $(ALL_3MF)

preview: $(PREVIEW)

list:
	@echo "Version:     v$(VERSION)"
	@echo "Output dir:  $(OUT_DIR)"
	@echo "Boards:      $(BOARDS)"
	@echo "Round pins:  $(ROUND_PINS)"
	@echo "Multi pins:  $(MULTI_PINS)"
	@echo "Connectors:  $(CONNECTORS)"
	@echo "Magnet conn: $(MAGNET_CONNECTORS)"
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
	@echo "// Round pin sizes: [cols, rows, count]" >> $@
	@printf "round_pin_sizes = [" >> $@
	@first=1; for size in $(ROUND_PIN_SIZES); do \
		cols=$$(echo $$size | cut -d_ -f1); \
		rows=$$(echo $$size | cut -d_ -f2); \
		count=$$(echo $$size | cut -d_ -f3); \
		if [ $$first -eq 1 ]; then first=0; else printf ", " >> $@; fi; \
		printf "[$$cols, $$rows, $$count]" >> $@; \
	done; echo "];" >> $@
	@echo "" >> $@
	@echo "// Multi-pin sizes: [cols, rows, count]" >> $@
	@printf "multi_pin_sizes = [" >> $@
	@first=1; for size in $(MULTI_PIN_SIZES); do \
		cols=$$(echo $$size | cut -d_ -f1); \
		rows=$$(echo $$size | cut -d_ -f2); \
		count=$$(echo $$size | cut -d_ -f3); \
		if [ $$first -eq 1 ]; then first=0; else printf ", " >> $@; fi; \
		printf "[$$cols, $$rows, $$count]" >> $@; \
	done; echo "];" >> $@
	@echo "" >> $@
	@echo "// Connector sizes: [cols, rows, count]" >> $@
	@printf "connector_sizes = [" >> $@
	@first=1; for size in $(CONNECTOR_SIZES); do \
		cols=$$(echo $$size | cut -d_ -f1); \
		rows=$$(echo $$size | cut -d_ -f2); \
		count=$$(echo $$size | cut -d_ -f3); \
		if [ $$first -eq 1 ]; then first=0; else printf ", " >> $@; fi; \
		printf "[$$cols, $$rows, $$count]" >> $@; \
	done; echo "];" >> $@
	@echo "" >> $@
	@echo "// Magnet connector sizes: [cols, rows, count]" >> $@
	@printf "magnet_connector_sizes = [" >> $@
	@first=1; for size in $(MAGNET_CONNECTOR_SIZES); do \
		cols=$$(echo $$size | cut -d_ -f1); \
		rows=$$(echo $$size | cut -d_ -f2); \
		count=$$(echo $$size | cut -d_ -f3); \
		if [ $$first -eq 1 ]; then first=0; else printf ", " >> $@; fi; \
		printf "[$$cols, $$rows, $$count]" >> $@; \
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
	$(eval COUNT := $(word 3,$(subst _, ,$*)))
	$(OPENSCAD) -o $@ $(RENDER_NONE) \
		-D 'render_round_pins=true' \
		-D 'round_pin_single=[$(COLS),$(ROWS),$(COUNT)]' \
		$(SRC)

# ----- MULTI-PIN SIZES (pattern rule) -----

$(OUT_DIR)/multi_pin_%.3mf: $(SRC) $(DEPS) | $(OUT_DIR)
	$(eval COLS := $(word 1,$(subst _, ,$*)))
	$(eval ROWS := $(word 2,$(subst _, ,$*)))
	$(eval COUNT := $(word 3,$(subst _, ,$*)))
	$(OPENSCAD) -o $@ $(RENDER_NONE) \
		-D 'render_multi_pins=true' \
		-D 'multi_pin_single=[$(COLS),$(ROWS),$(COUNT)]' \
		$(SRC)

# ----- CONNECTOR SIZES (pattern rule) -----

$(OUT_DIR)/connector_%.3mf: $(SRC) $(DEPS) | $(OUT_DIR)
	$(eval COLS := $(word 1,$(subst _, ,$*)))
	$(eval ROWS := $(word 2,$(subst _, ,$*)))
	$(eval COUNT := $(word 3,$(subst _, ,$*)))
	$(OPENSCAD) -o $@ $(RENDER_NONE) \
		-D 'render_connectors=true' \
		-D 'connector_single=[$(COLS),$(ROWS),$(COUNT)]' \
		$(SRC)

# ----- MAGNET CONNECTOR SIZES (pattern rule) -----

$(OUT_DIR)/magnet_connector_%.3mf: $(SRC) $(DEPS) | $(OUT_DIR)
	$(eval COLS := $(word 1,$(subst _, ,$*)))
	$(eval ROWS := $(word 2,$(subst _, ,$*)))
	$(eval COUNT := $(word 3,$(subst _, ,$*)))
	$(OPENSCAD) -o $@ $(RENDER_NONE) \
		-D 'render_magnet_connectors=true' \
		-D 'magnet_connector_single=[$(COLS),$(ROWS),$(COUNT)]' \
		$(SRC)

# ----- CONVENIENCE TARGETS -----

boards: $(BOARDS)
round_pins: $(ROUND_PINS)
multi_pins: $(MULTI_PINS)
connectors: $(CONNECTORS)
magnet_connectors: $(MAGNET_CONNECTORS)

clean:
	rm -rf $(OUT_DIR)

cleanall:
	rm -rf $(BASE_DIR)
