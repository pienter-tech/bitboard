# BitBoard Makefile
# Generates 3MF files for all components
#
# Edit sizes.conf to configure sizes, then run:
#   make sizes.scad   (regenerate OpenSCAD config)
#   make              (build all 3MF files)

OPENSCAD = openscad --enable=textmetrics
BASE_DIR = 3mf
SRC = bitboard.scad

# Source dependencies
DEPS = parameters.scad sizes.scad board.scad round_pin.scad square_pin.scad connector.scad magnet_connector.scad box.scad box_lid.scad icon_pin.scad tool.scad

# ----- SIZE CONFIGURATIONS -----
# Read from sizes.conf (single source of truth)
include sizes.conf

# Output directory with version
OUT_DIR = $(BASE_DIR)/v$(VERSION)

# ----- GENERATED FILE LISTS -----
# Each component type gets its own subfolder
BOARDS = $(foreach size,$(BOARD_SIZES),$(OUT_DIR)/boards/$(size).3mf)
ROUND_PINS = $(foreach size,$(ROUND_PIN_SIZES),$(OUT_DIR)/round_pins/$(size).3mf)
SQUARE_PINS = $(foreach size,$(SQUARE_PIN_SIZES),$(OUT_DIR)/square_pins/$(size).3mf)
CONNECTORS = $(foreach size,$(CONNECTOR_SIZES),$(OUT_DIR)/connectors/$(size).3mf)
MAGNET_CONNECTORS = $(foreach size,$(MAGNET_CONNECTOR_SIZES),$(OUT_DIR)/magnet_connectors/$(size).3mf)
BOXES = $(foreach size,$(BOX_SIZES),$(OUT_DIR)/boxes/$(size).3mf)
BOX_LIDS = $(foreach size,$(BOX_LID_SIZES),$(OUT_DIR)/box_lids/$(size).3mf)
TOOL = $(OUT_DIR)/tools/tool.3mf
PREVIEW = $(OUT_DIR)/bitboard.3mf

# Icon pins: grouped into subfolders
ICON_PIN_DIR = $(OUT_DIR)/icon_pins

# Helper to get icon sizes for a group
icon_files = $(foreach size,$(ICON_$(1)),$(ICON_PIN_DIR)/$(1)/$(size).3mf)

# Expand all icon pin files from all groups
ICON_PINS := $(foreach group,$(ICON_GROUPS),$(call icon_files,$(group)))

# Helper to get board file for a group (if ICON_<group>_BOARD is defined)
group_board = $(if $(ICON_$(1)_BOARD),$(ICON_PIN_DIR)/$(1)/board_$(ICON_$(1)_BOARD).3mf)

# Expand all group board files
ICON_GROUP_BOARDS := $(foreach group,$(ICON_GROUPS),$(call group_board,$(group)))

ALL_3MF = $(BOARDS) $(ROUND_PINS) $(SQUARE_PINS) $(CONNECTORS) $(MAGNET_CONNECTORS) $(BOXES) $(BOX_LIDS) $(TOOL) $(ICON_PINS) $(ICON_GROUP_BOARDS) $(PREVIEW)

# ----- COMMON FLAGS -----
RENDER_NONE = -D 'render_board=false' \
              -D 'render_round_pins=false' \
              -D 'render_square_pins=false' \
              -D 'render_connectors=false' \
              -D 'render_magnet_connectors=false' \
              -D 'render_boxes=false' \
              -D 'render_box_lids=false' \
              -D 'render_icon_pins=false'

.PHONY: all clean cleanall boards round_pins square_pins connectors magnet_connectors boxes box_lids tool icon_pins preview list sizes.scad

all: sizes.scad $(ALL_3MF)

preview: $(PREVIEW)

list:
	@echo "Version:     v$(VERSION)"
	@echo "Output dir:  $(OUT_DIR)"
	@echo "Boards:      $(words $(BOARDS)) files"
	@echo "Round pins:  $(words $(ROUND_PINS)) files"
	@echo "Square pins: $(words $(SQUARE_PINS)) files"
	@echo "Connectors:  $(words $(CONNECTORS)) files"
	@echo "Magnet conn: $(words $(MAGNET_CONNECTORS)) files"
	@echo "Boxes:       $(words $(BOXES)) files"
	@echo "Box lids:    $(words $(BOX_LIDS)) files"
	@echo "Tool:        $(TOOL)"
	@echo "Icon pins:   $(words $(ICON_PINS)) files in $(words $(ICON_GROUPS)) groups"
	@echo "  Groups: $(ICON_GROUPS)"
	@echo "Group boards: $(words $(ICON_GROUP_BOARDS)) files"
	@echo "Preview:     $(PREVIEW)"

# ----- PREVIEW (all components) -----

$(PREVIEW): $(SRC) $(DEPS)
	@mkdir -p $(dir $@)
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
	@echo "// Square pin sizes: [cols, rows]" >> $@
	@printf "square_pin_sizes = [" >> $@
	@first=1; for size in $(SQUARE_PIN_SIZES); do \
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
	@echo "// Icon pin sizes: [cols, rows, icon] - combined from all groups" >> $@
	@printf "icon_pin_sizes = [" >> $@
	@first=1; for size in $(ICON_letters) $(ICON_days) $(ICON_shortdays) $(ICON_caldays) $(ICON_calmonths) $(ICON_minutes) $(ICON_hours) $(ICON_misc) $(ICON_books) $(ICON_tasks) $(ICON_names) $(ICON_morning) $(ICON_evening); do \
		cols=$$(echo $$size | cut -d_ -f1); \
		rows=$$(echo $$size | cut -d_ -f2); \
		icon=$$(echo $$size | cut -d_ -f3- | sed 's/~s~/ /g; s/~c~/:/g; s/~h~/#/g; s/~d~/\$$/g; s/~f~/\//g; s/~a~/\&/g; s/~q~/'\''/g; s/~dq~/"/g; s/~t~/~/g'); \
		if [ $$first -eq 1 ]; then first=0; else printf ", " >> $@; fi; \
		printf "[$$cols, $$rows, \"$$icon\"]" >> $@; \
	done; echo "];" >> $@
	@echo "Generated $@ from sizes.conf"

# ----- BOARD SIZES (pattern rule) -----

$(OUT_DIR)/boards/%.3mf: $(SRC) $(DEPS)
	$(eval COLS := $(word 1,$(subst _, ,$*)))
	$(eval ROWS := $(word 2,$(subst _, ,$*)))
	@mkdir -p $(dir $@)
	$(OPENSCAD) -o $@ $(RENDER_NONE) \
		-D 'render_board=true' \
		-D 'board_single=[$(COLS),$(ROWS)]' \
		$(SRC)

# ----- ROUND PIN SIZES (pattern rule) -----

$(OUT_DIR)/round_pins/%.3mf: $(SRC) $(DEPS)
	$(eval COLS := $(word 1,$(subst _, ,$*)))
	$(eval ROWS := $(word 2,$(subst _, ,$*)))
	@mkdir -p $(dir $@)
	$(OPENSCAD) -o $@ $(RENDER_NONE) \
		-D 'render_round_pins=true' \
		-D 'round_pin_single=[$(COLS),$(ROWS)]' \
		$(SRC)

# ----- SQUARE PIN SIZES (pattern rule) -----

$(OUT_DIR)/square_pins/%.3mf: $(SRC) $(DEPS)
	$(eval COLS := $(word 1,$(subst _, ,$*)))
	$(eval ROWS := $(word 2,$(subst _, ,$*)))
	@mkdir -p $(dir $@)
	$(OPENSCAD) -o $@ $(RENDER_NONE) \
		-D 'render_square_pins=true' \
		-D 'square_pin_single=[$(COLS),$(ROWS)]' \
		$(SRC)

# ----- CONNECTOR SIZES (pattern rule) -----

$(OUT_DIR)/connectors/%.3mf: $(SRC) $(DEPS)
	$(eval COLS := $(word 1,$(subst _, ,$*)))
	$(eval ROWS := $(word 2,$(subst _, ,$*)))
	@mkdir -p $(dir $@)
	$(OPENSCAD) -o $@ $(RENDER_NONE) \
		-D 'render_connectors=true' \
		-D 'connector_single=[$(COLS),$(ROWS)]' \
		$(SRC)

# ----- MAGNET CONNECTOR SIZES (pattern rule) -----

$(OUT_DIR)/magnet_connectors/%.3mf: $(SRC) $(DEPS)
	$(eval COLS := $(word 1,$(subst _, ,$*)))
	$(eval ROWS := $(word 2,$(subst _, ,$*)))
	@mkdir -p $(dir $@)
	$(OPENSCAD) -o $@ $(RENDER_NONE) \
		-D 'render_magnet_connectors=true' \
		-D 'magnet_connector_single=[$(COLS),$(ROWS)]' \
		$(SRC)

# ----- BOX LID SIZES (pattern rule) -----

$(OUT_DIR)/box_lids/%.3mf: $(SRC) $(DEPS)
	$(eval COLS := $(word 1,$(subst _, ,$*)))
	$(eval ROWS := $(word 2,$(subst _, ,$*)))
	@mkdir -p $(dir $@)
	$(OPENSCAD) -o $@ $(RENDER_NONE) \
		-D 'render_box_lids=true' \
		-D 'box_lid_single=[$(COLS),$(ROWS)]' \
		$(SRC)

# ----- BOX SIZES (pattern rule) -----

$(OUT_DIR)/boxes/%.3mf: $(SRC) $(DEPS)
	$(eval COLS := $(word 1,$(subst _, ,$*)))
	$(eval ROWS := $(word 2,$(subst _, ,$*)))
	$(eval HEIGHT := $(word 3,$(subst _, ,$*)))
	@mkdir -p $(dir $@)
	$(OPENSCAD) -o $@ $(RENDER_NONE) \
		-D 'render_boxes=true' \
		-D 'box_single=[$(COLS),$(ROWS),$(HEIGHT)]' \
		$(SRC)

# ----- TOOL -----

$(TOOL): tool.scad parameters.scad
	@mkdir -p $(dir $@)
	$(OPENSCAD) -o $@ tool.scad

# ----- ICON PIN SIZES (pattern rule) -----
# Icons are organized in group subfolders: icon_pins/<group>/<size>.3mf

# Create group directories
define make_icon_group_dir
$(ICON_PIN_DIR)/$(1):
	mkdir -p $(ICON_PIN_DIR)/$(1)
endef

$(foreach group,$(ICON_GROUPS),$(eval $(call make_icon_group_dir,$(group))))

# Generate explicit rules for group boards
define make_group_board_rule
ifneq ($(ICON_$(1)_BOARD),)
$(ICON_PIN_DIR)/$(1)/board_$(ICON_$(1)_BOARD).3mf: $(SRC) $(DEPS)
	@mkdir -p $(ICON_PIN_DIR)/$(1)
	$(OPENSCAD) -o $$@ $(RENDER_NONE) \
		-D 'render_board=true' \
		-D 'board_single=[$(subst _, $(comma),$(ICON_$(1)_BOARD))]' \
		$(SRC)
endif
endef

comma := ,
$(foreach group,$(ICON_GROUPS),$(eval $(call make_group_board_rule,$(group))))

# Pattern rule for icon pins in any group subfolder
$(ICON_PIN_DIR)/%: $(SRC) $(DEPS)
	$(eval GROUP := $(word 1,$(subst /, ,$*)))
	$(eval SIZE := $(word 2,$(subst /, ,$(basename $*))))
	$(eval COLS := $(word 1,$(subst _, ,$(SIZE))))
	$(eval ROWS := $(word 2,$(subst _, ,$(SIZE))))
	$(eval ICON := $(shell echo "$(SIZE)" | cut -d_ -f3- | sed 's/~s~/ /g; s/~c~/:/g; s/~h~/#/g; s/~d~/\$$/g; s/~f~/\//g; s/~a~/\&/g; s/~q~/'\''/g; s/~dq~/"/g; s/~t~/~/g'))
	@mkdir -p $(dir $@)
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
tool: $(TOOL)
icon_pins: $(ICON_PINS)

# Build a specific icon group
define make_icon_group_target
icon_$(1): $$(foreach size,$$(ICON_$(1)),$$(ICON_PIN_DIR)/$(1)/$$(size).3mf)
endef

$(foreach group,$(ICON_GROUPS),$(eval $(call make_icon_group_target,$(group))))

clean:
	rm -rf $(OUT_DIR)

cleanall:
	rm -rf $(BASE_DIR)
