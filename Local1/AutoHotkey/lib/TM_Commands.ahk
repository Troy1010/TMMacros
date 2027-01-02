;-------Dependencies
#include <TM_CommonAHK>
;
OpenObsidian() {
	Run, cmd.exe /c "start obsidian://open/?vault=Troy1010"
	WinWaitActivate("Obsidian", 2)
	MoveAWinToSection(Constants.ScreenSectionEnum.BigRightThree)
}