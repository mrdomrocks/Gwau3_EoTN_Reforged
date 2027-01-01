; Eye of the North story runner, in Normal or Hard Mode.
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
#include "Story/Story_Team.au3"
#include "Story/Story_State.au3"
#include "Story/Story_Access.au3"
#include "Story/Story_Run.au3"
#include "Story/Story_Repeat.au3"
#include "Story/Story_Consumables.au3"
#include "Story/Story_Storage.au3"
#include "Story/Story_Update.au3"

Story_UpdateOnLaunch()

$DLL_PATH = @ScriptDir & "\..\..\API\Plugins\Pathfinder\GWPathfinder.dll"

Global Const $GC_S_BOT_TITLE = "Eye of the North Story Runner"
Global $g_i_ProcessID = 0
Global $g_b_BotCoreInitialized = False
Global $g_i_ModeShown = -1

#Region GUI
$g_h_MainGui = GUICreate($GC_S_BOT_TITLE, 760, 520, -1, -1, -1, BitOR($WS_EX_TOPMOST, $WS_EX_WINDOWEDGE))
GUISetBkColor(0xEAEAEA, $g_h_MainGui)
GUICtrlCreateTab(8, 8, 744, 504)
GUICtrlCreateTabItem("Story")

Global $g_h_NameCombo = GUICtrlCreateCombo("", 24, 40, 200, 25, BitOR($CBS_DROPDOWN, $CBS_AUTOHSCROLL))
Story_FillNameCombo()

Global $g_h_OnTopCheckbox = GUICtrlCreateCheckbox("On Top", 232, 39, 60, 24)
GUICtrlSetState($g_h_OnTopCheckbox, $GUI_CHECKED)
GUICtrlSetOnEvent($g_h_OnTopCheckbox, "GuiButtonHandler")

Global $g_h_AttachButton = GUICtrlCreateButton("Attach", 296, 39, 76, 25)
GUICtrlSetOnEvent($g_h_AttachButton, "GuiButtonHandler")
GUICtrlSetTip($g_h_AttachButton, "Connects to the character without starting, to set up teams on the Team tab.")

Global $g_h_StartButton = GUICtrlCreateButton("Start", 24, 76, 80, 25)
GUICtrlSetOnEvent($g_h_StartButton, "GuiButtonHandler")

Global $g_h_PauseButton = GUICtrlCreateButton("Pause", 112, 76, 80, 25)
GUICtrlSetOnEvent($g_h_PauseButton, "GuiButtonHandler")
GUICtrlSetState($g_h_PauseButton, $GUI_DISABLE)

Global $g_h_RefreshButton = GUICtrlCreateButton("Refresh", 200, 76, 80, 25)
GUICtrlSetOnEvent($g_h_RefreshButton, "GuiButtonHandler")

Global $g_h_DummyDefault = GUICtrlCreateButton("", -200, -200, 1, 1)
GUICtrlSetState($g_h_DummyDefault, BitOR($GUI_HIDE, $GUI_DEFBUTTON))

GUICtrlCreateLabel("Progress:", 316, 80, 56, 20)
Global $g_h_StepList = GUICtrlCreateListView("Chain|Step", 384, 40, 350, 460, BitOR($LVS_REPORT, $LVS_SINGLESEL, $LVS_SHOWSELALWAYS, $LVS_NOSORTHEADER), $WS_EX_CLIENTEDGE)
_GUICtrlListView_SetExtendedListViewStyle($g_h_StepList, $LVS_EX_FULLROWSELECT)
_GUICtrlListView_SetColumnWidth($g_h_StepList, 0, 100)
_GUICtrlListView_SetColumnWidth($g_h_StepList, 1, 228)
Global $g_ah_StepItem[$STORY_STEP_COUNT]
Local $i
For $i = 0 To $STORY_STEP_COUNT - 1
	$g_ah_StepItem[$i] = 0
	$g_ab_StepDone[$i] = False
Next
For $i = $STORY_STEP_RUN_FIRST To $STORY_STEP_RUN_END - 1
	$g_ah_StepItem[$i] = GUICtrlCreateListViewItem($g_as_StepChain[$i] & "|" & $g_as_StepNames[$i], $g_h_StepList)
	GUICtrlSetOnEvent($g_ah_StepItem[$i], "Story_OnPickStep")
Next

GUICtrlCreateGroup("", -99, -99, 1, 1)
GUICtrlCreateLabel("Difficulty:", 24, 111, 60, 20)
Global $g_h_NormalRadio = GUICtrlCreateRadio("Normal Mode", 88, 108, 100, 22)
Global $g_h_HardRadio = GUICtrlCreateRadio("Hard Mode", 196, 108, 100, 22)
GUICtrlCreateGroup("", -99, -99, 1, 1)
GUICtrlSetState(($g_b_StoryHardMode ? $g_h_HardRadio : $g_h_NormalRadio), $GUI_CHECKED)
GUICtrlSetOnEvent($g_h_NormalRadio, "GuiButtonHandler")
GUICtrlSetOnEvent($g_h_HardRadio, "GuiButtonHandler")
GUICtrlSetTip($g_h_HardRadio, "Used for the story run and for repeats. Pause to change it.")

$g_h_LogEdit = GUICtrlCreateEdit("", 16, 136, 356, 132, BitOR($ES_READONLY, $ES_AUTOVSCROLL, $ES_MULTILINE, $WS_VSCROLL))
$g_s_Log_Callback = "Story_LogCallback"

GUICtrlCreateLabel("Quest log:", 16, 276, 80, 18)
$g_h_QuestList = GUICtrlCreateListView("Quest|State", 16, 296, 356, 204, BitOR($LVS_REPORT, $LVS_SINGLESEL, $LVS_SHOWSELALWAYS, $LVS_NOSORTHEADER), $WS_EX_CLIENTEDGE)
_GUICtrlListView_SetExtendedListViewStyle($g_h_QuestList, $LVS_EX_FULLROWSELECT)
_GUICtrlListView_SetColumnWidth($g_h_QuestList, 0, 246)
_GUICtrlListView_SetColumnWidth($g_h_QuestList, 1, 86)
Story_RefreshQuestLog(True)

GUICtrlCreateTabItem("Team")
TeamGui_Create(20, 42, 640, Story_TeamWhats(), Story_NormName(GUICtrlRead($g_h_NameCombo)))
$g_h_TeamStatus = GUICtrlCreateLabel("", 20, 395, 640, 64)
GUICtrlCreateTabItem("Repeat")
Repeat_CreateGui()
GUICtrlCreateTabItem("Consumables")
Cons_CreateGui()
GUICtrlCreateTabItem("Storage")
Storage_CreateGui()
GUICtrlCreateTabItem("")
GUISetOnEvent($GUI_EVENT_CLOSE, "_Exit")
GUISetState(@SW_SHOW)
#EndRegion GUI

If Story_IsWine() Then
	Out("Wine detected. Run this in the same prefix as Guild Wars.")
ElseIf Not IsAdmin() Then
	Out("Not running as administrator. If the client cannot be read, start AutoIt as administrator.")
EndIf
If $g_s_StoryUpdateNote <> "" Then Out($g_s_StoryUpdateNote)
Out("Pick Normal Mode or Hard Mode below Start. This run goes from Finding Gadd through the Asura, Ebon Vanguard, and Norn quest lines and on to A Time for Heroes.")
Out("Copy this folder into GwAu3\\Scripts before starting.")

Log_SetDebugMode(False)

While 1
	Sleep(80)
	If $g_i_PendingStepPick >= 0 Then Story_ApplyStepPick()
	If $g_b_BotCoreInitialized And Story_ClientGone() Then
		If $g_b_RepeatMode Then Repeat_End("Guild Wars closed during the repeats.")
		$g_b_StoryRunning = False
		$g_b_StoryPaused = True
		$g_b_BotCoreInitialized = False
		Out("Guild Wars closed. Attach again after the character is back in game.")
		GUICtrlSetData($g_h_StartButton, "Start")
		GUICtrlSetState($g_h_StartButton, $GUI_ENABLE)
		GUICtrlSetState($g_h_PauseButton, $GUI_DISABLE)
	EndIf
	Story_RefreshQuestLog()
	Story_ShowMode()
	If $g_b_StorageCheck Then Storage_Check()
	If $g_b_BotCoreInitialized And $g_b_StoryRunning And Not $g_b_StoryPaused Then
		Story_SkipCinematic()
		If $g_b_RepeatMode Then
			Repeat_Tick()
		ElseIf $g_b_NeedResume Then
			$g_b_NeedResume = False
			Story_InferStep()
			Story_RefreshList()
		ElseIf $g_i_Step >= $STORY_STEP_RUN_END Then
			$g_ab_StepDone[$STORY_STEP_DONE] = True
			Story_SaveProgress()
			Story_RefreshList()
			Out("Eye of the North story is complete.")
			$g_b_StoryRunning = False
			GUICtrlSetData($g_h_StartButton, "Start")
			GUICtrlSetState($g_h_StartButton, $GUI_ENABLE)
			GUICtrlSetState($g_h_PauseButton, $GUI_DISABLE)
		Else
			While $g_i_Step < $STORY_STEP_RUN_END And $g_ab_StepDone[$g_i_Step]
				$g_i_Step += 1
			WEnd
			Story_RefreshList()
			If $g_i_Step < $STORY_STEP_RUN_END And Not $g_ab_StepDone[$g_i_Step] And Not Story_ExecuteStep($g_i_Step) Then Sleep(800)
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

; Connects to the client. The story does not run until Start.
Func Story_Attach()
	If $g_b_BotCoreInitialized Then Return True
	Local $l_s_Name = Story_NormName(GUICtrlRead($g_h_NameCombo))
	Local $l_i_Pid = Story_FindGwPid($l_s_Name)
	If $l_i_Pid = 0 Then
		Out("Guild Wars is not running, or the named character is not logged in.")
		MsgBox(16, "Error", "Could not find a Guild Wars client for '" & $l_s_Name & "'.")
		Return False
	EndIf
	$g_p_BasePointer = 0
	$g_h_GWWindow = 0
	Core_Initialize($l_i_Pid, True)
	If $g_h_GWProcess = 0 Or $g_p_BasePointer = 0 Then
		Out("Could not read Guild Wars. Run AutoIt as administrator.")
		MsgBox(16, "Error", "Pattern scan failed. Guild Wars may have updated, or AutoIt needs administrator rights.")
		Return False
	EndIf
	$g_s_CharName = Story_NormName(Player_GetCharName())
	$g_s_MainCharName = $g_s_CharName
	If $g_h_GWWindow <> 0 And $g_s_CharName <> "" Then WinSetTitle($g_h_GWWindow, "", "Guild Wars - " & $g_s_CharName)
	If Not Story_IsWine() And $g_h_GWWindow <> 0 Then WinActivate($g_h_GWWindow)

	GUICtrlSetState($g_h_NameCombo, $GUI_DISABLE)
	GUICtrlSetState($g_h_RefreshButton, $GUI_DISABLE)
	GUICtrlSetState($g_h_AttachButton, $GUI_DISABLE)
	WinSetTitle($g_h_MainGui, "", $g_s_CharName & " - " & $GC_S_BOT_TITLE)
	$g_b_BotCoreInitialized = True
	$g_i_ProcessID = $l_i_Pid
	TeamGui_SetChar($g_s_CharName)
	Story_RefreshQuestLog(True)
	Return True
EndFunc

Func StartBot()
	If $g_b_StorageBusy Then
		Out("Wait for the storage check to finish.")
		Return
	EndIf
	If $g_b_RepeatBusy Then
		Out("The repeat is still stopping. Press Start again in a moment.")
		Return
	EndIf
	If $g_b_RepeatMode Then Repeat_End("Repeats stopped for the story run.")
	If Not Story_Attach() Then Return
	GUICtrlSetState($g_h_PauseButton, $GUI_ENABLE)
	GUICtrlSetData($g_h_PauseButton, "Pause")
	GUICtrlSetData($g_h_StartButton, "Running")
	GUICtrlSetState($g_h_StartButton, $GUI_DISABLE)
	$g_b_StoryRunning = True
	$g_b_StoryPaused = False
	$g_b_NeedResume = True
	Story_ResetFails()
	Storage_NewRun()
	Story_ShowMode()
	Out("Initialized for " & $g_s_CharName & ". " & ($g_b_StoryHardMode ? "Hard Mode" : "Normal Mode") & " is selected. The Eye of the North story starts now.")
EndFunc

Func Story_ShowRepeatButtons($a_b_On)
	GUICtrlSetData($g_h_PauseButton, "Pause")
	GUICtrlSetState($g_h_PauseButton, $a_b_On ? $GUI_ENABLE : $GUI_DISABLE)
	GUICtrlSetData($g_h_StartButton, $a_b_On ? "Repeating" : "Start")
	GUICtrlSetState($g_h_StartButton, $a_b_On ? $GUI_DISABLE : $GUI_ENABLE)
	Story_ShowMode()
EndFunc

Func TogglePause()
	If Not $g_b_BotCoreInitialized Then Return
	If $g_b_StorageManual Then Return
	$g_b_StoryPaused = Not $g_b_StoryPaused
	If $g_b_RepeatMode Then
		$g_b_StoryRunning = Not $g_b_StoryPaused
		If $g_b_StoryPaused Then
			$g_i_RepeatBreaks += 1
			GUICtrlSetData($g_h_PauseButton, "Resume")
			GUICtrlSetData($g_h_StartButton, "Start")
			GUICtrlSetState($g_h_StartButton, $GUI_ENABLE)
			Out("[Repeat] Paused. Resume carries on with the same quest.")
		Else
			GUICtrlSetData($g_h_PauseButton, "Pause")
			GUICtrlSetData($g_h_StartButton, "Repeating")
			GUICtrlSetState($g_h_StartButton, $GUI_DISABLE)
		EndIf
		Repeat_ShowButtons()
		Story_ShowMode()
		Return
	EndIf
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
	Story_ShowMode()
EndFunc

; The story quests in the character's log. Read only while attached, and not on every pass of the loop.
Func Story_RefreshQuestLog($a_b_Force = False)
	If $g_h_QuestList = 0 Then Return
	If Not $a_b_Force And $g_h_QuestListRead <> 0 And TimerDiff($g_h_QuestListRead) < 2000 Then Return
	$g_h_QuestListRead = TimerInit()
	Local $l_s_Shown = ""
	If Not $g_b_BotCoreInitialized Then
		$l_s_Shown = "Attach to read the quest log|" & @LF
	Else
		Local $l_ai = Story_QuestLogIds()
		Local $i
		For $i = 1 To $l_ai[0]
			Local $l_s_Title = Story_QuestTitle($l_ai[$i])
			If $l_s_Title = "" Then ContinueLoop
			Local $l_s_State = "open"
			If Quest_GetQuestInfo($l_ai[$i], "IsCompleted") Then $l_s_State = "ready"
			$l_s_Shown &= $l_s_Title & "|" & $l_s_State & @LF
		Next
		If $l_s_Shown = "" Then $l_s_Shown = "No story quests in the log|" & @LF
	EndIf
	If $l_s_Shown = $g_s_QuestListShown Then Return
	$g_s_QuestListShown = $l_s_Shown
	_GUICtrlListView_DeleteAllItems($g_h_QuestList)
	Local $l_as = StringSplit(StringTrimRight($l_s_Shown, 1), @LF, 2)
	Local $l_i
	For $l_i = 0 To UBound($l_as) - 1
		GUICtrlCreateListViewItem($l_as[$l_i], $g_h_QuestList)
	Next
EndFunc

Func Story_RefreshList()
	Local $i
	For $i = $STORY_STEP_RUN_FIRST To $STORY_STEP_RUN_END - 1
		Local $l_s = $g_as_StepNames[$i]
		If $g_ab_StepDone[$i] Then $l_s = "[done] " & $l_s
		If $i = $g_i_Step Then $l_s = "> " & $l_s
		_GUICtrlListView_SetItemText($g_h_StepList, $i - $STORY_STEP_RUN_FIRST, $g_as_StepChain[$i], 0)
		_GUICtrlListView_SetItemText($g_h_StepList, $i - $STORY_STEP_RUN_FIRST, $l_s, 1)
	Next
EndFunc

Func Story_ApplyStepPick()
	Local $l_i = $g_i_PendingStepPick
	$g_i_PendingStepPick = -1
	If $l_i < $STORY_STEP_RUN_FIRST Or $l_i >= $STORY_STEP_RUN_END Then Return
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

; A list view reports header clicks only, so each row has the event.
Func Story_OnPickStep()
	If $g_b_StoryRunning Then
		Out("Press Pause before picking a step.")
		Return
	EndIf
	Local $i
	For $i = $STORY_STEP_RUN_FIRST To $STORY_STEP_RUN_END - 1
		If @GUI_CtrlId = $g_ah_StepItem[$i] Then $g_i_PendingStepPick = $i
	Next
EndFunc

Func GuiButtonHandler()
	Switch @GUI_CtrlId
		Case $g_h_StartButton
			StartBot()
		Case $g_h_AttachButton
			If Story_Attach() Then Out("Attached to " & $g_s_CharName & ". Set up teams on the Team tab, or press Start.")
		Case $g_h_PauseButton
			TogglePause()
		Case $g_h_RefreshButton
			If Story_FillNameCombo() = "" Then
				Out("Refresh found no logged-in character.")
			Else
				Out("Character listed: " & Story_NormName(GUICtrlRead($g_h_NameCombo)))
			EndIf
		Case $g_h_NormalRadio, $g_h_HardRadio
			$g_b_StoryHardMode = (GUICtrlRead($g_h_HardRadio) = $GUI_CHECKED)
			$g_b_MsnHardMode = $g_b_StoryHardMode
			IniWrite($g_s_SettingsIni, "Run", "HardMode", ($g_b_StoryHardMode ? 1 : 0))
		Case $g_h_OnTopCheckbox
			If GUICtrlRead($g_h_OnTopCheckbox) = $GUI_CHECKED Then
				WinSetOnTop($g_h_MainGui, "", 1)
			Else
				WinSetOnTop($g_h_MainGui, "", 0)
			EndIf
	EndSwitch
EndFunc

Func Story_ShowMode()
	Local $l_i_State = (($g_b_StoryRunning Or $g_b_RepeatBusy Or $g_b_StorageBusy) ? $GUI_DISABLE : $GUI_ENABLE)
	If $l_i_State = $g_i_ModeShown Then Return
	$g_i_ModeShown = $l_i_State
	GUICtrlSetState($g_h_NormalRadio, $l_i_State)
	GUICtrlSetState($g_h_HardRadio, $l_i_State)
	GUICtrlSetState($g_h_StorageCheck, $l_i_State)
EndFunc

Func _Exit()
	Storage_Save()
	Exit
EndFunc
