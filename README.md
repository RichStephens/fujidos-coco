# FujiDOS

FujiDOS is a disk ROM for the Tandy Color Computer with a FujiNet. It is
HDB-DOS 1.5 with FujiNet commands added, and talks DriveWire to the FujiNet
over the Becker port or the serial port.

| ROM | For |
|---|---|
| `fujidos.rom` | The Becker port, on a CoCo 2 or CoCo 3 |
| `fujidos-bitbanger-coco1.rom` | The serial port of a CoCo 1, at 38400 bps |
| `fujidos-bitbanger-coco2.rom` | The serial port of a CoCo 2, at 57600 bps |
| `fujidos-bitbanger-coco3.rom` | The serial port of a CoCo 3, at 115200 bps |
| `fujidos-bitbanger-27c512.rom` | All three, for the 27C512 in the serial-port FujiNet cartridge |

[BITBANGER.md](BITBANGER.md) explains how to put FujiDOS in the serial-port
cartridge, with an EPROM programmer or a One ROM.

`fujidos.rom` is built from the CoCo 3 HDB-DOS image, which checks for a
CoCo 3 at run time and also runs on a CoCo 2.

## Commands

| Command | What it does |
|---|---|
| `CONFIG` | Puts the FujiNet CONFIG disk back in drive 0 and reboots into CONFIG |
| `LOBBY` | Puts the FujiNet game lobby disk in drive 0 and reboots into the lobby |
| `FUJIEXP` | Finds the newest copy of the FUJIEXP disk, comparing the SD card's root with `/COCO` on tnfs.fujinet.online, puts it in drive 0 and reboots into it |
| `FINFO` | Prints the FujiNet's SSID, host name, IP address, netmask, DNS server, MAC address, BSSID and firmware version |
| `TIME$` | The FujiNet's time as `HH:MM:SS` (24-hour), or `""` if it doesn't answer |
| `DATE$` | The FujiNet's date as `YYYY-MM-DD`, or `""` if it doesn't answer |
| `GUID$` | A new random GUID from the FujiNet, 36 lowercase characters, or `""` if it doesn't answer |
| `IP$` | The FujiNet's IP address, or `""` if it has none or doesn't answer |
| `UCASE$(s$)`, `LCASE$(s$)` | `s$` with a-z in capitals, or A-Z in lowercase |
| `TRIM$(s$)` | `s$` without the spaces and control characters at its ends |
| `URLENCODE$(s$)` | `s$` for use in a URL: all but letters, digits and `- . _ ~` become `%XX`. `?LS ERROR` if the result is over 255 characters |
| `FIELD$(s$,n,d$)` | Piece `n` (1-255) of `s$` split at each `d$`, or `""` if there are fewer: `FIELD$("A,B,C",2,",")` is `B` |
| `FPRINT ON`, `FPRINT OFF` | Sends printer output (`PRINT #-2`, `LLIST`) to the FujiNet printer, or back to the serial port |
| `BACKUP #s TO #d` | Copies the disk image in FujiNet drive `s` (0-3) to the root of the SD card and mounts the copy in drive `d` |
| `DSKINI #d,"NAME"` | Creates blank disk image `NAME.DSK` in the root of the SD card and mounts it in FujiNet drive `d` |
| `COPY "NAME:#s" TO "NAME:#d"`, `COPY "NAME:#s" TO #d` | Copies a file from the disk in FujiNet drive `s` (0-3) to the disk in drive `d` |
| `QRCODE "text"`, `QRCODE @pos,"text"` | Draws `text` as a QR code on the 32-column screen, centered or with its top left at `PRINT @` position `pos` |
| `CPUSPEED`, `CPUSPEED HI`, `CPUSPEED LO` | Prints a CoCo 3's CPU speed, `HI` or `LO`, or sets it. DriveWire disk access sets it back to `HI`. A CoCo 2 is always `LO` |

CoCo 3 BASIC leaves almost no free command tokens, so FujiDOS commands are
plain words. They are reserved like BASIC keywords: `CONFIG=1` is a syntax
error, not an assignment, and so is `TIME$="12:00:00"`.

Get the printout from the printer page of the FujiNet's web interface. Each
download starts a new printout.

The `BACKUP #` copy keeps the image's file name. Both commands give
`?AE ERROR` if the file is already on the card. Without the `#`, `BACKUP` and
`DSKINI` are Disk BASIC's.

In `COPY`, `:#n` is the first disk of the image in FujiNet drive `n`, and
`TO #n` copies there under the same name. A name without `:#n` is on the
current drive, as before.

`FUJIEXP` looks for `FUJIEXP*` in both places and boots whichever copy is
newest by date. It puts tnfs.fujinet.online in an empty host slot if no slot
has it, or searches only the SD card if none is empty. It gives `?NE ERROR`
if neither place has the disk. Like `LOBBY`, it leaves the drive slots saved
in the FujiNet's settings as they were.

`QRCODE` draws black on buff and adds no border, so `CLS 5` first. The code
is 21, 25 or 29 characters wide and 11, 13 or 15 rows tall, the smallest that
holds the text: up to 17, 32 or 53 characters, more if it is all capitals and
digits. Longer text gives `?LS ERROR`; `WIDTH 40` and `80` give `?HP ERROR`.

## Network files

A file name starting `N:` opens a FujiNet network device on an ordinary file
number, for `PRINT #`, `INPUT #`, `LINE INPUT #`, `EOF`, `LOF` and `CLOSE`:

```
OPEN "I",#1,"N:https://icanhazdadjoke.com/"
```

`N:` uses the network unit matching the file number (1-8); `N1:`-`N8:` picks
one. Two open files can't share a unit. A protocol name must follow the
colon, so `"N:1"` is still disk file `N` on drive 1.

| Mode | Use |
|---|---|
| `I` | Read (HTTP GET) |
| `O` | Write (HTTP PUT, sent at `CLOSE`) |
| `D`, `R` | Read and write (HTTP GET that takes headers, TCP) |
| `P` | HTTP POST: `PRINT #` the body, then read the reply |
| `K` | HTTP DELETE, then read the reply |

An optional last argument sets the line ending, `OPEN "D",#1,"N:...",e`: 0 raw,
1 CR, 2 LF, 3 CR LF (the default). `PRINT #` ends lines with it; reading
accepts CR, LF or CR LF unless it is 0.

| Command | What it does |
|---|---|
| `HEADER #f,"Name: value"` | Adds an HTTP request header (modes `D`, `R` and `P`) |
| `JSONPARSE #f`, `XMLPARSE #f`, `HTMLPARSE #f` | Parses the file's data for queries |
| `JSONQUERY$(f,q$)`, `XMLQUERY$(f,q$)`, `HTMLQUERY$(f,q$)` | The value `q$` selects, at most 255 characters |
| `NREAD$(f,n)` | Up to `n` (0-255) of the bytes ready to read, unchanged; `""` if none are |
| `LOF(f)` | Bytes ready to read |
| `LOC(f)` | -1 while connected, else 0 |
| `NETERR(f)` | The FujiNet's error code: 1 OK, 136 end of data, 170 not found, 200 connection refused |
| `NETERR(0)` | The last network `OPEN`'s error code, 1 if it worked |

A failed `OPEN` gives `?IO ERROR`. Disk BASIC has no `ON ERROR`, so check
`NETERR(0)` after the program stops.

Over the serial port, a network command gives `?IO ERROR` if the FujiNet
hasn't answered in about 30 seconds.

Query results come back as plain ASCII: entities decoded and accented letters
folded to plain ones. XML and HTML parsing, ASCII results and the reason for a
failed `OPEN` need FujiNet firmware newer than 1.6.1.

## Building

Needs `lwasm` from [LWTOOLS](http://lwtools.projects.l-w.ca).

```
make
```

This produces the ROMs above. Each is a 16K image for $C000-$FEFF; the last
256 bytes are unused. `fujidos-bitbanger-27c512.rom` is the three serial-port
ROMs and a blank 16K.

A CoCo 3 with 512K or more keeps the upper 8K in RAM block $2F. FujiDOS
commands, line editing and file I/O run through it, so a program that
overwrites that block crashes BASIC. With less memory a CoCo 3 runs the upper
8K from the cartridge, at normal speed.

The serial-port ROMs keep their serial routines in the upper 8K. A CoCo 3
runs those from the cartridge at double speed.

`make disk` builds `fdtests.dsk` from `tests/*.bas` (needs `decb` from
ToolShed): DEMO (a tour of the commands), WEATHER, DADJOKE, NETCAT (a small
terminal), QRDEMO and NETTEST, a self-check against httpbin.org.

## Releasing

Set `VMAJOR` and `VMINOR` in `fujidos.asm`, add a `## [x.y]` section to
`CHANGELOG.md`, then push the tag `x.y`. The release fails unless the
banner version, the tag and the newest changelog section agree.

## Credits

FujiDOS is almost entirely HDB-DOS. All credit for it goes to its authors:

- **HDB-DOS**: Copyright (C) 2004 Boisy G. Pitre. Its source began as a 2002
  disassembly of Roger Krupski's binary.
- **Contributors** named in the HDB-DOS history: Robert Gault, David Ladd,
  and Darren Atkinson, who also wrote the DriveWire read and write routines
  (`dwread.asm`, `dwwrite.asm`).
- **Disk Extended Color BASIC**: Tandy, under license from Microsoft and
  Microware. HDB-DOS's copy of its source was taken from Spectral Associates'
  *Disk Color BASIC Unravelled*.
- **FlexiKey**: Copyright (C) 1984 Colin J. Stearman.

HDB-DOS lives in the NitrOS-9 project's ToolShed, along with its full source
and change history:
<https://github.com/nitros9project/toolshed/tree/main/hdbdos>.
`ecb_equates.asm` comes from the same repository's `cocoroms`.
