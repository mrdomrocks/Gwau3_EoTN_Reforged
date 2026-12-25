#include-once

; One step toward (X, Y). Pathfinder supplies the next walkable point when this map has a mesh.
Global $g_a_MsnPath[0][4]
Global $g_i_MsnPathIdx = 0
Global $g_f_MsnPathX = 0
Global $g_f_MsnPathY = 0
Global $g_i_MsnPathMap = 0

Func Msn_PathClear()
	ReDim $g_a_MsnPath[0][4]
	$g_i_MsnPathIdx = 0
	$g_f_MsnPathX = 0
	$g_f_MsnPathY = 0
	$g_i_MsnPathMap = 0
EndFunc

Func Msn_PathStep($a_f_X, $a_f_Y)
	If Not Story_PathfinderMapReady() Then
		Map_MoveLayer($a_f_X, $a_f_Y, Agent_GetAgentInfo(-2, "Plane"))
		Return
	EndIf
	If $g_i_MsnPathMap <> Map_GetMapID() Or Abs($g_f_MsnPathX - $a_f_X) > 40 Or Abs($g_f_MsnPathY - $a_f_Y) > 40 Or $g_i_MsnPathIdx >= UBound($g_a_MsnPath) Then
		Local $l_a_Path = Story_FindPath($a_f_X, $a_f_Y)
		If Not IsArray($l_a_Path) Then
			Msn_PathClear()
			Map_MoveLayer($a_f_X, $a_f_Y, Agent_GetAgentInfo(-2, "Plane"))
			Return
		EndIf
		$g_a_MsnPath = $l_a_Path
		$g_i_MsnPathIdx = 0
		$g_f_MsnPathX = $a_f_X
		$g_f_MsnPathY = $a_f_Y
		$g_i_MsnPathMap = Map_GetMapID()
	EndIf
	While $g_i_MsnPathIdx < UBound($g_a_MsnPath) - 1 And Agent_GetDistanceToXY($g_a_MsnPath[$g_i_MsnPathIdx][0], $g_a_MsnPath[$g_i_MsnPathIdx][1]) < 220
		$g_i_MsnPathIdx += 1
	WEnd
	Local $l_f_GoX = $a_f_X
	Local $l_f_GoY = $a_f_Y
	Local $l_i_Layer = Agent_GetAgentInfo(-2, "Plane")
	If $g_i_MsnPathIdx < UBound($g_a_MsnPath) Then
		$l_f_GoX = $g_a_MsnPath[$g_i_MsnPathIdx][0]
		$l_f_GoY = $g_a_MsnPath[$g_i_MsnPathIdx][1]
		$l_i_Layer = Story_PathLayer($g_a_MsnPath[$g_i_MsnPathIdx][2])
	EndIf
	Map_MoveLayer($l_f_GoX, $l_f_GoY, $l_i_Layer)
EndFunc

; Helpers the Eye of the North scripts call from Grand Court and Dasha Vestibule.
; Those two mission files are kept beside this one, but they are not included:
; they call Nightfall helpers that the story completer does not run.

Func Msn_GcUnflagHeroes()
	For $l_i_Hero = 1 To Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
		Party_CancelHero($l_i_Hero)
		Sleep(100)
	Next
	Party_CancelAll()
EndFunc

Func Msn_DvItemsNear($a_f_X, $a_f_Y, $a_f_Range)
	Local $l_a_Out[0]
	Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_ITEM)
	If Not IsArray($l_a_Agents) Then Return $l_a_Out
	For $l_i_Idx = 1 To $l_a_Agents[0]
		If ComputeDistance($a_f_X, $a_f_Y, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y")) > $a_f_Range Then ContinueLoop
		_ArrayAdd($l_a_Out, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID"))
	Next
	Return $l_a_Out
EndFunc

Func Msn_DvPickUp($a_i_Item)
	For $l_i_Try = 1 To 3
		If Agent_GetAgentPtr($a_i_Item) = 0 Then Return True
		Item_PickUpItem($a_i_Item)
		Local $l_h_Wait = TimerInit(), $l_i_Limit = 5000 + Agent_GetDistance($a_i_Item) * 7
		While Agent_GetAgentPtr($a_i_Item) <> 0 And TimerDiff($l_h_Wait) < $l_i_Limit
			If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
			Sleep(250)
		WEnd
	Next
	Return Agent_GetAgentPtr($a_i_Item) = 0
EndFunc
