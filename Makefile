# us428-class
#
#   make            build the loader (needs: brew install libusb pkg-config)
#                   and stage the firmware next to it in build/
#   make test       run the firmware tests in the 8051 emulator (Python 3)
#   make firmware   rebuild out/us428fw-class.ihx (needs the as31 assembler)
#   sudo make install / sudo make uninstall

CFLAGS  ?= -O2 -Wall -Wextra
LIBUSB_CFLAGS := $(shell pkg-config --cflags libusb-1.0)
LIBUSB_LIBS   := $(shell pkg-config --libs libusb-1.0)
# link libusb statically when available, so launchd doesn't depend on Homebrew paths
LIBUSB_A := $(firstword $(wildcard $(shell pkg-config --variable=libdir libusb-1.0 2>/dev/null)/libusb-1.0.a))
ifneq ($(LIBUSB_A),)
ifeq ($(shell uname),Darwin)
LIBUSB_LIBS := $(LIBUSB_A) -framework IOKit -framework CoreFoundation -framework Security
endif
endif

LOADER_SRC := loader/us428-boot.c loader/usb_boot.c loader/platform.c loader/hwtest.c
FW_FILES   := out/us428fw-class.ihx firmware/us428fw.ihx firmware/us428.prepad firmware/us428.rbt

all: build/us428-boot build/.firmware

build/us428-boot: $(LOADER_SRC) loader/usb_boot.h loader/platform.h loader/hwtest.h
	@mkdir -p build
	$(CC) $(CFLAGS) $(LIBUSB_CFLAGS) -o $@ $(LOADER_SRC) $(LIBUSB_LIBS) -lm

# stage the firmware next to the loader so it can run from build/ for testing
build/.firmware: $(FW_FILES)
	@mkdir -p build
	cp $(FW_FILES) build/
	@touch $@

firmware:
	cd firmware && python3 build.py

# path B (experimental): boot EEPROM image for a 24LC256, see docs/PATH_B.md
eeprom: out/us428fw-class.ihx firmware/us428.rbt
	python3 tools/mkeeprom.py out/us428fw-class.ihx firmware/us428.rbt out/us428-eeprom.bin

test:
	python3 sim/test_firmware.py
	python3 sim/test_surface.py

install: all
	scripts/install.sh

uninstall:
	scripts/uninstall.sh

clean:
	rm -rf build

.PHONY: all firmware eeprom test install uninstall clean
