#include-once

; Travel, movement, combat, dialog, party, and quest helpers.
; Out() comes from the imported vanquish engine, which writes the story log.

Func Story_LogCallback($a_s_Message, $a_i_MsgType = 0, $a_s_Author = "")
	#forceref $a_i_MsgType, $a_s_Author
	If $g_h_LogEdit = 0 Then Return
	Local $l_s_Now = GUICtrlRead($g_h_LogEdit)
	GUICtrlSetData($g_h_LogEdit, $l_s_Now & $a_s_Message & @CRLF)
	_GUICtrlEdit_Scroll($g_h_LogEdit, $SB_SCROLLCARET)
	If $g_b_RepeatMode And $g_h_RepeatLast <> 0 Then GUICtrlSetData($g_h_RepeatLast, $a_s_Message)
EndFunc

Func Story_NormName($a_s_Name)
	Local $l_i_Nul = StringInStr($a_s_Name, Chr(0))
	If $l_i_Nul > 0 Then $a_s_Name = StringLeft($a_s_Name, $l_i_Nul - 1)
	Return StringStripWS($a_s_Name, 3)
EndFunc

Func Story_Fold($a_s_Name)
	$a_s_Name = StringLower(Story_NormName($a_s_Name))
	$a_s_Name = StringReplace($a_s_Name, ".", "")
	$a_s_Name = StringReplace($a_s_Name, "'", "")
	$a_s_Name = StringReplace($a_s_Name, " ", "")
	$a_s_Name = StringReplace($a_s_Name, "-", "")
	Return $a_s_Name
EndFunc

Func Story_IsWine()
	DllCall("ntdll.dll", "ptr", "wine_get_version")
	Return @error = 0
EndFunc

Func Story_EnsureAdmin()
	If Story_IsWine() Or IsAdmin() Then Return
	Local $l_i_Arg
	For $l_i_Arg = 1 To $CmdLine[0]
		If $CmdLine[$l_i_Arg] = "-elevated" Then
			MsgBox(16, "Eye of the North Story Runner", "Windows needs this script to run as administrator so it can read Guild Wars.")
			Exit
		EndIf
	Next
	Local $l_s_Args = ""
	If Not @Compiled Then $l_s_Args = '"' & @ScriptFullPath & '"'
	For $l_i_Arg = 1 To $CmdLine[0]
		Local $l_s_One = $CmdLine[$l_i_Arg]
		If StringInStr($l_s_One, " ") Or $l_s_One = "" Then $l_s_One = '"' & $l_s_One & '"'
		If $l_s_Args <> "" Then $l_s_Args &= " "
		$l_s_Args &= $l_s_One
	Next
	If $l_s_Args <> "" Then $l_s_Args &= " "
	$l_s_Args &= "-elevated"
	ShellExecute(@AutoItExe, $l_s_Args, @ScriptDir, "runas")
	Exit
EndFunc

Func Story_WaitMs($a_i_Ms)
	Local $l_h = TimerInit()
	While TimerDiff($l_h) < $a_i_Ms
		If $g_b_StoryPaused Then Return False
		Story_SkipCinematic()
		If Story_ShouldFight() Then Story_CombatTick()
		Sleep(100)
	WEnd
	Return True
EndFunc

Func Story_PlayingCinematic()
	If Map_GetInstanceInfo("IsLoading") Then Return False
	Local $l_p = Game_GetGameInfo("Cinematic")
	If $l_p = 0 Then Return False
	If Memory_Read($l_p) = 0 And Memory_Read($l_p + 0x4) = 0 Then Return False
	Return True
EndFunc

Func Story_ClientGone()
	Return $g_i_ProcessID <> 0 And Not ProcessExists($g_i_ProcessID)
EndFunc

Func Story_SkipCinematic()
	If Story_ClientGone() Then Return False
	If Not Story_PlayingCinematic() Then
		$g_b_CinematicLogged = False
		Return False
	EndIf
	If $g_h_CinematicSkip <> 0 And TimerDiff($g_h_CinematicSkip) < 250 Then Return True
	Cinematic_SkipCinematic()
	$g_h_CinematicSkip = TimerInit()
	If Not $g_b_CinematicLogged Then
		Out("[Move] Skipping cinematic")
		$g_b_CinematicLogged = True
	EndIf
	Return True
EndFunc

Func Story_WaitCinematic($a_i_Start = 8000, $a_i_Play = 180000)
	Local $l_h = TimerInit()
	Local $l_b_Saw = False
	While TimerDiff($l_h) < $a_i_Start
		If $g_b_StoryPaused Then Return False
		If Story_ClientGone() Then Return False
		If Story_PlayingCinematic() Or Map_GetInstanceInfo("IsLoading") Then
			$l_b_Saw = True
			ExitLoop
		EndIf
		Sleep(150)
	WEnd
	If Not $l_b_Saw Then Return True
	$l_h = TimerInit()
	While Story_PlayingCinematic() Or Map_GetInstanceInfo("IsLoading")
		If $g_b_StoryPaused Then Return False
		If Story_ClientGone() Then Return False
		If TimerDiff($l_h) > $a_i_Play Then
			Out("[Move] Cinematic skip timed out")
			Return False
		EndIf
		Story_SkipCinematic()
		Sleep(200)
	WEnd
	Return Story_WaitReady()
EndFunc

Func Story_OnCinematicMap()
	Local $l_i_Map = Map_GetMapID()
	If $l_i_Map >= 679 And $l_i_Map <= 685 Then Return True
	Return $l_i_Map = 689 Or $l_i_Map = 694
EndFunc

; Skips cinematics, including the ones played on a map of their own, until the game has been quiet for $a_i_Quiet ms.
Func Story_SettleCinematics($a_i_Quiet = 3000, $a_i_Play = 180000)
	Local $l_h = TimerInit()
	Local $l_h_Quiet = TimerInit()
	While TimerDiff($l_h) < $a_i_Play
		If $g_b_StoryPaused Or Story_ClientGone() Then Return False
		If Story_PlayingCinematic() Or Map_GetInstanceInfo("IsLoading") Or Story_OnCinematicMap() Or Agent_GetAgentPtr(-2) = 0 Then
			If Story_PlayingCinematic() Then
				Story_SkipCinematic()
			ElseIf Story_OnCinematicMap() And Not Map_GetInstanceInfo("IsLoading") Then
				Cinematic_SkipCinematic()
			EndIf
			$l_h_Quiet = TimerInit()
		ElseIf TimerDiff($l_h_Quiet) >= $a_i_Quiet Then
			Return Story_WaitReady()
		EndIf
		Sleep(250)
	WEnd
	Out("[Move] Cinematic skip timed out on map " & Map_GetMapID())
	Return False
EndFunc

Func Story_WaitReady($a_i_Timeout = 45000)
	Local $l_h = TimerInit()
	While TimerDiff($l_h) < $a_i_Timeout
		If $g_b_StoryPaused Then Return False
		If Story_ClientGone() Then Return False
		Story_SkipCinematic()
		If Not Map_GetInstanceInfo("IsLoading") And Map_GetMapID() <> 0 And Agent_GetAgentPtr(-2) <> 0 Then
			Sleep(400)
			If Not Map_GetInstanceInfo("IsLoading") And Map_GetMapID() <> 0 And Agent_GetAgentPtr(-2) <> 0 Then
				; A load can still report 0, 0. Walking from that position joins the wrong part of a route.
				Local $l_h_Pos = TimerInit()
				While Abs(Agent_GetAgentInfo(-2, "X")) < 1 And Abs(Agent_GetAgentInfo(-2, "Y")) < 1 And TimerDiff($l_h_Pos) < 8000
					If $g_b_StoryPaused Or Story_ClientGone() Then Return False
					Sleep(200)
				WEnd
				Return True
			EndIf
		EndIf
		Sleep(200)
	WEnd
	If Story_ClientGone() Then Return False
	Return Not Map_GetInstanceInfo("IsLoading") And Map_GetMapID() <> 0
EndFunc

Func Story_WaitMap($a_i_Map, $a_i_Timeout = 45000)
	Local $l_i_Want = Story_ResolveMap($a_i_Map)
	Local $l_h = TimerInit()
	While TimerDiff($l_h) < $a_i_Timeout
		If $g_b_StoryPaused Then Return False
		If Story_ClientGone() Then Return False
		Story_SkipCinematic()
		If Story_MapMatches(Map_GetMapID(), $l_i_Want) And Not Map_GetInstanceInfo("IsLoading") Then Return Story_WaitReady()
		Sleep(200)
	WEnd
	Out("[Move] Timed out waiting for map " & $a_i_Map & " (still " & Map_GetMapID() & ")")
	Return Story_MapMatches(Map_GetMapID(), $l_i_Want)
EndFunc

Func Story_MapMatches($a_i_Have, $a_i_Want)
	If $a_i_Have = $a_i_Want Then Return True
	If Story_IsEotn($a_i_Have) And Story_IsEotn($a_i_Want) Then Return True
	If Story_IsLionsArch($a_i_Have) And Story_IsLionsArch($a_i_Want) Then Return True
	If Story_IsKamadan($a_i_Have) And Story_IsKamadan($a_i_Want) Then Return True
	Return False
EndFunc

Func Story_IsEotn($a_i_Map = -1)
	If $a_i_Map < 0 Then $a_i_Map = Map_GetMapID()
	Return $a_i_Map = $MAP_EOTN Or $a_i_Map = $MAP_EOTN_EVENT
EndFunc

Func Story_IsLionsArch($a_i_Map = -1)
	If $a_i_Map < 0 Then $a_i_Map = Map_GetMapID()
	Return $a_i_Map = $MAP_LIONS_ARCH Or $a_i_Map = $MAP_LIONS_ARCH_WINTERSDAY
EndFunc

Func Story_IsKamadan($a_i_Map = -1)
	If $a_i_Map < 0 Then $a_i_Map = Map_GetMapID()
	Return $a_i_Map = $MAP_KAMADAN Or ($a_i_Map >= $MAP_KAMADAN_HALLOWEEN And $a_i_Map <= $MAP_KAMADAN_NEW_YEAR)
EndFunc

Func Story_ResolveMap($a_i_Map)
	If $a_i_Map = $MAP_EOTN Or $a_i_Map = $MAP_EOTN_EVENT Then
		If Story_IsEotn() Then Return Map_GetMapID()
		If Map_IsMapUnlocked($MAP_EOTN_EVENT) Then Return $MAP_EOTN_EVENT
		Return $MAP_EOTN
	EndIf
	If $a_i_Map = $MAP_LIONS_ARCH Or $a_i_Map = $MAP_LIONS_ARCH_WINTERSDAY Then
		If Story_IsLionsArch() Then Return Map_GetMapID()
		If Map_IsMapUnlocked($MAP_LIONS_ARCH_WINTERSDAY) Then Return $MAP_LIONS_ARCH_WINTERSDAY
		Return $MAP_LIONS_ARCH
	EndIf
	If Story_IsKamadan($a_i_Map) Then
		If Story_IsKamadan() Then Return Map_GetMapID()
		Local $l_i_Event
		For $l_i_Event = $MAP_KAMADAN_HALLOWEEN To $MAP_KAMADAN_NEW_YEAR
			If Map_IsMapUnlocked($l_i_Event) Then Return $l_i_Event
		Next
		Return $MAP_KAMADAN
	EndIf
	Return $a_i_Map
EndFunc

Func Story_MapUnlocked($a_i_Map)
	$a_i_Map = Story_ResolveMap($a_i_Map)
	If Map_IsMapUnlocked($a_i_Map) Then Return True
	If $a_i_Map = $MAP_EOTN And Map_IsMapUnlocked($MAP_EOTN_EVENT) Then Return True
	If $a_i_Map = $MAP_LIONS_ARCH And Map_IsMapUnlocked($MAP_LIONS_ARCH_WINTERSDAY) Then Return True
	If Story_IsKamadan($a_i_Map) And Map_IsMapUnlocked($MAP_KAMADAN) Then Return True
	Return False
EndFunc

Func Story_ShouldFight()
	If $g_b_StoryFlee Then Return False
	If $g_i_StoryFleeQuest <> 0 And Story_HasQuest($g_i_StoryFleeQuest) Then Return False
	If Map_GetInstanceInfo("IsLoading") Then Return False
	If Map_GetInstanceInfo("IsOutpost") Then Return False
	Return True
EndFunc

Func Story_EnsureCombat()
	If Not Story_ShouldFight() Then
		$g_b_SkillCacheReady = False
		Return True
	EndIf
	Local $l_i_Map = Map_GetMapID()
	If $g_b_SkillCacheReady And $g_i_SkillCacheMap = $l_i_Map Then Return True
	Local $l_b_Cached = False
	If Map_GetInstanceInfo("IsExplorable") Then
		$l_b_Cached = Cache_SkillBar()
	Else
		UAI_CacheSkillBar()
		$l_b_Cached = True
	EndIf
	If $l_b_Cached Then
		$g_b_SkillCacheReady = True
		$g_i_SkillCacheMap = $l_i_Map
		Return True
	EndIf
	Return False
EndFunc

Func Story_CombatTick()
	If Not Story_ShouldFight() Then Return
	If Agent_GetAgentInfo(-2, "IsDead") Then Return
	Story_EnsureCombat()
	Cons_Tick()
	Local $l_f_X = Agent_GetAgentInfo(-2, "X")
	Local $l_f_Y = Agent_GetAgentInfo(-2, "Y")
	Local $l_i_Foes = Story_EnemyCount(1250)
	; A foe the fight leaves at once is not logged again on every tick.
	If $l_i_Foes = 0 Or ($g_h_StoryFightQuiet <> 0 And TimerDiff($g_h_StoryFightQuiet) < 5000) Then
		UAI_Fight($l_f_X, $l_f_Y, 1250, 3500)
		Return
	EndIf
	Out("[Combat] Fight started against " & $l_i_Foes & " foes at " & Round($l_f_X) & ", " & Round($l_f_Y) & ".")
	Local $l_h = TimerInit()
	UAI_Fight($l_f_X, $l_f_Y, 1250, 3500)
	Out("[Combat] Fight ended after " & Round(TimerDiff($l_h) / 1000) & " s at " & Round(Agent_GetAgentInfo(-2, "X")) & ", " & Round(Agent_GetAgentInfo(-2, "Y")) & ".")
	$g_h_StoryFightQuiet = 0
	If TimerDiff($l_h) < 1000 Then $g_h_StoryFightQuiet = TimerInit()
EndFunc

Func Story_EnsurePathfinder()
	If $g_b_PathfinderReady Then Return True
	If $g_b_PathfinderFailed Then Return False
	If $DLL_PATH = "" Then $DLL_PATH = @ScriptDir & "\..\..\API\Plugins\Pathfinder\GWPathfinder.dll"
	Local $l_s_Dir = StringRegExpReplace($DLL_PATH, "\\[^\\]+$", "")
	If Not FileExists($DLL_PATH) Then
		$g_b_PathfinderFailed = True
		Out("[Move] Pathfinder DLL is not next to the API. Walking recorded points directly.")
		Return False
	EndIf
	If Not FileExists($l_s_Dir & "\maps") Then
		$g_b_PathfinderFailed = True
		Out("[Move] Pathfinder maps are missing. Walking recorded points directly.")
		Return False
	EndIf
	; Pathfinder_Initialize is skipped. Its update check can delete the maps already installed.
	Local $l_h_Dll = $g_hPathfinderDLL
	If $l_h_Dll = 0 Or $l_h_Dll = -1 Then $l_h_Dll = DllOpen($DLL_PATH)
	If $l_h_Dll = -1 Then
		$g_b_PathfinderFailed = True
		Out("[Move] Pathfinder did not open. Walking recorded points directly.")
		Return False
	EndIf
	Local $l_av_Init = DllCall($l_h_Dll, "int:cdecl", "Initialize")
	If @error Or Not IsArray($l_av_Init) Or $l_av_Init[0] = 0 Then
		$g_b_PathfinderFailed = True
		Out("[Move] Pathfinder did not start. Walking recorded points directly.")
		Return False
	EndIf
	$g_hPathfinderDLL = $l_h_Dll
	$g_bPathfinder_Debug = False
	$g_b_PathfinderReady = True
	Out("[Move] Pathfinder is ready")
	Return True
EndFunc

Func Story_PathfinderMapReady()
	If Not Story_EnsurePathfinder() Then Return False
	Local $l_i_Type = Map_GetInstanceInfo("Type")
	If $l_i_Type <> 0 And $l_i_Type <> 1 Then Return False
	Return Pathfinder_IsMapAvailable(Map_GetMapID(), $l_i_Type)
EndFunc

; Path from here to (X, Y). 0 so the caller walks the recorded point.
; Pathfinder_FindPath is not called. That call stopped the run on map 641 before any move was sent.
Func Story_FindPath($a_f_X, $a_f_Y)
	#forceref $a_f_X, $a_f_Y
	If $g_i_StoryPathMap <> Map_GetMapID() Then
		$g_i_StoryPathMap = Map_GetMapID()
		Out("[Move] Walking recorded points on map " & $g_i_StoryPathMap & ".")
	EndIf
	Return 0
EndFunc

Func Story_PathLayer($a_v_Layer)
	If $a_v_Layer = "" Or Number($a_v_Layer) < 0 Then Return Agent_GetAgentInfo(-2, "Plane")
	Return Number($a_v_Layer)
EndFunc

; True while the client is in a map and the controlled character can be read.
Func Story_ClientReady()
	If Story_ClientGone() Then Return False
	If Map_GetInstanceInfo("IsLoading") Then Return False
	If Map_GetMapID() = 0 Then Return False
	If Agent_GetAgentPtr(-2) = 0 Then Return False
	Return True
EndFunc

; Sends a move with Map_Move. The layer write is left unused: a plane value the client rejects leaves the character standing.
Func Story_SendMove($a_f_X, $a_f_Y, $a_i_Layer)
	#forceref $a_i_Layer
	If Not Story_ClientReady() Then Return
	Map_Move($a_f_X, $a_f_Y, 0)
	Sleep(200)
EndFunc

; Walks the Pathfinder points to (X, Y), on each point's layer. False when there is no path or the walk stalls.
Func Story_WalkPath($a_f_X, $a_f_Y, $a_b_Combat)
	Local $l_a_Path = Story_FindPath($a_f_X, $a_f_Y)
	If Not IsArray($l_a_Path) Then Return False
	Local $l_i_Start = Map_GetMapID()
	Local $l_h = TimerInit()
	Local $l_i_Idx = 0
	Local $l_i_Stuck = 0
	Local $l_f_Last = 999999
	Local $l_b_Repathed = False
	Local $l_f_FromX = Agent_GetAgentInfo(-2, "X")
	Local $l_f_FromY = Agent_GetAgentInfo(-2, "Y")
	While TimerDiff($l_h) < 180000
		If $g_b_StoryPaused Then Return False
		Story_SkipCinematic()
		If Not Story_ClientReady() Then
			If Map_GetInstanceInfo("IsLoading") And Story_WaitReady() And Map_GetMapID() <> $l_i_Start Then Return True
			If Not Story_ClientReady() Then Return False
		EndIf
		If Map_GetMapID() <> $l_i_Start Then Return True
		If Story_IsWiped() Then Return False
		If Agent_GetDistanceToXY($a_f_X, $a_f_Y) < $STORY_ARRIVE Then Return True
		; Still on the starting spot: let the direct walk take over instead of waiting out the Pathfinder route.
		If TimerDiff($l_h) > 8000 Then
			Local $l_f_Drift = Sqrt((Agent_GetAgentInfo(-2, "X") - $l_f_FromX) ^ 2 + (Agent_GetAgentInfo(-2, "Y") - $l_f_FromY) ^ 2)
			If $l_f_Drift < 80 Then
				Out("[Move] Pathfinder walk stayed at " & Round($l_f_FromX) & ", " & Round($l_f_FromY) & ". Walking the point directly.")
				Return False
			EndIf
		EndIf
		If $a_b_Combat And Story_ShouldFight() And Story_EnemyNear(1250) Then
			Story_CombatTick()
			If Agent_GetDistanceToXY($a_f_X, $a_f_Y) < $STORY_ARRIVE Then Return True
			$l_a_Path = Story_FindPath($a_f_X, $a_f_Y)
			If Not IsArray($l_a_Path) Then Return False
			$l_i_Idx = 0
		EndIf
		While $l_i_Idx < UBound($l_a_Path) - 1 And Agent_GetDistanceToXY($l_a_Path[$l_i_Idx][0], $l_a_Path[$l_i_Idx][1]) < 220
			$l_i_Idx += 1
		WEnd
		Local $l_f_GoX = $a_f_X
		Local $l_f_GoY = $a_f_Y
		Local $l_i_Layer = Agent_GetAgentInfo(-2, "Plane")
		If $l_i_Idx < UBound($l_a_Path) Then
			$l_f_GoX = $l_a_Path[$l_i_Idx][0]
			$l_f_GoY = $l_a_Path[$l_i_Idx][1]
			$l_i_Layer = Story_PathLayer($l_a_Path[$l_i_Idx][2])
		EndIf
		Story_SendMove($l_f_GoX, $l_f_GoY, $l_i_Layer)
		Local $l_f_Now = Agent_GetDistanceToXY($a_f_X, $a_f_Y)
		If $l_f_Now > $l_f_Last - 25 Then
			$l_i_Stuck += 1
		Else
			$l_i_Stuck = 0
		EndIf
		$l_f_Last = $l_f_Now
		If $l_i_Stuck >= 10 Then
			If $l_b_Repathed Then Return Agent_GetDistanceToXY($a_f_X, $a_f_Y) < ($STORY_ARRIVE + 80)
			$l_a_Path = Story_FindPath($a_f_X, $a_f_Y)
			If Not IsArray($l_a_Path) Then Return False
			$l_i_Idx = 0
			$l_i_Stuck = 0
			$l_b_Repathed = True
		EndIf
	WEnd
	Return Agent_GetDistanceToXY($a_f_X, $a_f_Y) < ($STORY_ARRIVE + 80) Or Map_GetMapID() <> $l_i_Start
EndFunc

; $a_b_Route: a recorded waypoint with more moves after it, held in $g_a_StoryAhead.
Func Story_MoveDirect($a_f_X, $a_f_Y, $a_i_Timeout = 90000, $a_b_Route = False)
	Local $l_i_Start = Map_GetMapID()
	Local $l_i_Arrive = $STORY_ARRIVE
	If $a_b_Route Then $l_i_Arrive = $g_i_StoryArrive
	Local $l_h_Sent = 0
	Local $l_h = TimerInit()
	Local $l_f_Last = 999999
	Local $l_i_Stuck = 0
	Local $l_f_FromX = Agent_GetAgentInfo(-2, "X")
	Local $l_f_FromY = Agent_GetAgentInfo(-2, "Y")
	Local $l_h_Note = TimerInit()
	Local $l_i_Nudges = 0
	Local $l_f_Best = 999999
	While TimerDiff($l_h) < $a_i_Timeout
		If $g_b_StoryPaused Then Return False
		Story_SkipCinematic()
		If Story_ClientGone() Then Return False
		If Map_GetInstanceInfo("IsLoading") Then
			If Not Story_WaitReady() Then Return False
			If Map_GetMapID() <> $l_i_Start Then Return True
			ContinueLoop
		EndIf
		If Map_GetMapID() = 0 Then Return False
		If Map_GetMapID() <> $l_i_Start Then Return True
		If Story_IsWiped() Then Return False
		If Agent_GetDistanceToXY($a_f_X, $a_f_Y) < $l_i_Arrive Then Return True
		Local $l_b_Away = False
		Cons_Tick()
		If Story_ShouldFight() And Story_EnemyNear(1100) Then
			Local $l_h_Fight = TimerInit()
			Story_CombatTick()
			; A fight that ends at once leaves the timeout running, so an ignored foe cannot hold the walk forever.
			If TimerDiff($l_h_Fight) >= 1000 Then
				$l_b_Away = True
			Else
				$l_h_Sent = 0
			EndIf
		Else
			If Story_PickGold() Then $l_h_Sent = 0
			If Story_TakeNearbyNornBlessing() Then $l_b_Away = True
		EndIf
		If $l_b_Away Then
			If Map_GetMapID() <> $l_i_Start Then Return True
			If $a_b_Route Then
				$g_i_StoryAheadSkip = Story_AheadPoint()
				If $g_i_StoryAheadSkip > 0 Then Return True
			EndIf
			If Agent_GetDistanceToXY($a_f_X, $a_f_Y) < $l_i_Arrive Then Return True
			$l_h = TimerInit()
			$l_f_Last = 999999
			$l_f_Best = 999999
			$l_i_Stuck = 0
			$l_i_Nudges = 0
			$l_h_Sent = 0
		EndIf
		If $a_b_Route And $g_b_StoryEscort And Story_WaitForEgil() Then
			$l_h = TimerInit()
			$l_f_Last = 999999
			$l_i_Stuck = 0
			$l_h_Sent = 0
			ContinueLoop
		EndIf
		Local $l_i_Plane = Agent_GetAgentInfo(-2, "Plane")
		If $l_h_Sent <> 0 And TimerDiff($l_h_Sent) < $STORY_RESEND_MS And $l_i_Stuck < 3 And Agent_GetAgentInfo(-2, "IsMoving") Then
			Sleep(200)
		Else
			Story_SendMove($a_f_X, $a_f_Y, $l_i_Plane)
			$l_h_Sent = TimerInit()
		EndIf
		If TimerDiff($l_h_Note) > 5000 Then
			$l_h_Note = TimerInit()
			Local $l_f_Drift = Sqrt((Agent_GetAgentInfo(-2, "X") - $l_f_FromX) ^ 2 + (Agent_GetAgentInfo(-2, "Y") - $l_f_FromY) ^ 2)
			If $l_f_Drift < 20 Then
				Out("[Move] Still at " & Round($l_f_FromX) & ", " & Round($l_f_FromY) & " after the move to " & Round($a_f_X) & ", " & Round($a_f_Y) & ". Moving " & Agent_GetAgentInfo(-2, "IsMoving") & ", move vector " & Round(Agent_GetAgentInfo(-2, "MoveX")) & ", " & Round(Agent_GetAgentInfo(-2, "MoveY")) & ".")
			Else
				Out("[Move] Now at " & Round(Agent_GetAgentInfo(-2, "X")) & ", " & Round(Agent_GetAgentInfo(-2, "Y")) & ".")
			EndIf
		EndIf
		Local $l_f_Now = Agent_GetDistanceToXY($a_f_X, $a_f_Y)
		If $l_f_Now > $l_f_Last - 30 Then
			$l_i_Stuck += 1
		Else
			$l_i_Stuck = 0
		EndIf
		If $l_f_Now < $l_f_Best - 30 Then
			$l_f_Best = $l_f_Now
			$l_i_Nudges = 0
		EndIf
		$l_f_Last = $l_f_Now
		If $l_i_Stuck >= 12 Then
			$l_i_Nudges += 1
			Out("[Move] Walk stalled at " & Round(Agent_GetAgentInfo(-2, "X")) & ", " & Round(Agent_GetAgentInfo(-2, "Y")) & ", still " & Round($l_f_Now) & " from " & Round($a_f_X) & ", " & Round($a_f_Y) & ".")
			If $l_i_Nudges >= 3 Then Return False
			Story_SendMove($a_f_X + Random(-180, 180), $a_f_Y + Random(-180, 180), 0)
			Sleep(300)
			$l_i_Stuck = 0
			$l_h_Sent = 0
		EndIf
	WEnd
	Return Agent_GetDistanceToXY($a_f_X, $a_f_Y) < $l_i_Arrive Or Map_GetMapID() <> $l_i_Start
EndFunc

; How near an intermediate waypoint is handed on. Sharp turns and short legs keep the usual distance.
Func Story_PassDistance()
	If $g_i_StoryAheadCount < 2 Then Return $STORY_ARRIVE
	Local $l_f_X = $g_a_StoryAhead[0][0], $l_f_Y = $g_a_StoryAhead[0][1]
	Local $l_f_InX = $l_f_X - Agent_GetAgentInfo(-2, "X"), $l_f_InY = $l_f_Y - Agent_GetAgentInfo(-2, "Y")
	Local $l_f_OutX = $g_a_StoryAhead[1][0] - $l_f_X, $l_f_OutY = $g_a_StoryAhead[1][1] - $l_f_Y
	Local $l_f_In = Sqrt($l_f_InX ^ 2 + $l_f_InY ^ 2), $l_f_Out = Sqrt($l_f_OutX ^ 2 + $l_f_OutY ^ 2)
	If $l_f_Out < $STORY_PASS Then Return $STORY_ARRIVE
	If $l_f_In < 1 Then Return $STORY_PASS
	If ($l_f_InX * $l_f_OutX + $l_f_InY * $l_f_OutY) / ($l_f_In * $l_f_Out) < 0.5 Then Return $STORY_ARRIVE
	Return $STORY_PASS
EndFunc

; The nearest later waypoint of $g_a_StoryAhead, when it is nearer than the one being walked. 0 to stay on it.
; Only a short way along the route is looked at, and the look stops where the route turns back.
Func Story_AheadPoint()
	If $g_i_StoryAheadCount < 2 Then Return 0
	Local $l_i_Best = 0
	Local $l_f_Best = Agent_GetDistanceToXY($g_a_StoryAhead[0][0], $g_a_StoryAhead[0][1])
	Local $l_f_Along = 0
	Local $i
	For $i = 1 To $g_i_StoryAheadCount - 1
		$l_f_Along += Sqrt(($g_a_StoryAhead[$i][0] - $g_a_StoryAhead[$i - 1][0]) ^ 2 + ($g_a_StoryAhead[$i][1] - $g_a_StoryAhead[$i - 1][1]) ^ 2)
		If $l_f_Along > $STORY_AHEAD_DIST Then ExitLoop
		Local $l_f_Straight = Sqrt(($g_a_StoryAhead[$i][0] - $g_a_StoryAhead[0][0]) ^ 2 + ($g_a_StoryAhead[$i][1] - $g_a_StoryAhead[0][1]) ^ 2)
		If $l_f_Along > $l_f_Straight * 1.5 + 200 Then ExitLoop
		Local $l_f_Dist = Agent_GetDistanceToXY($g_a_StoryAhead[$i][0], $g_a_StoryAhead[$i][1])
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	If $l_i_Best > 0 Then Out("[Move] Skipping ahead to " & Round($g_a_StoryAhead[$l_i_Best][0]) & ", " & Round($g_a_StoryAhead[$l_i_Best][1]) & ".")
	Return $l_i_Best
EndFunc

; Stands a few seconds for Egil Fireteller when he has fallen far behind. True when it waited.
Func Story_WaitForEgil()
	If $g_h_StoryEscortWaited <> 0 And TimerDiff($g_h_StoryEscortWaited) < $STORY_EGIL_AGAIN_MS Then Return False
	Local $l_i_Egil = Story_EgilId()
	If $l_i_Egil = 0 Or Agent_GetAgentInfo($l_i_Egil, "IsDead") Then Return False
	Local $l_f_Dist = Agent_GetDistance($l_i_Egil)
	If $l_f_Dist < $STORY_EGIL_BEHIND Then Return False
	Out("[Move] Egil Fireteller is " & Round($l_f_Dist) & " behind. Waiting for him.")
	Agent_CancelAction()
	Local $l_h = TimerInit()
	While TimerDiff($l_h) < $STORY_EGIL_WAIT_MS
		If $g_b_StoryPaused Or Story_ClientGone() Or Story_IsWiped() Then ExitLoop
		If Agent_GetAgentPtr($l_i_Egil) = 0 Or Agent_GetDistance($l_i_Egil) < $STORY_EGIL_NEAR Then ExitLoop
		If Story_ShouldFight() And Story_EnemyNear(1100) Then ExitLoop
		Sleep(200)
	WEnd
	$g_h_StoryEscortWaited = TimerInit()
	Return True
EndFunc

; $a_b_Route: a recorded waypoint, with the moves after it in $g_a_StoryAhead.
Func Story_MoveTo($a_f_X, $a_f_Y, $a_b_Combat = True, $a_b_Route = False)
	If $g_b_StoryPaused Then Return False
	If Not Story_ClientReady() Then
		If Not Story_WaitReady() Then Return False
	EndIf
	If Not Story_ClientReady() Then Return False
	If Story_IsWiped() Then Return False
	Local $l_i_Start = Map_GetMapID()
	Local $l_b_Pass = $a_b_Route And $g_i_StoryAheadCount > 1
	Local $l_b_Keep = $l_b_Pass Or ($a_b_Route And $g_b_StoryPassed)
	If $a_b_Route Then $g_b_StoryPassed = False
	Local $l_i_Arrive = $STORY_ARRIVE
	If $a_b_Route Then
		$g_i_StoryArrive = Story_PassDistance()
		$l_i_Arrive = $g_i_StoryArrive
	EndIf
	If Agent_GetDistanceToXY($a_f_X, $a_f_Y) < $l_i_Arrive Then
		If $l_b_Pass Then $g_b_StoryPassed = True
		Return True
	EndIf
	Out("[Move] Walking to " & Round($a_f_X) & ", " & Round($a_f_Y) & " from " & Round(Agent_GetAgentInfo(-2, "X")) & ", " & Round(Agent_GetAgentInfo(-2, "Y")) & " on map " & $l_i_Start & ".")
	If Not ($l_b_Keep And Agent_GetAgentInfo(-2, "IsMoving")) Then Agent_CancelAction()
	If Story_ShouldFight() Then
		$a_b_Combat = True
		Story_EnsureCombat()
	Else
		$a_b_Combat = False
	EndIf

	; Pathfinder FindPath did not return on map 641, so the recorded point is walked first.
	Local $l_b_Ok = Story_MoveDirect($a_f_X, $a_f_Y, 90000, $a_b_Route)
	If Map_GetMapID() <> $l_i_Start Then Return True
	If $a_b_Route And $g_i_StoryAheadSkip > 0 Then Return True
	If Agent_GetDistanceToXY($a_f_X, $a_f_Y) < $l_i_Arrive Then
		Story_PickGold()
		If $l_b_Pass Then $g_b_StoryPassed = True
		Return True
	EndIf
	If $a_b_Combat Then Story_CombatTick()
	Story_PickGold()
	Return $l_b_Ok And Agent_GetDistanceToXY($a_f_X, $a_f_Y) < ($STORY_ARRIVE + 80)
EndFunc

; Gold coins on the ground in an explorable. Left alone in an outpost, and when the character already carries 99k.
Func Story_PickGold()
	If $g_b_StoryPaused Or $g_b_StoryFlee Then Return
	If Not Map_GetInstanceInfo("IsExplorable") Then Return
	If Story_IsWiped() Or Agent_GetAgentInfo(-2, "IsDead") Then Return
	If Story_EnemyNear(1100) Then Return
	If Number(Item_GetInventoryInfo("GoldCharacter")) >= 99000 Then Return
	Local $l_i_Up = Map_GetInstanceUpTime()
	If Map_GetMapID() <> $g_i_StoryGoldMap Or $l_i_Up < $g_i_StoryGoldUp Then
		$g_i_StoryGoldMap = Map_GetMapID()
		ReDim $g_ai_StoryGoldFailed[0]
	EndIf
	$g_i_StoryGoldUp = $l_i_Up
	Local $l_a_Items = Item_GetItemArray()
	If Not IsArray($l_a_Items) Then Return
	Local $l_b_Tried = False
	Local $i, $j
	For $i = 1 To $l_a_Items[0]
		If $g_b_StoryPaused Or Story_IsWiped() Then Return $l_b_Tried
		Local $l_p_Item = $l_a_Items[$i]
		If Number(Item_GetItemInfoByPtr($l_p_Item, "ModelID")) <> $STORY_GOLD_MODEL Then ContinueLoop
		Local $l_i_Agent = Item_GetItemInfoByPtr($l_p_Item, "AgentID")
		If $l_i_Agent = 0 Then ContinueLoop
		If Agent_GetDistance($l_i_Agent) > $STORY_GOLD_RANGE Then ContinueLoop
		Local $l_i_Owner = Agent_GetAgentInfo($l_i_Agent, "Owner")
		If $l_i_Owner <> 0 And $l_i_Owner <> Agent_GetMyID() Then ContinueLoop
		For $j = 0 To UBound($g_ai_StoryGoldFailed) - 1
			If $g_ai_StoryGoldFailed[$j] = $l_i_Agent Then ContinueLoop 2
		Next
		$l_b_Tried = True
		Out("[Loot] Picking up gold.")
		Item_PickUpItem($l_i_Agent)
		Local $l_h = TimerInit()
		Local $l_b_Again = False
		While Agent_GetAgentPtr($l_i_Agent) <> 0 And TimerDiff($l_h) < $STORY_GOLD_MS
			If $g_b_StoryPaused Or Story_ClientGone() Or Story_IsWiped() Then Return True
			If Not $l_b_Again And TimerDiff($l_h) > 600 And Not Agent_GetAgentInfo(-2, "IsMoving") Then
				Item_PickUpItem($l_i_Agent)
				$l_b_Again = True
			EndIf
			Sleep(100)
		WEnd
		If Agent_GetAgentPtr($l_i_Agent) <> 0 Then
			Out("[Loot] Could not pick up that gold. Leaving it.")
			Local $l_i_Size = UBound($g_ai_StoryGoldFailed)
			ReDim $g_ai_StoryGoldFailed[$l_i_Size + 1]
			$g_ai_StoryGoldFailed[$l_i_Size] = $l_i_Agent
		EndIf
	Next
	Return $l_b_Tried
EndFunc

Func Story_EnemyCount($a_f_Range)
	Local $l_i_Count = 0
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Agent_GetAgentInfo($i, "Allegiance") <> $GC_I_ALLEGIANCE_ENEMY Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		If Agent_GetDistance($i) <= $a_f_Range Then $l_i_Count += 1
	Next
	Return $l_i_Count
EndFunc

Func Story_EnemyNear($a_f_Range)
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Agent_GetAgentInfo($i, "Allegiance") <> $GC_I_ALLEGIANCE_ENEMY Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		If Agent_GetDistance($i) <= $a_f_Range Then Return True
	Next
	Return False
EndFunc

Func Story_IsWiped()
	If Map_GetInstanceInfo("IsLoading") Then Return False
	If Party_GetPartyContextInfo("IsDefeated") Then Return True
	Return False
EndFunc

Func Story_RecoverWipe()
	If Not Story_IsWiped() And Not Agent_GetAgentInfo(-2, "IsDead") Then Return True
	Out("[Move] Party is defeated. Returning to the outpost.")
	Map_ReturnToOutpost()
	Sleep(1000)
	Return Story_WaitReady(60000)
EndFunc

; Towns such as Rata Sum are travel destinations. Arrived means this map, loaded, and not an explorable.
Func Story_ArrivedTravel($a_i_Map)
	If Not Story_MapMatches(Map_GetMapID(), $a_i_Map) Then Return False
	If Map_GetInstanceInfo("IsLoading") Then Return False
	If Map_GetInstanceInfo("IsExplorable") Then Return False
	Return True
EndFunc

Func Story_TravelLanguage()
	Local $l_i = Number(Map_GetCharacterInfo("Language"))
	Switch $l_i
		Case 0, 2, 3, 4, 5, 9, 10
			Return $l_i
	EndSwitch
	Out("[Move] Language read as " & $l_i & ". Travelling in English.")
	Return 0
EndFunc

Func Story_TravelRegion()
	Local $l_i = Number(Map_GetCharacterInfo("Region"))
	Switch $l_i
		Case -2, 0, 1, 2, 3, 4
			Return $l_i
	EndSwitch
	Out("[Move] Region read as " & $l_i & ". Travelling to International.")
	Return -2
EndFunc

Func Story_TravelPlayerCount()
	Local $l_i = Number(Party_GetPartyContextInfo("PlayerCount"))
	If $l_i < 1 Then Return 1
	Return $l_i
EndFunc

; Heroes, henchmen, and every player in the party. Story_PartySize leaves other players out.
Func Story_TravelPartyCount()
	Local $l_i = Number(Party_GetPartyContextInfo("TotalPartySize"))
	Local $l_i_Own = Story_PartySize() + Story_TravelPlayerCount() - 1
	If $l_i_Own > $l_i Then Return $l_i_Own
	If $l_i < 1 Then Return Story_PartySize()
	Return $l_i
EndFunc

Func Story_TravelState($a_i_Map)
	Return "map " & Map_GetMapID() & ", region " & Map_GetCharacterInfo("Region") & ", language " & Map_GetCharacterInfo("Language") & _
		", district " & Map_GetCharacterInfo("DistrictNumber") & ", players " & Story_TravelPlayerCount() & _
		", party " & Story_TravelPartyCount() & ", leader " & Party_GetPartyContextInfo("IsPartyLeader") & _
		", hard mode " & Party_GetPartyContextInfo("IsHardMode") & ", unlocked " & Story_MapUnlocked($a_i_Map) & _
		", here limit " & Map_GetCurrentAreaInfo("MaxPartySize") & ", there limit " & Map_GetAreaInfo($a_i_Map, "MaxPartySize") & _
		", travel message 0x" & Hex($GC_I_UIMSG_TRAVEL)
EndFunc

Func Story_WaitOutpost($a_i_WaitMs = 15000)
	Local $l_h = TimerInit()
	While TimerDiff($l_h) < $a_i_WaitMs
		If $g_b_StoryPaused Then Return False
		If Map_GetInstanceInfo("IsOutpost") And Not Map_GetInstanceInfo("IsLoading") And Agent_GetAgentPtr(-2) <> 0 And Party_GetPartyContextInfo("MyPartyPtr") <> 0 Then Return True
		Sleep(250)
	WEnd
	Return Map_GetInstanceInfo("IsOutpost") And Not Map_GetInstanceInfo("IsLoading")
EndFunc

Func Story_SendTravel($a_i_Map, $a_i_Region, $a_i_Language, $a_i_District = 0)
	Map_InitMapIsLoaded()
	Map_MoveMap($a_i_Map, $a_i_Region, $a_i_District, $a_i_Language)
EndFunc

Func Story_ClientTravel($a_i_Map, $a_i_Region, $a_i_Language, $a_i_District = 0)
	Local $l_i_Msg = $GC_I_UIMSG_TRAVEL
	If $l_i_Msg <> $STORY_UIMSG_TRAVEL Then
		Out("[Move] This GwAu3 sends travel message 0x" & Hex($l_i_Msg) & ". The current client expects 0x" & Hex($STORY_UIMSG_TRAVEL) & ".")
		$l_i_Msg = $STORY_UIMSG_TRAVEL
	EndIf
	DllStructSetData($g_d_MoveMap, 2, $l_i_Msg)
	DllStructSetData($g_d_MoveMap, 3, $a_i_Map)
	DllStructSetData($g_d_MoveMap, 4, $a_i_Region)
	DllStructSetData($g_d_MoveMap, 5, $a_i_Language)
	DllStructSetData($g_d_MoveMap, 6, $a_i_District)
	Map_InitMapIsLoaded()
	Core_Enqueue($g_p_MoveMap, 24)
EndFunc

Func Story_TravelArrived($a_s_What)
	$g_b_SkillCacheReady = False
	If Not Story_WaitReady() Then Return False
	; A hop stops here on the way. The party stays together and is checked again at the destination.
	If $g_b_StoryTravelHop Then Return True
	Return Story_PrepareParty($a_s_What)
EndFunc

; A living party cannot use Return to Outpost. That command is for a defeat. Resign, then return once the party is defeated.
Func Story_LeaveExplorable()
	If Not Map_GetInstanceInfo("IsExplorable") Then Return True
	If Map_GetInstanceInfo("IsLoading") Then Story_WaitReady(45000)
	If Not Map_GetInstanceInfo("IsExplorable") Then Return Story_WaitReady()
	If Story_IsWiped() Or Agent_GetAgentInfo(-2, "IsDead") Then
		Out("[Move] Returning to the outpost.")
		Map_ReturnToOutpost()
	Else
		Out("[Move] Resigning to leave map " & Map_GetMapID() & ".")
		Chat_SendChat("resign", "/")
		Local $l_h_Resign = TimerInit()
		While Map_GetInstanceInfo("IsExplorable") And Not Map_GetInstanceInfo("IsLoading") And Not Story_IsWiped() And TimerDiff($l_h_Resign) < 30000
			If $g_b_StoryPaused Then Return False
			Sleep(250)
		WEnd
		If Map_GetInstanceInfo("IsExplorable") And Not Map_GetInstanceInfo("IsLoading") And Story_IsWiped() Then Map_ReturnToOutpost()
	EndIf
	Story_WaitReady(45000)
	If Map_GetInstanceInfo("IsLoading") Or Map_GetInstanceInfo("IsExplorable") Then
		Out("[Move] Still in map " & Map_GetMapID() & ". The party did not leave the explorable.")
		Return False
	EndIf
	Return Story_WaitReady()
EndFunc

Func Story_Travel($a_i_Map, $a_s_What = "")
	$a_i_Map = Story_ResolveMap($a_i_Map)
	If Story_ArrivedTravel($a_i_Map) Then Return Story_WaitReady()
	If Map_GetInstanceInfo("IsExplorable") Then
		If Not Story_LeaveExplorable() Then Return False
		If Story_ArrivedTravel($a_i_Map) Then Return True
	EndIf
	If Story_ArrivedTravel($a_i_Map) Then Return Story_WaitReady()
	If $g_b_StoryPaused Then Return False
	If Not Story_WaitOutpost() Then Return False
	If Not Story_PrepareParty($a_s_What, $a_i_Map) Then Return False
	Local $l_i_Region = Story_TravelRegion()
	Local $l_i_Language = Story_TravelLanguage()
	Local $l_i_District = Number(Map_GetCharacterInfo("DistrictNumber"))
	Out("[Move] Travel to map " & $a_i_Map & " from " & Story_TravelState($a_i_Map) & ". Sending region " & $l_i_Region & ", language " & $l_i_Language & ", district 0.")
	Story_SendTravel($a_i_Map, $l_i_Region, $l_i_Language)
	If Story_WaitTravel($a_i_Map) Then Return Story_TravelArrived($a_s_What)
	If $g_b_StoryPaused Then Return False
	Out("[Move] The game did not travel. Still in " & Story_TravelState($a_i_Map) & ".")

	Out("[Move] Travel to map " & $a_i_Map & " by the client command")
	Story_ClientTravel($a_i_Map, $l_i_Region, $l_i_Language)
	If Story_WaitTravel($a_i_Map) Then Return Story_TravelArrived($a_s_What)
	If $g_b_StoryPaused Then Return False
	Out("[Move] The game did not travel. Still in " & Story_TravelState($a_i_Map) & ".")

	If $l_i_District > 0 Then
		Out("[Move] Travel to map " & $a_i_Map & " in district " & $l_i_District)
		Story_SendTravel($a_i_Map, $l_i_Region, $l_i_Language, $l_i_District)
		If Story_WaitTravel($a_i_Map) Then Return Story_TravelArrived($a_s_What)
		If $g_b_StoryPaused Then Return False
		Out("[Move] The game did not travel. Still in " & Story_TravelState($a_i_Map) & ".")
		Story_ClientTravel($a_i_Map, $l_i_Region, $l_i_Language, $l_i_District)
		If Story_WaitTravel($a_i_Map) Then Return Story_TravelArrived($a_s_What)
		If $g_b_StoryPaused Then Return False
		Out("[Move] The game did not travel. Still in " & Story_TravelState($a_i_Map) & ".")
	EndIf

	Out("[Move] Travel to map " & $a_i_Map & " in International English")
	Story_SendTravel($a_i_Map, -2, 0)
	If Story_WaitTravel($a_i_Map) Then Return Story_TravelArrived($a_s_What)
	If $g_b_StoryPaused Then Return False
	Out("[Move] The game did not travel. Still in " & Story_TravelState($a_i_Map) & ".")

	If Not $g_b_StoryTravelHop And Story_TravelByEotn($a_i_Map, $a_s_What) Then Return True

	Out("[Move] Travel to map " & $a_i_Map & " failed. " & Story_TravelState($a_i_Map) & ".")
	If $GC_I_UIMSG_TRAVEL <> $STORY_UIMSG_TRAVEL Then
		Out("[Move] Update GwAu3 to the version for the 2026-09-30 Guild Wars client. This copy sends travel command 0x" & Hex($GC_I_UIMSG_TRAVEL) & ".")
	EndIf
	Return False
EndFunc

; When this outpost will not send the party on, stop at Eye of the North and travel from there. The party stays together.
Func Story_TravelByEotn($a_i_Map, $a_s_What)
	Local $l_i_Hub = Story_ResolveMap($MAP_EOTN)
	If Story_IsEotn() Or Story_MapMatches($a_i_Map, $l_i_Hub) Then Return False
	If Not Story_MapUnlocked($l_i_Hub) Then Return False
	Out("[Move] Travel to map " & $a_i_Map & " did not start. Going by way of Eye of the North.")
	$g_b_StoryTravelHop = True
	Local $l_b_Hub = Story_Travel($l_i_Hub, $a_s_What)
	Local $l_b_There = False
	If $l_b_Hub And Not $g_b_StoryPaused Then $l_b_There = Story_Travel($a_i_Map, $a_s_What)
	$g_b_StoryTravelHop = False
	If $l_b_There Then Return Story_PrepareParty($a_s_What)
	Return False
EndFunc

; Waits for the map itself. Party travel is delayed about 10 seconds, so allow 20 before calling it failed.
Func Story_WaitTravel($a_i_Map)
	Local $l_h = TimerInit()
	While TimerDiff($l_h) < 60000
		If $g_b_StoryPaused Then Return False
		If Map_GetInstanceInfo("IsLoading") Then
			Sleep(250)
			ContinueLoop
		EndIf
		If Story_ArrivedTravel($a_i_Map) Then Return True
		If TimerDiff($l_h) > 20000 Then Return False
		Sleep(250)
	WEnd
	Return False
EndFunc

Func Story_Exit($a_f_X, $a_f_Y, $a_i_Map)
	Local $l_i_Start = Map_GetMapID()
	If Story_MapMatches($l_i_Start, $a_i_Map) Then Return True
	If Not Story_ApplyMode() Then Return False
	Out("[Move] Exit to map " & $a_i_Map)
	Local $l_f_FromX = Agent_GetAgentInfo(-2, "X"), $l_f_FromY = Agent_GetAgentInfo(-2, "Y")
	Story_MoveTo($a_f_X, $a_f_Y, True)
	If Story_MapMatches(Map_GetMapID(), $a_i_Map) Then
		Local $l_b_Ready = Story_WaitReady()
		If $l_b_Ready Then Story_TakeVanguardBlessing()
		Return $l_b_Ready
	EndIf
	; Within arrival range is not through the portal. Walk past the coordinate until the map loads.
	Local $l_f_DX = $a_f_X - $l_f_FromX, $l_f_DY = $a_f_Y - $l_f_FromY
	Local $l_f_Len = Sqrt($l_f_DX ^ 2 + $l_f_DY ^ 2)
	Local $l_f_ThroughX = $a_f_X, $l_f_ThroughY = $a_f_Y
	If $l_f_Len >= 1 Then
		$l_f_ThroughX = $a_f_X + $l_f_DX / $l_f_Len * 450
		$l_f_ThroughY = $a_f_Y + $l_f_DY / $l_f_Len * 450
	EndIf
	Local $i
	For $i = 1 To 12
		If Map_GetMapID() <> $l_i_Start Then ExitLoop
		If Map_GetInstanceInfo("IsLoading") Then ExitLoop
		If Story_ClientGone() Then Return False
		If Not Story_ClientReady() Then
			Sleep(400)
			ContinueLoop
		EndIf
		If $i <= 4 Then
			Story_SendMove($a_f_X, $a_f_Y, 0)
		Else
			Out("[Move] Walking through the portal at " & Round($a_f_X) & ", " & Round($a_f_Y) & " from " & Round(Agent_GetAgentInfo(-2, "X")) & ", " & Round(Agent_GetAgentInfo(-2, "Y")) & ".")
			Story_SendMove($l_f_ThroughX, $l_f_ThroughY, 0)
		EndIf
		Sleep(400)
	Next
	If Map_GetMapID() <> $l_i_Start Or Map_GetInstanceInfo("IsLoading") Then
		Local $l_b_Left = Story_WaitMap($a_i_Map, 30000) Or Story_WaitReady()
		If $l_b_Left Then Story_TakeVanguardBlessing()
		Return $l_b_Left
	EndIf
	Out("[Move] Did not leave through " & Round($a_f_X) & ", " & Round($a_f_Y) & ". Now at " & Round(Agent_GetAgentInfo(-2, "X")) & ", " & Round(Agent_GetAgentInfo(-2, "Y")) & ".")
	Return False
EndFunc

; The blessing on the character is skill 2457, with ranks 2458-2460. 2578 is the other listed id.
Func Story_VanguardPatrolOn()
	Local $l_ai[10] = [2457, 2458, 2459, 2460, 2550, 2578, 2579, 2580, 2581, 2582]
	Local $i
	For $i = 0 To 9
		If Agent_GetAgentEffectInfo(-2, $l_ai[$i], "HasEffect") Then Return True
		If Agent_GetAgentEffectInfo(-2, $l_ai[$i]) <> 0 Then Return True
	Next
	Return False
EndFunc

; Ascalonian Refugees in the Charr homelands give Vanguard Patrol. The blessing ends when the map changes.
Func Story_TakeVanguardBlessing()
	Local $l_i_Map = Map_GetMapID()
	If $l_i_Map <> $MAP_GROTHMAR And $l_i_Map <> 647 And $l_i_Map <> $MAP_ASSAULT Then Return
	If Story_VanguardPatrolOn() Then
		Out("[Blessing] Vanguard Patrol is on.")
		Return
	EndIf
	Local $l_i_Npc = Story_FindByName("Ascalonian Refugee", 2500)
	If $l_i_Npc = 0 Then $l_i_Npc = Story_FindByModel(2036, 2500)
	If $l_i_Npc = 0 Then $l_i_Npc = Story_FindByModel(2037, 2500)
	If $l_i_Npc = 0 And $l_i_Map = $MAP_GROTHMAR Then
		Out("[Blessing] Walking to the Ascalonian Refugee.")
		Story_MoveTo(-21765, 11480, True)
		$l_i_Npc = Story_FindByName("Ascalonian Refugee", 2500)
		If $l_i_Npc = 0 Then $l_i_Npc = Story_FindByModel(2036, 2500)
		If $l_i_Npc = 0 Then $l_i_Npc = Story_FindByModel(2037, 2500)
	EndIf
	If $l_i_Npc = 0 Then
		Out("[Blessing] The Ascalonian Refugee was not nearby.")
		Return
	EndIf
	Local $l_i_Try, $l_i_Wait
	For $l_i_Try = 1 To 3
		If Story_VanguardPatrolOn() Then ExitLoop
		Out("[Blessing] Asking the Ascalonian Refugee for Vanguard Patrol.")
		Story_MoveTo(Agent_GetAgentInfo($l_i_Npc, "X"), Agent_GetAgentInfo($l_i_Npc, "Y"), True)
		If Story_Interact($l_i_Npc) Then
			Sleep(1000)
			Out("[Dialog] 0x84")
			Ui_Dialog(0x84)
			For $l_i_Wait = 1 To 8
				Sleep(400)
				If Story_VanguardPatrolOn() Then ExitLoop
			Next
		EndIf
	Next
	If Story_VanguardPatrolOn() Then
		Out("[Blessing] Vanguard Patrol is on.")
	Else
		Out("[Blessing] Vanguard Patrol is not on.")
	EndIf
	Agent_ClearTarget()
EndFunc

; Norn quests: in any explorable, the shrine Norn gives Norn Hunting Party after a duel.
Func Story_NornQuestNow()
	If $g_b_RepeatMode Then Return $g_b_RepeatNorn
	Return $g_i_Step >= $STORY_STEP_TRACKING And $g_i_Step <= $STORY_STEP_ALLIES_REWARD
EndFunc

Func Story_NornBlessingTalked($a_i_Id)
	Local $i
	For $i = 0 To UBound($g_ai_StoryBlessTalked) - 1
		If $g_ai_StoryBlessTalked[$i] = $a_i_Id Then Return True
	Next
	Return False
EndFunc

Func Story_MarkNornBlessing($a_i_Id)
	If Story_NornBlessingTalked($a_i_Id) Then Return
	Local $l_i_Size = UBound($g_ai_StoryBlessTalked)
	ReDim $g_ai_StoryBlessTalked[$l_i_Size + 1]
	$g_ai_StoryBlessTalked[$l_i_Size] = $a_i_Id
EndFunc

Func Story_NornBlessingOn()
	Local $l_ai[9] = [2469, 2470, 2471, 2472, 2551, 2591, 2592, 2593, 2594]
	Local $i
	For $i = 0 To 8
		If Agent_GetAgentEffectInfo(-2, $l_ai[$i]) <> 0 Then Return True
	Next
	Return False
EndFunc

; The game's chat log: 512 messages in a ring from +0xC, the next slot at +0x0.
Func Story_ChatLog()
	If $g_p_StoryChatLog = 0 Then
		Local $l_p_Start = Memory_GetValue("ChatLogStart")
		If $l_p_Start = -1 Or $l_p_Start = 0 Then Return 0
		; mov ebx, [chat log] sits just before the scanned bytes.
		If Memory_Read($l_p_Start + 0x1A, "ushort") <> 0x1D8B Then Return 0
		$g_p_StoryChatLog = Memory_Read($l_p_Start + 0x1C, "ptr")
		If $g_p_StoryChatLog = 0 Then Return 0
	EndIf
	Return Memory_Read($g_p_StoryChatLog, "ptr")
EndFunc

; The last "N enemies slain." the game reported on this map. It reports every 5 kills.
Func Story_EnemiesSlain()
	Local $l_p_Log = Story_ChatLog()
	If $l_p_Log = 0 Then Return 0
	Local $l_i_Next = Memory_Read($l_p_Log, "dword")
	If $l_i_Next < 0 Or $l_i_Next > 0x1FF Then Return 0
	Local $l_d_Now = DllStructCreate("int64")
	DllCall($g_h_Kernel32, "none", "GetSystemTimeAsFileTime", "ptr", DllStructGetPtr($l_d_Now))
	Local $l_i_Since = DllStructGetData($l_d_Now, 1) - Int(Map_GetInstanceUpTime(), 2) * 10000
	Local $l_d_Msg = DllStructCreate("dword;dword;int64;dword;ushort;ushort;ushort")
	Local $i
	For $i = 1 To 0x200
		Local $l_p_Msg = Memory_Read($l_p_Log + 0xC + BitAND($l_i_Next - $i, 0x1FF) * 4, "ptr")
		If $l_p_Msg = 0 Then ExitLoop
		If Not Memory_ReadToStruct($l_p_Msg, $l_d_Msg) Then ExitLoop
		If DllStructGetData($l_d_Msg, 3) < $l_i_Since Then ExitLoop
		If DllStructGetData($l_d_Msg, 4) <> $STORY_CHAT_SLAIN Or DllStructGetData($l_d_Msg, 5) <> 0x101 Then ContinueLoop
		Local $l_i_Word = DllStructGetData($l_d_Msg, 6)
		Local $l_i_Count = BitAND($l_i_Word, 0x7FFF) - 0x100
		If BitAND($l_i_Word, 0x8000) Then $l_i_Count = $l_i_Count * 0x7F00 + BitAND(DllStructGetData($l_d_Msg, 7), 0x7FFF) - 0x100
		Return $l_i_Count
	Next
	Return 0
EndFunc

Func Story_FindNornBlessing($a_f_Range)
	Local $l_i_Up = Map_GetInstanceUpTime()
	If Map_GetMapID() <> $g_i_StoryBlessMap Or $l_i_Up < $g_i_StoryBlessUp Then
		$g_i_StoryBlessMap = Map_GetMapID()
		ReDim $g_ai_StoryBlessTalked[0]
		$g_i_StoryBlessSlainAt = 0
	EndIf
	$g_i_StoryBlessUp = $l_i_Up
	Local $l_i_Best = 0
	Local $l_f_Best = $a_f_Range
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		Local $l_i_Model = Number(Agent_GetAgentInfo($i, "PlayerNumber"))
		If $l_i_Model <> 6425 And $l_i_Model <> 6431 Then ContinueLoop
		If Agent_GetAgentInfo($i, "Allegiance") <> $GC_I_ALLEGIANCE_NPC Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		Local $l_i_Id = Story_AgentId($i)
		If Story_NornBlessingTalked($l_i_Id) Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistance($i)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

; Which Norn Hunting Party rank is on and since when, to tell a new one from the one already held.
Func Story_NornBlessingMark()
	Local $l_ai[9] = [2469, 2470, 2471, 2472, 2551, 2591, 2592, 2593, 2594]
	Local $i
	For $i = 0 To 8
		If Agent_GetAgentEffectInfo(-2, $l_ai[$i]) <> 0 Then Return $l_ai[$i] & ":" & Agent_GetAgentEffectInfo(-2, $l_ai[$i], "Timestamp")
	Next
	Return ""
EndFunc

; $a_s_Was: a Story_NornBlessingMark. The wait ends early once a new blessing is on.
Func Story_WaitNornAllegiance($a_i_Id, $a_i_Allegiance, $a_i_Timeout, $a_s_Was = "-")
	Local $l_h = TimerInit()
	While TimerDiff($l_h) < $a_i_Timeout
		If $g_b_StoryPaused Or Story_IsWiped() Then Return False
		If Agent_GetAgentPtr($a_i_Id) = 0 Then Return False
		If Agent_GetAgentInfo($a_i_Id, "Allegiance") = $a_i_Allegiance Then Return True
		If $a_s_Was <> "-" Then
			Local $l_s_Now = Story_NornBlessingMark()
			If $l_s_Now <> "" And $l_s_Now <> $a_s_Was Then Return False
		EndIf
		Sleep(200)
	WEnd
	Return Agent_GetAgentPtr($a_i_Id) <> 0 And Agent_GetAgentInfo($a_i_Id, "Allegiance") = $a_i_Allegiance
EndFunc

; True when a nearby shrine Norn was visited. The walk that called this then carries on.
Func Story_TakeNearbyNornBlessing()
	If $g_b_StoryBlessing Or $g_b_StoryPaused Then Return False
	If Not Story_NornQuestNow() Then Return False
	If Not Map_GetInstanceInfo("IsExplorable") Then Return False
	If Story_IsWiped() Or Agent_GetAgentInfo(-2, "IsDead") Then Return False
	If $g_h_StoryBlessScan <> 0 And TimerDiff($g_h_StoryBlessScan) < 2000 Then Return False
	$g_h_StoryBlessScan = TimerInit()
	Local $l_i_Npc = Story_FindNornBlessing(2500)
	If $l_i_Npc = 0 Then Return False
	Local $l_b_On = Story_NornBlessingOn()
	Local $l_i_Slain = 0
	If $l_b_On Then
		$l_i_Slain = Story_EnemiesSlain()
		If $l_i_Slain - $g_i_StoryBlessSlainAt < $STORY_BLESS_SLAIN Then Return False
	EndIf
	Local $l_i_Id = Story_AgentId($l_i_Npc)
	Story_MarkNornBlessing($l_i_Id)
	$g_i_StoryBlessSlainAt = $l_i_Slain
	$g_b_StoryBlessing = True
	If $l_b_On Then
		Out("[Blessing] " & $l_i_Slain & " enemies slain. Speaking to the shrine Norn again.")
	Else
		Out("[Blessing] Shrine Norn nearby. Taking Norn Hunting Party.")
	EndIf
	Story_MoveTo(Agent_GetAgentInfo($l_i_Npc, "X"), Agent_GetAgentInfo($l_i_Npc, "Y"), True)
	Local $l_s_Was = Story_NornBlessingMark()
	If Story_Interact($l_i_Npc) Then
		Sleep(800)
		Ui_Dialog(0x84)
	EndIf
	If Story_WaitNornAllegiance($l_i_Id, $GC_I_ALLEGIANCE_ENEMY, 4000, $l_s_Was) Then
		Out("[Blessing] The shrine Norn wants a fight first.")
		Local $l_h_Duel = TimerInit()
		While Agent_GetAgentPtr($l_i_Id) <> 0 And Agent_GetAgentInfo($l_i_Id, "Allegiance") = $GC_I_ALLEGIANCE_ENEMY And TimerDiff($l_h_Duel) < 60000
			If $g_b_StoryPaused Or Story_IsWiped() Then ExitLoop
			Story_CombatTick()
			Sleep(250)
		WEnd
		If Story_WaitNornAllegiance($l_i_Id, $GC_I_ALLEGIANCE_NPC, 5000) Then
			Story_MoveTo(Agent_GetAgentInfo($l_i_Id, "X"), Agent_GetAgentInfo($l_i_Id, "Y"), True)
			If Story_Interact($l_i_Id) Then
				Sleep(800)
				Ui_Dialog(0x84)
				Story_WaitNornAllegiance($l_i_Id, $GC_I_ALLEGIANCE_ENEMY, 2000, $l_s_Was)
			EndIf
		EndIf
	EndIf
	Local $l_s_Now = Story_NornBlessingMark()
	If ($l_s_Now = "" Or $l_s_Now = $l_s_Was) And Agent_GetAgentPtr($l_i_Id) <> 0 And Agent_GetAgentInfo($l_i_Id, "Allegiance") = $GC_I_ALLEGIANCE_NPC Then
		Story_Interact($l_i_Id)
		Sleep(600)
	EndIf
	$l_s_Now = Story_NornBlessingMark()
	If $l_s_Now <> "" And $l_s_Now <> $l_s_Was Then
		Out("[Blessing] Norn Hunting Party is on.")
	ElseIf $l_s_Now <> "" Then
		Out("[Blessing] Norn Hunting Party is still on, unchanged.")
	Else
		Out("[Blessing] Norn Hunting Party is not on.")
	EndIf
	Agent_ClearTarget()
	$g_b_StoryBlessing = False
	Return True
EndFunc

Func Story_FindByName($a_s_Name, $a_f_Range = 6000)
	Local $l_s_Want = Story_Fold($a_s_Name)
	If $l_s_Want = "" Then Return 0
	Local $l_i_Best = 0
	Local $l_f_Best = $a_f_Range
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		Local $l_s_Have = Story_Fold(Agent_GetAgentInfo($i, "Name"))
		If $l_s_Have = "" Then ContinueLoop
		If $l_s_Have <> $l_s_Want And Not StringInStr($l_s_Have, $l_s_Want) And Not StringInStr($l_s_Want, $l_s_Have) Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistance($i)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

Func Story_FindByModel($a_i_Model, $a_f_Range = 6000)
	Local $l_i_Best = 0
	Local $l_f_Best = $a_f_Range
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Number(Agent_GetAgentInfo($i, "PlayerNumber")) <> $a_i_Model Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistance($i)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

Func Story_FindNearestTalk($a_f_X, $a_f_Y, $a_f_Range = 500)
	Local $l_i_Best = 0
	Local $l_f_Best = $a_f_Range
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		Local $l_i_Alleg = Agent_GetAgentInfo($i, "Allegiance")
		Local $l_b_Gadget = Agent_GetAgentInfo($i, "IsGadgetType")
		If $l_i_Alleg <> $GC_I_ALLEGIANCE_NPC And Not $l_b_Gadget Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistanceToXY($a_f_X, $a_f_Y, $i)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

Func Story_FindQuestNpc($a_f_Range = 2500)
	Local $l_i_Best = 0
	Local $l_f_Best = $a_f_Range
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Not Agent_GetAgentInfo($i, "HasQuest") Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistance($i)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

Func Story_FindGadgetAt($a_f_X, $a_f_Y, $a_f_Range = 600)
	Local $l_i_Best = 0
	Local $l_f_Best = $a_f_Range
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Not Agent_GetAgentInfo($i, "IsGadgetType") Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistanceToXY($a_f_X, $a_f_Y, $i)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

Func Story_FindGroundModel($a_i_Model, $a_f_Range = 2500)
	Local $l_i_Best = 0
	Local $l_f_Best = $a_f_Range
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		Local $l_i_ItemModel = Item_GetItemInfoByAgentID($i, "ModelID")
		If Number($l_i_ItemModel) <> $a_i_Model Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistance($i)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

Func Story_AgentId($a_i_Agent)
	Local $l_i_Id = Number(Agent_GetAgentInfo($a_i_Agent, "ID"))
	If $l_i_Id = 0 Then $l_i_Id = Number($a_i_Agent)
	Return $l_i_Id
EndFunc

Func Story_Approach($a_i_Agent, $a_i_Timeout = 8000)
	If $a_i_Agent = 0 Then Return False
	Local $l_i_Id = Story_AgentId($a_i_Agent)
	Local $l_h = TimerInit()
	While TimerDiff($l_h) < $a_i_Timeout
		If $g_b_StoryPaused Then Return False
		If Agent_GetAgentPtr($a_i_Agent) = 0 Then Return False
		If Agent_GetDistance($a_i_Agent) < $STORY_TALK Then Return True
		If Not Story_ClientReady() Then Return False
		If Agent_GetDistance($a_i_Agent) > 600 Then
			Story_MoveTo(Agent_GetAgentInfo($a_i_Agent, "X"), Agent_GetAgentInfo($a_i_Agent, "Y"), Story_ShouldFight())
		Else
			Story_SendMove(Agent_GetAgentInfo($a_i_Agent, "X"), Agent_GetAgentInfo($a_i_Agent, "Y"), 0)
		EndIf
		Sleep(200)
	WEnd
	Return Agent_GetDistance($a_i_Agent) < ($STORY_TALK + 80)
EndFunc

Func Story_Interact($a_i_Agent)
	If $a_i_Agent = 0 Then Return False
	Local $l_i_Id = Story_AgentId($a_i_Agent)
	Agent_ChangeTarget($l_i_Id)
	Sleep(150)
	If Agent_GetAgentInfo($a_i_Agent, "IsGadgetType") Then
		Agent_GoSignpost($l_i_Id)
	Else
		Agent_GoNPC($l_i_Id)
	EndIf
	Sleep(400)
	Return Story_Approach($a_i_Agent)
EndFunc

Func Story_SendDialogs($a_s_Ids)
	Local $l_as = StringSplit($a_s_Ids, ",", 2)
	Local $i
	For $i = 0 To UBound($l_as) - 1
		Local $l_s = StringStripWS($l_as[$i], 3)
		If $l_s = "" Then ContinueLoop
		Local $l_i = Number($l_s)
		Out("[Dialog] " & $l_s)
		Ui_Dialog($l_i)
		Sleep(700)
		Story_SkipCinematic()
	Next
	Return True
EndFunc

; Nearest agent with this model, or with this gadget id. 0 when there is none.
Func Story_FindModelOrGadget($a_i_Id, $a_f_Range = 6000)
	Local $l_i_Best = 0
	Local $l_f_Best = $a_f_Range
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		Local $l_b_Match = Number(Agent_GetAgentInfo($i, "PlayerNumber")) = $a_i_Id
		If Not $l_b_Match And Agent_GetAgentInfo($i, "IsGadgetType") Then $l_b_Match = Number(Agent_GetAgentInfo($i, "GadgetID")) = $a_i_Id
		If Not $l_b_Match Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistance($i)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

; Finding Gadd names change with the client language. The model and gadget ids do not.
Func Story_FindKnownModel($a_s_Name, $a_f_Range = 6000)
	Local $l_s_Want = Story_Fold($a_s_Name)
	If $l_s_Want = Story_Fold("Livia") Then Return Story_FindModelOrGadget($MODEL_LIVIA, $a_f_Range)
	If $l_s_Want = Story_Fold("Bartholos") Then Return Story_FindModelOrGadget($MODEL_BARTHOLOS, $a_f_Range)
	If $l_s_Want = Story_Fold("Gadd") Then Return Story_FindModelOrGadget($MODEL_GADD, $a_f_Range)
	If $l_s_Want = Story_Fold("Inscription Stone") Then Return Story_FindModelOrGadget($MODEL_INSCRIPTION_STONE, $a_f_Range)
	If $l_s_Want <> Story_Fold("Inscribed Ettin") Then Return 0
	Local $l_i_Best = 0
	Local $l_f_Best = $a_f_Range
	Local $l_ai_Model[3] = [$MODEL_INSCRIBED_ETTIN_1, $MODEL_INSCRIBED_ETTIN_2, $MODEL_INSCRIBED_ETTIN_3]
	Local $i
	For $i = 0 To 2
		Local $l_i = Story_FindModelOrGadget($l_ai_Model[$i], $a_f_Range)
		If $l_i = 0 Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistance($l_i)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $l_i
		EndIf
	Next
	Return $l_i_Best
EndFunc

Func Story_ResolveNamed($a_s_Name)
	Local $l_i = Story_FindByName($a_s_Name)
	If $l_i <> 0 Then Return $l_i
	If Story_Fold($a_s_Name) = Story_Fold("Jora") Then
		$l_i = Story_FindByModel($MODEL_JORA)
		If $l_i = 0 Then $l_i = Story_FindByModel($MODEL_JORA_ALT)
	EndIf
	If Story_Fold($a_s_Name) = Story_Fold("Gwen") Then $l_i = Story_FindByModel($MODEL_GWEN)
	If Story_Fold($a_s_Name) = Story_Fold("Ogden Stonehealer") Then $l_i = Story_FindByModel($MODEL_OGDEN)
	If Story_Fold($a_s_Name) = Story_Fold("Vekk") Then $l_i = Story_FindByModel($MODEL_VEKK)
	If Story_Fold($a_s_Name) = Story_Fold("Scrying Pool") Then $l_i = Story_FindByModel($MODEL_POOL)
	If $l_i = 0 And Story_Fold($a_s_Name) = Story_Fold("Siege Devourer") Then $l_i = Story_FindByModel($MODEL_SIEGE_DEVOURER)
	If $l_i = 0 And Story_Fold($a_s_Name) = Story_Fold("Jalis Ironhammer") Then $l_i = Story_FindByModel($MODEL_JALIS)
	If $l_i = 0 Then $l_i = Story_FindKnownModel($a_s_Name)
	If $l_i = 0 Then $l_i = Story_FindQuestNpc(1800)
	Return $l_i
EndFunc

Func Story_TalkName($a_s_Name)
	Local $l_i = 0
	If $a_s_Name = "" Then
		$l_i = Story_FindQuestNpc(2500)
		If $l_i = 0 Then $l_i = Story_FindNearestTalk(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), 600)
	Else
		$l_i = Story_ResolveNamed($a_s_Name)
	EndIf
	If $l_i = 0 Then
		Out("[Dialog] Could not find " & $a_s_Name)
		Return False
	EndIf
	Story_MoveTo(Agent_GetAgentInfo($l_i, "X"), Agent_GetAgentInfo($l_i, "Y"), Story_ShouldFight())
	If $a_s_Name = "" Then
		Local $l_i_Again = Story_FindQuestNpc(800)
		If $l_i_Again = 0 Then $l_i_Again = Story_FindNearestTalk(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), 500)
		If $l_i_Again <> 0 Then $l_i = $l_i_Again
	Else
		Local $l_i_Named = Story_ResolveNamed($a_s_Name)
		If $l_i_Named <> 0 Then $l_i = $l_i_Named
	EndIf
	If $l_i = 0 Or Agent_GetAgentPtr($l_i) = 0 Then Return False
	Return Story_Interact($l_i)
EndFunc

; $a_i_Next: the quest this hand-in brings. Once it is in the log, no cinematic is waited for.
Func Story_DialogName($a_s_Name, $a_s_Ids, $a_i_Next = 0)
	If $a_s_Name = "Scrying Pool" Then Return Story_UseScryingPool()
	If Not Story_TalkName($a_s_Name) Then
		; Quest objects sometimes have no usable name until approached.
		Local $l_i = Story_FindQuestNpc(2200)
		If $l_i = 0 Then Return False
		Story_MoveTo(Agent_GetAgentInfo($l_i, "X"), Agent_GetAgentInfo($l_i, "Y"), Story_ShouldFight())
		If Not Story_Interact($l_i) Then Return False
	EndIf
	Sleep(400)
	; Bonwor's training talk is two steps: What Must Be Done, then Let's Rumble.
	If $a_s_Name = "Bonwor Fierceblade" And $a_s_Ids = "0x15,0x84" Then
		Story_SendDialogs("0x15")
		Sleep(900)
		Story_SendDialogs("0x84")
	Else
		Story_SendDialogs($a_s_Ids)
	EndIf
	If $a_i_Next <> 0 And Story_HasQuest($a_i_Next) And Not Story_PlayingCinematic() And Not Map_GetInstanceInfo("IsLoading") Then Return True
	Story_WaitCinematic(2500, 120000)
	Return True
EndFunc

Func Story_UseGadget($a_s_Name, $a_f_X, $a_f_Y, $a_s_Ids = "")
	If $a_f_X <> 0 Or $a_f_Y <> 0 Then Story_MoveTo($a_f_X, $a_f_Y, True)
	Local $l_i = 0
	If $a_s_Name <> "" Then $l_i = Story_FindByName($a_s_Name, 1200)
	If $l_i = 0 And $a_s_Name <> "" Then $l_i = Story_FindKnownModel($a_s_Name, 1200)
	If $l_i = 0 And ($a_f_X <> 0 Or $a_f_Y <> 0) Then $l_i = Story_FindGadgetAt($a_f_X, $a_f_Y, 800)
	If $l_i = 0 Then $l_i = Story_FindNearestTalk($a_f_X, $a_f_Y, 700)
	If $l_i = 0 Then
		Out("[Dialog] Gadget " & $a_s_Name & " was not found")
		Return False
	EndIf
	If Not Story_Interact($l_i) Then Return False
	If $a_s_Ids <> "" Then Story_SendDialogs($a_s_Ids)
	Sleep(500)
	Return True
EndFunc

Func Story_PickupModel($a_i_Model)
	Local $l_h = TimerInit()
	While TimerDiff($l_h) < 12000
		If $g_b_StoryPaused Then Return False
		Local $l_i = Story_FindGroundModel($a_i_Model)
		If $l_i <> 0 Then
			Story_MoveTo(Agent_GetAgentInfo($l_i, "X"), Agent_GetAgentInfo($l_i, "Y"), True)
			Agent_ChangeTarget(Story_AgentId($l_i))
			Sleep(150)
			Item_PickUpItem(Story_AgentId($l_i))
			Sleep(700)
			Return True
		EndIf
		Sleep(250)
	WEnd
	Out("[Item] Ground model " & $a_i_Model & " was not found")
	Return False
EndFunc

Func Story_KillName($a_s_Name, $a_i_Timeout = 90000)
	Out("[Combat] Fighting " & $a_s_Name)
	Local $l_h = TimerInit()
	Local $l_b_Seen = False
	While TimerDiff($l_h) < $a_i_Timeout
		If $g_b_StoryPaused Then Return False
		If Story_IsWiped() Then Return False
		Story_SkipCinematic()
		Local $l_i = Story_FindByName($a_s_Name, 5000)
		If $l_i = 0 Then $l_i = Story_FindKnownModel($a_s_Name, 5000)
		If $l_i = 0 Then
			If $l_b_Seen Then
				Story_PickGold()
				Return True
			EndIf
			Story_CombatTick()
			Sleep(250)
			ContinueLoop
		EndIf
		If Agent_GetAgentInfo($l_i, "IsDead") Then
			Story_PickGold()
			Return True
		EndIf
		$l_b_Seen = True
		Story_MoveTo(Agent_GetAgentInfo($l_i, "X"), Agent_GetAgentInfo($l_i, "Y"), True)
		Agent_ChangeTarget(Story_AgentId($l_i))
		Agent_Attack(Story_AgentId($l_i), True)
		Story_CombatTick()
	WEnd
	Story_PickGold()
	Local $l_i_Left = Story_FindByName($a_s_Name, 5000)
	If $l_i_Left = 0 Then $l_i_Left = Story_FindKnownModel($a_s_Name, 5000)
	If $l_i_Left = 0 Or Agent_GetAgentInfo($l_i_Left, "IsDead") Then
		Story_PickGold()
		Return True
	EndIf
	Out("[Combat] " & $a_s_Name & " is still alive")
	Return False
EndFunc

Func Story_HasQuest($a_i_Quest)
	If $a_i_Quest = 0 Then Return False
	Return Quest_GetQuestInfo($a_i_Quest, "HasQuest")
EndFunc

Func Story_QuestReady($a_i_Quest)
	If Not Story_HasQuest($a_i_Quest) Then Return False
	Return Quest_GetQuestInfo($a_i_Quest, "IsCompleted")
EndFunc

Func Story_QuestDialog($a_i_Quest, $a_i_Kind)
	; Accept is 0x008<quest>01, reward is 0x008<quest>07, written as the dialog id the client expects.
	Return Number("0x" & Hex(BitOR(0x00800000, BitShift($a_i_Quest, -8), $a_i_Kind), 8))
EndFunc

Func Story_RewardQuest($a_i_Quest, $a_s_Name = "")
	If Not Story_HasQuest($a_i_Quest) Then Return True
	If Not Story_QuestReady($a_i_Quest) Then Return False
	If $a_s_Name <> "" Then Story_TalkName($a_s_Name)
	If $a_s_Name = "" Then
		Local $l_f_X = Quest_GetQuestInfo($a_i_Quest, "MarkerX")
		Local $l_f_Y = Quest_GetQuestInfo($a_i_Quest, "MarkerY")
		If $l_f_X <> 0 Or $l_f_Y <> 0 Then Story_MoveTo($l_f_X, $l_f_Y, Story_ShouldFight())
		Local $l_i = Story_FindQuestNpc(1500)
		If $l_i = 0 Then $l_i = Story_FindNearestTalk(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), 400)
		If $l_i <> 0 Then Story_Interact($l_i)
	EndIf
	Ui_Dialog(Story_QuestDialog($a_i_Quest, 0x07))
	Sleep(700)
	Ui_RewardQuest($a_i_Quest)
	Sleep(700)
	Return Not Story_HasQuest($a_i_Quest)
EndFunc

Func Story_WaitQuestReady($a_i_Quest, $a_i_Timeout = 180000)
	Local $l_h = TimerInit()
	While TimerDiff($l_h) < $a_i_Timeout
		If $g_b_StoryPaused Then Return False
		If Story_IsWiped() Then Return False
		Story_SkipCinematic()
		If Not Story_HasQuest($a_i_Quest) Then Return True
		If Story_QuestReady($a_i_Quest) Then Return True
		If Story_ShouldFight() Then Story_CombatTick()
		Sleep(300)
	WEnd
	Return Story_QuestReady($a_i_Quest) Or Not Story_HasQuest($a_i_Quest)
EndFunc

Func Story_HeroCount()
	Local $l_i = Party_GetPartyContextInfo("HeroCount")
	If $l_i > 0 Then Return $l_i
	Return Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
EndFunc

Func Story_PartyHasHero($a_i_Hero)
	Local $l_i_Count = Story_HeroCount()
	Local $i
	For $i = 1 To $l_i_Count
		If Party_GetMyPartyHeroInfo($i, "HeroID") = $a_i_Hero Then Return True
	Next
	Return False
EndFunc

Func Story_PartySize()
	Local $l_i = 1 + Story_HeroCount()
	Local $l_i_Hench = Party_GetMyPartyInfo("ArrayHenchmanPartyMemberSize")
	If $l_i_Hench > 0 Then $l_i += $l_i_Hench
	Return $l_i
EndFunc

Func Story_TryAddHero($a_i_Hero, $a_s_Bar)
	If Story_PartyHasHero($a_i_Hero) Then Return True
	Local $l_i_Max = Map_GetCurrentAreaInfo("MaxPartySize")
	If $l_i_Max <= 0 Then $l_i_Max = 4
	If Story_PartySize() >= $l_i_Max Then Return False
	Party_AddHero($a_i_Hero)
	Sleep(400)
	If Not Story_PartyHasHero($a_i_Hero) Then Return False
	Local $l_i_Count = Story_HeroCount()
	Local $i
	For $i = 1 To $l_i_Count
		If Party_GetMyPartyHeroInfo($i, "HeroID") = $a_i_Hero Then
			If $a_s_Bar <> "" Then Attribute_LoadSkillTemplate($a_s_Bar, $i)
			ExitLoop
		EndIf
	Next
	Return True
EndFunc

Func Story_AddHenchmen()
	Local $l_i_Max = Map_GetCurrentAreaInfo("MaxPartySize")
	If $l_i_Max <= 0 Then $l_i_Max = 4
	Local $i
	For $i = 1 To 10
		If Story_PartySize() >= $l_i_Max Then ExitLoop
		Party_AddNpc($i)
		Sleep(250)
	Next
EndFunc

; Sets the difficulty picked on the Story tab. Only in an outpost: changing it mid-load crashes the client.
; Hard Mode that will not take in Eye of the North pauses the run.
Func Story_ApplyMode()
	$g_b_MsnHardMode = $g_b_StoryHardMode
	If Map_GetInstanceInfo("IsLoading") Or Not Map_GetInstanceInfo("IsOutpost") Then Return True
	If SwitchMode(($g_b_StoryHardMode ? 1 : 0)) Then Return True
	Local $l_i_Map = Map_GetMapID()
	If $g_b_StoryHardMode And Map_GetAreaInfo($l_i_Map, "Campaign") = $GC_I_MAP_CAMPAIGN_EOTN Then
		Out("Hard Mode could not be set. Check that this character is the party leader and has Hard Mode unlocked, or pick Normal Mode.")
		If $g_b_StoryRunning Then TogglePause()
		Return False
	EndIf
	If $g_i_StoryModeWarned <> $l_i_Map Then
		$g_i_StoryModeWarned = $l_i_Map
		Out(($g_b_StoryHardMode ? "Hard Mode" : "Normal Mode") & " could not be set in map " & $l_i_Map & ".")
	EndIf
	Return True
EndFunc

; A team saved on the Team tab comes first. $a_s_What: "Mission: <name>". $a_i_Outpost: where the party is going.
Func Story_PrepareParty($a_s_What = "", $a_i_Outpost = 0)
	If Not Map_GetInstanceInfo("IsOutpost") Then Return True
	; Restocking comes first, so the team asked for is the one loaded afterwards.
	If $a_i_Outpost = 0 And Not $g_b_RepeatMode Then
		Storage_Maybe()
		If $g_b_StoryPaused Or Not Map_GetInstanceInfo("IsOutpost") Then Return False
	EndIf
	If Not Story_ApplyMode() Then Return False
	If Story_LoadSavedTeam($a_s_What, $a_i_Outpost) Then Return True
	Story_TryAddHero($GC_I_HERO_ID_GWEN, "OQhkAsC8gFKgGckjHFRUGCA")
	Story_TryAddHero($GC_I_HERO_ID_VEKK, "OgVDI8gsCawROeUEtZIA")
	Story_TryAddHero($GC_I_HERO_ID_OGDEN_STONEHEALER, "OwUUMsG/E4GgMnZskzkIZQAA")
	Story_TryAddHero($GC_I_HERO_ID_MOX, "OgCikys8wchuD4xb5VAAAAAA")
	Story_TryAddHero($GC_I_HERO_ID_OLIAS, "OABBYJ8YmVhmZCAAAA")
	Story_TryAddHero($GC_I_HERO_ID_JORA, "")
	Story_TryAddHero($GC_I_HERO_ID_XANDRA, "")
	Story_TryAddHero($GC_I_HERO_ID_PYRE_FIERCESHOT, "")
	Story_TryAddHero($GC_I_HERO_ID_LIVIA, "")
	If Story_HeroCount() = 0 Then Story_AddHenchmen()
	Story_RememberTeam()
	Return True
EndFunc

Func Story_FlagHeroes($a_f_X, $a_f_Y)
	Party_CommandAll($a_f_X, $a_f_Y)
	Sleep(200)
EndFunc

Func Story_UnflagHeroes()
	Party_CancelAll()
	Sleep(200)
EndFunc

Func Story_UseScryingPool()
	Out("[Move] Using the scrying pool")
	Story_MoveTo(-6662, 6584, False)
	Local $l_i_Pool = Story_FindByModel($MODEL_POOL, 800)
	If $l_i_Pool = 0 Then $l_i_Pool = Story_FindGadgetAt(-6662, 6584, 500)
	If $l_i_Pool = 0 Then $l_i_Pool = Story_FindByName("Scrying Pool", 800)
	If $l_i_Pool = 0 Then
		Out("[Move] Scrying pool was not found")
		Return False
	EndIf
	Local $l_i_Try
	For $l_i_Try = 1 To 2
		If $g_b_StoryPaused Then Return False
		Story_Interact($l_i_Pool)
		Sleep(1000)
		; Against the Destroyers' pages can sit in front of the pool's buttons.
		Local $l_ai[5] = [$DIALOG_DESTROYERS_STEP, $DIALOG_DESTROYERS_STEP, $DIALOG_DESTROYERS_STEP, $DIALOG_POOL_LOOK, $DIALOG_POOL_OPEN]
		Local $i
		For $i = 0 To 4
			If Story_PoolVisionStarted() Then ExitLoop
			Out("[Dialog] 0x" & Hex($l_ai[$i], 6))
			Ui_Dialog($l_ai[$i])
			Sleep(1000)
		Next
		Local $l_h = TimerInit()
		While Not Story_PoolVisionStarted() And TimerDiff($l_h) < 8000
			If $g_b_StoryPaused Then Return False
			Sleep(200)
		WEnd
		If Story_PoolVisionStarted() Then
			Out("[Move] The scrying pool's vision has started.")
			ExitLoop
		EndIf
		Out("[Move] The scrying pool's vision did not start (try " & $l_i_Try & " of 2).")
	Next
	If Not Story_PoolVisionStarted() Then Return False
	Sleep(1500)
	Story_SettleCinematics(3000, 240000)
	If Map_GetMapID() <> $MAP_HOM Then Map_WaitMapLoading($MAP_HOM, -1, 30000)
	Return Story_WaitReady()
EndFunc

Func Story_PoolVisionStarted()
	Return Story_PlayingCinematic() Or Map_GetInstanceInfo("IsLoading") Or Map_GetMapID() <> $MAP_HOM
EndFunc

Func Story_ProgressPath()
	Local $l_s = Story_NormName(Player_GetCharName())
	If $l_s = "" Then $l_s = $g_s_CharName
	$l_s = StringRegExpReplace($l_s, '[\\/:*?"<>|]', "_")
	DirCreate(@ScriptDir & "\Progress")
	Return @ScriptDir & "\Progress\" & $l_s & ".txt"
EndFunc

Func Story_SaveProgress()
	Local $l_s_Path = Story_ProgressPath()
	Local $l_h = FileOpen($l_s_Path, 2)
	If $l_h = -1 Then Return
	FileWriteLine($l_h, "# Format: 2")
	FileWriteLine($l_h, "# Current step: " & $g_i_Step)
	Local $i
	For $i = 0 To $STORY_STEP_COUNT - 1
		If $g_ab_StepDone[$i] Then FileWriteLine($l_h, $g_as_StepNames[$i])
	Next
	FileClose($l_h)
EndFunc

Func Story_LoadProgress()
	Local $l_s_Path = Story_ProgressPath()
	If Not FileExists($l_s_Path) Then Return False
	Local $l_h = FileOpen($l_s_Path, 0)
	If $l_h = -1 Then Return False
	; Older files can hold steps that were marked done by mistake.
	If StringStripWS(FileReadLine($l_h), 3) <> "# Format: 2" Then
		FileClose($l_h)
		Out("[Step] The progress file is from an older version. Its marks are not used.")
		Return False
	EndIf
	Local $l_i_Current = -1
	While 1
		Local $l_s = FileReadLine($l_h)
		If @error Then ExitLoop
		$l_s = StringStripWS($l_s, 3)
		If StringLeft($l_s, 15) = "# Current step:" Then
			$l_i_Current = Number(StringStripWS(StringTrimLeft($l_s, 15), 3))
			ContinueLoop
		EndIf
		Local $i
		For $i = 0 To $STORY_STEP_COUNT - 1
			If $l_s = $g_as_StepNames[$i] Then $g_ab_StepDone[$i] = True
		Next
	WEnd
	FileClose($l_h)
	If $l_i_Current >= 0 And $l_i_Current < $STORY_STEP_COUNT Then $g_i_Step = $l_i_Current
	Return True
EndFunc

Func Story_MarkDone($a_i_Step)
	If $a_i_Step < 0 Or $a_i_Step >= $STORY_STEP_COUNT Then Return
	$g_ab_StepDone[$a_i_Step] = True
	Story_SaveProgress()
EndFunc
