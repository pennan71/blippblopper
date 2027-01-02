# The Blipp Blopper v0.101 - Help

Chip tune tracker for Atari ST and STE. Written by Niclas Pennskog, (C) 1991 TKT/Unit 17.

This is the demo version. It has three PSG chip channels, plus a fourth channel for samples on the STE.

The text is based on the help windows in the program. Text marked **[code]** is not in the built-in help and comes from reading the source code. It has not been tested in the running program.

On an ST or STE, the program needs low or medium resolution at start and does not work in high resolution. On a TT or Falcon with a colour or VGA monitor, it can be started in any resolution. It switches to ST low by itself and goes back to the previous resolution at exit, and while the file selector is open. It does not work on a monochrome monitor.

## Contents

- [Quick start](#quick-start)
- [Keys](#keys)
- [Function keys](#function-keys)
- [Cursor keys](#cursor-keys)
- [Note keyboard](#note-keyboard)
- [Pattern format](#pattern-format)
- [Effects](#effects)
- [Samples on channel 4](#samples-on-channel-4)
- [Main screen buttons](#main-screen-buttons)
- [Sound editor](#sound-editor)
- [Editing names](#editing-names)
- [Loading and saving](#loading-and-saving)
- [Not finished in this version](#not-finished-in-this-version)

## Quick start

**[code]**

1. Press `Keypad *` to turn recording on.
2. Choose a channel with `Shift` + left/right.
3. Set `FX DATA` to `00` if you want plain notes. It starts at `47`, which gives an arpeggio.
4. Play notes on the keyboard. The cursor moves down by the `STEP` value after each note.
5. Press `Enter` to play the song, and `Space` to stop.

With recording off, you hear the notes but they are not stored.

## Keys

| Key | Function |
|---|---|
| `Esc` | Quit. In the sound editor: back to the main screen **[code]** |
| `Enter` or `Return` | Play / OK |
| `Shift` + `Enter` | Play the current pattern in a loop, from the current row **[code]** |
| `Keypad *` | Record on/off |
| `Keypad 0` | Stop / Cancel |
| `Keypad /` | Monitor on/off |
| `Space` | Stop if playing, otherwise clear the event under the cursor (recording must be on) |
| `Tab` | Poly on/off |
| `Help` | Open the help windows |
| `Home` | Go to row `$00` |
| `Backspace` | Insert effect and data only, without a note |

- **Monitor:** plays each row as you move through the pattern.
- **Poly:** each new note goes to the next of the three chip channels. **[code]**
- **Help windows:** press `Enter` or click OK for the next page. The window closes after the last one. **[code]**

## Function keys

| Key | Function | With `Shift` |
|---|---|---|
| `F1` | Cut all | Cut one |
| `F2` | Paste all | Paste one |
| `F3` | Clear all | Clear one |
| `F4` | Switch between 50 and 60 Hz | |
| `F7` | Go to row `$00` | |
| `F8` | Go to row `$10` | |
| `F9` | Go to row `$20` | |
| `F10` | Go to row `$30` | |

`F5` and `F6` have no function.

- **All** means the whole pattern. **One** means the current chip channel, and does not work on channel 4. **[code]**
- **Cut** only copies. The pattern is not cleared. **[code]**

## Cursor keys

| Key | Function |
|---|---|
| Up / Down | Scroll up/down by the `STEP` value |
| `Shift` + Up / Down | Scroll 4 rows up/down |
| `Ctrl` + Up / Down | Song position +/- |
| `Alt` + arrows | Move the mouse pointer |
| Left / Right | Move through the data columns |
| `Shift` + Left / Right | Previous/next channel |
| `Ctrl` + Left / Right | Pattern number -/+ |
| `Keypad -` / `Keypad +` | Same as Up / Down **[code]** |

## Note keyboard

The keys form one continuous keyboard of just over three octaves. The help window shows this layout:

```
      2 3 4   6 7   9 0 -
     Q W E R T Y U I O P [

      S D   G H J   L ;
     Z X C V B N M , . /
```

These are the notes with `OCTAVES` set to 345, the start value. **[code]**

| Row | Keys and notes |
|---|---|
| Lower | `Z` C3, `S` C#3, `X` D3, `D` D#3, `C` E3, `V` F3, `G` F#3, `B` G3, `H` G#3, `N` A3, `J` A#3, `M` B3 |
| Lower, continued | `,` C4, `L` C#4, `.` D4, `;` D#4, `/` E4 |
| Upper | `Q` F4, `2` F#4, `W` G4, `3` G#4, `E` A4, `4` A#4, `R` B4 |
| Upper, continued | `T` C5, `6` C#5, `Y` D5, `7` D#5, `U` E5, `I` F5, `9` F#5, `O` G5, `0` G#5, `P` A5, `-` A#5, `[` B5, `]` C6 |

- The keys are shown as on a US keyboard. Other keyboards use the same positions.
- Hold `Shift` while playing a note to change only the note and sound, and keep the velocity and effect already in the pattern. **[code]**

## Pattern format

A pattern has 64 rows, numbered `$00` to `$3F`. All numbers are hexadecimal.

### Channels 1-3

Example: `C#403E047`

| Part | Meaning | Range |
|---|---|---|
| `C#` | Tone | C-B |
| `4` | Octave | 1-8 |
| `03` | Sound number | 00-FF |
| `E` | Velocity | 0-F |
| `0` | Effect number | 0-F |
| `47` | Effect data | 00-FF |

- The built-in help gives 00-FF for sounds, but the editor only lets you choose 01 to 20. **[code]**
- Velocity `F` is full volume, and lower values are quieter. `0` means no change, but a new sound always starts at full volume, so `0` together with a sound number is also full volume. **[code]**
- To change digits, turn recording on, move the cursor to a digit with left/right and type `0`-`9` or `A`-`F`. **[code]**

### Channel 4

Example: `03000`

| Part | Meaning | Range |
|---|---|---|
| `03` | Sample number | 00-FF |
| `0` | Command, not implemented | 0-F |
| `00` | Data, not implemented | 00-FF |

## Effects

The names come from the program. The data column comes from the player code. **[code]**

| No. | Name | Data | Works |
|---|---|---|---|
| `0` | Normal/Arpeggio | Two intervals in semitones, one per digit. `47` = major chord, `00` = no effect | Yes |
| `1` | Portamento up | Amount to raise the pitch. Repeat on each row for a longer slide | Yes |
| `2` | Portamento down | Amount to lower the pitch | Yes |
| `3` | Auto slide | | No |
| `4` | Vibrato | First digit = speed, second digit = depth | Yes |
| `5` | Double note | Number of frames to play one octave higher | Yes |
| `6` | Not used yet | | No |
| `7` | Buzz bass #1 | Envelope period. With `00`, the editor fills in a value that fits the note | Yes |
| `8` | Buzz bass #2 | Same as `7`. Meant to play without the tone, but the tone comes back at once when a sound starts | Partly |
| `9` | ST drums | | No |
| `A` | Not used yet | An unfinished glide in the player | Partly |
| `B` | Not used yet | | No |
| `C` | Set volume | | No |
| `D` | Pattern break | | No |
| `E` | Not used yet | | No |
| `F` | Tempo | Frames per row. Lower is faster, and 4 is the start value | Yes |

The program marks vibrato and buzz bass #2 with `*` (unfinished). The player has code for both, but both have bugs.

For buzz bass, use velocity `F`. A lower velocity turns off the hardware envelope that makes the sound.

## Samples on channel 4

This channel needs an STE, or a TT.

**[code]** With the cursor on channel 4, the tone you play chooses the sample. The octave makes no difference.

| Tone | Sample |
|---|---|
| C | None |
| C# | 1 Bass drum |
| D | 2 Snare drum |
| D# | 3 Closed hi-hat |
| E | 4 Open hi-hat |
| F | 5 Bass drum 2 |
| F# | 6 Snare drum 2 |
| G | 7 Closed hi-hat 2 |
| G# | 8 Open hi-hat 2 |
| A | 9 Zap |
| A#, B | 10 and 11, empty |

The `SAMPLE` value on the main screen only chooses which sample name is shown and edited.

## Main screen buttons

The built-in help does not describe the buttons. This section comes from the source. **[code]**

### Values

Click the arrows to change a value. Click the name to reset it.

| Value | Function | Range | Reset to |
|---|---|---|---|
| Position | Current song position | 0 to length - 1 | 00 |
| Pattern | Pattern number at this position | 00-0A | 00 |
| Length | Number of positions in the song | from 01 | 01 |
| Restart | Position to continue from at the end | 0 to length - 1 | 00 |
| Sound | Sound for new notes | 01-20 | 01 |
| Velocity | Velocity for new notes | 00-0F | 0E |
| Sample | Sample name to show | 01-0C | 01 |
| Step | Rows to move after each note | 00-3F | 01 |
| Octaves | Octave range of the keyboard | 123 to 678 | 345 |
| FX | Effect for new notes | 0-F | 0 |
| Data | Effect data, remembered for each effect | 00-FF | 00 |

For effects `0` and `4`, the left mouse button changes the first digit of the data with one arrow and the second digit with the other. The right button counts the other way.

### Other buttons

| Button | Function |
|---|---|
| Rec, Play, Rew, FF, Stop | Recording and playback. Right-click Play to loop the pattern |
| Load, Save | Load or save a `.TUN` file |
| Scissors, brush, Clear | Cut, paste and clear, with ONE and ALL |
| Monitor, Poly | Same as the keys |
| Border | Lower border on/off |
| Values | Show mouse position, key timer and key code |
| Help, Info | Help windows, and hardware, TOS version, memory and sync mode |
| Sound Editor | Open the sound editor |
| Red 1-4 above the pattern | Turn a channel on/off. Channel 4 only on STE and TT |

## Sound editor

**[code]** Open it with the Sound Editor button. Leave it with `Esc` or the box in the top left corner.

- **Envelope:** draw the volume envelope with the mouse.
- **Sound:** choose the sound to edit, 01-1F.
- **Pitch:** choose the pitch envelope for the sound, 00-20.
- **Delay:** the row next to Sound sets the volume envelope speed, and the row next to Pitch sets the pitch envelope speed. Lower is faster.
- **Name:** click the name at the top to change it.

Pitch envelopes can be chosen, but not drawn or edited. The LOAD/SAVE button and the Octaves arrows have no function.

## Editing names

**[code]** Click the file name, sound name or sample name on the main screen.

| Key | Function |
|---|---|
| `Return` | Done |
| `Esc` | Clear the field |
| `Undo` | Restore the old text |
| Left / Right | Move the cursor |
| Up / Down | End / start of the field |
| `Insert` | Insert a space |
| `Delete`, `Backspace` | Delete a character |

File names cannot contain space, `*`, `?` or `.`

## Loading and saving

Tunes are saved as `.TUN` files. The program shows this note when you save:

> This demo version will save the tune as a block of data, which will not be recognised by the final version.

- Press `Enter` or click OK to continue to the file selector. **[code]**
- Files without the right header are refused with "This is no .TUN file". **[code]**
- If a file can not be loaded, the tune in memory is kept. **[code]**
- `LOAD` replaces the whole tune, including sounds and samples. Sound and sample **names** are not stored in the file. **[code]**

## Not finished in this version

The help windows mark these as unfinished:

- `Insert` and `Delete` in patterns
- Command and data on channel 4

The program lists these plans for the finished version:

- MIDI input (?)
- New file selector (?)
- Better recording
- Completed sound editor
- More and better effects
- Replay routines
- And maybe sampled drums on the ST

## About this document

- The built-in help shows the channel 4 example `03000` with sample `[01]`. That looks like a typo for `[03]`.
- The arrow symbols in the help text are special characters in the program's font. They are written out as words here.
- The contact page with postal addresses from 1991 and the greetings pages were left out.
