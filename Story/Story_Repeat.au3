#include-once

; Repeat tab: the repeatable Eye of the North primary quests.
; Each one is taken again from the Scrying Pool in the Hall of Monuments and run by its mission script.
; The Scrying Pool's choice for a quest is the quest's own id.

Global Const $REPEAT_COUNT = 11
Global Const $REPEAT_NAME = 0
Global Const $REPEAT_QUEST = 1
Global Const $REPEAT_ARC = 2
Global Const $g_a_Repeats[$REPEAT_COUNT][3] = [ _
		["Finding the Bloodstone", $QUEST_BLOODSTONE, "Asura"], _
		["The Elusive Golemancer", $QUEST_GOLEMANCER, "Asura"], _
		["G.O.L.E.M.", $QUEST_GOLEM, "Asura"], _
		["Against the Charr", $QUEST_CHARR, "Ebon Vanguard"], _
		["Warband of Brothers", $QUEST_WARBAND, "Ebon Vanguard"], _
		["Assault on the Stronghold", $QUEST_ASSAULT, "Ebon Vanguard"], _
		["Curse of the Nornbear", $QUEST_CURSE, "Norn"], _
		["Blood Washes Blood", $QUEST_BLOOD, "Norn"], _
		["A Gate Too Far", $QUEST_GATE, "Norn"], _
		["Destruction's Depths", $QUEST_DEPTHS, "Finale"], _
		["A Time for Heroes", $QUEST_HEROES, "Finale"]]

Global Const $REPEAT_DONE = 1
Global Const $REPEAT_FAILED = 0
Global Const $REPEAT_UNAVAILABLE = -1
Global Const $REPEAT_STOPPED = -2

Global $g_s_RepeatIni = @ScriptDir & "\Repeats.ini"
Global $g_ah_RepeatBox[$REPEAT_COUNT]
Global $g_ah_RepeatState[$REPEAT_COUNT]
Global $g_h_RepeatAll = 0
Global $g_h_RepeatNone = 0
Global $g_h_RepeatRounds = 0
Global $g_h_RepeatForever = 0
Global $g_h_RepeatStart = 0
Global $g_h_RepeatPause = 0
Global $g_h_RepeatStop = 0
Global $g_h_RepeatStatus = 0

Global $g_ab_RepeatPicked[$REPEAT_COUNT]
Global $g_ab_RepeatGone[$REPEAT_COUNT] ; the Scrying Pool would not give it on this run
Global $g_ai_RepeatWins[$REPEAT_COUNT]
Global $g_i_RepeatAt = 0
Global $g_i_RepeatRound = 1
Global $g_i_RepeatRounds = 1 ; 0: until stopped
Global $g_i_RepeatRoundWins = 0
Global $g_i_RepeatTotal = 0
Global $g_b_RepeatBusy = False ; a repeat is being run by the main loop
Global $g_b_RepeatCarryOn = False ; the current quest was paused part way
Global $g_b_RepeatHeld = False ; the current quest was in the log when its mission began
Global $g_i_RepeatBreaks = 0 ; counts pauses and stops, so a quick Resume is still seen

Func Repeat_CreateGui()
	GUICtrlCreateLabel("Tick the quests to repeat. Each is taken again from the Scrying Pool in the Hall of Monuments, " & _
			"which offers a quest once this character has finished it.", 24, 40, 712, 32)
	Local $l_i_Y = 80, $l_s_Arc = "", $i
	For $i = 0 To $REPEAT_COUNT - 1
		If $g_a_Repeats[$i][$REPEAT_ARC] <> $l_s_Arc Then
			$l_s_Arc = $g_a_Repeats[$i][$REPEAT_ARC]
			GUICtrlCreateLabel($l_s_Arc, 24, $l_i_Y, 200, 18)
			GUICtrlSetFont(-1, 9, 700)
			$l_i_Y += 19
		EndIf
		$g_ah_RepeatBox[$i] = GUICtrlCreateCheckbox($g_a_Repeats[$i][$REPEAT_NAME], 32, $l_i_Y, 200, 22)
		$g_ah_RepeatState[$i] = GUICtrlCreateLabel("", 236, $l_i_Y + 4, 150, 18)
		If IniRead($g_s_RepeatIni, "Quests", $g_a_Repeats[$i][$REPEAT_QUEST], "0") = "1" Then GUICtrlSetState($g_ah_RepeatBox[$i], $GUI_CHECKED)
		$l_i_Y += 24
	Next

	$g_h_RepeatAll = GUICtrlCreateButton("Select all", 410, 84, 100, 25)
	GUICtrlSetOnEvent($g_h_RepeatAll, "Repeat_OnButton")
	$g_h_RepeatNone = GUICtrlCreateButton("Clear", 518, 84, 100, 25)
	GUICtrlSetOnEvent($g_h_RepeatNone, "Repeat_OnButton")

	GUICtrlCreateLabel("Rounds:", 410, 130, 50, 20)
	$g_h_RepeatRounds = GUICtrlCreateInput(IniRead($g_s_RepeatIni, "Run", "Rounds", "1"), 464, 127, 60, 22, $ES_NUMBER)
	GUICtrlCreateUpdown($g_h_RepeatRounds)
	GUICtrlSetLimit(-1, 99, 1)
	GUICtrlSetTip($g_h_RepeatRounds, "Each round runs every ticked quest once, in the order listed.")
	$g_h_RepeatForever = GUICtrlCreateCheckbox("Keep repeating until stopped", 410, 158, 240, 22)
	GUICtrlSetOnEvent($g_h_RepeatForever, "Repeat_OnButton")
	If IniRead($g_s_RepeatIni, "Run", "Forever", "0") = "1" Then GUICtrlSetState($g_h_RepeatForever, $GUI_CHECKED)

	$g_h_RepeatStart = GUICtrlCreateButton("Start repeats", 410, 196, 110, 28)
	GUICtrlSetOnEvent($g_h_RepeatStart, "Repeat_OnButton")
	GUICtrlSetTip($g_h_RepeatStart, "Uses the character picked on the Story tab and the teams on the Team tab.")
	$g_h_RepeatPause = GUICtrlCreateButton("Pause", 528, 196, 90, 28)
	GUICtrlSetOnEvent($g_h_RepeatPause, "Repeat_OnButton")
	$g_h_RepeatStop = GUICtrlCreateButton("Stop", 626, 196, 90, 28)
	GUICtrlSetOnEvent($g_h_RepeatStop, "Repeat_OnButton")

	$g_h_RepeatStatus = GUICtrlCreateLabel("", 410, 244, 320, 70)
	$g_h_RepeatLast = GUICtrlCreateLabel("", 410, 322, 320, 110)
	GUICtrlCreateLabel("The full log is on the Story tab.", 410, 440, 320, 20)
	Repeat_ShowButtons()
EndFunc

Func Repeat_OnButton()
	Switch @GUI_CtrlId
		Case $g_h_RepeatAll
			Repeat_TickAll($GUI_CHECKED)
		Case $g_h_RepeatNone
			Repeat_TickAll($GUI_UNCHECKED)
		Case $g_h_RepeatForever
			Repeat_ShowButtons()
		Case $g_h_RepeatStart
			Repeat_Start()
		Case $g_h_RepeatPause
			If $g_b_RepeatMode Then TogglePause()
		Case $g_h_RepeatStop
			If $g_b_RepeatMode Then Repeat_End("Repeats stopped after " & $g_i_RepeatTotal & " finished.")
	EndSwitch
EndFunc

Func Repeat_TickAll($a_i_State)
	Local $i
	For $i = 0 To $REPEAT_COUNT - 1
		GUICtrlSetState($g_ah_RepeatBox[$i], $a_i_State)
	Next
EndFunc

Func Repeat_ShowButtons()
	Local $l_i_Edit = $g_b_RepeatMode ? $GUI_DISABLE : $GUI_ENABLE, $i
	For $i = 0 To $REPEAT_COUNT - 1
		GUICtrlSetState($g_ah_RepeatBox[$i], $l_i_Edit)
	Next
	GUICtrlSetState($g_h_RepeatAll, $l_i_Edit)
	GUICtrlSetState($g_h_RepeatNone, $l_i_Edit)
	GUICtrlSetState($g_h_RepeatForever, $l_i_Edit)
	GUICtrlSetState($g_h_RepeatRounds, (GUICtrlRead($g_h_RepeatForever) = $GUI_CHECKED) ? $GUI_DISABLE : $l_i_Edit)
	GUICtrlSetState($g_h_RepeatStart, $l_i_Edit)
	GUICtrlSetData($g_h_RepeatStart, $g_b_RepeatMode ? "Running" : "Start repeats")
	GUICtrlSetState($g_h_RepeatPause, $g_b_RepeatMode ? $GUI_ENABLE : $GUI_DISABLE)
	GUICtrlSetState($g_h_RepeatStop, $g_b_RepeatMode ? $GUI_ENABLE : $GUI_DISABLE)
	GUICtrlSetData($g_h_RepeatPause, ($g_b_RepeatMode And $g_b_StoryPaused) ? "Resume" : "Pause")
EndFunc

Func Repeat_Status($a_s_Text)
	GUICtrlSetData($g_h_RepeatStatus, $a_s_Text)
EndFunc

Func Repeat_Start()
	If $g_b_RepeatMode Then Return
	If $g_b_StoryRunning Or $g_b_RepeatBusy Then
		Repeat_Status("Pause the story on the Story tab before starting repeats.")
		Return
	EndIf
	If $g_b_StorageBusy Then
		Repeat_Status("Wait for the storage check to finish.")
		Return
	EndIf
	Local $l_i_Picked = 0, $i
	For $i = 0 To $REPEAT_COUNT - 1
		$g_ab_RepeatPicked[$i] = GUICtrlRead($g_ah_RepeatBox[$i]) = $GUI_CHECKED
		If $g_ab_RepeatPicked[$i] Then $l_i_Picked += 1
	Next
	If $l_i_Picked = 0 Then
		Repeat_Status("Tick at least one quest first.")
		Return
	EndIf
	Local $l_i_Rounds = Int(GUICtrlRead($g_h_RepeatRounds))
	If $l_i_Rounds < 1 Then $l_i_Rounds = 1
	If $l_i_Rounds > 99 Then $l_i_Rounds = 99
	GUICtrlSetData($g_h_RepeatRounds, $l_i_Rounds)
	Local $l_b_Forever = GUICtrlRead($g_h_RepeatForever) = $GUI_CHECKED
	If Not Story_Attach() Then Return

	For $i = 0 To $REPEAT_COUNT - 1
		IniWrite($g_s_RepeatIni, "Quests", $g_a_Repeats[$i][$REPEAT_QUEST], $g_ab_RepeatPicked[$i] ? 1 : 0)
		$g_ab_RepeatGone[$i] = False
		$g_ai_RepeatWins[$i] = 0
		GUICtrlSetData($g_ah_RepeatState[$i], $g_ab_RepeatPicked[$i] ? "Waiting" : "")
	Next
	IniWrite($g_s_RepeatIni, "Run", "Rounds", $l_i_Rounds)
	IniWrite($g_s_RepeatIni, "Run", "Forever", $l_b_Forever ? 1 : 0)

	$g_i_RepeatRounds = $l_b_Forever ? 0 : $l_i_Rounds
	$g_i_RepeatRound = 1
	$g_i_RepeatAt = 0
	$g_i_RepeatRoundWins = 0
	$g_i_RepeatTotal = 0
	$g_b_RepeatCarryOn = False
	$g_b_RepeatHeld = False
	$g_b_RepeatNorn = False
	$g_b_RepeatMode = True
	$g_b_StoryRunning = True
	$g_b_StoryPaused = False
	$g_b_NeedResume = False
	Storage_NewRun()
	Story_ShowRepeatButtons(True)
	Repeat_ShowButtons()
	Repeat_Status("Starting repeats for " & $g_s_CharName & ".")
	Out("[Repeat] Repeating " & $l_i_Picked & " quest(s) " & ($l_b_Forever ? "until stopped" : "for " & $l_i_Rounds & " round(s)") & " in " & ($g_b_StoryHardMode ? "Hard Mode" : "Normal Mode") & ".")
EndFunc

; Leaves repeat mode. A mission still unwinding sees the run stopped.
Func Repeat_End($a_s_Why)
	$g_i_RepeatBreaks += 1
	$g_b_RepeatMode = False
	$g_b_RepeatNorn = False
	$g_b_RepeatCarryOn = False
	$g_b_RepeatHeld = False
	$g_b_StoryRunning = False
	$g_b_StoryPaused = False
	Story_ShowRepeatButtons(False)
	Local $i
	For $i = 0 To $REPEAT_COUNT - 1
		If $g_ab_RepeatPicked[$i] And Not $g_ab_RepeatGone[$i] Then GUICtrlSetData($g_ah_RepeatState[$i], $g_ai_RepeatWins[$i] & " done")
	Next
	Repeat_ShowButtons()
	Repeat_Status($a_s_Why)
	Out("[Repeat] " & $a_s_Why)
EndFunc

Func Repeat_RoundText()
	If $g_i_RepeatRounds = 0 Then Return "Round " & $g_i_RepeatRound
	Return "Round " & $g_i_RepeatRound & " of " & $g_i_RepeatRounds
EndFunc

; Called by the main loop while repeats run: one quest per call.
Func Repeat_Tick()
	While $g_i_RepeatAt < $REPEAT_COUNT And (Not $g_ab_RepeatPicked[$g_i_RepeatAt] Or $g_ab_RepeatGone[$g_i_RepeatAt])
		$g_i_RepeatAt += 1
	WEnd
	If $g_i_RepeatAt >= $REPEAT_COUNT Then
		If $g_i_RepeatRoundWins = 0 Then
			Repeat_End("No quest finished in round " & $g_i_RepeatRound & ", so the repeats have stopped. The log on the Story tab says why.")
			Return
		EndIf
		If $g_i_RepeatRounds > 0 And $g_i_RepeatRound >= $g_i_RepeatRounds Then
			Repeat_End("Repeats complete: " & $g_i_RepeatTotal & " finished.")
			Return
		EndIf
		$g_i_RepeatRound += 1
		$g_i_RepeatRoundWins = 0
		$g_i_RepeatAt = 0
		Return
	EndIf

	Local $l_i = $g_i_RepeatAt
	Local $l_s_Name = $g_a_Repeats[$l_i][$REPEAT_NAME]
	Local $l_i_Breaks = $g_i_RepeatBreaks
	$g_s_CurrentHeader = $l_s_Name
	Repeat_Status(Repeat_RoundText() & ": " & $l_s_Name & @CRLF & $g_i_RepeatTotal & " finished so far.")
	GUICtrlSetData($g_ah_RepeatState[$l_i], "Running")
	Out("=== Repeat, " & Repeat_RoundText() & ": " & $l_s_Name & " ===")

	$g_b_RepeatBusy = True
	$g_b_RepeatNorn = $g_a_Repeats[$l_i][$REPEAT_ARC] = "Norn"
	Local $l_i_Result = Repeat_RunQuest($l_i, $l_i_Breaks)
	$g_b_RepeatNorn = False
	$g_b_RepeatBusy = False
	$g_s_MsnCarryOn = ""
	$g_b_MsnJoinNearest = False
	$g_b_Vanquisher_TransitOnly = False
	$g_s_MsnFightHook = ""
	$g_s_MsnFightTick = ""
	$g_s_MsnDownHook = ""
	$g_i_MsnLeashR = 0
	$g_b_MsnFormations = False
	Story_ForgetObjectives()

	If Not $g_b_RepeatMode Then Return
	If $l_i_Result = $REPEAT_STOPPED Then
		$g_b_RepeatCarryOn = True
		GUICtrlSetData($g_ah_RepeatState[$l_i], "Paused")
		Repeat_Status(Repeat_RoundText() & ": " & $l_s_Name & " is paused.")
		Return
	EndIf
	$g_b_RepeatCarryOn = False
	$g_b_RepeatHeld = False
	Switch $l_i_Result
		Case $REPEAT_DONE
			$g_ai_RepeatWins[$l_i] += 1
			$g_i_RepeatRoundWins += 1
			$g_i_RepeatTotal += 1
			GUICtrlSetData($g_ah_RepeatState[$l_i], $g_ai_RepeatWins[$l_i] & " done")
			Out("[Repeat] " & $l_s_Name & " is finished.")
		Case $REPEAT_UNAVAILABLE
			$g_ab_RepeatGone[$l_i] = True
			GUICtrlSetData($g_ah_RepeatState[$l_i], "Not offered")
			Out("[Repeat] The Scrying Pool did not give " & $l_s_Name & ". It is skipped for this run. Finish it once in the story first.")
		Case Else
			GUICtrlSetData($g_ah_RepeatState[$l_i], "Failed, " & $g_ai_RepeatWins[$l_i] & " done")
			Out("[Repeat] " & $l_s_Name & " did not finish. Going on to the next quest.")
	EndSwitch
	$g_i_RepeatAt += 1
EndFunc

Func Repeat_Broken($a_i_Breaks)
	Return $g_i_RepeatBreaks <> $a_i_Breaks Or Msn_ShouldStop() Or Story_ClientGone()
EndFunc

Func Repeat_RunQuest($a_i, $a_i_Breaks)
	Local $l_s_Name = $g_a_Repeats[$a_i][$REPEAT_NAME]
	Local $l_i_Quest = $g_a_Repeats[$a_i][$REPEAT_QUEST]
	Story_MissionReady($l_s_Name)
	Story_EnsurePathfinder()
	Story_SettleCinematics(2000, 120000)
	If Repeat_Broken($a_i_Breaks) Then Return $REPEAT_STOPPED
	If Story_IsWiped() Then Story_RecoverWipe()

	; Paused just as the mission ended: the quest has already left the log.
	If $g_b_RepeatCarryOn And $g_b_RepeatHeld And Not Story_HasQuest($l_i_Quest) Then
		Repeat_ToOutpost()
		If Repeat_Broken($a_i_Breaks) Then Return $REPEAT_STOPPED
		Return $REPEAT_DONE
	EndIf

	If Not ($g_b_RepeatCarryOn And Story_HasQuest($l_i_Quest) And Repeat_CanCarryOn($l_i_Quest)) Then
		If Not Repeat_ToOutpost() Then Return Repeat_Broken($a_i_Breaks) ? $REPEAT_STOPPED : $REPEAT_FAILED
		Storage_Maybe(False)
	EndIf
	If Repeat_Broken($a_i_Breaks) Then Return $REPEAT_STOPPED

	If Not Story_HasQuest($l_i_Quest) Then
		If Not Repeat_ToNorth() Then Return Repeat_Broken($a_i_Breaks) ? $REPEAT_STOPPED : $REPEAT_FAILED
		If Not Msn_PoolQuest($l_i_Quest, $l_i_Quest, $l_s_Name) Then
			If Repeat_Broken($a_i_Breaks) Then Return $REPEAT_STOPPED
			Return (Map_GetMapID() = $MAP_HOM) ? $REPEAT_UNAVAILABLE : $REPEAT_FAILED
		EndIf
	EndIf
	If Repeat_Broken($a_i_Breaks) Then Return $REPEAT_STOPPED
	$g_b_RepeatHeld = True
	If Not Story_PrepareParty("Mission: " & $l_s_Name) Then Return $REPEAT_STOPPED

	Local $l_b_Done
	If $l_i_Quest = $QUEST_HEROES Then
		; Ends in the Epilogue, which is not an outpost.
		Story_MissionReady($l_s_Name)
		_Vanquisher_ShowTitle(Msn_MissionTitle($l_s_Name))
		$l_b_Done = Msn_RunATimeForHeroes()
	Else
		$l_b_Done = Msn_RunMission($l_s_Name)
	EndIf
	If Repeat_Broken($a_i_Breaks) Then
		If $l_b_Done And $g_b_RepeatMode Then Return $REPEAT_DONE
		Return $REPEAT_STOPPED
	EndIf

	Story_SettleCinematics(2000, 120000)
	If Story_IsWiped() Then Story_RecoverWipe()
	If Repeat_Broken($a_i_Breaks) Then Return $l_b_Done ? $REPEAT_DONE : $REPEAT_STOPPED
	; The log reads empty for a moment after a map load.
	Sleep(2000)
	Local $l_b_Over = $l_b_Done And Not Story_HasQuest($l_i_Quest)
	If $l_b_Over And $l_i_Quest = $QUEST_HEROES And Story_HasQuest($QUEST_AGAINST_DESTROYERS) Then _
			Out("[Repeat] Against the Destroyers is still in the quest log. Its reward is taken by the story run.")
	Repeat_ToOutpost()
	Return $l_b_Over ? $REPEAT_DONE : $REPEAT_FAILED
EndFunc

; Missions that carry on from inside after a pause.
Func Repeat_CanCarryOn($a_i_Quest)
	If Not Map_GetInstanceInfo("IsExplorable") Then Return False
	Local $l_i_Map = Map_GetMapID()
	Switch $a_i_Quest
		Case $QUEST_HEROES
			Return $l_i_Map = $MSN_ATFH_MAP
		Case $QUEST_DEPTHS
			Return ($l_i_Map >= $MSN_DDP_L1 And $l_i_Map <= $MSN_DDP_L3) Or $l_i_Map = $MSN_DDP_BATTLEDEPTHS
		Case $QUEST_BLOOD
			Return $l_i_Map = $MSN_BW_JAGA Or $l_i_Map = $MSN_BW_BJORA
		Case $QUEST_GOLEMANCER
			Return $l_i_Map = $MSN_EGM_MAGUS
		Case $QUEST_GATE
			Return Msn_GtAtRavensPoint()
	EndSwitch
	Return False
EndFunc

Func Repeat_ToOutpost()
	Story_WaitReady(30000)
	If Msn_ShouldStop() Then Return False
	If Map_GetMapID() = $MAP_HEROES_END Then Return Story_LeaveEpilogue()
	If Map_GetMapID() = $MAP_HOM Or Map_GetInstanceInfo("IsOutpost") Then Return True
	If Story_IsWiped() Then
		Story_RecoverWipe()
		If Map_GetInstanceInfo("IsOutpost") Then Return True
	EndIf
	If Repeat_ToNorth() Then Return True
	If Msn_ShouldStop() Then Return False
	Msn_LeaveMission($MAP_EOTN)
	Return Map_GetInstanceInfo("IsOutpost")
EndFunc

Func Repeat_ToNorth()
	If Map_GetMapID() = $MAP_HOM Then Return True
	If Story_IsEotn() And Map_GetInstanceInfo("IsOutpost") Then Return True
	Local $l_i_To = Story_ResolveMap($MAP_EOTN)
	Out("[Repeat] Travelling to Eye of the North.")
	Travel_To($l_i_To, False)
	If Not Story_WaitMap($l_i_To, 30000) Then Return False
	Sleep(2000)
	Return Map_GetInstanceInfo("IsOutpost")
EndFunc
