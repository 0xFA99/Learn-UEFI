OVMF_CODE = /usr/share/ovmf/x64/OVMF_CODE.4m.fd
OVMF_VARS = /usr/share/ovmf/x64/OVMF_VARS.4m.fd

SRC			= main.asm
BIN			= BOOTX64.EFI
ISO_DIR		= iso
EFI_PATH	= $(ISO_DIR)/EFI/BOOT/$(BIN)
VARS_LOCAL	= $(ISO_DIR)/NvVars

.PHONY: all build run debug clean

all: build

build:
	@mkdir -p $(ISO_DIR)/EFI/BOOT
	fasm $(SRC) $(BIN)
	cp $(BIN) $(EFI_PATH)
	@if [ ! -f $(VARS_LOCAL) ]; then cp $(OVMF_VARS) $(VARS_LOCAL); fi
	@echo "fs0:\EFI\BOOT\BOOTX64.EFI" > $(ISO_DIR)/startup.nsh

run: build
	qemu-system-x86_64														\
		-drive if=pflash,format=raw,readonly=on,file=$(OVMF_CODE)			\
		-drive if=pflash,format=raw,file=$(VARS_LOCAL)						\
		-drive format=raw,file=fat:rw:$(ISO_DIR)							\
		-net none

debug: build
	qemu-system-x86_64														\
		-drive if=pflash,format=raw,readonly=on,file=$(OVMF_CODE)			\
		-drive if=pflash,format=raw,file=$(VARS_LOCAL)						\
		-drive format=raw,file=fat:rw:$(ISO_DIR)							\
		-net none															\
		-s -S

clean:
	rm -rf $(ISO_DIR) $(BIN)
