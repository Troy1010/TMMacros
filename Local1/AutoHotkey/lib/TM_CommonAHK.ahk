;-------Init
;*Child scripts should use this callback
init_TM_CommonAHK() {
    FileDelete, %A_WorkingDir%\TMLog.txt
	FormatTime, tempTime,, hh:mm:ss tt
    Log("#TMLog " tempTime)
}
;-------Dependencies
#include <CopyPasta>
;-------Private Methods
__GetActiveWinPos() {
    WinGetPos, xPos, yPos, , , A	;A:ActiveWindow
    Tooltip, xPos:%xPos% yPos:%yPos%
}
;-------Labels
__WaiterTooltip:
    Tooltip
    return
;-------Global
class Constants {
    static ScreenSectionEnum := Object("Left", 0, "Right", 1, "BotLeft", 2, "BotRight", 3, "TopRight", 4, "TopLeft", 5, "Fullscreen", 6, "BigRight", 7, "BigRightSecondary", 8, "BigRightThree", 9, "BigRightFour", 10)
}
class ScreenType {
	static z4k := 0
	static z1080p := 1
}
;-------Public
;1000ms to 1sec
;Timestamp just needs to be an empty variable stored outside this lib
;..would be better if this could be obj oriented
GetTimePassed(ByRef fTimestamp) {
    if (fTimestamp == 0) {
        fReturning := 0
    }
    else {
        fReturning := A_TickCount - fTimestamp
    }
    fTimestamp := A_TickCount
    return fReturning
}

WaitUntilWinTextActive(sText, vIgnorablePID:=0, vTimeoutDuration=3000) {
    fTimestamp := A_TickCount
    WinGetText, tempText, A
    WinGet, tempPID, PID, A
	While (((A_TickCount - fTimestamp)<vTimeoutDuration) and (!InStr(tempText, sText) or (vIgnorablePID and (vIgnorablePID == tempPID))) ) {
		sleep, 1
		WinGetText, tempText, A
        WinGet, tempPID, PID, A
	}
}

CloseMouseoverWindow() {
    MouseGetPos,,, vMouseoverWin
    if (!IsDesktop("ahk_id "+vMouseoverWin))
    {
        WinClose, ahk_id %vMouseoverWin%
    }
}

IsWinMinimized(vWin) {
	WinGet MinMaxState, MinMax, %vWin%
    return MinMaxState == -1
}

MinimizeMouseoverWindow() {
    MouseGetPos,,, vMouseoverWin
    if (!IsDesktop("ahk_id "+vMouseoverWin))
    {
        WinMinimize, ahk_id %vMouseoverWin%
    }
}

CloseActiveWindow() {
    WinClose, A
}

SnapAWinToSection(eSection) {
    ; Unsnap
    ;For some reason, if window is snapped to fullscreen, it will not unsnap by WinMove
    WinGetPos, xPos, yPos,,, A
    if ((xPos = -8) and (yPos = -8)) {
        Send #{Down}
    }
    ;Unsnap by WinMove
    WinMove,A,,100,100
    ; Snap AWin to section
    switch eSection {
        case Constants.ScreenSectionEnum.Left:
            Send {LWin Down}
            Send {Left}
            Send {LWin Up}
        case Constants.ScreenSectionEnum.Right:
            Send {LWin Down}
            Send {Right}
            Send {LWin Up}
        case Constants.ScreenSectionEnum.BotLeft:
            Send {LWin Down}
            Send {Left}
            Send {Down}
            Send {LWin Up}
        case Constants.ScreenSectionEnum.BotRight:
            Send {LWin Down}
            Send {Right}
            Send {Down}
            Send {LWin Up}
        case Constants.ScreenSectionEnum.TopLeft:
            Send {LWin Down}
            Send {Left}
            Send {Up}
            Send {LWin Up}
        case Constants.ScreenSectionEnum.TopRight:
            Send {LWin Down}
            Send {Right}
            Send {Up}
            Send {LWin Up}
        case Constants.ScreenSectionEnum.Fullscreen:
            WinMaximize, A
        case Constants.ScreenSectionEnum.BigRight:
            Send {LWin Down}
            Send {Right}
            Send {LWin Up}
            MoveAWinToSection(Constants.ScreenSectionEnum.BigRight)
        case Constants.ScreenSectionEnum.BigRightSecondary:
            MsgBox2("Snapping to Constants.ScreenSectionEnum.BigRightSecondary currently doesn't work")
        case Constants.ScreenSectionEnum.BigRightThree:
            MsgBox2("Snapping to Constants.ScreenSectionEnum.BigRightThree currently doesn't work")
    }
    return
}

Log(s) {
	FileAppend, `n%s%, %A_WorkingDir%\TMLog.txt
    return
}

ScreenType() {
	if (A_screenWidth == 2560)
		return ScreenType.z4k
	else
		return ScreenType.z1080p
}

MoveAWinToSection(eSection) {
	Log("MoveAWinToSection.ScreenType():" + ScreenType())
	; Define positions
	posXLeft := -7
	switch ScreenType() {
		case ScreenType.z4k:
			posXMid := 1287
		default:
			posXMid := 953
	}
	posYTop := 0
	posYTopAlmost := 26
	posYTopAlmost2 := 26 * 2
	posYTopAlmost3 := 26 * 3
	switch ScreenType() {
		case ScreenType.z4k:
			posYMid := 705
		default:
			posYMid := 525
	}
	switch ScreenType() {
		case ScreenType.z4k:
			WidthHalfway := 1294
		default:
			WidthHalfway := 974
	}
	switch ScreenType() {
		case ScreenType.z4k:
			WidthFullway := 2576
		default:
			WidthFullway := 1294
	}
	switch ScreenType() {
		case ScreenType.z4k:
			HeightHalfway := 712
		default:
			HeightHalfway := 532
	}
	switch ScreenType() {
		case ScreenType.z4k:
			HeightFullway := 1417
		default:
			HeightFullway := 1056
	}
	switch ScreenType() {
		case ScreenType.z4k:
			HeightFullwayAlmost := 1392
		default:
			HeightFullwayAlmost := 1031
	}
	switch ScreenType() {
		case ScreenType.z4k:
			HeightFullwayAlmost2 := 1360
		default:
			HeightFullwayAlmost2 := 999
	}
	switch ScreenType() {
		case ScreenType.z4k:
			HeightFullwayAlmost3 := 1328
		default:
			HeightFullwayAlmost3 := 967
	}
	switch ScreenType() {
		case ScreenType.z4k:
			posXBigRight := 629
		default:
			posXBigRight := 466
	}
	switch ScreenType() {
		case ScreenType.z4k:
			posXBigRightSecondary := 598
		default:
			posXBigRightSecondary := 433
	}
	switch ScreenType() {
		case ScreenType.z4k:
			posXBigRightThree := 566
		default:
			posXBigRightThree := 401
	}
	switch ScreenType() {
		case ScreenType.z4k:
			posXBigRightFour := 535
		default:
			posXBigRightFour := 369
	}
	switch ScreenType() {
		case ScreenType.z4k:
			WidthBigRight := 1941
		default:
			WidthBigRight := 1461
	}
	switch ScreenType() {
		case ScreenType.z4k:
			WidthBigRightSecondary := 1973
		default:
			WidthBigRightSecondary := 1493
	}
	switch ScreenType() {
		case ScreenType.z4k:
			WidthBigRightThree := 2005
		default:
			MsgBox2("TODO")
	}
	switch ScreenType() {
		case ScreenType.z4k:
			WidthBigRightFour := 2037
		default:
			WidthBigRightFour := 1557
	}
    ;For some reason, if window is snapped to fullscreen, it will not automatically unsnap
    WinGetPos,posX,posY,,,A
    if ((posX = -8) and (posY = -8)) {
        Send #{Down}
    }
    ; Move AWin to section
	Log("MoveAWinToSection.eSection:" + eSection)
    switch eSection {
        case Constants.ScreenSectionEnum.Left:
            WinMove,A,,posXLeft,posYTop,WidthHalfway,HeightFullway
        case Constants.ScreenSectionEnum.Right:
            WinMove,A,,posXMid,posYTop,WidthHalfway,HeightFullway
        case Constants.ScreenSectionEnum.BotLeft:
            WinMove,A,,posXLeft,posYMid,WidthHalfway,HeightHalfway
        case Constants.ScreenSectionEnum.BotRight:
            WinMove,A,,posXMid,posYMid,WidthHalfway,HeightHalfway
        case Constants.ScreenSectionEnum.TopLeft:
            WinMove,A,,posXLeft,posYTop,WidthHalfway,HeightHalfway
        case Constants.ScreenSectionEnum.TopRight:
            WinMove,A,,posXMid,posYTop,WidthHalfway,HeightHalfway
        case Constants.ScreenSectionEnum.Fullscreen:
            WinMove,A,,posXLeft,posYTop,WidthFullway,HeightFullway
        case Constants.ScreenSectionEnum.BigRight:
            WinMove,A,,posXBigRight,posYTop,WidthBigRight,HeightFullway
        case Constants.ScreenSectionEnum.BigRightSecondary:
            WinMove,A,,posXBigRightSecondary,posYTopAlmost,WidthBigRightSecondary,HeightFullwayAlmost
        case Constants.ScreenSectionEnum.BigRightThree:
            WinMove,A,,posXBigRightThree,posYTopAlmost2,WidthBigRightThree,HeightFullwayAlmost2
        case Constants.ScreenSectionEnum.BigRightFour:
            WinMove,A,,posXBigRightFour,posYTopAlmost3,WidthBigRightFour,HeightFullwayAlmost3
    }
    return
}

ResizeWindowLeft(multiplier) {
    BlockInput MouseMove
    WinGetPos,X,Y,W,H,A
    fXAdjustment := W*multiplier
    WinMove A,,(X-fXAdjustment),Y,(W+fXAdjustment),H
    BlockInput MouseMoveOff
}

ResizeWindowRight(multiplier) {
    BlockInput MouseMove
    WinGetPos,X,Y,W,H,A
    WinMove A,,X,Y,W*multiplier,H
    BlockInput MouseMoveOff
    return
}

WinTab() {
    Send {LWin Down}
    Send {Tab}
    Send {LWin Up}
    return
}

IsDesktop(vWinTitle) {
    WinGet, sProcessName, ProcessName, %vWinTitle%
    StringUpper, sProcessName, sProcessName
    WinGetTitle, sTitle, %vWinTitle%
    return "EXPLORER.EXE" == sProcessName and sTitle == ""
}

;Buggy if using multiple desktops
NarrateActiveWindow() {
    return NarrateWindow("A")
}

;Example: NarrateWindow("ahk_id "+vMouseoverWin)
;Concatenation operator is .
NarrateWindow(vWinTitle) {
    sReturning := ""
    WinGet, sProcessName, ProcessName, %vWinTitle%
    sReturning .= "ProcessName:" sProcessName
    WinGet, vID, ID, %vWinTitle%
    sReturning .= "`nID:" vID
    WinGet, cControlList, ControlList, %vWinTitle%
    sReturning .= "`nControlList:" Narrate(cControlList)
    WinGetTitle, sTitle, %vWinTitle%
    sReturning .= "`nTitle:" Narrate(sTitle)
    return sReturning
}

Narrate(vVar) {
    sReturning := ""
    if IsObject(vVar) {
        sReturning := "Object.."
        for vKey, vValue in vVar {
        sReturning .= "`n  " vKey ":" vValue
    }
    }
    else if (InStr(vVar,"`n")) {
        sReturning := "MultilineString.."
        cCollection := StrSplit(vVar,"`n")
        for vKey, vValue in cCollection {
        sReturning .= "`n  " vValue
    }
    }
    else {
        sReturning := "" . vVar ;Probably unnecessary
    }
    return sReturning
}

BeepIf(bBool) {
    if (bBool)
    {
        SoundPlay, *-1
    }
    return
}

Tooltip2(s,iTimer=2500) {
    Tooltip, %s%
    SetTimer, __WaiterTooltip, %iTimer%
}

;Set [bCopyable] to true if you want to be able to copy from the MsgBox
;Example: MsgBox2(x "," y "," w "," h)
MsgBox2(s,bCopyable:=false) {
    if (!bCopyable)
    {
        MsgBox % s
    }
    else
    {
        Gui, Destroy
        Gui, Add,Edit,ReadOnly,%s%
        Gui, Show
    }
}

GetActiveExplorerWinDir() {
    WinGetText, sText, A
    RegExMatch(sText,"Address: \K\V+",sDir)
    if (!IsDir(sDir))
        sDir = 
    return sDir
}

IsDir(s) {
    return InStr( FileExist(s), "D")
}

OpenCmdAtActiveWindow() {
    address := GetActiveExplorerWinDir()
    
    if (address <> "") 
        Run, cmd.exe, %address%
    else 
        Run, cmd.exe, C:\
}

ControlSend2(vControl:="",vKeys:="",vWinTitle:="",vWinText:="",vExcludeTitle:="",vExcludeText:="") {
    ControlFocus, %vControl%, %vWinTitle%, %vWinText%, %vExcludeTitle%, %vExcludeText%
    ControlSend, %vControl%, %vKeys%, %vWinTitle%, %vWinText%, %vExcludeTitle%, %vExcludeText%
}
