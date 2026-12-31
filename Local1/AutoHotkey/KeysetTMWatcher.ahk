;This is meant to help ChatGPT Desktop gain the ability to reload Keyset_TM.ahk.
#SingleInstance Force

sReloadSignalPath := A_ScriptDir . "\KeysetTMReloadSignal.txt"
FileRead, sLastReloadSignal, %sReloadSignalPath%
sRelaunchTMAppSignalPath := A_ScriptDir . "\KeysetTMRelaunchTMAppSignal.txt"
FileRead, sLastRelaunchTMAppSignal, %sRelaunchTMAppSignalPath%
SetTimer, CheckReloadSignal, 250

Loop
{
	Sleep 10
}
return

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
		SendLevel, 1
		SendInput, {XButton2 down}
		Sleep, 100
		SendInput, {XButton2 up}
		Sleep, 50
		SendInput, {XButton1 down}{XButton1 up}
	}
	return
