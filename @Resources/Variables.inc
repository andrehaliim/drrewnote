; drrewnote - look and size. Edit here, then refresh the notes.

[Variables]

; Size (pixels)
; The width of a note until its corner is dragged.
NoteW=280
; The most a note can be dragged to.
NoteMaxW=600
NoteMaxH=1000
HeaderH=30
PadX=12
RowPadY=5
BodyPadY=6
DelW=26
; Checkbox column on the left, and the space between it and the text.
CheckW=30
CheckGap=4
; The Windows edit box draws its text a few pixels in from its edge. The box is
; moved left and up by this much so text does not jump when a line is edited.
InputOffsetX=3
InputOffsetY=0
; Same idea for the title box in the header: pixels to move it down.
TitleOffsetY=1

; The dialog that asks before a note is deleted: its width, the space inside it, the space
; between its two buttons and their height.
ConfirmW=224
ConfirmPad=12
ConfirmGap=8
ConfirmButtonH=28

; Milliseconds the buttons behind "More" take to slide in or out. 0 turns it off.
MenuMs=180

; Text
FontFace=Segoe UI
FontSize=10
IconFont=Segoe MDL2 Assets

; Monochrome palette (R,G,B). This is the default theme, Mono (Dark). The other themes
; are in Themes.inc.
ColorHeader=69,69,69
ColorBody=43,43,43
ColorHover=58,58,58
ColorButtonHover=90,90,90
ColorDrag=90,90,90
ColorText=230,230,230
ColorHint=138,138,138

; Limits. MaxRows must match the rows in Rows.inc,
; MaxNotes must match the Notes\NoteNN folders.
MaxRows=20
MaxNotes=20
