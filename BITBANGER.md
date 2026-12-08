# FujiDOS in a serial-port FujiNet cartridge

The CoCo FujiNet Rev0000 cartridge talks DriveWire over the CoCo's serial
port and boots from a 27C512 in a socket. Its DIP switches pick one of four
16K banks in that chip and tell the FujiNet the baud rate.
`fujidos-bitbanger-27c512.rom` is a 64K image for that chip:

| Bank | Computer | Baud | SW1-1 | SW1-2 |
|---|---|---|---|---|
| $0000 | CoCo 1 | 38400 | ON | ON |
| $4000 | CoCo 2 | 57600 | OFF | ON |
| $8000 | CoCo 3 | 115200 | ON | OFF |
| $C000 | blank | | OFF | OFF |

The chip the cartridge came with has HDB-DOS for a Dragon in the fourth
bank. Keep that chip: FujiDOS has no Dragon version.

The three banks are also built on their own, as
`fujidos-bitbanger-coco1.rom`, `-coco2.rom` and `-coco3.rom`.

Update the FujiNet's firmware first. Network files failed with older
firmware and work with the nightly build of 2026-11-28.

This has been tested on a 512K CoCo 3 with a One ROM Fire 28 C, and from an
EPROM on a CoCo 1, a CoCo 2 and a 2MB CoCo 3 with a GIME-Z.

## With an EPROM programmer

Write the whole 64K file to a 27C512 or a compatible chip such as the Winbond
W27C512, and verify it. A UV EPROM has to be erased first; a W27C512 is erased
by the programmer.

Fit the chip with its notch matching the socket's, and set the switches for
the computer.

## With a One ROM

A 28-pin [One ROM](https://onerom.org) takes the place of the chip. It has
to be set up as a 27512, so that it reads the two bank lines from the socket.

1. Solder a row of 14 pins along each long edge, from the underside. The
   small block of holes at the end is not needed.
2. With the CoCo off, connect the One ROM to a computer by USB.
3. In a Chromium-based browser open <https://onerom.org/web>, choose the
   Custom ROM Image tab and set:

   | Setting | Value |
   |---|---|
   | Model, PCB Revision | Your board, for example Fire and Fire 28 C |
   | Upload ROM Image | `fujidos-bitbanger-27c512.rom` |
   | File Format | Binary |
   | ROM Type | 27512 |
   | Size Handling | None |

4. Click Connect and choose One ROM, then Build Firmware, then Program.
5. Unplug the USB cable, fit the One ROM with pin 1 at the socket's notch,
   and set the switches for the computer.

A One ROM Fire can also be written with
[picotool](https://github.com/raspberrypi/picotool): click Save Firmware in
place of Program, then, with your file's name:

```
sudo picotool reboot -u --vid 0x1209 --pid 0xf542
sudo picotool load -v -x firmware.bin -t bin -o 0x10000000
```

The first command is not needed if the One ROM already shows up as
"RP2350 Boot".
