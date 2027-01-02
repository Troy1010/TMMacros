;-------Notes
; When adding an include for a specific window, make sure to also add a check in IsDefaultContext
;
;-------Settings
bDebug := false
Process, Priority, , H
;
init_TM_CommonAHK()
;-------Globals
iXB2Count := 0
bEasyResetMode := false
fScrollFastTimer := 0
iScrollCount := 0
bScrollingFast := false
fTimestamp := 0
timestampSkypeMute = %A_TickCount% ; currently should be in SkypeMute, but idk how to refactor it
bTypingToggle := false
bDRGMicToggle := true
sPlexampPlaylistIDToPlay := ""
iPlexampWaitCount := 0
sFirefoxYouTubeUrlToSend := ""
iFirefoxYouTubeWaitCount := 0
iFirefoxYouTubeLoadWaitCount := 0
iFirefoxYouTubePointerX := 0
iFirefoxYouTubePointerY := 0
sFirefoxOldMouseCoordMode := ""
iTMAppStartupSpinnerFrame := 0
sTMAppStartupSpinnerText := ""
;-------End Init
return
;-------Safety Exit
^Escape::ExitApp
;-------Dependencies
#include <TM_CommonAHK>
#include <TM_Commands>
;-------Helper Functions
RunTMMacroPy(s) {
	oldWorkingDirectory := A_WorkingDir
	SetWorkingDir, C:\TMLocal\Coding\AllLanguages\TMMacros\TMMacrosPy\ApiLink_Windows\
	Run, %s%
	SetWorkingDir, oldWorkingDirectory
}
RunTMMacroJs(s) {
	RunWait, "C:\Users\troys\AppData\Roaming\npm\ts-node" "C:\TMLocal\Coding\AllLanguages\TMMacros\TMMacrosJs\ApiLink\%s%", , Hide
}
CloseChromeWindow() {
	Send {ctrl down}w{ctrl up}
}
EasyResetMode() {
	global bEasyResetMode
	bEasyResetMode := true
}
ResetGlobals() {
	global bEasyResetMode
	global iXB2Count
	global fScrollFastTimer
	global iScrollCount
	global bScrollingFast
	bEasyResetMode := false
	iXB2Count := 0
	fScrollFastTimer := 0
	iScrollCount := 0
	bScrollingFast := false
	SetTimer, WaiterScroll_XB1Context, off
	SetTimer, WaiterXB2, off
}
IsDefaultContext() {
	return !WinActive("Heroes of the Storm") and !WinActive("Warhammer: Vermintide 2") and !WinActive("Path") and !WinActive("Factorio") and !WinActive("Risk") and !WinActive("Monster Hunter Rise") and !WinActive("Dragon Age: Origins") and !WinActive("Dragon Age II") and !WinActive("Oblivion") and !WinActive("Path of Exile") and !WinActive("BOKURA") and !WinActive("They Are Billions") and !WinActive("Check the error message :)") and !WinActive("FTL") and !WinActive("GTFO") and !WinActive("WWZ CLIENT") and !WinActive("League") and !WinActive("Last Epoch") and !WinActive("Path of Exile 2") and !WinActive("PortalWars2") and !WinActive("Age of Mythology: Retold") and !WinActive("Deep Rock Galactic")
}
OpenFolderAndMoveToSection(path, sectionEnumIndex) {
	Run, Explorer %path%
	WinGet, vIgnorablePID, PID, A
	WaitUntilWinTextActive(path, vIgnorablePID)
	MoveAWinToSection(sectionEnumIndex)
}
ShowPlexampPlaylistPicker() {
	Gui, PlexampPlaylistPicker:Destroy
	Gui, PlexampPlaylistPicker:New, +AlwaysOnTop +ToolWindow -MaximizeBox -MinimizeBox, Play a Plexamp playlist
	Gui, PlexampPlaylistPicker:Add, Button, w230 h40 gPlayNormalEnergy, Troy - Normal Energy
	Gui, PlexampPlaylistPicker:Add, Button, w230 h40 gPlayHighEnergy, Troy - High Energy
	Gui, PlexampPlaylistPicker:Show, AutoSize Center
}
ShowEnvironmentVariablePicker() {
	Gui, EnvironmentVariablePicker:Destroy
	Gui, EnvironmentVariablePicker:New, +AlwaysOnTop +ToolWindow -MaximizeBox -MinimizeBox, Environment variable
	Gui, EnvironmentVariablePicker:Add, Button, w230 h40 gPrepareEnvironmentVariableCommand, Set env var
	Gui, EnvironmentVariablePicker:Add, Button, w230 h40 gShowEnvironmentVariables, Show env vars
	Gui, EnvironmentVariablePicker:Show, AutoSize Center
}
ShowTMAppDevEnvPicker() {
	global
	Gui, TMAppDevEnvPicker:Destroy
	FileRead, sTMAppDevEnvList, C:\TMLocal\Coding\AllLanguages\TMApp\DevEnvList.txt
	if (ErrorLevel) {
		MsgBox, 16, TMApp startup mode, Could not read DevEnvList.txt.
		return
	}
	Gui, TMAppDevEnvPicker:New, +AlwaysOnTop +ToolWindow -MaximizeBox -MinimizeBox, TMApp startup mode
	iTMAppDevEnvButtonCount := 0
	Loop, Parse, sTMAppDevEnvList, `n, `r
	{
		sTMAppDevEnvName := Trim(A_LoopField)
		if (sTMAppDevEnvName = "")
			continue
		iTMAppDevEnvButtonCount += 1
		Gui, TMAppDevEnvPicker:Add, Button, w230 h40 gSelectTMAppDevEnv, %sTMAppDevEnvName%
	}
	if (!iTMAppDevEnvButtonCount) {
		Gui, TMAppDevEnvPicker:Destroy
		MsgBox, 16, TMApp startup mode, DevEnvList.txt contains no environment names.
		return
	}
	Gui, TMAppDevEnvPicker:Show, AutoSize Center
}
SetTMAppDevEnvAndLaunch(value) {
	if (WriteDevEnvSetting(value))
		OpenTMApp()
	else
		MsgBox, 16, TMApp startup mode, Could not write settings.devenv.txt.
}
WriteDevEnvSetting(value) {
	oDevEnvSettings := FileOpen("C:\TMLocal\Coding\AllLanguages\TMApp\settings.devenv.txt", "w")
	if (!IsObject(oDevEnvSettings))
		return false
	oDevEnvSettings.Write("# Possible launchMode values are listed in DevEnvList.txt." . Chr(13) . Chr(10))
	oDevEnvSettings.Write("launchMode = " . Chr(34) . value . Chr(34))
	oDevEnvSettings.Close()
	return true
}
ShowDefaultContextKeysetHelp() {
	MsgBox,
	(
F2: Layer 1: Reload Keyset_TM.ahk
A: Layer 1: TMApp Coding Layout
S: Layer 1: Toggle Plexamp play/pause
N:
  Layer 1: Skip to next song
  Layer 2: Go to previous song
D: Layer 1: Choose a Plexamp playlist
C: Layer 1: Open environment-variable command picker
V: Layer 1: Choose TMApp startup mode
F: Layer 1: Send YouTube video to phone (hover video first)
Numpad +/-: Layer 1: Adjust Plexamp volume (5`% per press; stay in layer)
Z: Layer 1: Narrate active window
LButton:
  Layer 1: Open Git client; hold XButton2 for help
  Layer 2: Move window right; hold XButton2 to open Oblivion
  Layer 3: Move window top-left; hold XButton2 to open Mod Organizer
RButton:
  Layer 1: Auto Move; hold XButton2 to open ChatGPT Chrome app
  Layer 2: Move window right; hold XButton2 to close active window
  Layer 3: Maximize window
  Layer 4: Close Chrome window
Wheel:
  Layer 1: Faster scrolling
  Layer 2: Up minimizes; down closes mouseover window
XButton1:
  Layer 1: Open TMApp; hold XButton2 for Obsidian
  Layer 2: Open C:\
  Layer 3: Open terminal
	)
}
StartPlexampPlaylistPlayback(playlistID) {
	global sPlexampPlaylistIDToPlay
	global iPlexampWaitCount
	sPlexampPlaylistIDToPlay := playlistID
	iPlexampWaitCount := 0
	IfWinNotExist, ahk_exe Plexamp.exe
		Run, "C:\Users\troys\AppData\Local\Plexamp\Plexamp.exe"
	SetTimer, WaiterPlexampApi, -250
	return
}
PlexampCreatePlaylistQueue(playlistID) {
	sUrl := "http://127.0.0.1:32500/player/playback/createPlayQueue?playlistID=" . playlistID . "&type=audio&shuffle=1&commandID=" . A_TickCount
	try {
		oRequest := ComObjCreate("WinHttp.WinHttpRequest.5.1")
		oRequest.SetTimeouts(1000, 1000, 1500, 2000)
		oRequest.Open("GET", sUrl, false)
		oRequest.Send()
		return oRequest.Status == 200
	} catch e {
		return false
	}
}
PlexampChangeVolume(iChange) {
	try {
		oTimelineRequest := ComObjCreate("WinHttp.WinHttpRequest.5.1")
		oTimelineRequest.SetTimeouts(1000, 1000, 1500, 2000)
		oTimelineRequest.Open("GET", "http://127.0.0.1:32500/player/timeline/poll?commandID=" . A_TickCount, false)
		oTimelineRequest.Send()
		if (oTimelineRequest.Status != 200)
			return false
		oTimelineXml := ComObjCreate("MSXML2.DOMDocument.6.0")
		oTimelineXml.async := false
		if (!oTimelineXml.loadXML(oTimelineRequest.ResponseText))
			return false
		oMusicTimeline := oTimelineXml.selectSingleNode("/MediaContainer/Timeline[@type='music']")
		if (!IsObject(oMusicTimeline))
			return false
		iVolume := oMusicTimeline.getAttribute("volume")
		if (iVolume = "")
			return false
		iVolume := Min(100, Max(0, iVolume + iChange))
		oVolumeRequest := ComObjCreate("WinHttp.WinHttpRequest.5.1")
		oVolumeRequest.SetTimeouts(1000, 1000, 1500, 2000)
		oVolumeRequest.Open("GET", "http://127.0.0.1:32500/player/playback/setParameters?volume=" . iVolume . "&commandID=" . A_TickCount . "&type=music", false)
		oVolumeRequest.Send()
		return oVolumeRequest.Status == 200
	} catch e {
		return false
	}
}
ShowFirefoxYouTubeFailure(sMessage) {
	MsgBox, 48, YouTube to phone stopped, %sMessage%
}
ShowTMAppStartupSpinner() {
	global iTMAppStartupSpinnerFrame
	global sTMAppStartupSpinnerText
	global TMAppLoadingText
	iTMAppStartupSpinnerFrame := 0
	sTMAppStartupSpinnerText := "|   TMApp is starting..."
	Gui, TMAppLoading:Destroy
	Gui, TMAppLoading:New, +AlwaysOnTop -Caption +Border +ToolWindow
	Gui, TMAppLoading:Margin, 18, 14
	Gui, TMAppLoading:Font, s11, Segoe UI
	Gui, TMAppLoading:Add, Text, vTMAppLoadingText w230 h30 Center, %sTMAppStartupSpinnerText%
	Gui, TMAppLoading:Show, AutoSize Center
	SetTimer, WaiterTMAppStartupSpinner, 120
}
CloseTMAppStartupSpinner() {
	SetTimer, WaiterTMAppStartupSpinner, Off
	Gui, TMAppLoading:Destroy
}
;-------Labels
WaiterScroll_XB1Context:
	fScrollFastTimer := 0
	bScrollingFast := false
	SetTimer, WaiterScroll_XB1Context, off
	return
WaiterXB2:
	ResetGlobals()
	SoundPlay, res\26777__junggle__btn402_edited_quiet.wav
	SetTimer, WaiterXB2, off
	return
WaiterDRGMouseZOff:
	SoundBeep, 400, 150
	SetTimer, WaiterDRGMouseZOff, off
	return
WaiterTMAppStartupSpinner:
	iTMAppStartupSpinnerFrame := Mod(iTMAppStartupSpinnerFrame, 4) + 1
	if (iTMAppStartupSpinnerFrame = 1)
		sTMAppStartupSpinnerText := "|   TMApp is starting..."
	else if (iTMAppStartupSpinnerFrame = 2)
		sTMAppStartupSpinnerText := "/   TMApp is starting..."
	else if (iTMAppStartupSpinnerFrame = 3)
		sTMAppStartupSpinnerText := "-   TMApp is starting..."
	else
		sTMAppStartupSpinnerText := "\   TMApp is starting..."
	GuiControl, TMAppLoading:, TMAppLoadingText, %sTMAppStartupSpinnerText%
	return
WaiterSelectEnvironmentVariableValue:
	SendInput, {Left 10}+{Left 5}
	SetTimer, WaiterSelectEnvironmentVariableValue, Off
	return
WaiterFirefoxCopyYouTubeTime:
	; Click the fourth YouTube player-menu row: Copy video URL at current time.
	iFirefoxYouTubeMenuClickX := iFirefoxYouTubePointerX + 100
	if (iFirefoxYouTubeMenuClickX > A_ScreenWidth - 25)
		iFirefoxYouTubeMenuClickX := iFirefoxYouTubePointerX - 100
	if (iFirefoxYouTubePointerY > A_ScreenHeight - 320)
		iFirefoxYouTubeMenuClickY := iFirefoxYouTubePointerY - 138
	else
		iFirefoxYouTubeMenuClickY := iFirefoxYouTubePointerY + 160
	CoordMode, Mouse, Screen
	MouseMove, %iFirefoxYouTubeMenuClickX%, %iFirefoxYouTubeMenuClickY%, 0
	Click
	CoordMode, Mouse, %sFirefoxOldMouseCoordMode%
	SetTimer, WaiterFirefoxCheckYouTubeClipboard, -200
	return
WaiterFirefoxCheckYouTubeClipboard:
	if ((InStr(Clipboard, "youtube.com") or InStr(Clipboard, "youtu.be")) and RegExMatch(Clipboard, "[?&]t=")) {
		sFirefoxYouTubeUrlToSend := Clipboard
		Clipboard := sFirefoxYouTubeUrlToSend
		SendInput, ^l
		Sleep, 100
		SendInput, ^a
		SendInput, ^v
		Sleep, 400
		Clipboard := ""
		SendInput, ^a
		SendInput, ^c
		Sleep, 200
		if (!((InStr(Clipboard, "youtube.com") or InStr(Clipboard, "youtu.be")) and RegExMatch(Clipboard, "[?&]t="))) {
			ShowFirefoxYouTubeFailure("Paste verification failed. The address bar did not contain a timestamped YouTube URL, so no new tab was opened.")
			return
		}
		SendInput, !{Enter}
		iFirefoxYouTubeLoadWaitCount := 0
		SetTimer, WaiterFirefoxOpenSendToMobileMenu, -250
		return
	}
	iFirefoxYouTubeWaitCount += 1
	if (iFirefoxYouTubeWaitCount >= 10) {
		iFirefoxYouTubeWaitCount := 0
		ShowFirefoxYouTubeFailure("Copy step failed. The clipboard did not contain a YouTube URL with a time marker after clicking the player menu.")
		return
	}
	SetTimer, WaiterFirefoxCheckYouTubeClipboard, -200
	return
WaiterFirefoxOpenSendToMobileMenu:
	WinGetTitle, sFirefoxActiveTitle, A
	if (!InStr(sFirefoxActiveTitle, "YouTube")) {
		iFirefoxYouTubeLoadWaitCount += 1
		if (iFirefoxYouTubeLoadWaitCount >= 40) {
			ShowFirefoxYouTubeFailure("New-tab load check failed. The active Firefox tab title did not show YouTube within 10 seconds, so the script stopped before opening the Send to Mobile menu.")
			return
		}
		SetTimer, WaiterFirefoxOpenSendToMobileMenu, -250
		return
	}
	SendInput, ^m
	; Focus the address bar, then tab backward to Firefox's active tab.
	SendInput, ^l
	Sleep, 250
	SendInput, +{Tab}
	Sleep, 100
	SendInput, +{Tab}
	Sleep, 100
	SendInput, +{Tab}
	Sleep, 100
	SendInput, +{Tab}
	Sleep, 150
	SendInput, +{F10}
	SetTimer, WaiterFirefoxChooseMobile, -200
	return
WaiterFirefoxChooseMobile:
	; The tab menu's access key opens Send to Mobile; the submenu has the phone shown by Firefox.
	SendInput, n
	SetTimer, WaiterFirefoxChoosePhone, -150
	return
WaiterFirefoxChoosePhone:
	SendInput, f{Enter}
	SetTimer, WaiterFirefoxCloseSentTab, -750
	return
WaiterFirefoxCloseSentTab:
	if (!WinActive("ahk_exe firefox.exe")) {
		ShowFirefoxYouTubeFailure("Send/close step failed. Firefox was no longer active, so the temporary tab was left open.")
		return
	}
	WinGetTitle, sFirefoxActiveTitle, A
	if (InStr(sFirefoxActiveTitle, "YouTube"))
		SendInput, ^w
	else
		ShowFirefoxYouTubeFailure("Send/close step failed. The active tab was no longer YouTube, so the script left it open. The Send to Mobile menu may not have received focus.")
	return
PlayNormalEnergy:
	Gui, PlexampPlaylistPicker:Destroy
	StartPlexampPlaylistPlayback("332666")
	return
PlayHighEnergy:
	Gui, PlexampPlaylistPicker:Destroy
	StartPlexampPlaylistPlayback("242137")
	return
PrepareEnvironmentVariableCommand:
	sEnvVarCommand := "[Environment]::SetEnvironmentVariable('NAME', 'VALUE', 'User')"
	Gui, EnvironmentVariablePicker:Destroy
	Run, powershell.exe -NoExit -Command "$Host.UI.RawUI.WindowTitle = 'Set env var'"
	WinWaitActive, Set env var,, 10
	if (!ErrorLevel) {
		SendRaw, %sEnvVarCommand%
	}
	return
ShowEnvironmentVariables:
	Gui, EnvironmentVariablePicker:Destroy
	Run, powershell.exe -NoExit -Command "$Host.UI.RawUI.WindowTitle = 'Environment variables'; 'User scope'; [Environment]::GetEnvironmentVariables('User').GetEnumerator() | Sort-Object Key | Format-List; 'Machine scope'; [Environment]::GetEnvironmentVariables('Machine').GetEnumerator() | Sort-Object Key | Format-List; 'Current process scope'; Get-ChildItem Env: | Sort-Object Name | Format-List"
	return
WaiterPlexampApi:
	if (PlexampCreatePlaylistQueue(sPlexampPlaylistIDToPlay)) {
		sPlexampPlaylistIDToPlay := ""
		SetTimer, WaiterPlexampApi, off
		WinMinimize, ahk_exe Plexamp.exe
		return
	}
	iPlexampWaitCount += 1
	if (iPlexampWaitCount > 40) {
		sPlexampPlaylistIDToPlay := ""
		SetTimer, WaiterPlexampApi, off
		SoundBeep, 400, 150
		return
	}
	SetTimer, WaiterPlexampApi, -250
	return
;-------Labels
SelectTMAppDevEnv:
	sSelectedTMAppDevEnv := A_GuiControl
	Gui, TMAppDevEnvPicker:Destroy
	FileRead, sTMAppDevEnvList, C:\TMLocal\Coding\AllLanguages\TMApp\DevEnvList.txt
	if (ErrorLevel) {
		MsgBox, 16, TMApp startup mode, Could not read DevEnvList.txt.
		return
	}
	iTMAppDevEnvIndex := 0
	Loop, Parse, sTMAppDevEnvList, `n, `r
	{
		sTMAppDevEnvName := Trim(A_LoopField)
		if (sTMAppDevEnvName = "")
			continue
		iTMAppDevEnvIndex += 1
		if (sTMAppDevEnvName = sSelectedTMAppDevEnv)
			break
	}
	if (iTMAppDevEnvIndex = 0 || sTMAppDevEnvName != sSelectedTMAppDevEnv) {
		MsgBox, 16, TMApp startup mode, The selected environment was not found in DevEnvList.txt.
		return
	}
	SetTMAppDevEnvAndLaunch(sSelectedTMAppDevEnv)
	return
;-------Keyset
#if IsDefaultContext()
MButton::WinTab()
XButton1::F18
	return
XButton2::
	timestampSkypeMute = %A_TickCount% ;Should be refactored out to SkypeMute
	if (bEasyResetMode)
	{
		ResetGlobals()
	}
	else
	{
		iXB2Count += 1
	}
	SetTimer, WaiterXB2, 500
	return
XButton2 Up::
	SetTimer, WaiterXB2, off
	return
#if IsDefaultContext() and (iXB2Count == 1)
c::
	ResetGlobals()
	ShowEnvironmentVariablePicker()
	return
d::
	ResetGlobals()
	ShowPlexampPlaylistPicker()
	return
v::
	ResetGlobals()
	ShowTMAppDevEnvPicker()
	return
n::
	ResetGlobals()
	SendInput, {Media_Next}
	return
z::
	ResetGlobals()
	MsgBox2(NarrateActiveWindow(), true)
	return
f::
	ResetGlobals()
	if (!WinActive("ahk_exe firefox.exe")) {
		ShowFirefoxYouTubeFailure("Start check failed. Firefox was not the active window.")
		return
	}
	WinGetTitle, sFirefoxActiveTitle, A
	if (!InStr(sFirefoxActiveTitle, "YouTube")) {
		ShowFirefoxYouTubeFailure("Start check failed. The active Firefox tab title did not contain YouTube.")
		return
	}
	Clipboard := ""
	iFirefoxYouTubeWaitCount := 0
	sFirefoxOldMouseCoordMode := A_CoordModeMouse
	CoordMode, Mouse, Screen
	MouseGetPos, iFirefoxYouTubePointerX, iFirefoxYouTubePointerY
	Click, Right
	CoordMode, Mouse, %sFirefoxOldMouseCoordMode%
	SetTimer, WaiterFirefoxCopyYouTubeTime, -150
	return
NumpadAdd::
	EasyResetMode()
	if (!PlexampChangeVolume(5))
		SoundBeep, 400, 150
	return
NumpadSub::
	EasyResetMode()
	if (!PlexampChangeVolume(-5))
		SoundBeep, 400, 150
	return
LButton::
	if (GetKeyState("XButton2", "P")) {
		ResetGlobals()
		ShowDefaultContextKeysetHelp()
	} else {
		ResetGlobals()
		RunTMMacroJs("openGitClient.js")
	}
	return
F2::
	ResetGlobals()
	Reload
	return
a::
	ResetGlobals()
	Run, explorer.exe shell:AppsFolder\OpenAI.Codex_2p2nqsd0c76g0!App
	WinWait, ahk_exe ChatGPT.exe,, 10
	if (!ErrorLevel) {
		WinActivate, ahk_exe ChatGPT.exe
		WinWaitActive, ahk_exe ChatGPT.exe,, 10
		if (!ErrorLevel) {
			MoveAWinToSection(Constants.ScreenSectionEnum.BotLeft)
		}
	}
	OpenFolderAndMoveToSection("C:\Users\troys\.tmapp", Constants.ScreenSectionEnum.TopLeft)
	RunTMMacroJs("openTMAppInIntelliJ.js")
	RunTMMacroJs("openGitClient.js")
	return
s::
	ResetGlobals()
	SendInput, {Media_Play_Pause}
	return
RButton::
	ResetGlobals()
	if (GetKeyState("XButton2","P")) {
		Run, %A_AppData%\Microsoft\Windows\Start Menu\Programs\Chrome Apps\ChatGPT.lnk
		WinWait, ChatGPT ahk_exe chrome.exe,, 10
		if (!ErrorLevel) {
			WinActivate, ChatGPT ahk_exe chrome.exe
			WinWaitActive, ChatGPT ahk_exe chrome.exe,, 10
			if (!ErrorLevel)
				MoveAWinToSection(Constants.ScreenSectionEnum.Left)
		}
	} else {
		RunTMMacroJs("autoMove.js")
	}
	return
XButton1 Up::
	ResetGlobals()
	if (GetKeyState("XButton2","P")) {
		RunTMMacroJs("launchObsidian.js")
	} else {
		OpenTMApp()
	}
	return
WheelUp::
	EasyResetMode()
	if (!bScrollingFast) {				
		if (fScrollFastTimer < 525) {	;x = z/r
			fScrollFastTimer += 477		;y = z/((z-1)*r)
		}								;z:scrolls required		2.1scrolls required
		else {							;r:scrolls/sec			4scrolls/s
			iScrollCount += 26
			bScrollingFast := true
		}
	}
	if (bScrollingFast) {
		iScrollCount += 15
	}
	else {
		iScrollCount += 2
	}
	SetTimer, WaiterScroll_XB1Context, 500
	return
WheelDown::
	EasyResetMode()
	if (!bScrollingFast) {
		if (fScrollFastTimer < 525) {
			fScrollFastTimer += 477
		}
		else {
			iScrollCount -= 26
			bScrollingFast := true
		}
	}
	if (bScrollingFast) {
		iScrollCount -= 15
	}
	else {
		iScrollCount -= 2
	}
	SetTimer, WaiterScroll_XB1Context, 500
	return
#if IsDefaultContext() and (iXB2Count == 2)
LButton::
	ResetGlobals()
	if (GetKeyState("XButton2","P")) {
		RunWait C:\TMLocal\Coding\AllLanguages\TMMacros\Local1\Links\Oblivion
	} else {
		MoveAWinToSection(Constants.ScreenSectionEnum.Right)
	}
	return
RButton::
	ResetGlobals()
	if (GetKeyState("XButton2","P")) {
		CloseActiveWindow()
	} else {
		MoveAWinToSection(Constants.ScreenSectionEnum.Right)
	}
	return
n::
	ResetGlobals()
	SendInput, {Media_Prev}
	return
XButton1 Up::
	ResetGlobals()
	OpenFolderAndMoveToSection("C:\", Constants.ScreenSectionEnum.BotLeft)
	return
WheelUp::EasyResetMode(),MinimizeMouseoverWindow()
WheelDown::EasyResetMode(),CloseMouseoverWindow()
#if IsDefaultContext() and (iXB2Count == 3)
LButton::
	ResetGlobals()
	if (GetKeyState("XButton2","P")) {
		RunWait C:\TMLocal\Coding\AllLanguages\TMMacros\Local1\Links\ModOrganizer
	} else {
		MoveAWinToSection(Constants.ScreenSectionEnum.TopLeft)
	}
	return
RButton::ResetGlobals(),SnapAWinToSection(Constants.ScreenSectionEnum.Fullscreen)
XButton1 Up::
	ResetGlobals()
	RunTMMacroPy("open_terminal.pyw")
	return
#if IsDefaultContext() and (iXB2Count == 4)
RButton::EasyResetMode(),CloseChromeWindow()
#if WinActive("Last Epoch")
XButton2::l
#if WinActive("BOKURA")
v::Enter
#if WinActive("Dungeon of the Endless")
#Include DungeonOfTheEndless.ahk
#if WinActive("Heroes of the Storm")
#Include HotS.ahk
#if WinActive("Warhammer: Vermintide 2")
#Include Vermintide.ahk
#if WinActive("Path of Exile")
#Include PoE2.ahk
#if WinActive("They Are Billions")
#Include TheyAreBillions.ahk
#if WinActive("Oblivion")
#Include Oblivion.ahk
#if WinActive("Dragon Age: Origins")
#Include DragonAgeOrigins.ahk
#if WinActive("Dragon Age II")
#Include DragonAge2.ahk
#if WinActive("Factorio")
#Include Factorio.ahk
#if WinActive("Risk")
#Include RiskOfRain2.ahk
#if WinActive("Monster Hunter Rise")
#Include MonsterHunterRise.ahk
#if WinActive("WWZ CLIENT")
#Include WWZ.ahk
#if WinActive("FTL") or WinActive("Check the error message :)")
c::p
v::Send { Enter }
b::j
#if WinActive("PortalWars2")
F1::MsgBox2(NarrateWindow("ahk_id "+vMouseoverWin), true)
#if WinActive("Age of Mythology: Retold")
XButton2::Space
#if WinActive("Deep Rock Galactic")
^+m::
	bDRGMicToggle := !bDRGMicToggle
	if (bDRGMicToggle) {
		SetTimer, WaiterDRGMouseZOff, off
		SoundBeep, 1000, 150
	} else {
		SoundBeep, 400, 150
		SetTimer, WaiterDRGMouseZOff, -50
	}
	return
#if WinActive("Deep Rock Galactic") and bDRGMicToggle
XButton1::z
#if WinActive("Warhammer 40,000k: Darktide")
F1::MsgBox2(NarrateWindow("ahk_id "+vMouseoverWin), true)
XButton1::t
#if WinActive("PlateUp")
v::p
b::o
space::p
shift::o
;^space::
;	bTypingToggle := true
;	return
;!space::
;	bTypingToggle := false
;	return
;space::
;	if (bTypingToggle)
;		Send { space }
;	else
;		Send { p }
;	return
;shift::
;	if (bTypingToggle)
;		Send { shift down }
;	else
;		Send { o }
;	return
;shift Up::
;	if (bTypingToggle)
;		Send { shift up }
;	else
;		Send { o }
;	return
#if (bDebug = true)
F1::
    MouseGetPos,,, vMouseoverWin
	MsgBox2(NarrateWindow("ahk_id "+vMouseoverWin), true)
	return
F2::
	WinGetText, sText, A
	MsgBox2("sText:" . sText)
	Log("sText:" . sText)
	return
F3::
	SnapAWinToSection(Constants.ScreenSectionEnum.Fullscreen)
	return
F4::
	WinGetPos, X, Y, W, H, A
	MsgBox2("X:" . X . " Y:" . Y . " W:" . W . " H:" . H, true)
	return
F5::
    MouseGetPos,x ,y , vMouseoverWin
	MsgBox2("x:" + x)
	MsgBox2("y:" + y)
	return
F6::
	vWinTitle:="ahk_exe Skype.exe"
    ControlFocus,, %vWinTitle%
    ControlSend,, ^m, %vWinTitle%
	return
F7::
	ControlSend2(,"b","ahk_exe Discord.exe")
	return
F8::
	MsgBox2(NarrateActiveWindow(),true)
	return
	
