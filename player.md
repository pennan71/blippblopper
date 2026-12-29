# The Blipp Blopper tune player

How to use `src/player.s`, the replay routine that plays `.TUN` files, and `src/playtun.s`, a small example program that uses it.

| | |
|---|---|
| Version | The Blipp Blopper Muzak Routine 0.78a, by Niclas Pennskog |
| Origin | Extracted from the disassembly of The Blipp Blopper v0.89 (`src/tracker.s`) |
| Plays | `.TUN` files from v0.89 (version word `$0089`) |
| Machine | Atari ST, STE, TT or Falcon. Tunes that use samples on channel 4 need DMA sound (not on a plain ST) |
| Size | 2,414 bytes (`$96E`), plus the tune (43,232 bytes) |
| CPU time | About 3,170 cycles per VBL on average on an ST, at most about 6,270 (under 4 % of a 50 Hz frame at 8 MHz) |

Text marked **[tested]** was checked by running the player in an emulator. Everything else about the code comes from reading the source. Nothing here was tested on real hardware. See [How this was checked](#how-this-was-checked).

## Contents

- [Quick start](#quick-start)
- [Building](#building)
- [Using the player in your own program](#using-the-player-in-your-own-program)
- [Entry points](#entry-points)
- [The example: playtun.s](#the-example-playtuns)
- [How the player works](#how-the-player-works)
- [Effects](#effects)
- [Limitations and known bugs](#limitations-and-known-bugs)
- [How this was checked](#how-this-was-checked)

## Quick start

From the root of the repository, on Windows with vasm in the path:

```bat
mkdir bin
build_player.cmd
build_playtun.cmd
```

Skip `mkdir` if `bin` already exists. It is in `.gitignore`, so a fresh clone does not have it.

Run `bin\playtun.prg` on an STE or in an STE emulator. It plays `tunes\elof_mix.tun` until you press a key.

## Building

| Script | Command | Result |
|---|---|---|
| `build_player.cmd` | `vasmm68k_mot -m68000 -no-opt -Fbin -o bin\player.bin src\player.s` | The player as raw binary |
| `build_playtun.cmd` | `vasmm68k_mot -m68000 -Ftos -nosym -o bin\playtun.prg src\playtun.s` | A TOS program |

- **Build the player first.** `playtun.s` includes `bin\player.bin`.
- **Keep `-no-opt` for the player.** The entry points are at fixed offsets, and each is a four-byte `bra.w`. If the assembler shortens anything, the offsets can move. A correct `player.bin` is exactly 2,414 bytes.
- **`-no-opt` is not needed for `playtun.s`**, because the player is included there as finished binary data.

`FIX_60HZ` at the top of `player.s` controls the fix for [issue #4](https://github.com/pennan71/blippblopper/issues/4):

| Value | Result |
|---|---|
| `1` (default) | Uses its own counter for 60 Hz timing |
| `0` | Same code as in v0.89, which writes to the fixed address `$12989E` at 60 Hz |

## Using the player in your own program

The tune must come **directly after** the player, with nothing between them. The player finds it through its last label, `song_data`.

```
muzak	incbin	"player.bin"
tune	incbin	"tune.tun"
	even
```

- `muzak` must be at an even address.
- The code is position independent, so it can be loaded anywhere without relocation. **[tested]**
- It must be in RAM, because the player writes to its own variables and to the playback state in the tune.
- Init, setting the VBL queue and writing to the sound chip need supervisor mode. Init looks for the `_MCH` cookie through `$5A0`.

### Start

```
	jsr	muzak			; init
	move.l	#muzak+16,$4d2		; call the player on every VBL
```

`$4D2` is the second slot in the default TOS VBL queue, which starts at `$4CE`. You can also call `muzak+16` from your own VBL handler. In that case, save `d0-d7/a0-a4/a6` around the call.

### Stop

Remove the player from the queue first, then turn off the sound yourself. The entry at `+28` does not do it.

```
	move.l	#0,$4d2			; stop calling the player
	lea	$ffff8800.w,a0
	move.b	#8,(a0)			; volume, channel 1
	move.b	#0,2(a0)
	move.b	#9,(a0)			; volume, channel 2
	move.b	#0,2(a0)
	move.b	#10,(a0)		; volume, channel 3
	move.b	#0,2(a0)
	move.b	#0,$ffff8901.w		; stop the sample, STE only
```

Leave out the last line on a plain ST, where that register does not exist.

### Play from the beginning

Init does not rewind the tune. It continues from the position and row stored in the tune **[tested]**. To start over, stop calling the player, then clear both before init:

```
	lea	tune,a0
	move.l	$22(a0),d0		; offset of the playback state
	move.b	#0,0(a0,d0.l)		; position
	move.b	#0,5(a0,d0.l)		; row
	jsr	muzak
```

The tempo is not reset either. If the tune changes tempo with effect `F`, put an `F` on its first row too.

## Entry points

All offsets are from the start of `player.bin`.

| Offset | Function | Input | Registers changed |
|---|---|---|---|
| `+0` | Init. Finds out if it runs on a TT or a Falcon, and with which monitor, and resets the three chip voices. Call it in supervisor mode | None | `a0-a2/a4/a6` **[tested]** |
| `+16` | Play one VBL of the tune | None | `d0-d7/a0-a4/a6` **[tested]** |
| `+20` | Play a row supplied by the caller | `d0`, `a0`, `a1`, see below | `d0-d7/a0-a4/a6` **[tested]** |
| `+28` | Clear the volumes in the player's own table | None | `a1` **[tested]** |

`+4`, `+8`, `+12`, `+24` and `+32` also go to init. The version text is at `+36`.

There is no song number and no signal when the tune ends. It continues from its restart position forever.

### `+20`: play a row

The tracker uses this entry, because it steps through the song itself. Call it on every VBL.

| Register | In | Out |
|---|---|---|
| `d0` | Channel mask, bits 0-3 for channels 1-4 | |
| `a0` | Address of the song | `voice_1` |
| `a1` | Address of a 13-byte row, in the same format as in a pattern | `voice_2` |
| `a2`, `a3` | | `voice_3`, `voice_4` |

- The row is cleared after it has been read, so the following calls only update the sound until you fill in a new row. **[tested]**
- A cleared bit 0-2 sets the volume of that channel to 0. A cleared bit 3 stops new samples from starting. **[tested]**
- This entry has no 50/60 Hz correction. The caller has to handle the tempo.

### `+28`: silence

Despite its purpose, this entry does not silence anything. It clears three volumes in `psg_registers` but never writes to the sound chip, and the next replay call fills them in again **[tested]**. Use the [stop code](#stop) above.

## The example: playtun.s

`playtun.s` plays `tunes\elof_mix.tun` until a key is pressed.

| Step | Code | What it does |
|---|---|---|
| 1 | GEMDOS `$20` (`Super`) | Enters supervisor mode and keeps the old stack pointer in `save_sp` |
| 2 | `jsr muzak` | Init. `d0` is set to 1 first, but this player does not use it |
| 3 | `move.l #muzak+16,$4d2` | Adds the player to the VBL queue |
| 4 | GEMDOS `$07` (`Crawcin`) | Waits for a key |
| 5 | `move.l #0,$4d2` | Removes the player from the queue |
| 6 | `trap #1` with `save_sp` | Meant to return to user mode, see below |
| 7 | GEMDOS `$00` (`Pterm0`) | Ends the program |

To play another tune, change the second `incbin`. The tune must have version word `$0089`.

### Things to fix in the example

1. **It never returns to user mode.** Step 6 pushes `clr.l -(a7)` where it should push the function number `$20`. GEMDOS reads function number 0, which is `Pterm0`, so the program ends there, still in supervisor mode, and step 7 is never reached **[tested]**. The fix is one line:

   ```
   	move.l	save_sp,-(a7)
   	move.w	#$20,-(a7)		; was: clr.l -(a7)
   	trap	#1
   	addq.l	#6,a7
   ```

2. **The last notes can keep sounding after it quits.** The sound chip is not silenced. Add the [stop code](#stop) after step 5.
3. **It needs an STE.** `elof_mix.tun` uses samples, and neither the program nor the player checks the machine.
4. **It takes the VBL slot without checking** whether another program already uses `$4D2`.

## How the player works

### Every VBL

1. **Check the refresh rate.** At 60 Hz every sixth call is skipped, which keeps the 50 Hz tempo. The rate comes from bit 1 of `$FF820A`, except on a TT and on a Falcon with a VGA monitor. The screen runs at 60 Hz there even if that bit says 50 Hz, so the player always uses 60 Hz. On a Falcon, init reads the monitor type from the top two bits of `$FF8006`. **[tested]**
2. **Count down to the next row.** At zero, read a row for all four channels and move to the next row. After 64 rows, move to the next position. After the last position, go to the restart position.
3. **Update the three chip voices:** volume envelope, arpeggio, double note, vibrato, glide and pitch envelope.
4. **Write PSG registers 0-10.** The method depends on the machine that init found:
   - **ST, STE and TT:** a single `movem.l` to `$FF8800`-`$FF882B`. It relies on the two sound chip addresses being repeated up to `$FF88FF`.
   - **Falcon:** one register at a time through `$FF8800` and `$FF8802`, with interrupts off. The repeated addresses do not exist there, and writing to them gives a bus error. **[tested]** Machines with a higher `_MCH` value than the Falcon also use this method.

In `elof_mix.tun` the song loops after 1,536 VBLs, or about 31 seconds at 50 Hz. **[tested]**

### The tune

The player uses these fields in the file. Offsets are from the start of the tune. The complete format is in [disasm_claude.md](disasm_claude.md#the-tun-file-format).

| Offset | Points to |
|---|---|
| `$0A` | Sound table |
| `$0E` | Pitch envelope table |
| `$12` | Sample table. A sample ends where the next one starts |
| `$16` | Order list |
| `$1E` | Patterns, 64 rows of 13 bytes |
| `$22` | Playback state |

The playback state is six bytes, and the player changes it while playing:

| Byte | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|
| Meaning | Position | Length | Restart position | VBLs per row | VBLs left | Row |

### Chip channels 1-3

- **Volume:** the value from the volume envelope, minus (15 - velocity), but never below 0. Velocity `F` is full volume. Velocity `0` means no change, and a new sound resets it to full volume.
- **Volume 16:** turns on the hardware envelope, which buzz bass needs.
- **Period:** note period + portamento + pitch envelope offset, with vibrato and glide added to the note period.
- **Tone and noise:** chosen for each step of the pitch envelope. The noise period is always 12.

### Sample channel 4

A sample number other than 0 starts that sample as 12.5 kHz mono DMA sound. It plays once, and a new sample cuts off the previous one. If no row has a sample number, the DMA registers are never touched.

## Effects

| No. | Effect | Data |
|---|---|---|
| `0` | Arpeggio | Two intervals in semitones, one per digit. One step per VBL. `00` = none |
| `1` | Portamento up | Amount, added once per row. Lasts until a new sound |
| `2` | Portamento down | Same as `1` |
| `4` | Vibrato | First digit = speed, second digit = depth |
| `5` | Double note | Number of VBLs to play one octave higher |
| `7` | Buzz bass 1 | Hardware envelope period |
| `8` | Buzz bass 2 | Same as `7`. Meant to play without the tone |
| `A` | Glide, unfinished | First digit = start step. The second digit is not used |
| `F` | Tempo | VBLs per row |

Other effect numbers are ignored.

## Limitations and known bugs

### Using the player

- **No check for STE.** On a plain ST, a tune with samples gives a bus error at the first sample. A tune without samples can be used on an ST.
- **No version check.** Tunes for the older 0.74 player (version word `$0070`) store sounds in another format. They must be converted first, or they sound wrong.
- **Only 50 and 60 Hz are handled.** In high resolution (about 71 Hz) the tempo is wrong. So is a mode on a TT or on a Falcon with VGA that does not run at 60 Hz.
- **One tune at a time**, because the voices and the tune are part of the player's memory.
- **Sounds and pitch envelopes must be in the first 32 KB of the tune**, because their offsets are used as signed 16-bit values. Tunes saved by v0.89 are within that limit, except for sound `20` (issue #6).

### Bugs that affect playback

These come from v0.89 and are also in `player.s`:

| Issue | Problem |
|---|---|
| [#6](https://github.com/pennan71/blippblopper/issues/6) | Sound `20` points to the wrong place in tunes saved by the tracker |
| [#9](https://github.com/pennan71/blippblopper/issues/9) | Notes above 95 read outside the period table |
| [#11](https://github.com/pennan71/blippblopper/issues/11) | Buzz bass 2 sounds the same as buzz bass 1 |
| [#12](https://github.com/pennan71/blippblopper/issues/12) | Buzz bass loses its hardware envelope below velocity `F` |
| [#13](https://github.com/pennan71/blippblopper/issues/13) | Vibrato drops back to the plain note between steps |
| [#14](https://github.com/pennan71/blippblopper/issues/14) | Glide runs away and never stops |
| [#15](https://github.com/pennan71/blippblopper/issues/15) | Not all pitch envelope offsets can be stored |
| [#16](https://github.com/pennan71/blippblopper/issues/16) | Reads its pitch envelope from address 0 until the first sound |

[#4](https://github.com/pennan71/blippblopper/issues/4) is fixed in `player.s` but not in `tracker.s`. The `+28` entry and the problems in `playtun.s` have no issue yet.

### Unused code

- `digidrum_timer_handler` plays samples through the sound chip on a plain ST, but nothing installs it.
- Labels that start with `unused_` are never called.

## How this was checked

- **The player** was run in a 68000 emulator with `elof.tun` and `elof_mix.tun`, 4,000 VBLs each at 50 and 60 Hz, and at two memory addresses. This was before the Falcon support was added.
- **The Falcon support** was tested in Hatari with EmuTOS as ST, STE, TT and Falcon, with a build made with GNU as. On ST, STE and TT the player writes the same values to the sound chip as before, VBL by VBL. The Falcon was run with an RGB and a VGA monitor. The tempo on the TT and on VGA was checked by counting skipped VBLs, not by ear.
- **`playtun.s`** was assembled with GNU as and run with a simple stand-in for GEMDOS, to see which calls it makes. It was not run under TOS.
- **CPU time** is the emulator's cycle count from before the Falcon support, plus the 74 cycles it adds on an ST. It leaves out the ST's memory wait states, so real hardware is slightly slower.
- **Not tested here:** the vasm build scripts, sound by ear, and real hardware.
