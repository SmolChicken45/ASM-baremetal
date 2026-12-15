
B		:= build/pc
ISO_ROOT := $(B)/iso_root
SHARED	:= src/engine src/game src/common
DIRS	:= $(SHARED) src/platform/pc src/boot/pc
INCLUDE	:= include/pc
ASM		:= $(shell find $(DIRS) -name '*.asm')
CSRC	:= $(shell find $(DIRS) -name '*.c')
INC		:= $(shell find $(INCLUDE) -name '*.inc')
BIN		:= $(shell find $(ASSETS_SRC) -name '*.bin')
ASSETS_SRC	:= assets/images/ready
OBJ		:= $(ASM:src/%.asm=$(B)/obj/%.asm.o) $(CSRC:src/%.c=$(B)/obj/%.c.o)
ASSETS_OUT	:= $(patsubst $(ASSETS_SRC)/%.png,$(ISO_ROOT)/ASSETS/%.RAW,$(wildcard $(ASSETS_SRC)/*.png))
BIN_OUT	:= $(BIN:$(ASSETS_SRC)/ASSETS/%.bin=$(ISO_ROOT)/%.BIN)

NASM 	?= nasm
CC		:= clang
LD		:= ld.lld
XORRISO	?= xorriso
LIMINE	?= outils/linux/limine
CFLAGS	:= -c -Wall -Wextra -O2 -ffreestanding -fno-stack-protector \
			-mno-red-zone -Iinclude --target=x86_64-unknown-elf -MMD -MP

CONVERT		:= outils/convert.py
XORRISOFLAGS	:= -as mkisofs -r -b limine-bios-cd.bin -no-emul-boot -boot-load-size 4 -boot-info-table \
					--efi-boot limine-uefi-cd.bin -efi-boot-part --efi-boot-image --protective-msdos-label \
					--sort-weight 1000 /limine.conf --sort-weight 1000 /limine-bios.sys --sort-weight 1000 /main.elf \
					--sort-weight -1000 /ASSETS -o

all: $(B)/MonJeu.iso


.PHONY: all clean
clean:
	rm -rf $(B)

# Assemble le code .asm
$(B)/obj/%.asm.o: src/%.asm $(INC)
	@mkdir -p $(@D)
	$(NASM) -f elf64 -i $(INCLUDE)/ -MD $(@:.o=.d) -MP $< -o $@

# Compiler le code .c
$(B)/obj/%.c.o: src/%.c
	@mkdir -p $(@D)
	$(CC) $(CFLAGS) $< -o $@

# Linker tout les fichiers
$(ISO_ROOT)/main.elf: $(OBJ) linker.ld
	@mkdir -p $(@D)
	$(LD) -T linker.ld $(OBJ) -o $@
	@cp limine.conf $(ISO_ROOT)/
	@cp limine/* $(ISO_ROOT)/


# Copier et tranformer les images prêtes
$(ISO_ROOT)/ASSETS/%.RAW: $(ASSETS_SRC)/%.png
	@mkdir -p $(@D)
	python3 $(CONVERT) $< $@

# Copier les binaires
$(ISO_ROOT)/ASSETS/%.BIN: $(ASSETS_SRC)/%.bin
	@mkdir -p $(@D)
	@cp $< $@

# Création de l'ISO avec secteur d'amorçage
$(B)/MonJeu.iso: $(ASSETS_OUT) $(BIN_OUT) $(ISO_ROOT)/main.elf
	$(XORRISO) $(XORRISOFLAGS) $@ $(ISO_ROOT)
	$(LIMINE) bios-install $@


-include $(shell find $(B) -name '*.d' 2>/dev/null)
