
BUILD_DIR	= build/n64
SOURCE_DIR	= src
include $(N64_INST)/include/n64.mk

SRC			:= $(shell find src/engine src/game src/common src/platform/n64 -name '*.c' | sed 's|^src/||')
N64_CFLAGS	+= -Iinclude

all: game.z64
$(BUILD_DIR)/game.elf: $(SRC:%.c=$(BUILD_DIR)/%.o)
game.z64: N64_ROM_TITLE = "MonJeu"
-include $(wildcard $(BUILD_DIR)/*.d)