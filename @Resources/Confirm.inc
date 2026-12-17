; The dialog that asks before a note is deleted. It covers the whole note while it is open.
; The script places it, sets its colors and text, and makes a short note taller to fit it.

[ConfirmTextStyle]
Group=Confirm
W=(#ConfirmW#-#ConfirmPad#*2)
ClipString=2
FontFace=#FontFace#
AntiAlias=1
Hidden=1

[ConfirmButtonStyle]
Group=Confirm
W=((#ConfirmW#-#ConfirmPad#*2-#ConfirmGap#)/2)
H=#ConfirmButtonH#
StringAlign=CenterCenter
FontFace=#FontFace#
FontSize=#FontSize#
FontColor=#ColorText#
SolidColor=#ColorHover#
AntiAlias=1
Hidden=1

; Darkens the note and takes the clicks meant for what is under it. A click on it is the
; same as Cancel.
[ConfirmDim]
Meter=Shape
Group=Confirm
Shape=Rectangle 0,0,#NoteW#,(#HeaderH#+#BodyH#) | Fill Color 0,0,0,128 | StrokeWidth 0
DynamicVariables=1
Hidden=1
MouseActionCursor=0
LeftMouseUpAction=[!CommandMeasure Script "CancelDelete()"]

; Its action only keeps a click on the dialog from reaching ConfirmDim.
[ConfirmBox]
Meter=Shape
Group=Confirm
Shape=Rectangle 0,0,1,1 | StrokeWidth 0
Hidden=1
MouseActionCursor=0
LeftMouseUpAction=[!CommandMeasure Script "ReleaseElsewhere()"]

[ConfirmTitle]
Meter=String
MeterStyle=ConfirmTextStyle
FontSize=#FontSize#
Text=Delete this note?

[ConfirmText]
Meter=String
MeterStyle=ConfirmTextStyle
FontSize=(#FontSize#-1)

[ConfirmCancel]
Meter=String
MeterStyle=ConfirmButtonStyle
Text=Cancel
LeftMouseUpAction=[!CommandMeasure Script "CancelDelete()"]
MouseOverAction=[!CommandMeasure Script "HoverConfirm('ConfirmCancel',1)"]
MouseLeaveAction=[!CommandMeasure Script "HoverConfirm('ConfirmCancel',0)"]

[ConfirmDelete]
Meter=String
MeterStyle=ConfirmButtonStyle
Text=Delete
LeftMouseUpAction=[!CommandMeasure Script "ConfirmDelete()"]
MouseOverAction=[!CommandMeasure Script "HoverConfirm('ConfirmDelete',1)"]
MouseLeaveAction=[!CommandMeasure Script "HoverConfirm('ConfirmDelete',0)"]
