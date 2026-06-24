OC := odin build
ASM := nasm -f elf64
SOURCE := src
BUILD := build
TMP := $(BUILD)/tmp
TMP_FILE := $(TMP)/ioctl.o
BIN := $(BUILD)/bin
OUT := $(BIN)/gonz
FLAGS := -file -extra-linker-flags:$(TMP_FILE) -out:$(OUT)

.PHONY: all clean
all: $(TMP)/assemble $(TMP)/compile

$(TMP)/assemble: $(SOURCE)/ioctl.asm
	mkdir -p $(TMP)
	$(ASM) $(SOURCE)/ioctl.asm -o $(TMP_FILE) 
	touch $@
$(TMP)/compile: $(TMP_FILE) $(SOURCE)/sandbox.odin
	mkdir -p $(BIN)
	$(OC) $(SOURCE)/sandbox.odin $(FLAGS)
	touch $@

clean:
	rm -rf ./build
