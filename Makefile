AS    = lwasm -r --pragma=condundefzero,nodollarlocal,noindex0tonone
ROM   = fujidos.rom
BB1   = fujidos-bitbanger-coco1.rom
BB2   = fujidos-bitbanger-coco2.rom
BB3   = fujidos-bitbanger-coco3.rom
ROMS  = $(ROM) $(BB1) $(BB2) $(BB3)
EPROM = fujidos-bitbanger-27c512.rom
DISK  = fdtests.dsk
SRC   = ecb_equates.asm fujidos.asm dwdefs.d dwread.asm dwwrite.asm

# Becker port, CoCo 2 and 3
$(ROM): FLAGS = -DDW -DLevel=2 -DBECKER
# Serial port, as the HDB-DOS DW3 ROMs: 38400, 57600 and 115200 bps
$(BB1): FLAGS = -DDW -DLevel=1 -DBAUD38400
$(BB2): FLAGS = -DDW -DLevel=1
$(BB3): FLAGS = -DDW -DLevel=2

all: $(ROMS) $(EPROM)

$(ROMS): $(SRC)
	$(AS) ecb_equates.asm fujidos.asm -o$@ $(FLAGS)
	@test $$(stat -c %s $@) -eq 16384 || { echo "$@ is not 16384 bytes"; rm -f $@; exit 1; }

# 27C512 for the serial-port FujiNet cart: its switches pick a 16K bank.
# The fourth bank, the Dragon's, is left blank.
$(EPROM): $(BB1) $(BB2) $(BB3)
	{ cat $^; head -c 16384 /dev/zero | tr '\0' '\377'; } > $@
	@test $$(stat -c %s $@) -eq 65536 || { echo "$@ is not 65536 bytes"; rm -f $@; exit 1; }

# BASIC test programs, to mount in a FujiNet slot
disk: $(DISK)

$(DISK): tests/*.bas
	rm -f $@
	decb dskini $@
	for f in $^; do n=$$(basename $$f .bas | tr a-z A-Z); decb copy -0 -a -t $$f $@,$$n.BAS || exit 1; done

clean:
	rm -f $(ROMS) $(EPROM) $(DISK)

.PHONY: all disk clean
