#include-once

; Repeat tab: the repeatable Eye of the North primary quests.
; Each one is taken again from its quest giver, reached by map travel, and run by its mission script.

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

; Ways to the quest givers who stand outside an outpost, taken from the story routes.
; The way to the Bear Spirit goes straight to her Sacred Altar.
Global Const $g_a_RepeatToStone[28][2] = [ _
		[-9451, -19766], [-8574, -19241], [-7551, -19331], [-6572, -19581], [-5604, -19846], [-4738, -20422], _
		[-4081, -21239], [-3370, -22002], [-2657, -22698], [-2082, -23449], [-1158, -23836], [-208, -24188], _
		[810, -24151], [1822, -24037], [2803, -23990], [3746, -23590], [4770, -23402], [5803, -23464], _
		[6653, -23299], [7618, -22932], [8572, -22679], [9537, -22961], [10019, -23101], [10502, -23242], _
		[10988, -23370], [11456, -23622], [11756, -24052], [11767, -24072]]
Global Const $g_a_RepeatToAltar[115][2] = [ _
		[-11949, -23710], [-11435, -23629], [-10955, -23489], [-10482, -23317], [-10002, -23116], [-9524, -22940], _
		[-9114, -22629], [-9002, -22103], [-8794, -21644], [-8579, -21146], [-8381, -20685], [-8221, -20182], _
		[-8036, -19713], [-7831, -19219], [-7637, -18753], [-7445, -18290], [-7265, -17814], [-7090, -17342], _
		[-6900, -16879], [-6687, -16386], [-6391, -15979], [-6279, -15458], [-6049, -14991], [-5838, -14537], _
		[-5625, -14080], [-5414, -13626], [-5217, -13166], [-5003, -12670], [-4800, -12200], [-4578, -11723], _
		[-4387, -11228], [-4156, -10784], [-3914, -10344], [-3660, -9881], [-3416, -9438], [-3160, -8973], _
		[-3010, -8473], [-2918, -7977], [-2850, -7476], [-2412, -7232], [-2012, -6889], [-1630, -6552], _
		[-1252, -6218], [-840, -5914], [-503, -5542], [-140, -5191], [165, -4758], [417, -4323], _
		[669, -3868], [903, -3424], [1114, -2958], [1323, -2500], [1551, -2035], [1768, -1559], _
		[1992, -1100], [2209, -638], [2427, -172], [2648, 299], [2868, 769], [3086, 1236], _
		[3303, 1698], [3466, 2180], [3351, 2697], [3353, 1594], [3295, 1095], [3180, 600], _
		[3049, 111], [2911, -408], [2931, -920], [3191, -1389], [3484, -1800], [3776, -2210], _
		[4065, -2619], [4351, -3031], [4639, -3446], [4938, -3877], [5219, -4293], [5516, -4706], _
		[5786, -5132], [6070, -5548], [6375, -5969], [6656, -6388], [6949, -6825], [7236, -7237], _
		[7585, -7600], [7939, -7954], [8301, -8329], [8655, -8719], [8993, -9090], [9333, -9464], _
		[9632, -9865], [9895, -10294], [10157, -10720], [10431, -11167], [10695, -11597], [10961, -12031], _
		[11249, -12491], [11456, -12985], [11663, -13441], [11726, -13941], [11791, -14463], [11769, -15002], _
		[11601, -15495], [11327, -15920], [11149, -16397], [11048, -16888], [11178, -17392], [11072, -17891], _
		[10862, -18368], [10850, -18889], [10871, -19416], [10671, -19883], [10432, -20324], [10088, -20698], _
		[9706, -21029]]

Global Const $g_a_RepeatToHelmet[25][2] = [ _
		[-20840, 11205], [-20202, 10839], [-19701, 10345], [-19230, 9803], [-18716, 9312], [-18213, 8816], _
		[-17720, 8302], [-17234, 7770], [-16768, 7208], [-16179, 6769], [-15654, 6287], [-15168, 5763], _
		[-14675, 5259], [-14160, 4736], [-13659, 4228], [-13190, 3696], [-12760, 3123], [-12301, 2557], _
		[-11951, 1939], [-11639, 1289], [-11328, 650], [-11037, -2], [-10606, -566], [-10296, -1217], _
		[-9916, -2350]]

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
Global $g_ab_RepeatGone[$REPEAT_COUNT] ; the quest giver would not give it on this run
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
	GUICtrlCreateLabel("Tick the quests to repeat. Each is taken again from its quest giver, who offers it " & _
			"once this character has finished it.", 24, 40, 712, 32)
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
	Story_ShowRepeatButtons(True)
	Repeat_ShowButtons()
	Repeat_Status("Starting repeats for " & $g_s_CharName & ".")
	Out("[Repeat] Repeating " & $l_i_Picked & " quest(s) " & ($l_b_Forever ? "until stopped" : "for " & $l_i_Rounds & " round(s)") & ".")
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
			Out("[Repeat] The quest giver did not give " & $l_s_Name & ". It is skipped for this run. Finish it once in the story first.")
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

	; A quest that still has to be picked up is fetched by map travel to its giver, not by a trip back to Eye of the North.
	If Story_HasQuest($l_i_Quest) And Not ($g_b_RepeatCarryOn And Repeat_CanCarryOn($l_i_Quest)) Then
		If Not Repeat_ToOutpost() Then Return Repeat_Broken($a_i_Breaks) ? $REPEAT_STOPPED : $REPEAT_FAILED
	EndIf
	If Repeat_Broken($a_i_Breaks) Then Return $REPEAT_STOPPED

	If Not Story_HasQuest($l_i_Quest) Then
		Local $l_i_Take = Repeat_TakeQuest($l_i_Quest, $l_s_Name)
		If Repeat_Broken($a_i_Breaks) Then Return $REPEAT_STOPPED
		If $l_i_Take <> $REPEAT_DONE Then Return $l_i_Take
	EndIf
	If Repeat_Broken($a_i_Breaks) Then Return $REPEAT_STOPPED
	$g_b_RepeatHeld = True
	Story_PrepareParty("Mission: " & $l_s_Name)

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

; Walks a route of points from the one nearest the party. False when the run stopped or the party was wiped.
Func Repeat_Walk(Const ByRef $a_a_Path, $a_s_Name)
	Out("[Repeat] Walking: " & $a_s_Name & ".")
	Local $l_i_Last = UBound($a_a_Path) - 1
	Local $i
	For $i = Msn_NearestPoint($a_a_Path, 0, $l_i_Last) To $l_i_Last
		If Msn_ShouldStop() Or Story_IsWiped() Then Return False
		Story_MoveTo($a_a_Path[$i][0], $a_a_Path[$i][1], True, True)
		If Map_GetInstanceInfo("IsLoading") Then Story_WaitReady()
	Next
	Return Not Msn_ShouldStop() And Not Story_IsWiped()
EndFunc

; Walks up to the quest giver's recorded spot, then asks for the quest until it is in the log.
Func Repeat_AskQuest($a_i_Quest, $a_s_Name, $a_s_Giver, $a_f_X, $a_f_Y)
	If Agent_GetDistanceToXY($a_f_X, $a_f_Y) > 250 Then Story_MoveTo($a_f_X, $a_f_Y, Story_ShouldFight())
	; Jalis goes by "King Jalis" on some accounts.
	If $a_s_Giver = "Jalis Ironhammer" And Story_FindByName("Jalis Ironhammer", 6000) = 0 And Story_FindByName("King Jalis", 6000) <> 0 Then $a_s_Giver = "King Jalis"
	Local $l_s_Accept = "0x" & Hex(Story_QuestDialog($a_i_Quest, 0x01), 6)
	Local $l_i_Map = Map_GetMapID()
	Local $l_i_Try
	For $l_i_Try = 1 To 3
		If Msn_ShouldStop() Then Return False
		If Map_GetMapID() <> $l_i_Map Then Return Story_HasQuest($a_i_Quest)
		Out("[Repeat] Asking " & $a_s_Giver & " for " & $a_s_Name & " (try " & $l_i_Try & " of 3).")
		Story_DialogName($a_s_Giver, $l_s_Accept)
		If Story_WaitHasQuest($a_i_Quest, 6000) Then
			Out("[Repeat] Got " & $a_s_Name & " from " & $a_s_Giver & ".")
			Return True
		EndIf
	Next
	Return False
EndFunc

; Travels to the quest giver's outpost by map travel and takes the quest there: REPEAT_DONE, REPEAT_UNAVAILABLE when the
; giver would not give it, or REPEAT_FAILED when the way there failed.
Func Repeat_TakeQuest($a_i_Quest, $a_s_Name)
	Local $l_i_Outpost = 0, $l_s_Outpost = "", $l_s_Giver = ""
	Local $l_i_Area = 0, $l_f_ExitX = 0, $l_f_ExitY = 0
	Switch $a_i_Quest
		Case $QUEST_BLOODSTONE
			$l_i_Outpost = $MAP_GADDS
			$l_s_Outpost = "Gadd's Encampment"
			$l_i_Area = $MSN_FB_SWAMP
			$l_f_ExitX = -9528
			$l_f_ExitY = -20315
			$l_s_Giver = "Inscription Stone"
		Case $QUEST_GOLEMANCER
			$l_i_Outpost = $MAP_RATA
			$l_s_Outpost = "Rata Sum"
			$l_i_Area = $MAP_MAGUS
			$l_f_ExitX = 16407
			$l_f_ExitY = 13739
			$l_s_Giver = "Blimm"
		Case $QUEST_GOLEM
			$l_i_Outpost = $MAP_RATA
			$l_s_Outpost = "Rata Sum"
			$l_s_Giver = "Mamp"
		Case $QUEST_CHARR
			$l_i_Outpost = $MAP_LONGEYE
			$l_s_Outpost = "Longeye's Ledge"
			$l_i_Area = $MAP_GROTHMAR
			$l_f_ExitX = -22051
			$l_f_ExitY = 12850
			$l_s_Giver = "Vanguard Helmet"
		Case $QUEST_WARBAND
			$l_i_Outpost = $MAP_DOOMLORE
			$l_s_Outpost = "Doomlore Shrine"
			$l_s_Giver = "Gron Fierceclaw"
		Case $QUEST_ASSAULT
			$l_i_Outpost = $MAP_DOOMLORE
			$l_s_Outpost = "Doomlore Shrine"
			$l_i_Area = $MAP_DALADA
			$l_f_ExitX = -15272
			$l_f_ExitY = 13607
			$l_s_Giver = "Roan Fierceheart"
		Case $QUEST_CURSE
			$l_i_Outpost = $MAP_SIFHALLA
			$l_s_Outpost = "Sifhalla"
			$l_s_Giver = "Sif Shadowhunter"
		Case $QUEST_BLOOD
			$l_i_Outpost = $MAP_SIFHALLA
			$l_s_Outpost = "Sifhalla"
			$l_i_Area = $MAP_JAGA
			$l_f_ExitX = 16690
			$l_f_ExitY = 22876
			$l_s_Giver = "Bear Spirit"
		Case $QUEST_GATE
			$l_i_Outpost = $MAP_OLAFSTEAD
			$l_s_Outpost = "Olafstead"
			$l_s_Giver = "Olaf Olafson"
		Case $QUEST_DEPTHS
			; King Jalis stands in Battledepths, just outside Central Transfer Chamber.
			$l_i_Outpost = Story_MapUnlocked($MAP_CTC) ? $MAP_CTC : $MAP_EOTN
			$l_s_Outpost = ($l_i_Outpost = $MAP_CTC) ? "Central Transfer Chamber" : "Eye of the North"
			$l_i_Area = $MAP_BATTLEDEPTHS
			$l_s_Giver = "Jalis Ironhammer"
		Case $QUEST_HEROES
			$l_i_Outpost = $MAP_CTC
			$l_s_Outpost = "Central Transfer Chamber"
			$l_s_Giver = "High Priest Alkar"
	EndSwitch
	If $l_i_Outpost = 0 Then Return $REPEAT_FAILED
	; A run paused on the way keeps going from where the party stands.
	Local $l_b_There = $l_i_Area <> 0 And Map_GetMapID() = $l_i_Area And Map_GetInstanceInfo("IsExplorable")
	If Not $l_b_There Then
		Out("[Repeat] Travelling to " & $l_s_Outpost & " for " & $a_s_Name & ".")
		If Not Story_Travel($l_i_Outpost, "Repeat: " & $a_s_Name) Then Return $REPEAT_FAILED
		If Not Story_PrepareParty("Repeat: " & $a_s_Name, $l_i_Outpost) Then Return $REPEAT_FAILED
		If $l_i_Area = $MAP_BATTLEDEPTHS Then
			If Not Repeat_ToBattledepths() Then Return $REPEAT_FAILED
		ElseIf $l_i_Area <> 0 Then
			If Not Story_Exit($l_f_ExitX, $l_f_ExitY, $l_i_Area) Then Return $REPEAT_FAILED
		EndIf
	EndIf
	Local $l_b_Way = True
	Local $l_f_GiverX = 0, $l_f_GiverY = 0
	Switch $a_i_Quest
		Case $QUEST_BLOODSTONE
			$l_b_Way = Repeat_Walk($g_a_RepeatToStone, "Sparkfly Swamp, to the Inscription Stone")
			$l_f_GiverX = $MSN_FB_STONE_X
			$l_f_GiverY = $MSN_FB_STONE_Y
		Case $QUEST_GOLEMANCER
			; Blimm gives the repeat at the entrance to Oola's lab, not at the Magus Stones start.
			Story_MoveTo($MSN_EGM_KREWE_X, $MSN_EGM_KREWE_Y, True)
			Story_DialogName("Experiment Krewe Member", "0x84")
			$l_b_Way = Repeat_Walk($g_a_MsnEgmToBlimm, "Magus Stones, to Blimm")
			$l_f_GiverX = $MSN_EGM_BLIMM_X
			$l_f_GiverY = $MSN_EGM_BLIMM_Y
		Case $QUEST_GOLEM
			$l_f_GiverX = $MSN_GL_MAMP_X
			$l_f_GiverY = $MSN_GL_MAMP_Y
		Case $QUEST_CHARR
			$l_b_Way = Repeat_Walk($g_a_RepeatToHelmet, "Grothmar Wardowns, to the Vanguard Helmet")
			$l_f_GiverX = $MSN_ATC_HELMET_X
			$l_f_GiverY = $MSN_ATC_HELMET_Y
		Case $QUEST_WARBAND
			$l_f_GiverX = $MSN_WB_GRON_X
			$l_f_GiverY = $MSN_WB_GRON_Y
		Case $QUEST_ASSAULT
			$l_b_Way = Repeat_Walk($g_a_MsnAsToRoan, "Dalada Uplands, to Roan Fierceheart")
			$l_f_GiverX = $MSN_AS_ROAN_X
			$l_f_GiverY = $MSN_AS_ROAN_Y
		Case $QUEST_CURSE
			$l_f_GiverX = $MSN_CN_SIF_X
			$l_f_GiverY = $MSN_CN_SIF_Y
		Case $QUEST_BLOOD
			$l_b_Way = Repeat_Walk($g_a_RepeatToAltar, "Jaga Moraine, to the Sacred Altar")
			; The Bear Spirit comes to the altar once it is taken.
			If $l_b_Way And Not Msn_BwSpiritHere() Then
				Story_MissionReady($a_s_Name)
				Msn_MissionStart()
				$l_b_Way = Msn_BwAltar(False)
				$g_b_Vanquisher_TransitOnly = False
			EndIf
			$l_f_GiverX = $MSN_BW_SPIRIT_X
			$l_f_GiverY = $MSN_BW_SPIRIT_Y
		Case $QUEST_GATE
			$l_f_GiverX = $MSN_GT_OLAF_TOWN_X
			$l_f_GiverY = $MSN_GT_OLAF_TOWN_Y
		Case $QUEST_DEPTHS
			Story_MissionReady($a_s_Name)
			Msn_MissionStart()
			Local $l_i_Last = UBound($g_a_MsnDdpToJalis) - 1
			$l_b_Way = Msn_MissionWalk($g_a_MsnDdpToJalis, Msn_NearestPoint($g_a_MsnDdpToJalis, 0, $l_i_Last), $l_i_Last, "To King Jalis")
			$g_b_Vanquisher_TransitOnly = False
			$l_f_GiverX = $MSN_DDP_JALIS_X
			$l_f_GiverY = $MSN_DDP_JALIS_Y
		Case $QUEST_HEROES
			If Agent_GetDistanceToXY($MSN_ATFH_ALKAR_X, $MSN_ATFH_ALKAR_Y) > 800 Then
				If Msn_HsPathDist($g_a_MsnAtfhOutToAlkar) < Msn_HsPathDist($g_a_MsnAtfhToAlkar) Then
					$l_b_Way = Msn_DdpOutpostWalk($g_a_MsnAtfhOutToAlkar)
				Else
					$l_b_Way = Msn_DdpOutpostWalk($g_a_MsnAtfhToAlkar)
				EndIf
			EndIf
			$l_f_GiverX = $MSN_ATFH_ALKAR_X
			$l_f_GiverY = $MSN_ATFH_ALKAR_Y
	EndSwitch
	If Not $l_b_Way Or Msn_ShouldStop() Then Return $REPEAT_FAILED
	If Repeat_AskQuest($a_i_Quest, $a_s_Name, $l_s_Giver, $l_f_GiverX, $l_f_GiverY) Then Return $REPEAT_DONE
	If Msn_ShouldStop() Then Return $REPEAT_FAILED
	; The giver was reached and still did not give it: this character has not finished the quest yet.
	Return $REPEAT_UNAVAILABLE
EndFunc

; Out of Central Transfer Chamber into Battledepths, or the long way through Ice Cliff Chasms.
Func Repeat_ToBattledepths()
	If Map_GetMapID() = $MAP_CTC Then
		Story_MissionReady("Destruction's Depths")
		Local $l_b_Out = Msn_DdpOutpostWalk($g_a_MsnDdpCtcToOut) And Msn_AtcWalkInto($g_a_MsnDdpCtcOut, $MAP_BATTLEDEPTHS)
		$g_b_Vanquisher_TransitOnly = False
		If $l_b_Out Then
			Sleep(2000)
			Return Story_WaitReady()
		EndIf
		If Msn_ShouldStop() Then Return False
	EndIf
	Local $l_b_Long = Msn_HsToBattledepths(1, "Destruction's Depths")
	$g_b_Vanquisher_TransitOnly = False
	Return $l_b_Long
EndFunc
