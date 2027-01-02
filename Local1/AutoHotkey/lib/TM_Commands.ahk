;-------Dependencies
#include <TM_CommonAHK>
;
OpenObsidian() {
	Run, cmd.exe /c "start obsidian://open/?vault=Troy1010"
	WinWaitActivate("Obsidian", 2)
	MoveAWinToSection(Constants.ScreenSectionEnum.BigRightThree)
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
	Run, wscript.exe "C:\TMLocal\Coding\AllLanguages\TMApp\Start TMApp - Possible DevEnv.vbs"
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
