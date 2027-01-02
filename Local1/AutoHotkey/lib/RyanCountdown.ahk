;-------Globals
iRyanCountdown := 0
;-------Functions
ShowText(text) {
	Gui, +E0x08000000 ; This might not be necessary, or it might help with keeping the windows NoActivate.
	Gui, Hide
	Gui, -Caption +AlwaysOnTop ; Other people used   +Owner +LastFound   . I'm not sure if they're necessary.. They seemed to remove the pink background
	WinSet, TransColor, EEAA99
	Gui, Color, EEAA99
	Gui, Font, s80 w700 q4, Times New Roman
	Gui, Add, Text, x0 y0, %text%
	Gui, Show, x0 y0 NoActivate
}
;-------Waiters
WaiterRyanCountdown:
	ShowText(iRyanCountdown)
	if (iRyanCountdown <= 0) {
		Gui, Hide
		SetTimer, WaiterRyanCountdown, off
	}
	iRyanCountdown := iRyanCountdown - 1
	return
;-------Keyset
~e::
	iRyanCountdown = 18
	SetTimer, WaiterRyanCountdown, 1000
	GoTo, WaiterRyanCountdown
	return
;This is just extra, in case you want to stop the timer early.
^F1::
	SetTimer, WaiterRyanCountdown, off
	Gui, Hide
	return