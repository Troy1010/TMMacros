;-------Dependencies
#include <TM_CommonAHK>
;
OpenObsidian() {
	Run, cmd.exe /c "start obsidian://open/?vault=Troy1010"
	WinWaitActivate("Obsidian", 2)
	MoveAWinToSection(Constants.ScreenSectionEnum.BigRightThree)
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
OpenTMApp() {
	WinGet, hTMAppToClose, ID, TMApp ahk_exe javaw.exe
	if (hTMAppToClose) {
		WinClose, ahk_id %hTMAppToClose%
		WinWaitClose, ahk_id %hTMAppToClose%,, 10
		if (ErrorLevel) {
			MsgBox, The original TMApp window is still open, so TMApp was not reopened.
			return false
		}
	}
	ShowTMAppStartupSpinner()
	Run, wscript.exe "C:\TMLocal\Coding\AllLanguages\TMApp\Launch TMApp - Development.vbs"
	WinWait, TMApp ahk_exe javaw.exe,, 90
	if (!ErrorLevel) {
		WinActivate, TMApp ahk_exe javaw.exe
		WinWaitActive, TMApp ahk_exe javaw.exe,, 10
		if (!ErrorLevel)
			MoveAWinToSection(Constants.ScreenSectionEnum.BigRightFour)
	}
	CloseTMAppStartupSpinner()
	return !ErrorLevel
}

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
