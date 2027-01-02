;-------Notes
;This is meant to help Codex gain the ability to trigger AHK actions.
;(Perhaps I should just make it have .ahk files to launch?)
;
;-------Settings
#SingleInstance Force
;
;-------Globals
sReloadSignalPath := A_ScriptDir . "\KeysetTMReloadSignal.txt"
;-------Init
FileRead, sLastReloadSignal, %sReloadSignalPath%
sRelaunchTMAppSignalPath := A_ScriptDir . "\KeysetTMRelaunchTMAppSignal.txt"
FileRead, sLastRelaunchTMAppSignal, %sRelaunchTMAppSignalPath%
SetTimer, CheckReloadSignal, 250
Loop
{
	Sleep 10
}
return
;-------Dependencies
#include <TM_Commands>
;-------Labels
CheckReloadSignal:
	FileRead, sCurrentReloadSignal, %sReloadSignalPath%
	if (ErrorLevel) {
		return
	}
	if (sCurrentReloadSignal != sLastReloadSignal) {
		sLastReloadSignal := sCurrentReloadSignal
		Run, "C:\Program Files\AutoHotkey\AutoHotkey.exe" /restart "C:\TMLocal\Coding\AllLanguages\TMMacros\Local1\AutoHotkey\Keyset_TM.ahk"
		return
	}
	FileRead, sCurrentRelaunchTMAppSignal, %sRelaunchTMAppSignalPath%
	if (!ErrorLevel && sCurrentRelaunchTMAppSignal != sLastRelaunchTMAppSignal) {
		sLastRelaunchTMAppSignal := sCurrentRelaunchTMAppSignal
		OpenTMApp()
	}
	return