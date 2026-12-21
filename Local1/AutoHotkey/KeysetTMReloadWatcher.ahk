;This is meant to help ChatGPT Desktop gain the ability to reload Keyset_TM.ahk.
#SingleInstance Force

sReloadSignalPath := A_ScriptDir . "\KeysetTMReloadSignal.txt"
FileRead, sLastReloadSignal, %sReloadSignalPath%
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
	}
	return
