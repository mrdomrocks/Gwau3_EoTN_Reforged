; Eye of the North normal-mode story completer.
; Place this folder in GwAu3\Scripts so the includes resolve to the API beside it.
; Do not use #RequireAdmin. Wine never shows a window after that relaunch.

Opt("GUIOnEventMode", True)
Opt("GUICloseOnESC", False)
Opt("TrayAutoPause", 0)
Opt("TrayMenuMode", 1)

Story_EnsureAdmin()

#include "../../API/_GwAu3.au3"
#include "Story/Story_Const.au3"
#include "Story/Story_Core.au3"
#include "Story/Story_Recipes.au3"
#include "Zaishen_Load.au3"
#include "Story/Story_State.au3"
#include "Story/Story_Run.au3"

$DLL_PATH = @ScriptDir & "\..\..\API\Plugins\Pathfinder\GWPathfinder.dll"

Global Const $GC_S_BOT_TITLE = "Eye of the North Story Completer"
Global $g_i_ProcessID = 0
Global $g_b_BotCoreInitialized = False

#Region GUI
$g_h_MainGui = GUICreate($GC_S_BOT_TITLE, 680, 520, -1, -1, -1, BitOR($WS_EX_TOPMOST, $WS_EX_WINDOWEDGE))
GUISetBkColor(0xEAEAEA, $g_h_MainGui)
GUICtrlCreateGroup("Normal mode story", 8, 8, 664, 504)

Global $g_h_NameCombo = GUICtrlCreateCombo("", 24, 32, 200, 25, BitOR($CBS_DROPDOWN, $CBS_AUTOHSCROLL))
Story_FillNameCombo()

Global $g_h_OnTopCheckbox = GUICtrlCreateCheckbox("On Top", 240, 31, 70, 24)
GUICtrlSetState($g_h_OnTopCheckbox, $GUI_CHECKED)
GUICtrlSetOnEvent($g_h_OnTopCheckbox, "GuiButtonHandler")

Global $g_h_StartButton = GUICtrlCreateButton("Start", 24, 72, 80, 25)
GUICtrlSetOnEvent($g_h_StartButton, "GuiButtonHandler")

Global $g_h_PauseButton = GUICtrlCreateButton("Pause", 112, 72, 80, 25)
GUICtrlSetOnEvent($g_h_PauseButton, "GuiButtonHandler")
GUICtrlSetState($g_h_PauseButton, $GUI_DISABLE)

Global $g_h_RefreshButton = GUICtrlCreateButton("Refresh", 200, 72, 80, 25)
GUICtrlSetOnEvent($g_h_RefreshButton, "GuiButtonHandler")

Global $g_h_DummyDefault = GUICtrlCreateButton("", -200, -200, 1, 1)
GUICtrlSetState($g_h_DummyDefault, BitOR($GUI_HIDE, $GUI_DEFBUTTON))

GUICtrlCreateLabel("Progress:", 300, 76, 80, 20)
Global $g_h_StepList = GUICtrlCreateListView("Step", 384, 32, 270, 460, BitOR($LVS_REPORT, $LVS_SINGLESEL, $LVS_SHOWSELALWAYS, $LVS_NOCOLUMNHEADER, $LVS_NOSORTHEADER), $WS_EX_CLIENTEDGE)
_GUICtrlListView_SetExtendedListViewStyle($g_h_StepList, $LVS_EX_FULLROWSELECT)
_GUICtrlListView_SetColumnWidth($g_h_StepList, 0, 246)
Local $i
For $i = 0 To $STORY_STEP_COUNT - 1
	GUICtrlCreateListViewItem($g_as_StepNames[$i], $g_h_StepList)
	$g_ab_StepDone[$i] = False
Next
GUICtrlSetOnEvent($g_h_StepList, "GuiButtonHandler")

$g_h_LogEdit = GUICtrlCreateEdit("", 16, 112, 356, 380, BitOR($ES_READONLY, $ES_AUTOVSCROLL, $ES_MULTILINE, $WS_VSCROLL))
$g_s_Log_Callback = "Story_LogCallback"

GUICtrlCreateGroup("", -99, -99, 1, 1)
GUISetOnEvent($GUI_EVENT_CLOSE, "_Exit")
GUISetState(@SW_SHOW)
#EndRegion GUI

If Story_IsWine() Then
	Out("Wine detected. Run this in the same prefix as Guild Wars.")
ElseIf Not IsAdmin() Then
	Out("Not running as administrator. If the client cannot be read, start AutoIt as administrator.")
EndIf
Out("Normal mode only. The run follows the Eye of the North primary story through A Time for Heroes.")
Out("Copy this folder into GwAu3\\Scripts before starting.")

Log_SetDebugMode(False)

While 1
	Sleep(80)
	If $g_i_PendingStepPick >= 0 Then Story_ApplyStepPick()
	If $g_b_BotCoreInitialized And $g_b_StoryRunning And Not $g_b_StoryPaused Then
		Story_SkipCinematic()
		If $g_b_NeedResume Then
			$g_b_NeedResume = False
			Story_InferStep()
			Story_RefreshList()
		ElseIf $g_i_Step >= $STORY_STEP_DONE And Story_AnyStoryQuestInLog() Then
			Out("[Step] A story quest is still in the log. Going back to it.")
			$g_b_NeedResume = True
		ElseIf $g_i_Step >= $STORY_STEP_DONE Then
			$g_ab_StepDone[$STORY_STEP_DONE] = True
			Story_SaveProgress()
			Story_RefreshList()
			Out("Eye of the North normal mode story is complete.")
			$g_b_StoryRunning = False
			GUICtrlSetData($g_h_StartButton, "Start")
			GUICtrlSetState($g_h_StartButton, $GUI_ENABLE)
			GUICtrlSetState($g_h_PauseButton, $GUI_DISABLE)
		Else
			While $g_i_Step < $STORY_STEP_DONE And $g_ab_StepDone[$g_i_Step]
				$g_i_Step += 1
			WEnd
			Story_SkipOpenOutposts()
			Story_RefreshList()
			If $g_i_Step < $STORY_STEP_DONE And Not $g_ab_StepDone[$g_i_Step] And Not Story_ExecuteStep($g_i_Step) Then Sleep(800)
			Story_RefreshList()
		EndIf
	EndIf
WEnd

Func Story_FillNameCombo()
	Local $l_s_Names = Scanner_GetLoggedCharNames()
	GUICtrlSetData($g_h_NameCombo, "")
	If $l_s_Names = "" Then Return ""
	Local $l_s_Default = $l_s_Names
	Local $l_i_Bar = StringInStr($l_s_Names, "|")
	If $l_i_Bar > 1 Then $l_s_Default = StringLeft($l_s_Names, $l_i_Bar - 1)
	GUICtrlSetData($g_h_NameCombo, $l_s_Names, $l_s_Default)
	Return Story_NormName(GUICtrlRead($g_h_NameCombo))
EndFunc

Func Story_FindGwPid($a_s_Wanted)
	$a_s_Wanted = Story_NormName($a_s_Wanted)
	Local $l_as_Procs = ProcessList("gw.exe")
	Local $l_i_Count = 0
	If IsArray($l_as_Procs) Then $l_i_Count = $l_as_Procs[0][0]
	Local $l_i_Only = 0
	Local $l_i_Named = 0
	Local $l_i_NamedPid = 0
	Local $i
	For $i = 1 To $l_i_Count
		Local $l_i_Pid = Number($l_as_Procs[$i][1])
		Memory_Open($l_i_Pid)
		Local $l_s_Name = ""
		If $g_h_GWProcess <> 0 And Scanner_InitializeSections() Then
			Scanner_ScanForCharname()
			$l_s_Name = Story_NormName(Player_GetCharName())
		EndIf
		Memory_Close()
		If $l_i_Only = 0 Then
			$l_i_Only = $l_i_Pid
		Else
			$l_i_Only = -1
		EndIf
		If $l_s_Name <> "" Then
			$l_i_Named += 1
			$l_i_NamedPid = $l_i_Pid
		EndIf
		If $a_s_Wanted <> "" And StringCompare($l_s_Name, $a_s_Wanted, 1) = 0 Then Return $l_i_Pid
	Next
	If $l_i_Named = 1 Then Return $l_i_NamedPid
	If $l_i_Only > 0 Then Return $l_i_Only
	Return 0
EndFunc

Func StartBot()
	Local $l_s_Name = Story_NormName(GUICtrlRead($g_h_NameCombo))
	Local $l_i_Pid = Story_FindGwPid($l_s_Name)
	If $l_i_Pid = 0 Then
		Out("Guild Wars is not running, or the named character is not logged in.")
		MsgBox(16, "Error", "Could not find a Guild Wars client for '" & $l_s_Name & "'.")
		Return
	EndIf
	$g_p_BasePointer = 0
	$g_h_GWWindow = 0
	Core_Initialize($l_i_Pid, True)
	If $g_h_GWProcess = 0 Or $g_p_BasePointer = 0 Then
		Out("Could not read Guild Wars. Run AutoIt as administrator.")
		MsgBox(16, "Error", "Pattern scan failed. Guild Wars may have updated, or AutoIt needs administrator rights.")
		Return
	EndIf
	$g_s_CharName = Story_NormName(Player_GetCharName())
	$g_s_MainCharName = $g_s_CharName
	If $g_h_GWWindow <> 0 And $g_s_CharName <> "" Then WinSetTitle($g_h_GWWindow, "", "Guild Wars - " & $g_s_CharName)
	If Not Story_IsWine() And $g_h_GWWindow <> 0 Then WinActivate($g_h_GWWindow)

	GUICtrlSetState($g_h_NameCombo, $GUI_DISABLE)
	GUICtrlSetState($g_h_RefreshButton, $GUI_DISABLE)
	GUICtrlSetState($g_h_PauseButton, $GUI_ENABLE)
	GUICtrlSetData($g_h_StartButton, "Running")
	GUICtrlSetState($g_h_StartButton, $GUI_DISABLE)
	WinSetTitle($g_h_MainGui, "", $g_s_CharName & " - " & $GC_S_BOT_TITLE)

	$g_b_StoryRunning = True
	$g_b_StoryPaused = False
	$g_b_BotCoreInitialized = True
	$g_b_NeedResume = True
	$g_i_ProcessID = $l_i_Pid
	Ui_SetDifficulty(False)
	Story_EnsurePathfinder()
	Out("Initialized for " & $g_s_CharName & ". Normal mode is selected.")
EndFunc

Func TogglePause()
	If Not $g_b_BotCoreInitialized Then Return
	$g_b_StoryPaused = Not $g_b_StoryPaused
	If $g_b_StoryPaused Then
		$g_b_StoryRunning = False
		GUICtrlSetData($g_h_PauseButton, "Resume")
		GUICtrlSetState($g_h_StartButton, $GUI_ENABLE)
		GUICtrlSetData($g_h_StartButton, "Start")
		Out("Paused. Pick a step to change the resume point, or press Resume.")
	Else
		$g_b_StoryRunning = True
		$g_b_NeedResume = True
		Story_ResetFails()
		GUICtrlSetData($g_h_PauseButton, "Pause")
		GUICtrlSetData($g_h_StartButton, "Running")
		GUICtrlSetState($g_h_StartButton, $GUI_DISABLE)
	EndIf
EndFunc

Func Story_RefreshList()
	Local $i
	For $i = 0 To $STORY_STEP_COUNT - 1
		Local $l_s = $g_as_StepNames[$i]
		If $g_ab_StepDone[$i] Then $l_s = "[done] " & $l_s
		If $i = $g_i_Step Then $l_s = "> " & $l_s
		_GUICtrlListView_SetItemText($g_h_StepList, $i, $l_s)
	Next
EndFunc

Func Story_ApplyStepPick()
	Local $l_i = $g_i_PendingStepPick
	$g_i_PendingStepPick = -1
	If $l_i < 0 Or $l_i >= $STORY_STEP_COUNT Then Return
	Local $i
	For $i = 0 To $STORY_STEP_COUNT - 1
		$g_ab_StepDone[$i] = ($i < $l_i)
	Next
	$g_i_Step = $l_i
	If Not $g_b_StoryRunning Or $g_b_StoryPaused Then $g_i_ForcedStep = $l_i
	If $g_b_BotCoreInitialized Then Story_SaveProgress()
	Story_RefreshList()
	Out("Resume point set to " & $g_as_StepNames[$l_i])
EndFunc

Func GuiButtonHandler()
	Switch @GUI_CtrlId
		Case $g_h_StartButton
			If $g_b_BotCoreInitialized Then
				$g_b_StoryPaused = False
				$g_b_StoryRunning = True
				$g_b_NeedResume = True
				Story_ResetFails()
				GUICtrlSetData($g_h_StartButton, "Running")
				GUICtrlSetState($g_h_StartButton, $GUI_DISABLE)
				GUICtrlSetData($g_h_PauseButton, "Pause")
				GUICtrlSetState($g_h_PauseButton, $GUI_ENABLE)
			Else
				StartBot()
			EndIf
		Case $g_h_PauseButton
			TogglePause()
		Case $g_h_RefreshButton
			If Story_FillNameCombo() = "" Then
				Out("Refresh found no logged-in character.")
			Else
				Out("Character listed: " & Story_NormName(GUICtrlRead($g_h_NameCombo)))
			EndIf
		Case $g_h_OnTopCheckbox
			If GUICtrlRead($g_h_OnTopCheckbox) = $GUI_CHECKED Then
				WinSetOnTop($g_h_MainGui, "", 1)
			Else
				WinSetOnTop($g_h_MainGui, "", 0)
			EndIf
		Case $g_h_StepList
			$g_i_PendingStepPick = _GUICtrlListView_GetSelectedIndices($g_h_StepList)
			If StringInStr($g_i_PendingStepPick, "|") Then $g_i_PendingStepPick = StringSplit($g_i_PendingStepPick, "|")[1]
			$g_i_PendingStepPick = Number($g_i_PendingStepPick)
	EndSwitch
EndFunc

Func _Exit()
	Exit
EndFunc
