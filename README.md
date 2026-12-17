# drrewnote

Sticky notes for [Rainmeter](https://www.rainmeter.net/).

![A drrewnote sticky note with a title, five lines and the pin on](docs/screenshot.png)

The Windows Sticky Notes app opens every note as its own window, so notes crowd the taskbar and Alt+Tab. These notes are Rainmeter skins: they sit on the desktop and never show up in either.

## Features

- Any number of notes up to 20, each one draggable, with its position remembered.
- Text is written line by line. Click a line to edit it, hover it to delete it, hold and drag it to reorder.
- A checkbox on every line to cross it out when it is done, with the date next to it.
- A title per note, edited in place in the header.
- A pin on each note to keep it above other windows.
- Drag the corner of a note to set its width and height.
- 16 themes, 8 dark and 8 pastel, picked per note.
- Notes are saved as plain text files, one per note.
- Deleting a note that is not empty asks first.

## Requirements

- Windows 10 or 11
- Rainmeter 4.5 or later

Nothing else to install. The skin uses Rainmeter's built-in InputText and RunCommand plugins, Lua, and the PowerShell that comes with Windows.

## Install

1. Download the latest `drrewnote_x.y.rmskin` from the [Releases](https://github.com/andrehaliim/drrewnote/releases) page.
2. Double-click it and choose Install.

The first note appears near the top-left corner of the screen.

To install by hand instead:

1. Download this repository (Code, then Download ZIP) or clone it.
2. Put the folder in your Rainmeter skins folder, usually `Documents\Rainmeter\Skins`. The folder name does not matter; `drrewnote` is a good one.
3. Right-click the Rainmeter tray icon and choose Refresh all.
4. Open Manage, find the folder under Skins, and load `Notes\Note01\Note.ini`.

## Upgrade

Install the newer `.rmskin` over the old one. Your notes stay where they are: the package replaces the skin's own files and touches nothing in `@Resources\Data`.

`@Resources\Variables.inc` and `@Resources\Themes.inc` are the skin's own files, so an upgrade resets them. If you changed sizes, fonts or colors there, keep a copy and put your values back afterwards. The theme and size of each note are kept.

## Use

| Action | How |
| --- | --- |
| Add a line | Click "Add a line", type, press Enter. The box reopens for the next line. Press Esc when done. |
| Edit a line | Click it, change the text, press Enter. |
| Cross out a line | Click the checkbox on its left. The date, as (dd/mm), is added after the text. Click again to undo. |
| Delete a line | Hover the line and click the × on its right. |
| Reorder lines | Hold the mouse button on a line until it lights up, then drag it up or down. Drag it out of the note to cancel. |
| Set the title | Click "Title" in the header, type, press Enter. Clear it to remove the title. |
| New note | Click + in the header. |
| Show the other buttons | Click the three dots in the header: the pin, the theme and the trash can slide in. Click × to hide them. |
| Keep on top | Click the dots, then the pin. A filled pin means the note stays above other windows. |
| Change the theme | Click the dots, then the palette. Hover an icon to see the note in that theme, click it to keep it. Click the palette again, or ×, to leave the theme as it was. |
| Delete a note | Click the dots, then the trash can. A note with a title or lines asks first: click Delete to go ahead, or Cancel or anywhere outside the dialog to keep it. An empty note is deleted right away. A deleted note cannot be brought back. |
| Move a note | Drag it by the header or an empty part. |
| Resize a note | Move the mouse over the note and drag its bottom right corner. A note still grows when its lines need more room. Drag only to the side to keep the height automatic. Double-click the corner to go back to the normal size. |

Clicking outside the box saves, the same as Enter, and so does switching to another window. Press Esc to cancel an edit. A click on the same note while the box is open only saves; click again to use the button or line under it.

If PowerShell is blocked on your computer, clicking outside does nothing and the box stays open until you press Enter or Esc. Dragging the corner of a note does nothing either.

Deleting the only note left empties it instead of closing it, so there is always a + to click.

## Where notes are stored

Everything lives in `@Resources\Data`:

- `NoteNN.txt` is the note. The first line is `Title: <title>`, then one line per line of the note. A crossed out line starts with the date it was crossed out, such as `[x 2026-12-31] `.
- `NoteNN.pin` is an empty file that exists while the note is pinned.
- `NoteNN.theme` holds the name of the note's theme, such as `Blue (Pastel)`. A note without it uses Mono (Dark).
- `NoteNN.size` holds the width and height of the note, such as `320x240`, or `320xauto` when the height follows the lines. A note without it has the normal size.

Deleting a note deletes these files for good. No copy is kept, not even in the Recycle Bin. Earlier versions kept one in `Deleted\`; if you have that folder, the skin no longer uses it.

These files are ignored by git, so your notes are never committed.

## Customize

Edit `@Resources\Variables.inc`, then refresh the notes:

- `NoteW`, `PadX`, `CheckW`, `RowPadY` and friends set the size. `NoteW` is the width of a note that was not resized.
- `NoteMaxW` and `NoteMaxH` set how large a note can be dragged.
- `FontFace` and `FontSize` set the text.
- The `Color...` values set the palette of the default theme, Mono (Dark).
- `ConfirmW`, `ConfirmPad` and friends set the size of the dialog that asks before a note is deleted. Its Delete button takes the colors of the red themes.
- `MenuMs` sets how long the header buttons take to slide, in milliseconds. `0` turns the slide off. It is also off when animations are turned off in Windows.

The other 15 themes are in `@Resources\Themes.inc`, one per line.

If you change the font and the text jumps a little when you click a line to edit it, adjust `InputOffsetX`, `InputOffsetY` and `TitleOffsetY`.

## Limits

- 20 notes, and 20 lines per note.
- No rich text and no images.
- Lines cannot be dragged to another note.
- A word longer than the note is wide, such as a long URL, is cut off at the right edge.
- A note cannot be made shorter than its lines, or narrower than the dialog that asks before it is deleted.
- The corner has to be on the screen to drag it, and a note can only be dragged as wide as the screen has room. Move the note first if it is at the edge.
- The theme picker can be taller than the note. Near the bottom of the screen, move the note up to reach all of it.
- Deleting a line happens without confirmation.

## Working on the skin

- Every `Notes\NoteNN\Note.ini` is the same three lines; the skin itself is `@Resources\Note.inc`. Rainmeter shows one skin per folder at a time, so each note needs a folder of its own.
- The behaviour is in `@Resources\Scripts\Notes.lua`. **Keep that file encoded as UTF-16 LE with a BOM.** Rainmeter only passes Unicode text to a script saved that way; in any other encoding, non-English note text gets corrupted.
- `@Resources\Scripts\SaveOnClick.ps1` is what saves on a click outside the box. InputText can only discard the text there, so the script runs while a box is open, watches for the click and presses Enter in the box. It exits about 10 seconds after the last box closes.
- `@Resources\Scripts\ResizeNote.ps1` follows the mouse while the corner of a note is dragged, because Rainmeter does not report the mouse while a button is held. It starts when the mouse is over the corner and exits about 5 seconds after it was last there.
- `@Resources\Rows.inc` holds the 20 rows. If you change `MaxRows`, add or remove rows there to match. If you change `MaxNotes`, add or remove `Notes\NoteNN` folders to match.
- `@Resources\Picker.inc` holds the 16 icons of the theme picker. The script places and draws them.
- `@Resources\Confirm.inc` holds the dialog that asks before a note is deleted. It is included last, so it is drawn over the rest of the note and gets the clicks first.

### Building the installer

```powershell
powershell -File tools\build-rmskin.ps1
```

This writes `dist\drrewnote_<version>.rmskin`, with the version taken from `[Metadata]` in `@Resources\Note.inc`. It needs git on the PATH.

Use the script and not Rainmeter's own Skin Packager. The packager takes every file in the skin folder that is not hidden, so it would ship your notes from `@Resources\Data`. The script packages only the files git tracks under `@Resources` and `Notes`.

The package is built with `MergeSkins=1`, which is what keeps a user's notes through an upgrade. It also means an upgrade never removes a file, so one deleted from the skin in a later version stays on disk for people who installed an earlier one.
