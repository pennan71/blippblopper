# Disassembly of The Blipp Blopper v0.89

How `blipp89c.prg` was turned into the labelled source file `tracker.s`. Work done by Claude on 2026-12-26.

## Summary

| | |
|---|---|
| Program | The Blipp Blopper v0.89 (demo version), chip tune tracker for Atari ST/STE |
| Credits in the program | Written by Niclas Pennskog, (C) 1991 TKT/Unit 17 |
| Input | `blipp89c.prg`, 86,338 bytes, packed |
| Output | `tracker.s`, about 11,450 lines |
| Labels | 777 global labels and 388 local labels |
| Verification | Reassembles to a file identical to the unpacked original |
| Not tested | vasm, Devpac, and running the program on an ST or in an emulator |

## Delivered files

`blipp89c-source.zip` contains:

| File | Contents |
|---|---|
| `tracker.s` | Labelled and commented source |
| `data/*.pi1` | Three screens as DEGAS pictures: main screen, sound editor, graphics sheet |
| `data/*.sam` | Nine drum samples, raw data as used by the STE DMA sound |
| `labels.csv` | Global labels and graphics names with offset, type and description |
| `TRACKER_unpacked.prg` | The original program after unpacking |

The source includes the files in `data/` with `incbin`, so keep the folder next to the `.s` file.

## Method

### 1. Unpacking

The PRG was packed with LArc's PFX 1.13P. It consisted of a 556-byte depacker followed by an LZ5 archive.

1. I disassembled the depacker to see exactly how it worked.
2. I reimplemented the decompression in Python. The packed program was never run.
3. The result was checked against the CRC-16 stored in the archive (`$6928`), and it matched.

The archive held `D:\TRACKER.PRG`:

| Part | Size |
|---|---|
| Whole file | 271,108 bytes |
| TEXT | `$79B6` |
| DATA | `$3A20A` |
| BSS | 0 |
| Relocations | 1,751 |

### 2. Separating code from data

I wrote a 68000 disassembler that follows the program flow instead of decoding from top to bottom. It started from:

- the program start
- interrupt and exception handlers installed by the code
- handler addresses in the mouse zone tables
- the jump table of the music player
- unreferenced code found by inspecting the remaining gaps

The relocation table shows which 32-bit values are addresses, so constants and addresses were not mixed up.

### 3. Understanding the program

I read through the code and used these clues for the names:

- **System calls:** GEMDOS, BIOS, XBIOS and AES function numbers
- **Hardware registers:** Shifter, PSG, MFP, ACIA, DMA sound and Microwire
- **Mouse zones:** the coordinates were matched against the buttons in the rendered main screen
- **Texts:** help pages, effect names, error messages and value names
- **Data usage:** how each variable, table and buffer is read and written

### 4. Generating the source

A script produced the `.s` file from the disassembly and the list of names. It also added:

- constants for hardware registers, system variables, windows, play modes and structures
- local labels (`.loop`, `.skip`, `.repeat`, `.exit`, `.done`)
- comments on important routines, system calls and mouse zones
- the original offset after each global label

### 5. Verification

I wrote a small 68000 assembler, separate from the disassembler, that reads only the source and its data files. The rebuilt file, including the header and all 1,751 relocations, was compared with the unpacked original:

```
SHA-256 (both files)
d2e07df80409be82ae8be889fdb1b23154aafccf658076836661c05c63fc667c
```

This proves that the source describes the same bytes. It does not prove that every label or comment is right.

I first planned to use vasm for this step, but the sandbox blocked building it from a third-party GitHub copy. That is why I wrote my own checker.

## Assembling

Suggested command, not yet tested:

```
vasmm68k_mot -m68000 -no-opt -Ftos -o tracker.prg tracker.s
```

Turn optimisation off in Devpac too. Otherwise the assembler may choose shorter instructions, and the result will differ from the original. Even without optimisation, an assembler could encode some instructions differently (for example `cmp.b #2,d0`), so compare the result with `TRACKER_unpacked.prg`.

## Program structure

| Offset | Contents |
|---|---|
| `$00000` | Start-up, machine detection, system initialisation |
| `$00238` | Main loop, keyboard and mouse dispatch |
| `$00A9C` | Interrupt installation, system state, reset handler |
| `$00DE4` | Windows, disk errors, crash handlers |
| `$0160A` | Sound editor |
| `$01FAA` | Cursor movement and pattern display |
| `$02F40` | Record, play, stop |
| `$033E8` | Editor variables |
| `$03814` | Load, save, file selector |
| `$041BC` | Value buttons on the main screen |
| `$04D5E` | Mouse pointer |
| `$058D6` | Keyboard, mouse and MIDI interrupt |
| `$05E64` | VBL, song timing, Timer B rasters |
| `$06D76` | Window drawing, text output, text editing |
| `$079B6` | Texts, variables, tables, mouse zones (start of DATA) |
| `$16468` | Graphics |
| `$369DC` | Music player ("Muzak Routine 0.78a") |
| `$372E0` | Default song and samples |

### Timing

- The main loop waits for the VBL, updates the screen, and then handles mouse and keyboard.
- The VBL handler steps the song and calls the music player.
- At 60 Hz, song steps are skipped now and then to keep the 50 Hz tempo.
- A chain of Timer B interrupts changes colours down the screen and opens the lower border.

## The .TUN file format

A tune is saved as one block of `$A8E0` (43,232) bytes from `song_data`. All offsets are relative to the start of the file.

| Offset | Contents |
|---|---|
| `$00` | `Elof`, magic number |
| `$04` | Three words, meaning unknown (`$0089`, `$FFFF`, `$0000`) |
| `$0A` | Offset of the sound table |
| `$0E` | Offset of the pitch envelope table |
| `$12` | Offset of the sample table |
| `$16` | Offset of the order list (256 bytes, one pattern number per position) |
| `$1A` | Zero, not used by the code I read |
| `$1E` | Offset of the patterns |
| `$22` | Offset of the playback state |

**Playback state:** position, length, restart position, speed, tick counter, row (one byte each).

**Pattern:** 64 rows of 13 bytes, `$340` bytes in total. The file has room for 11 patterns (0-10).

| Bytes in a row | Contents |
|---|---|
| 0-3 | Channel 1: note, sound, velocity/effect, effect data |
| 4-7 | Channel 2 |
| 8-11 | Channel 3 |
| 12 | Sample number for channel 4 |

A note value of `$FF` means no note. The velocity is in the high four bits and the effect number in the low four.

**Sound:** `$4C` bytes: volume envelope speed, pitch envelope number, pitch envelope speed, then the volume values, ended by `$FF`.

**Pitch envelope:** `$4A` bytes of words. The high byte holds the tone and noise bits, and the rest is a pitch offset. `$FFFF` ends the envelope.

### Effects handled by the player

| No. | Effect |
|---|---|
| 0 | Arpeggio |
| 1 | Portamento up |
| 2 | Portamento down |
| 4 | Vibrato |
| 5 | Double note |
| 7 | Buzz bass 1 |
| 8 | Buzz bass 2 |
| A | Glide (listed as "not used yet" in the editor) |
| F | Tempo |

The editor also lists auto slide, ST drums, set volume and pattern break, but the player ignores them.

## Observations

### Hidden or unfinished features

- **Cheat code:** typing `DEMO SAVE` followed by F10 enables saving. The start-up code already sets the same flag, so the code has no effect in this version.
- **Pitch envelope display:** `draw_pitch_envelope` starts with `rts`, so the drawing code after it never runs.
- **ST digidrums:** `digidrum_timer_handler` plays samples through the PSG, but nothing installs it.
- **MIDI input:** note-on data is received and passed on as key codes, which looks like the start of MIDI support.
- **Reset-proof:** the program installs a reset handler and restarts itself after a reset.

### Likely bugs

I left these unchanged, and they are commented in the source.

| Label | Problem |
|---|---|
| `init_system` | The last Microwire value (`$401`) is loaded but never sent |
| `install_interrupts` | Vectors `$30`-`$5C` point at the text `txt_err_unknown` instead of code |
| `player_replay` | Adds to the fixed address `$12989E` at 60 Hz. The tracker itself never calls this routine |

## Limitations

- The original label names and comments are not in the PRG. All names are my interpretation of the code.
- For labels starting with `unused_`, I found no use in the running program. A few are referenced only by other unused code.
- Offsets into screen memory are still plain numbers.
- The meaning of some data is unknown, such as the three words at the start of a tune.
- The about text contains two postal addresses from 1991. Consider removing them before publishing the source.
