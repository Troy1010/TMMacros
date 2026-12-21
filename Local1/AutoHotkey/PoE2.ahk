#include <TM_CommonAHK>
;-------Globals
;TODO: Copied from Keyset_TM, but might not be necessary.
iXB2Count2 := 0
bEasyResetMode := false
fScrollFastTimer := 0
iScrollCount := 0
bScrollingFast := false
fTimestamp := 0
timestampSkypeMute = %A_TickCount% ; currently should be in SkypeMute, but idk how to refactor it
bTypingToggle := false
;-------Labels
;TODO: Copied from Keyset_TM, but might not be necessary.
WaiterXB22: ;TODO:Added 2 suffix to prevent namespace conflicts.
	ResetGlobals2()
	SoundPlay, res\26777__junggle__btn402_edited_quiet.wav
	SetTimer, WaiterXB22, off
	return
;-------
EasyResetMode2() { ;TODO: Doesn't really apply here
	global bEasyResetMode
	bEasyResetMode := true
}
ResetGlobals2() { ;TODO:Added 2 suffix to prevent namespace conflicts.
	global bEasyResetMode
	global iXB2Count2
	global fScrollFastTimer
	global iScrollCount
	global bScrollingFast
	bEasyResetMode := false
	iXB2Count2 := 0
	fScrollFastTimer := 0
	iScrollCount := 0
	bScrollingFast := false
	SetTimer, WaiterScroll_XB1Context, off
	SetTimer, WaiterXB22, off
}
RandomZ(min, max) {
    Random, aNumber, min, max
    return aNumber
}
;-------Keyset
; Commenting out for now, to re-enable sprint
;*Space::
;	if (GetKeyState("Space", "P"))  ; only trigger on the actual press
;	{
;		; prevent repeats by waiting for release
;		if !spaceDown
;		{
;			spaceDown := true
;			Send {Space down}{Space up}
;		}
;	}
;	return
;*Space up::
;	spaceDown := false
;	return
+Z::
	if (bEasyResetMode)
	{
		ResetGlobals2()
	}
	else
	{
		iXB2Count2 += 1
	}
	SetTimer, WaiterXB22, 500
	return
+Z Up::
	SetTimer, WaiterXB22, off
	return
#if (iXB2Count2 == 1)
!LButton:: ; TODO: This is a duct-tape solution to make the keybind work even while modifiers are pressed, but I'm not sure why it is necessary.
+LButton:: ; TODO: This is a duct-tape solution to make the keybind work even while modifiers are pressed, but I'm not sure why it is necessary.
^LButton:: ; TODO: This is a duct-tape solution to make the keybind work even while modifiers are pressed, but I'm not sure why it is necessary.
~LButton:: ; TODO: This is a duct-tape solution to make the keybind work even while modifiers are pressed, but I'm not sure why it is necessary.
    While GetKeyState("LButton", "P")
    {
		;SoundPlay, res\26777__junggle__btn402_edited_quiet.wav
        Click Down
        Sleep % RandomZ(35, 50)
		Click Up
        Sleep % RandomZ(50, 120)
    }
	ResetGlobals2()
	return
