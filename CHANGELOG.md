# Changelog

## [1.3] 2026-12-16

- `FINFO` prints the FujiNet's network settings and firmware version
- `FUJIEXP` boots the newest copy of the FUJIEXP disk, from the SD card or tnfs.fujinet.online

## [1.2] 2026-12-07

- Fixed: crash at power-up on a 2MB CoCo 3 with the GIME-Z GIME replacement

## [1.1] 2026-11-28

- ROMs for the serial-port FujiNet cartridge: `fujidos-bitbanger-coco1.rom` (38400 bps), `-coco2.rom` (57600) and `-coco3.rom` (115200)
- `fujidos-bitbanger-27c512.rom`, the three as a 64K image for the cartridge's 27C512
- `BITBANGER.md`: fitting it with an EPROM programmer or a One ROM

## [1.0] 2026-11-24

- HDB-DOS 1.5 (DriveWire over the Becker port) as a 16K ROM for the CoCo 2 and CoCo 3
- `CONFIG` and `LOBBY` reboot into FujiNet CONFIG and the game lobby
- `TIME$`, `DATE$`, `GUID$` and `IP$` from the FujiNet
- `UCASE$`, `LCASE$`, `TRIM$`, `URLENCODE$` and `FIELD$`
- Network files: `OPEN`, `PRINT #`, `INPUT #`, `LINE INPUT #`, `EOF`, `LOF` and `CLOSE` on `N:` names, with `HEADER`, `NREAD$`, `NETERR` and JSON, XML and HTML queries
- `FPRINT` sends printer output to the FujiNet printer
- `BACKUP #`, `DSKINI #` and `COPY` with `:#n` names work on the images in the FujiNet drives
- `QRCODE` draws a QR code on the 32-column screen
- `CPUSPEED` prints or sets a CoCo 3's CPU speed
- Test disk with DEMO, WEATHER, DADJOKE, NETCAT, QRDEMO and NETTEST
