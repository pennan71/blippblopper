# blipplay

A GEM program that plays `.TUN` files from The Blipp Blopper.

| | |
|---|---|
| Version | 0.101, shown in the window title (`txt_title` in the source) |
| Source | `src/blipplay.s`, with the compiled bliplib (`bin\bliplib.bin`) built in |
| Plays | `.TUN` files from v0.89 and later (version word `$0089`) |
| Machine | Atari ST, STE, TT or Falcon, in all resolutions. Samples on channel 4 need DMA sound (not on a plain ST) |
| Size | About 50 KB on disk and 100 KB in memory |

Text marked **[tested]** was checked by running the program in an emulator. Everything else comes from the source. Nothing here was tested on real hardware. See [How this was checked](#how-this-was-checked).

## Contents

- [Using the program](#using-the-program)
- [Messages](#messages)
- [Building](#building)
- [How it works](#how-it-works)
- [Limitations](#limitations)
- [How this was checked](#how-this-was-checked)

## Using the program

Start `blipplay.prg` from the desktop. Click Load, choose a tune and click Play.

| Button | Key | What it does |
|---|---|---|
| Load | `L` | Choose a tune with the file selector |
| Play | `P` | Play from the beginning, or go on after a pause |
| Pause | `Space` | Pause, or go on after a pause |
| Stop | `S` | Stop. The next Play starts from the beginning |

Close the window, or press `Q` or `Ctrl+Q`, to quit. The sound is turned off. **[tested]** with the window and `Q`

- **Buttons that do nothing at the moment are grey**, and so are their keys. **[tested]**
- **Tune** is the file name without `.TUN`, as in the tracker, because a `.TUN` file has no tune name inside. At most 24 characters are shown.
- **Status** is `No tune loaded`, `Stopped`, `Playing` or `Paused`.
- **Loading while a tune plays:** the old tune goes on until the new one has been read and checked. If that fails, or you click Cancel, it keeps playing. **[tested]** After a successful load, the new tune is stopped until you click Play.
- **A sample does not continue after a pause.** Channel 4 is silent until the next sample starts.

## Messages

| Message | Reason |
|---|---|
| The file could not be read. | The file was not found, or there was a disk error |
| This is no tune from The Blipp Blopper 0.89 or later. | Wrong header or version, a file that is too short, or damaged offsets |
| This tune has samples, but this computer has no DMA sound. Only the sound chip will be heard. | The tune was loaded without the samples on channel 4 |
| Another program uses all slots in the VBL queue. blipplay cannot start. | There is no free slot for bliplib |

## Building

From the root of the repository, on Windows with vasm in the path:

```bat
mkdir bin
build_bliplib.cmd
build_blipplay.cmd
```

Skip `mkdir` if `bin` already exists. Build bliplib first, because `blipplay.s` includes `bin\bliplib.bin`. The result is `bin\blipplay.prg`. There is no resource file.

## How it works

The entry points of bliplib and its own limits are described in [bliplib.md](bliplib.md).

### Window

The whole window is one AES object tree, stored in the source with positions in characters. `rsrc_obfix` converts them to pixels at the start, so the same tree fits every resolution. The program does not use the VDI.

`tune_state` holds the status. `state_table` gives the status text and the state of each button for every value.

### Loading

1. The file is read to `load_buffer`, and `check_tune` checks the length, the magic number, the version word and the offsets in the header.
2. The sound is turned off and the tune is copied to `tune`, directly after bliplib.
3. Without DMA sound, `remove_samples` clears the sample number in every row. bliplib would give a bus error at the first sample. DMA sound is found through bit 1 of the `_SND` cookie.

### Playing

`vbl_replay` runs from a free slot in the VBL queue. The first slot is left to GEM. It calls bliplib at `+16` only while `replay_on` is set.

**Play from the beginning** first copies an untouched bliplib (`bliplib_backup`) over the one that plays, because bliplib's init does not reset all of its variables. It then clears the position and the row in the tune, and sets the tempo back to the one in the file.

**Pause, Stop and Quit** clear `replay_on`, set the three volumes to 0 and stop the DMA sound. They do not use bliplib's entry at `+28`, which does not write to the sound chip.

### Tempo

A tune needs 50 bliplib calls a second. bliplib itself only handles 50 and 60 Hz, so blipplay does its own timing:

- **At the start,** it measures the screen by counting 200 Hz ticks during 20 VBLs.
- **At about 50 Hz,** it calls bliplib on every VBL.
- **At any other rate,** it uses the 200 Hz counter to choose the VBLs that call bliplib.
- **When bliplib skips a call** as its own 60 Hz correction, blipplay calls it once more. It sees this because neither the tick counter nor the row has changed.

| Machine and screen | VBLs per second | bliplib calls per second **[tested]** |
|---|---|---|
| STE, 50 Hz | 50 | 50 |
| STE, 60 Hz | 60 | 50 |
| ST, monochrome | 71 | 50 |
| TT | 60 | 50 |
| Falcon, RGB and VGA | 50 in the emulator | 50 |

## Limitations

- The bugs in bliplib that affect playback are here too. See [bliplib.md](bliplib.md#bugs-that-affect-playback).
- The key click of the system uses the sound chip, so pressing a key while a tune plays can disturb the sound for a moment. The mouse does not.
- A tune can only be opened with Load, not by double-clicking the `.TUN` file.
- It is a program, not a desk accessory.

## How this was checked

- The program was run in Hatari with EmuTOS 1.3 as ST, STE, TT and Falcon, and as an ST with a monochrome monitor.
- **On all of them:** loading, playing, stopping and quitting with the keys, and the tempo.
- **On an STE:** the buttons, moving and closing the window with the mouse, and pausing.
- **On an ST:** a tune with samples, a missing file, and files that were too short, too old or damaged.
- **Not tested:** the vasm build script (the test build was made with GNU as), Atari's own TOS, real hardware, sound by ear, and the message about the VBL queue.
