# drrewnote

Sticky notes for [Rainmeter](https://www.rainmeter.net/).

![Three drrewnote sticky notes in different themes and sizes, with some lines crossed out and dated](docs/screenshot.png)

The Windows Sticky Notes app opens every note as its own window, so notes crowd the taskbar and Alt+Tab. These notes are Rainmeter skins: they sit on the desktop and never show up in either.

## Features

- Stays on the desktop, out of the taskbar and Alt+Tab. Pin a note to keep it above other windows.
- 16 themes, 8 dark and 8 pastel, picked per note. Hover one to see the note in it before you choose.
- Check off a line to cross it out, with the date next to it.
- Hold and drag lines to reorder them, and drag the corner of a note to resize it.
- Click anywhere outside the box to save what you typed.
- Up to 20 notes, and each one remembers its position, size and theme.
- Your notes are plain text files on your own computer.

![A note with the theme picker open, showing the 8 dark and 8 pastel themes](docs/themes.png)

## Requirements

- Windows 10 or 11
- Rainmeter 4.5 or later ([download](https://www.rainmeter.net/))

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

Deleting a note deletes these files for good. No copy is kept, not even in the Recycle Bin. Version 1.0 kept one in `Deleted\`; if you have that folder, the skin no longer uses it.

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

## Credits

- Made by [Andre Haliim](https://github.com/andrehaliim).
- Runs on [Rainmeter](https://www.rainmeter.net/) and its InputText and RunCommand plugins.
- Icons from Segoe MDL2 Assets, the icon font that comes with Windows.
