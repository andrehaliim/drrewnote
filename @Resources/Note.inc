; drrewnote - shared template for every note.
; Each Notes\NoteNN\Note.ini only includes this file. Look and size live in Variables.inc,
; behaviour lives in Scripts\Notes.lua.

[Rainmeter]
Update=-1
AccurateText=1
DynamicWindowSize=1
DefaultAlwaysOnTop=-2
DefaultWindowX=80
DefaultWindowY=80
OnRefreshAction=[!CommandMeasure Script "Render()"]
; End a drag of a line that is not released over a line or a button.
LeftMouseUpAction=[!CommandMeasure Script "ReleaseElsewhere()"]
MouseOverAction=[!CommandMeasure Script "Enter()"]
MouseLeaveAction=[!CommandMeasure Script "Leave()"]

[Metadata]
Name=drrewnote
Information=Sticky notes with a theme per note. Text is written line by line and saved in @Resources\Data.
Version=1.0

[Variables]
@Include=#@#Variables.inc
@Include2=#@#Themes.inc
; Body height in pixels. Set by the script after every change.
BodyH=40

; ---------------------------------------------------------------- measures

[Script]
Measure=Script
ScriptFile=#@#Scripts\Notes.lua
UpdateDivider=-1

; The box is positioned by the script right before it opens.
; Command1 only exists to open the box; the script reads the typed text
; from this measure's string value, so quotes in the text cannot break a bang.
; FocusDismiss=1 would throw the text away on a click outside the box, so it is
; off and the Watcher below saves the box instead.
[Input]
Measure=Plugin
Plugin=InputText
X=(#CheckW#+#CheckGap#)
Y=#HeaderH#
W=(#NoteW#-#CheckW#-#CheckGap#-#DelW#)
H=20
FontFace=#FontFace#
FontSize=#FontSize#
FontColor=#ColorText#
SolidColor=#ColorBody#
FocusDismiss=0
Command1=[!SetVariable NoteInput """$UserInput$"""]
Command2=[!CommandMeasure Script "Commit()"]
Command3=[!Delay 120][!CommandMeasure Script "Chain()"]
OnDismissAction=[!CommandMeasure Script "Cancel()"]
UpdateDivider=-1

; Saves the box on a click outside it. Started by the script when a box opens.
[Watcher]
Measure=Plugin
Plugin=RunCommand
Program=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe
Parameter=-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "#@#Scripts\SaveOnClick.ps1" -SkinFile "#CURRENTPATH##CURRENTFILE#" -Config "#CURRENTCONFIG#" -Rainmeter "#PROGRAMPATH#Rainmeter.exe"
State=Hide
FinishAction=[!CommandMeasure Script "WatcherDone()"]
UpdateDivider=-1

; Follows the mouse while the corner of the note is dragged. Started by the script when the
; mouse is over the corner.
[Resizer]
Measure=Plugin
Plugin=RunCommand
Program=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe
Parameter=-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "#@#Scripts\ResizeNote.ps1" -SkinFile "#CURRENTPATH##CURRENTFILE#" -Config "#CURRENTCONFIG#"
State=Hide
FinishAction=[!CommandMeasure Script "ResizerDone()"]
UpdateDivider=-1

; Whether animations are on in Windows (Settings, Ease of Access). Read by the script
; before it slides the buttons of the header.
[WindowsEffects]
Measure=Registry
RegHKey=HKEY_CURRENT_USER
RegKey=Control Panel\Desktop
RegValue=UserPreferencesMask
UpdateDivider=-1

; ---------------------------------------------------------------- styles

[ButtonStyle]
Y=(#HeaderH#/2)
W=#HeaderH#
H=#HeaderH#
StringAlign=CenterCenter
FontFace=#IconFont#
FontSize=9
FontColor=#ColorText#
SolidColor=0,0,0,1
AntiAlias=1

[RowStyle]
X=#CheckW#
Y=#HeaderH#
W=(#NoteW#-#CheckW#-#CheckGap#-#DelW#)
Padding=#CheckGap#,#RowPadY#,0,#RowPadY#
ClipString=2
FontFace=#FontFace#
FontSize=#FontSize#
FontColor=#ColorText#
SolidColor=0,0,0,0
AntiAlias=1
Hidden=1

; Always visible. The script sets the glyph and tooltip: an empty box, or a
; checked one when the line is crossed out.
[CheckStyle]
X=(#CheckW#/2)
Y=#HeaderH#
W=#CheckW#
H=20
StringAlign=CenterCenter
FontFace=#IconFont#
FontSize=10
FontColor=#ColorHint#
SolidColor=0,0,0,0
AntiAlias=1
Hidden=1
Text=[\xE739]
ToolTipText=Cross out

[DelStyle]
Group=Deletes
X=(#NoteW#-#DelW#/2)
Y=#HeaderH#
W=#DelW#
H=20
StringAlign=CenterCenter
FontFace=#IconFont#
FontSize=7
FontColor=0,0,0,0
SolidColor=0,0,0,0
AntiAlias=1
Hidden=1
Text=[\xE8BB]
ToolTipText=Delete line

[PickLabelStyle]
Group=Picker
FontFace=#FontFace#
FontSize=8
FontColor=#ColorText#
AntiAlias=1
Hidden=1

[PickStyle]
Group=Picker
Shape=Rectangle 0,0,1,1 | StrokeWidth 0
Hidden=1

; ---------------------------------------------------------------- header

[Header]
Meter=Shape
Shape=Rectangle 0,0,#NoteW#,#HeaderH# | Fill Color #ColorHeader# | StrokeWidth 0
DynamicVariables=1

[ButtonAdd]
Meter=String
MeterStyle=ButtonStyle
X=(#HeaderH#/2)
Text=[\xE710]
ToolTipText=New note
LeftMouseUpAction=[!CommandMeasure Script "NewNote()"]
MouseOverAction=[!CommandMeasure Script "HoverButton('ButtonAdd',1)"]
MouseLeaveAction=[!CommandMeasure Script "HoverButton('ButtonAdd',0)"]

; The note's title. The script sets its text and color: the title, a dim
; placeholder when there is none, or a short status message. It also makes it
; narrower while the buttons behind "More" are out.
[Title]
Meter=String
X=(#HeaderH#+4)
Y=(#HeaderH#/2)
W=(#NoteW#-#HeaderH#*2-8)
H=#HeaderH#
StringAlign=LeftCenter
ClipString=1
FontFace=#FontFace#
FontSize=#FontSize#
FontColor=#ColorHint#
StringStyle=Bold
AntiAlias=1
Text=Title
LeftMouseUpAction=[!CommandMeasure Script "StartTitle()"]

; The buttons behind "More". They slide in from the right, and this cuts off the part
; of them that is not in place yet. Positions are relative to it. The script moves them.
[MenuArea]
Meter=Shape
X=(#NoteW#-#HeaderH#*4)
Y=0
Shape=Rectangle 0,0,(#HeaderH#*3),#HeaderH# | Fill Color 255,255,255 | StrokeWidth 0

; Always on top, on or off. The script sets the glyph, color and tooltip:
; an outlined dim pin when off, a filled bright pin when on.
[ButtonPin]
Meter=String
MeterStyle=ButtonStyle
Container=MenuArea
Hidden=1
Text=[\xE718]
ToolTipText=Keep on top
LeftMouseUpAction=[!CommandMeasure Script "TogglePin()"]
MouseOverAction=[!CommandMeasure Script "HoverButton('ButtonPin',1)"]
MouseLeaveAction=[!CommandMeasure Script "HoverButton('ButtonPin',0)"]

; Shows the theme picker in place of the lines, or puts the lines back.
[ButtonTheme]
Meter=String
MeterStyle=ButtonStyle
Container=MenuArea
Hidden=1
Text=[\xE790]
ToolTipText=Change theme
LeftMouseUpAction=[!CommandMeasure Script "TogglePicker()"]
MouseOverAction=[!CommandMeasure Script "HoverButton('ButtonTheme',1)"]
MouseLeaveAction=[!CommandMeasure Script "HoverButton('ButtonTheme',0)"]

; Deletes the note for good, after asking if it is not empty.
[ButtonDelete]
Meter=String
MeterStyle=ButtonStyle
Container=MenuArea
Hidden=1
Text=[\xE74D]
ToolTipText=Delete note
LeftMouseUpAction=[!CommandMeasure Script "DeleteNote()"]
MouseOverAction=[!CommandMeasure Script "HoverButton('ButtonDelete',1)"]
MouseLeaveAction=[!CommandMeasure Script "HoverButton('ButtonDelete',0)"]

; Shows and hides the three buttons above. Its dots fade into the cross of MenuCross,
; which is drawn over it and takes no clicks.
[ButtonMenu]
Meter=String
MeterStyle=ButtonStyle
X=(#NoteW#-#HeaderH#/2)
Text=[\xE712]
ToolTipText=More
LeftMouseUpAction=[!CommandMeasure Script "ToggleMenu()"]
MouseOverAction=[!CommandMeasure Script "HoverButton('ButtonMenu',1)"]
MouseLeaveAction=[!CommandMeasure Script "HoverButton('ButtonMenu',0)"]

[MenuCross]
Meter=String
MeterStyle=ButtonStyle
X=(#NoteW#-#HeaderH#/2)
FontColor=0,0,0,0
SolidColor=0,0,0,0
Text=[\xE8BB]

; ---------------------------------------------------------------- body

[Body]
Meter=Shape
Shape=Rectangle 0,#HeaderH#,#NoteW#,#BodyH# | Fill Color #ColorBody# | StrokeWidth 0
DynamicVariables=1

@Include=#@#Rows.inc
@Include2=#@#Picker.inc

[AddRow]
Meter=String
Group=Rows
X=0
Y=(#HeaderH#+#BodyPadY#)
W=(#NoteW#-#CheckW#-#CheckGap#-#PadX#)
Padding=(#CheckW#+#CheckGap#),#RowPadY#,#PadX#,#RowPadY#
FontFace=#FontFace#
FontSize=#FontSize#
FontColor=#ColorHint#
SolidColor=0,0,0,0
AntiAlias=1
Text=Add a line
LeftMouseUpAction=[!CommandMeasure Script "Release(0)"]
MouseOverAction=[!CommandMeasure Script "Hover(0,1,1)"]
MouseLeaveAction=[!CommandMeasure Script "Hover(0,1,0)"]

; The corner that resizes the note. It shows while the mouse is over the note. The script
; places and draws it.
[Grip]
Meter=Shape
X=(#NoteW#-16)
Y=0
Shape=Rectangle 0,0,16,16 | Fill Color 0,0,0,1 | StrokeWidth 0
Hidden=1
MouseActionCursorName=SIZE_NWSE
LeftMouseDownAction=[!CommandMeasure Script "StartResize($MouseX$,$MouseY$)"]
LeftMouseDoubleClickAction=[!CommandMeasure Script "ResetSize()"]
MouseOverAction=[!CommandMeasure Script "HoverGrip(1)"]
MouseLeaveAction=[!CommandMeasure Script "HoverGrip(0)"]

; Last, so it is drawn over everything else and gets the clicks first.
@Include=#@#Confirm.inc
