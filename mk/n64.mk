ROMNAME := game
ROM_DIR	:= build/z64
BUILD_DIR	= build/n64
SOURCE_DIR	= src
ifeq ($(N64_INST),)
  $(error N64_INST is not set)
endif
$(info Using N64_INST=$(N64_INST))
ifeq ($(wildcard $(N64_INST)/include/n64.mk),)
  $(error $(N64_INST)/include/n64.mk does not exist: N64_INST may be incorrect)
endif
# Including n64.mk is of primary importance. It essentially contains the build system.
# Do not hand-roll your own make rules as they may break with libdragon updates.
include $(N64_INST)/include/n64.mk


all: $(ROM_DIR)/$(ROMNAME).z64
.PHONY: all

$(ROM_DIR)/$(ROMNAME).z64: $(ROMNAME).z64
	@mkdir -p $(ROM_DIR)
	cp $< $@

.INTERMEDIATE: $(ROMNAME).z64

C_FILES		:= $(shell find src/engine src/game src/common src/platform/n64 src/boot/n64 -name '*.c')
N64_CFLAGS	+= -Iinclude
OBJS		:= $(patsubst $(SOURCE_DIR)/%.c, $(BUILD_DIR)/%.o, $(C_FILES))


$(BUILD_DIR)/$(ROMNAME).elf: $(OBJS)
$(ROMNAME): N64_ROM_TITLE = "Deltarune"

clean:
	$(RM) -r $(BUILD_DIR) *.z64
.PHONY: clean

ifneq ($(wildcard $(BUILD_DIR)),)
	-include $(shell find $(BUILD_DIR) -name '*.d')
endif