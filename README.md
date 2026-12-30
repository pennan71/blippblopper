# The Blipp Blopper
The Blipp Blopper is a classic tracker and chiptune program (music editor) released in 1991 for the Atari ST and Atari STe.

It was created by Jason of the demoscene group The Knight Team/Unit Seventeen and was used to compose electronic chip music in the 1990s demoscene.

The tracker was never finished. The sound editor and file compressed format was never completed.

Latest known original version is 0.89. Fixes and additions made to the source code here start at version 0.100, since there might be lost versions between 0.89 and that. Tunes use the same file format as in 0.89.

## Technical features
* Audio channels:
  Uses the Atari ST's built-in sound chip (YM2149) with three channels, paired with support for digidrums (sampled drum sounds) via DMA on the Atari STe without loading the CPU.
* Instrument editor:
  Includes a built-in editor for creating and tweaking chip instruments.
* Versions:
  Released in several versions in 1991, with 0.73, 0.79, and 0.89 being the best known. Song files from the older versions are not compatible with 0.89.

# Run
Run the application on real hardware (Atari ST or STe) or in an emulator.

It is also possible to [run in a web browser](https://habib256.github.io/neost/?machine=ste&mem=1m&mono=0&rom=etos256us.img&profile=1040ste&hd=https://raw.githubusercontent.com/pennan71/blippblopper4neost/main/blippblopper.zip&boot=c:\tracker.prg) using [NeoST](https://github.com/habib256/neost).

# Source Code
The application was written in Motorola 68000 assembler for Atari ST and STe and compiled with Turbo Assembler.

The original source code was unfortunately lost and is not available. Archived diskettes were stolen from a (physical) storage room long ago.

Sice the original source was lost, `blipp89c.prg` found in Internet archives has been disassembled with Claude to source code with descriptive labels and data extracted to files.

This source code can be compiled using [vasm](https://sun.hasenbraten.de/vasm/):

```bat
vasmm68k_mot -m68000 -Ftos -nosym -o bin\tracker.prg src\tracker.s
```

# blipplay
`blipplay` is a GEM program that plays `.TUN` files. It runs in a window in all resolutions, on an ST, STE, TT or Falcon.

| Button | Key | What it does |
|---|---|---|
| Load | `L` | Choose a tune with the file selector |
| Play | `P` | Play from the beginning, or go on after a pause |
| Pause | `Space` | Pause, or go on after a pause |
| Stop | `S` | Stop |

Close the window or press `Q` to quit.

* The name shown is the file name, as in the tracker, because a `.TUN` file has no tune name inside.
* On a computer without DMA sound, such as a plain ST, tunes play without the samples on channel 4.
* Only tunes in the format of version 0.89 and later can be loaded.

The source is `src/blipplay.s`. It uses the compiled [player](player.md), so build that first:

```bat
build_player.cmd
build_blipplay.cmd
```

# Screenshots
**Main Screen**

<img width="640" height="400" alt="neost-20261226-153940" src="https://github.com/user-attachments/assets/110d39ea-9059-468f-a02d-0994d73b7d24" />

**Sound Editor**

<img width="640" height="400" alt="neost-20261226-161107" src="https://github.com/user-attachments/assets/37f66cc6-60a6-48b3-ba7e-ceb8179b63e6" />

# Videos
A video clip can be found on YouTube: https://youtu.be/kPXUiuojTVg?si=hW1rbfMA0rmQPA7V

# Download
Download binaries from the [releases](https://github.com/pennan71/blippblopper/releases). This is the official download of The Blipp Blopper.

# External Info
External information and downloads.
* Dead Hackers Society Files - [Blipp Blopper v0.89](https://dhs.nu/files.php?t=single&ID=41)
* pouët.net - [Blipp Blopper by The Knight Team & Unit 17](https://www.pouet.net/prod.php?which=29327)
* Demozoo - [The Blipp Blopper V0.89](https://demozoo.org/productions/76840/)
