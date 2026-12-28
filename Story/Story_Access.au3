#include-once

; The way into Eye of the North from Nightfall, and the walk from Boreal Station to Eye of the North.
; The routes were laid out on the Pathfinder maps, so each leg is a clear straight walk.

Global Const $MODEL_BENDAH = 4756
Global Const $ACCESS_BENDAH_NAME = 63241 ; Bendah's encoded name, the same in every language
Global $g_b_AccessMoxTried = False

; Kamadan, from the south side up to Bendah.
Global Const $g_a_AccessKamadan[12][2] = [ _
		[-4232, 9549], [-4632, 9665], [-5432, 9665], [-5782, 9116], [-6982, 9116], [-7582, 9116], _
		[-8182, 9924], [-8232, 10877], [-8632, 11801], [-8382, 12927], [-8532, 14052], [-8700, 14150] _
		]
; Kamadan, from the Consulate side to Bendah.
Global Const $g_a_AccessKamadanConsulate[5][2] = [ _
		[-5782, 16737], [-6982, 16737], [-7482, 15813], [-8132, 15034], [-8700, 14150] _
		]
; Kamadan, from the Sun Docks side to Bendah.
Global Const $g_a_AccessKamadanDocks[5][2] = [ _
		[-5532, 14861], [-6882, 14947], [-7482, 14947], [-8432, 14341], [-8700, 14150] _
		]
; Kamadan, from the north-west side to Bendah.
Global Const $g_a_AccessKamadanNorth[4][2] = [ _
		[-11332, 15438], [-10282, 14601], [-9232, 14572], [-8700, 14150] _
		]
; Kamadan, from the south-west side onto the main way to Bendah.
Global Const $g_a_AccessKamadanWest[4][2] = [ _
		[-10982, 9405], [-9832, 9549], [-8782, 9636], [-8182, 9924] _
		]
; Bendah to the Plains of Jarin portal.
Global Const $g_a_AccessKamadanExit[3][2] = [ _
		[-8682, 14485], [-9032, 15438], [-9232, 16304] _
		]
; Plains of Jarin, west and south around the cliffs to the fissure.
Global Const $g_a_AccessJarin[18][2] = [ _
		[18524, -337], [17474, 96], [16324, 355], [15274, -78], [14474, -944], [13724, -1896], _
		[13074, -3022], [12374, -4061], [11674, -5100], [11324, -6226], [10774, -7352], [10224, -8478], _
		[9974, -9546], [10624, -10672], [11374, -11278], [12174, -12144], [13274, -12837], [13761, -13108] _
		]
; Caverns Below Kamadan, through the Corsairs to Ogden and Vekk.
Global Const $g_a_AccessCaverns[22][2] = [ _
		[-5433, 8183], [-4833, 9223], [-4033, 10031], [-3333, 10897], [-2233, 10551], [-1183, 10175], _
		[-133, 10724], [417, 11330], [1517, 11157], [2667, 11070], [3767, 10724], [4617, 11503], _
		[4767, 12687], [4767, 13726], [5167, 14246], [6317, 14332], [7367, 14361], [8417, 14332], _
		[9517, 14332], [10117, 15141], [10117, 16064], [10134, 16742] _
		]
; The Beginning of the End: the run to the Asura Gate.
Global Const $g_a_AccessEscape[31][2] = [ _
		[10117, 16757], [10117, 15545], [9717, 14448], [8517, 14332], [7267, 14361], [5967, 14361], _
		[4867, 14708], [4167, 15920], [3667, 16497], [3717, 17046], [3267, 17306], [1867, 17363], _
		[567, 18345], [-633, 18518], [-1933, 18518], [-3283, 18662], [-3983, 18836], [-4183, 17623], _
		[-4333, 17363], [-5633, 17363], [-6883, 17219], [-7683, 16699], [-9033, 16671], [-10433, 16671], _
		[-11683, 17104], [-12333, 17537], [-12683, 18489], [-13983, 18662], [-15283, 18778], [-16583, 18778], _
		[-18183, 18662] _
		]
; Boreal Station to its exit.
Global Const $g_a_AccessBoreal[5][2] = [ _
		[9980, -27493], [8980, -27667], [7880, -27667], [6830, -27984], [5330, -27919] _
		]
; Ice Cliff Chasms, from Boreal Station to Jora.
Global Const $g_a_AccessJora[7][2] = [ _
		[4380, -27898], [3530, -27234], [3130, -26252], [2780, -25415], [3230, -24347], [3730, -23308], _
		[3579, -22007] _
		]
; Jora to Eye of the North, around the west side and up the east road.
Global Const $g_a_AccessIceCliff[38][2] = [ _
		[3580, -22009], [2780, -21143], [1680, -20450], [580, -20103], [-570, -19497], [-1570, -18977], _
		[-2770, -18804], [-3170, -18285], [-3020, -17794], [-2720, -17274], [-2820, -16928], [-3520, -16235], _
		[-4020, -15600], [-3270, -14994], [-2420, -14157], [-1220, -14330], [30, -14243], [1330, -14243], _
		[2230, -14936], [3230, -15513], [4430, -15802], [5230, -14994], [5630, -14128], [5730, -13031], _
		[6730, -12511], [7880, -12309], [7680, -11039], [7130, -9913], [6330, -9047], [5430, -8701], _
		[4830, -7719], [4030, -6853], [3980, -5670], [4030, -4371], [3580, -3245], [3030, -2292], _
		[2480, -1166], [2557, -276] _
		]

; Walks a route from the point nearest the character.
; $a_i_StopQuest: stop early once that quest is in the log. $a_b_Back: walk the route from its end to its start.
Func Access_Walk(Const ByRef $a_a_Route, $a_s_What, $a_i_StopQuest = 0, $a_b_Back = False)
	Local $l_i_Map = Map_GetMapID()
	Local $l_i_Count = UBound($a_a_Route)
	Local $l_a[$l_i_Count][2], $l_as[$l_i_Count], $i
	For $i = 0 To $l_i_Count - 1
		Local $l_i_From = ($a_b_Back ? $l_i_Count - 1 - $i : $i)
		$l_a[$i][0] = $a_a_Route[$l_i_From][0]
		$l_a[$i][1] = $a_a_Route[$l_i_From][1]
		$l_as[$i] = "move|" & $l_a[$i][0] & "|" & $l_a[$i][1] & "|1"
	Next
	$i = Access_Nearest($l_a)
	; Standing between this point and the next one: go on to the next.
	If $i < $l_i_Count - 1 Then
		Local $l_f_Leg = Sqrt(($l_a[$i + 1][0] - $l_a[$i][0]) ^ 2 + ($l_a[$i + 1][1] - $l_a[$i][1]) ^ 2)
		If Agent_GetDistanceToXY($l_a[$i + 1][0], $l_a[$i + 1][1]) < $l_f_Leg Then $i += 1
	EndIf
	Out("[Move] " & $a_s_What & ".")
	$g_b_StoryEscort = False
	$g_b_StoryPassed = False
	While $i < $l_i_Count
		If $g_b_StoryPaused Then Return False
		If Story_IsWiped() Then
			Story_RecoverWipe()
			Return False
		EndIf
		If $a_i_StopQuest <> 0 And Story_HasQuest($a_i_StopQuest) Then Return True
		Story_RouteAhead($l_as, $i)
		Local $l_b_Done = Story_MoveTo($g_a_StoryAhead[0][0], $g_a_StoryAhead[0][1], True, True)
		Local $l_i_Skip = $g_i_StoryAheadSkip
		$g_i_StoryAheadCount = 0
		$g_i_StoryAheadSkip = 0
		If Map_GetMapID() <> $l_i_Map Or Map_GetInstanceInfo("IsLoading") Then
			If Not Story_SettleCinematics(1000) Then Return False
			If Map_GetMapID() <> $l_i_Map Then Return True
		EndIf
		If $a_i_StopQuest <> 0 And Story_HasQuest($a_i_StopQuest) Then Return True
		If Not $l_b_Done Then
			If Story_IsWiped() Then Story_RecoverWipe()
			If Not $g_b_StoryPaused Then Out("[Move] " & $a_s_What & " stopped short of " & $l_a[$i][0] & ", " & $l_a[$i][1] & ".")
			Return False
		EndIf
		If $l_i_Skip > 0 Then
			$i += $l_i_Skip
		Else
			$i += 1
		EndIf
	WEnd
	$g_b_StoryPassed = False
	Return True
EndFunc

Func Access_Nearest(Const ByRef $a_a_Route)
	Local $l_i_Best = 0, $l_f_Best = 1e9, $i
	For $i = 0 To UBound($a_a_Route) - 1
		Local $l_f_Dist = Agent_GetDistanceToXY($a_a_Route[$i][0], $a_a_Route[$i][1])
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

Func Access_RouteGap(Const ByRef $a_a_Route)
	Local $i = Access_Nearest($a_a_Route)
	Return Agent_GetDistanceToXY($a_a_Route[$i][0], $a_a_Route[$i][1])
EndFunc

Func Access_NearRoute(Const ByRef $a_a_Route, $a_f_Range = 2500)
	Return Access_RouteGap($a_a_Route) <= $a_f_Range
EndFunc

; The NPC or gadget with this name, model or name id nearest (X, Y). 0 when there is none.
Func Access_FindNpc($a_s_Name, $a_f_X, $a_f_Y, $a_f_Range, $a_i_Model = 0, $a_i_NameId = 0)
	Local $l_s_Want = Story_Fold($a_s_Name)
	Local $l_i_Best = 0, $l_f_Best = $a_f_Range
	Local $l_i_Max = Agent_GetMaxAgents(), $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		Local $l_b_Living = Agent_GetAgentInfo($i, "IsLivingType")
		If $l_b_Living Then
			If Agent_GetAgentInfo($i, "IsPlayer") Or Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
			Switch Agent_GetAgentInfo($i, "Allegiance")
				Case $GC_I_ALLEGIANCE_NPC, $GC_I_ALLEGIANCE_ALLY
				Case Else
					ContinueLoop
			EndSwitch
		ElseIf Not Agent_GetAgentInfo($i, "IsGadgetType") Then
			ContinueLoop
		EndIf
		Local $l_f_Dist = Agent_GetDistanceToXY($a_f_X, $a_f_Y, $i)
		If $l_f_Dist >= $l_f_Best Then ContinueLoop
		Local $l_b_Match = False
		If $l_b_Living Then
			If Access_InParty($i) Then ContinueLoop
			Local $l_i_Model = Number(Agent_GetAgentInfo($i, "PlayerNumber"))
			If $a_i_Model <> 0 And $l_i_Model = $a_i_Model Then $l_b_Match = True
			If Not $l_b_Match And $a_i_NameId <> 0 Then $l_b_Match = (Agent_GetNpcInfo($l_i_Model, "NameEnc") = $a_i_NameId)
		EndIf
		If Not $l_b_Match Then $l_b_Match = (Story_Fold(Agent_GetAgentInfo($i, "Name")) = $l_s_Want)
		If Not $l_b_Match Then ContinueLoop
		$l_f_Best = $l_f_Dist
		$l_i_Best = $i
	Next
	Return $l_i_Best
EndFunc

Func Access_InParty($a_i_Agent)
	Local $i
	For $i = 1 To Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
		If Party_GetMyPartyHeroInfo($i, "AgentID") = $a_i_Agent Then Return True
	Next
	For $i = 1 To Party_GetMyPartyInfo("ArrayHenchmanPartyMemberSize")
		If Party_GetMyPartyHenchmanInfo($i, "AgentID") = $a_i_Agent Then Return True
	Next
	Return False
EndFunc

; The NPC nearest (X, Y), as an agent id.
Func Access_NpcAt($a_f_X, $a_f_Y, $a_f_Range)
	Local $l_v = Story_NpcNear($a_f_X, $a_f_Y, $a_f_Range)
	If $l_v = 0 Then Return 0
	Return Story_AgentId($l_v)
EndFunc

; Opens the dialog with this agent. True once the character stands beside it.
Func Access_Open($a_i_Agent)
	If $a_i_Agent = 0 Or Agent_GetAgentPtr($a_i_Agent) = 0 Then Return False
	If Agent_GetDistance($a_i_Agent) > 600 Then Story_MoveTo(Agent_GetAgentInfo($a_i_Agent, "X"), Agent_GetAgentInfo($a_i_Agent, "Y"))
	If $g_b_StoryPaused Or Agent_GetAgentPtr($a_i_Agent) = 0 Then Return False
	Agent_ChangeTarget($a_i_Agent)
	Sleep(150)
	Local $l_b_Gadget = Agent_GetAgentInfo($a_i_Agent, "IsGadgetType")
	If $l_b_Gadget Then
		Agent_GoSignpost($a_i_Agent)
	Else
		Agent_GoNPC($a_i_Agent)
	EndIf
	Local $l_h = TimerInit()
	Sleep(500)
	While TimerDiff($l_h) < 8000 And Agent_GetAgentPtr($a_i_Agent) <> 0 And Agent_GetAgentInfo(-2, "IsMoving")
		If $g_b_StoryPaused Then Return False
		Sleep(150)
	WEnd
	Sleep(600)
	Return Agent_GetAgentPtr($a_i_Agent) <> 0 And Agent_GetDistance($a_i_Agent) < 600
EndFunc

; The story party, with henchmen in the places no hero took. A new character has few or no heroes yet.
; A saved team whose heroes all joined is left as it is.
Func Access_Party()
	If Not Map_GetInstanceInfo("IsOutpost") Then Return True
	Local $l_i_Map = Map_GetMapID()
	; Henchmen left from an earlier try would keep a newly unlocked hero out.
	If Party_GetMyPartyInfo("ArrayHenchmanPartyMemberSize") > 0 Then Team_DropHenchmen("", False)
	If Not Story_PrepareParty() Then Return False
	If $g_b_StoryPaused Then Return False
	If Map_GetMapID() <> $l_i_Map And Not Story_Travel($l_i_Map) Then Return False
	Local $l_i_Max = Number(Map_GetCurrentAreaInfo("MaxPartySize"))
	If $l_i_Max <= 0 Or Story_PartySize() >= $l_i_Max Then Return True
	Local $l_s_Char = Story_NormName(Player_GetCharName())
	Local $l_s_Use = Story_TeamUsed($l_s_Char, "", Story_TeamSize())
	If $l_s_Use <> "" Then
		Local $l_a_Team = Team_Get($l_s_Char, $l_s_Use)
		Local $l_i_Want = Story_TeamHeroes($l_a_Team)
		If $l_i_Want > 0 And Party_GetMyPartyInfo("ArrayHeroPartyMemberSize") >= $l_i_Want Then Return True
	EndIf
	Story_AddHenchmen()
	Story_RememberTeam()
	Out("[Step] Party of " & Story_PartySize() & " for the way into Eye of the North.")
	Return Not $g_b_StoryPaused
EndFunc

; Which campaign's way into Eye of the North this character takes.
Func Access_Campaign()
	Local $l_i_Map = Map_GetMapID()
	Switch $l_i_Map
		Case $MAP_HOLE_OF_ISTAN
			Return $GC_I_MAP_CAMPAIGN_NIGHTFALL
		Case $MAP_TUNNELS_CANTHA
			Return $GC_I_MAP_CAMPAIGN_FACTIONS
		Case $MAP_TUNNELS_KRYTA
			Return $GC_I_MAP_CAMPAIGN_PROPHECIES
	EndSwitch
	Local $l_i_Here = Map_GetCurrentAreaInfo("Campaign")
	If Story_IsKamadan() Then $l_i_Here = $GC_I_MAP_CAMPAIGN_NIGHTFALL
	If Story_IsLionsArch() Then $l_i_Here = $GC_I_MAP_CAMPAIGN_PROPHECIES
	; The campaign the character stands in comes first.
	If Access_CityOpen($l_i_Here) Then Return $l_i_Here
	If Story_HasQuest($QUEST_HOLE_OF_ISTAN) Then Return $GC_I_MAP_CAMPAIGN_NIGHTFALL
	If Story_HasQuest($QUEST_EARTH_MOVE) Then Return $GC_I_MAP_CAMPAIGN_FACTIONS
	If Story_HasQuest($QUEST_WHAT_LIES_BENEATH) Then Return $GC_I_MAP_CAMPAIGN_PROPHECIES
	; From a core outpost, a character who began in Chahbek Village takes the Nightfall way.
	If Map_IsMapUnlocked($GC_I_MAP_ID_CHAHBEK_VILLAGE_OUTPOST) And Access_CityOpen($GC_I_MAP_CAMPAIGN_NIGHTFALL) Then Return $GC_I_MAP_CAMPAIGN_NIGHTFALL
	If Access_CityOpen($GC_I_MAP_CAMPAIGN_FACTIONS) Then Return $GC_I_MAP_CAMPAIGN_FACTIONS
	If Access_CityOpen($GC_I_MAP_CAMPAIGN_NIGHTFALL) Then Return $GC_I_MAP_CAMPAIGN_NIGHTFALL
	If Access_CityOpen($GC_I_MAP_CAMPAIGN_PROPHECIES) Then Return $GC_I_MAP_CAMPAIGN_PROPHECIES
	Return $l_i_Here
EndFunc

Func Access_CityOpen($a_i_Campaign)
	Switch $a_i_Campaign
		Case $GC_I_MAP_CAMPAIGN_NIGHTFALL
			Return Story_IsKamadan() Or Story_MapUnlocked($MAP_KAMADAN)
		Case $GC_I_MAP_CAMPAIGN_FACTIONS
			Return Map_GetMapID() = $MAP_KAINENG Or Story_MapUnlocked($MAP_KAINENG)
		Case $GC_I_MAP_CAMPAIGN_PROPHECIES
			Return Story_IsLionsArch() Or Story_MapUnlocked($MAP_LIONS_ARCH)
	EndSwitch
	Return False
EndFunc

; Hole of Istan: Bendah in Kamadan, the fissure in Plains of Jarin, the caverns, and the run to the Asura Gate.
Func Access_Nightfall()
	If Story_ReachedNorth() Then Return True
	Out("[Step] Entering Eye of the North from Nightfall with Hole of Istan.")
	Local $l_i_Level = Number(Agent_GetAgentInfo(-2, "Level"))
	If $l_i_Level > 0 And $l_i_Level < 10 Then
		$g_s_StoryBlocked = "Hole of Istan needs level 10. This character is level " & $l_i_Level & "."
		Return False
	EndIf
	If Map_GetMapID() = $MAP_PLAINS_OF_JARIN And (Not Story_HasQuest($QUEST_HOLE_OF_ISTAN) Or Not Access_NearRoute($g_a_AccessJarin)) Then
		If Not Story_Travel($MAP_KAMADAN) Then Return False
	EndIf
	If Map_GetMapID() <> $MAP_HOLE_OF_ISTAN And Map_GetMapID() <> $MAP_PLAINS_OF_JARIN Then
		If Not Access_LeaveKamadan() Then Return False
	EndIf
	If Map_GetMapID() = $MAP_PLAINS_OF_JARIN Then
		If Access_RecruitMox() And Access_WantsMox() Then
			Out("[Step] Going back to Kamadan to bring M.O.X.")
			If Not Story_Travel($MAP_KAMADAN) Then Return False
			If Not Access_LeaveKamadan() Then Return False
		EndIf
		If $g_b_StoryPaused Then Return False
		If Map_GetMapID() <> $MAP_PLAINS_OF_JARIN Then Return False
		If Not Access_Walk($g_a_AccessJarin, "Walking to the fissure in Plains of Jarin") Then Return False
		If Map_GetMapID() = $MAP_PLAINS_OF_JARIN And Not Access_EnterFissure() Then Return False
	EndIf
	If Map_GetMapID() <> $MAP_HOLE_OF_ISTAN Then Return Story_ReachedNorth()
	If Not Story_WaitReady() Then Return False
	If Not Story_HasQuest($QUEST_BEGINNING_OF_THE_END) Then
		If Not Story_WaitMs(2000) Then Return False
		$g_i_StoryFleeQuest = $QUEST_BEGINNING_OF_THE_END
		Local $l_b_Walked = Access_Walk($g_a_AccessCaverns, "Walking through Caverns Below Kamadan", $QUEST_BEGINNING_OF_THE_END)
		$g_i_StoryFleeQuest = 0
		If Not $l_b_Walked Then Return False
		If Not Access_WaitEscape() Then Return False
	EndIf
	If Map_GetMapID() <> $MAP_HOLE_OF_ISTAN Then Return Story_ReachedNorth()
	Return Access_Escape()
EndFunc

Func Access_LeaveKamadan()
	If Not Story_Travel($MAP_KAMADAN) Then
		If Not $g_b_StoryPaused And Not Story_MapUnlocked($MAP_KAMADAN) Then $g_s_StoryBlocked = "Kamadan is not unlocked on this character."
		Return False
	EndIf
	; The party first: putting it together can leave Kamadan and come back.
	If Not Access_Party() Then Return False
	If Not Story_IsKamadan() Then Return False
	If Not Story_HasQuest($QUEST_HOLE_OF_ISTAN) Or Not Access_NearRoute($g_a_AccessKamadanExit, 1000) Then
		If Not Access_ToBendah() Then Return False
	EndIf
	If Not Story_HasQuest($QUEST_HOLE_OF_ISTAN) And Not Access_TakeHoleOfIstan() Then Return False
	If Not Access_Walk($g_a_AccessKamadanExit, "Walking to the Plains of Jarin portal") Then Return False
	If Not Story_Exit(-9253, 17219, $MAP_PLAINS_OF_JARIN) Then Return False
	Return Map_GetMapID() = $MAP_PLAINS_OF_JARIN
EndFunc

; Takes whichever way to Bendah starts nearest.
Func Access_ToBendah()
	Local $l_s_What = "Walking to Bendah in Kamadan"
	Local $l_f_Main = Access_RouteGap($g_a_AccessKamadan)
	Local $l_f_Consulate = Access_RouteGap($g_a_AccessKamadanConsulate)
	Local $l_f_Docks = Access_RouteGap($g_a_AccessKamadanDocks)
	Local $l_f_North = Access_RouteGap($g_a_AccessKamadanNorth)
	Local $l_f_West = Access_RouteGap($g_a_AccessKamadanWest)
	Local $l_f_Best = $l_f_Main
	If $l_f_Consulate < $l_f_Best Then $l_f_Best = $l_f_Consulate
	If $l_f_Docks < $l_f_Best Then $l_f_Best = $l_f_Docks
	If $l_f_North < $l_f_Best Then $l_f_Best = $l_f_North
	If $l_f_West < $l_f_Best Then $l_f_Best = $l_f_West
	If $l_f_Best = $l_f_Main Then Return Access_Walk($g_a_AccessKamadan, $l_s_What)
	If $l_f_Best = $l_f_Consulate Then Return Access_Walk($g_a_AccessKamadanConsulate, $l_s_What)
	If $l_f_Best = $l_f_Docks Then Return Access_Walk($g_a_AccessKamadanDocks, $l_s_What)
	If $l_f_Best = $l_f_North Then Return Access_Walk($g_a_AccessKamadanNorth, $l_s_What)
	If Not Access_Walk($g_a_AccessKamadanWest, "Walking across Kamadan") Then Return False
	Return Access_Walk($g_a_AccessKamadan, $l_s_What)
EndFunc

Func Access_TakeHoleOfIstan()
	Local $l_i_Try
	For $l_i_Try = 1 To 3
		If $g_b_StoryPaused Then Return False
		Local $l_i_Bendah = Access_FindNpc("Bendah", -8793, 14255, 1500, $MODEL_BENDAH, $ACCESS_BENDAH_NAME)
		If $l_i_Bendah = 0 Then $l_i_Bendah = Access_NpcAt(-8793, 14255, 250)
		If $l_i_Bendah = 0 Then
			Out("[Dialog] Bendah was not found in Kamadan.")
			Sleep(1000)
			ContinueLoop
		EndIf
		If Access_Open($l_i_Bendah) Then
			Story_SendDialogs("0x" & Hex($DIALOG_HOLE_ACCEPT, 6))
			If Story_WaitHasQuest($QUEST_HOLE_OF_ISTAN, 4000) Then
				Out("[Quest] Hole of Istan taken from Bendah.")
				Story_ClearTalkTarget()
				Return True
			EndIf
		EndIf
	Next
	If Not $g_b_StoryPaused Then $g_s_StoryBlocked = "Bendah did not give Hole of Istan. Check that the account has Eye of the North."
	Return False
EndFunc

; M.O.X. stands just outside Kamadan until recruited. True when M.O.X. was recruited now.
Func Access_RecruitMox()
	If $g_b_AccessMoxTried Or Story_HeroUnlocked($GC_I_HERO_ID_MOX) Then Return False
	If Agent_GetDistanceToXY(18191, 167) > 2500 Then Return False
	$g_b_AccessMoxTried = True
	Sleep(1000)
	Local $l_i_Mox = Access_FindNpc("M.O.X.", 18191, 167, 1200)
	If $l_i_Mox = 0 Then
		; M.O.X.'s name may not read. The NPC standing on that spot is M.O.X.
		$l_i_Mox = Access_NpcAt(18191, 167, 300)
		If $l_i_Mox = 0 Then Return False
	EndIf
	Out("[Quest] Recruiting M.O.X.")
	If Not Access_Open($l_i_Mox) Then Return False
	Story_SendDialogs("0x85")
	Local $l_h = TimerInit()
	While TimerDiff($l_h) < 4000 And Not Story_HeroUnlocked($GC_I_HERO_ID_MOX)
		If $g_b_StoryPaused Then Return False
		Sleep(250)
	WEnd
	Story_ClearTalkTarget()
	If Story_HeroUnlocked($GC_I_HERO_ID_MOX) Then
		Out("[Quest] M.O.X. is recruited.")
		Return True
	EndIf
	Out("[Quest] M.O.X. was not recruited. Going on without M.O.X.")
	Return False
EndFunc

; M.O.X. joins the story party, or a saved team that names M.O.X.
Func Access_WantsMox()
	Local $l_s_Char = Story_NormName(Player_GetCharName())
	Local $l_s_Use = Story_TeamUsed($l_s_Char, "", Story_TeamSize())
	If $l_s_Use = "" Then Return True
	Local $l_a_Team = Team_Get($l_s_Char, $l_s_Use), $i
	If Story_TeamHeroes($l_a_Team) = 0 Then Return True
	For $i = 1 To $TEAM_HEROES
		If $l_a_Team[$i][0] = $GC_I_HERO_ID_MOX Then Return True
	Next
	Return False
EndFunc

Func Access_FindFissure()
	Local $l_f_X = 13761, $l_f_Y = -13108
	Local $l_i = Access_FindNpc("Fissure", $l_f_X, $l_f_Y, 1500)
	If $l_i <> 0 Then Return $l_i
	If Story_QuestMapTo($QUEST_HOLE_OF_ISTAN) = $MAP_PLAINS_OF_JARIN Then
		Local $l_f_MX = Number(Quest_GetQuestInfo($QUEST_HOLE_OF_ISTAN, "MarkerX"))
		Local $l_f_MY = Number(Quest_GetQuestInfo($QUEST_HOLE_OF_ISTAN, "MarkerY"))
		If Sqrt(($l_f_MX - $l_f_X) ^ 2 + ($l_f_MY - $l_f_Y) ^ 2) < 1500 Then
			$l_f_X = $l_f_MX
			$l_f_Y = $l_f_MY
		EndIf
	EndIf
	$l_i = Access_NpcAt($l_f_X, $l_f_Y, 700)
	If $l_i = 0 Then $l_i = Story_FindGadgetAt($l_f_X, $l_f_Y, 700)
	If $l_i = 0 Then
		Local $l_i_Quest = Story_FindQuestNpc(1500)
		If $l_i_Quest <> 0 And Agent_GetDistanceToXY($l_f_X, $l_f_Y, $l_i_Quest) < 1000 Then $l_i = $l_i_Quest
	EndIf
	Return $l_i
EndFunc

; "Explore the fissure." and "Yes."
Func Access_EnterFissure()
	Local $l_as_Tries[3] = ["0x84", "0x86,0x84", "0x84"]
	Local $l_i_Try
	For $l_i_Try = 0 To UBound($l_as_Tries) - 1
		If $g_b_StoryPaused Then Return False
		If Story_IsWiped() Then
			Story_RecoverWipe()
			Return False
		EndIf
		If Story_EnemyNear(1100) Then Story_CombatTick()
		Local $l_i_Fissure = Access_FindFissure()
		If $l_i_Fissure = 0 Then
			Out("[Dialog] The fissure was not found.")
			Story_WaitMs(1500)
			ContinueLoop
		EndIf
		If Not Access_Open($l_i_Fissure) Then ContinueLoop
		Story_SendDialogs($l_as_Tries[$l_i_Try])
		Local $l_h = TimerInit()
		While TimerDiff($l_h) < 8000 And Map_GetMapID() = $MAP_PLAINS_OF_JARIN And Not Map_GetInstanceInfo("IsLoading")
			If $g_b_StoryPaused Then Return False
			Sleep(200)
		WEnd
		If Map_GetMapID() <> $MAP_PLAINS_OF_JARIN Or Map_GetInstanceInfo("IsLoading") Then Return Story_WaitMap($MAP_HOLE_OF_ISTAN, 45000)
	Next
	If Not $g_b_StoryPaused Then $g_s_StoryBlocked = "The fissure in Plains of Jarin did not lead into Caverns Below Kamadan."
	Return False
EndFunc

; The cinematic at Ogden and Vekk hands out The Beginning of the End.
Func Access_WaitEscape()
	Local $l_h = TimerInit()
	Local $l_h_All = TimerInit()
	While TimerDiff($l_h) < 15000 And TimerDiff($l_h_All) < 180000
		If $g_b_StoryPaused Or Story_ClientGone() Then Return False
		If Story_IsWiped() Then
			Story_RecoverWipe()
			Return False
		EndIf
		If Story_PlayingCinematic() Or Map_GetInstanceInfo("IsLoading") Or Story_OnCinematicMap() Then
			If Not Story_SettleCinematics(1000) Then Return False
			$l_h = TimerInit()
		EndIf
		If Map_GetMapID() <> $MAP_HOLE_OF_ISTAN Then Return True
		If Story_HasQuest($QUEST_BEGINNING_OF_THE_END) Then Return True
		Sleep(200)
	WEnd
	Out("[Quest] The Beginning of the End is not in the log. Running for the Asura Gate anyway.")
	Return True
EndFunc

; Three minutes to reach the Asura Gate. The Destroyers are left behind.
Func Access_Escape()
	Out("[Step] The Beginning of the End: running to the Asura Gate without fighting.")
	Local $l_i_Heroes = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
	If $l_i_Heroes > 8 Then $l_i_Heroes = 8
	Local $l_ai_Was[9], $i
	For $i = 1 To $l_i_Heroes
		$l_ai_Was[$i] = Party_GetHeroFlagInfo($i, "Behavior")
		Party_SetHeroAggression($i, 2)
		Sleep(100)
	Next
	$g_b_StoryFlee = True
	Local $l_b_Ok = Access_Walk($g_a_AccessEscape, "Running to the Asura Gate")
	If $l_b_Ok And Map_GetMapID() = $MAP_HOLE_OF_ISTAN Then $l_b_Ok = Access_EnterGate()
	$g_b_StoryFlee = False
	If Not $g_b_StoryPaused And Map_GetMapID() <> $MAP_HOLE_OF_ISTAN Then
		Story_SettleCinematics(2000)
		If Not Story_ReachedNorth() Then Story_WaitMap($MAP_BOREAL, 30000)
	EndIf
	If Story_ClientReady() Then
		For $i = 1 To $l_i_Heroes
			If $i > Party_GetMyPartyInfo("ArrayHeroPartyMemberSize") Then ExitLoop
			Party_SetHeroAggression($i, $l_ai_Was[$i])
			Sleep(100)
		Next
	EndIf
	If Not $l_b_Ok And Not $g_b_StoryPaused And Map_GetMapID() = $MAP_HOLE_OF_ISTAN Then
		; The escape is timed, so the next try starts again from Kamadan.
		Out("[Step] The escape to the Asura Gate failed. Going back to Kamadan.")
		Story_Travel($MAP_KAMADAN)
		Return False
	EndIf
	If Map_GetMapID() = $MAP_BOREAL Then Out("[Step] Arrived at Boreal Station.")
	Return Map_GetMapID() = $MAP_BOREAL Or Story_ReachedNorth()
EndFunc

Func Access_EnterGate()
	Story_MoveTo(-18684, 19064)
	Local $l_h = TimerInit()
	Local $l_h_Sent = 0
	While TimerDiff($l_h) < 20000
		If $g_b_StoryPaused Or Story_ClientGone() Then Return False
		If Map_GetMapID() <> $MAP_HOLE_OF_ISTAN Or Map_GetInstanceInfo("IsLoading") Then Return Story_WaitReady()
		If Story_IsWiped() Then
			Story_RecoverWipe()
			Return False
		EndIf
		If Story_PlayingCinematic() Then
			Story_SkipCinematic()
		ElseIf $l_h_Sent = 0 Or TimerDiff($l_h_Sent) > 2000 Then
			Story_SendMove(-18775, 19097, 0)
			$l_h_Sent = TimerInit()
		EndIf
		Sleep(200)
	WEnd
	Out("[Move] The Asura Gate did not take the party to Boreal Station.")
	Return False
EndFunc

; Boreal Station to Jora in Ice Cliff Chasms.
Func Access_ToJora()
	If Map_GetMapID() <> $MAP_ICE_CLIFF Then
		If Not Story_Travel($MAP_BOREAL) Then Return False
		If Not Access_Party() Then Return False
		If Map_GetMapID() <> $MAP_BOREAL Then Return False
		If Not Access_Walk($g_a_AccessBoreal, "Walking out of Boreal Station") Then Return False
		If Not Story_Exit(4684, -27869, $MAP_ICE_CLIFF) Then Return False
		If Map_GetMapID() <> $MAP_ICE_CLIFF Then Return False
	EndIf
	Return Access_Walk($g_a_AccessJora, "Walking to Jora")
EndFunc

; Jora's talk for Against the Destroyers. She needs a while after the party arrives.
Func Access_TalkJora()
	If Story_ObjectiveState($QUEST_AGAINST_DESTROYERS, "Speak with Jora") = 1 Then Return True
	Out("[Quest] Waiting for Jora.")
	If Not Story_WaitMs(15000) Then Return False
	Local $l_i_Try
	For $l_i_Try = 1 To 3
		If $g_b_StoryPaused Then Return False
		If Story_IsWiped() Then
			Story_RecoverWipe()
			Return False
		EndIf
		Local $l_i_Jora = Access_FindNpc("Jora", 3537, -21937, 2500, $MODEL_JORA)
		If $l_i_Jora = 0 Then $l_i_Jora = Access_FindNpc("Jora", 3537, -21937, 2500, $MODEL_JORA_ALT)
		If $l_i_Jora = 0 Then $l_i_Jora = Access_NpcAt(3537, -21937, 400)
		If $l_i_Jora <> 0 And Access_Open($l_i_Jora) Then
			Story_SendDialogs("0x" & Hex($DIALOG_DESTROYERS_STEP, 6))
			Story_WaitCinematic(2500, 120000)
			Story_ClearTalkTarget()
			Sleep(1000)
			Story_ForgetObjectives()
			If Story_ObjectiveState($QUEST_AGAINST_DESTROYERS, "Speak with Jora") <> 0 Then Return True
		EndIf
		If Not Story_WaitMs(3000) Then Return False
	Next
	Out("[Quest] Jora's talk did not finish.")
	Return False
EndFunc

Func Access_BorealToNorth()
	If Story_IsEotn() Or Map_GetMapID() = $MAP_HOM Then Return True
	Local $l_b_Past = False
	If Map_GetMapID() = $MAP_ICE_CLIFF Then
		Local $l_f_Jora = Access_RouteGap($g_a_AccessJora), $l_f_On = Access_RouteGap($g_a_AccessIceCliff)
		If $l_f_Jora > 2500 And $l_f_On > 2500 Then
			; Elsewhere in Ice Cliff Chasms: start again from Boreal Station.
			If Not Story_Travel($MAP_BOREAL) Then Return False
		ElseIf Access_Nearest($g_a_AccessIceCliff) > 0 And $l_f_On < $l_f_Jora Then
			$l_b_Past = (Story_ObjectiveState($QUEST_AGAINST_DESTROYERS, "Speak with Jora") <> 0)
			If Not $l_b_Past And Not Access_Walk($g_a_AccessIceCliff, "Walking back to Jora", 0, True) Then Return False
		EndIf
	EndIf
	If Not $l_b_Past Then
		If Not Access_ToJora() Then Return False
		Access_TalkJora()
		If $g_b_StoryPaused Or Map_GetMapID() <> $MAP_ICE_CLIFF Then Return False
	EndIf
	If Not Access_Walk($g_a_AccessIceCliff, "Walking through Ice Cliff Chasms to Eye of the North") Then Return False
	If Map_GetMapID() = $MAP_ICE_CLIFF Then
		; Reaching this spot can load Eye of the North by itself.
		Local $l_h = TimerInit()
		While TimerDiff($l_h) < 5000 And Map_GetMapID() = $MAP_ICE_CLIFF And Not Map_GetInstanceInfo("IsLoading")
			If $g_b_StoryPaused Then Return False
			Sleep(200)
		WEnd
		If Map_GetMapID() = $MAP_ICE_CLIFF And Not Map_GetInstanceInfo("IsLoading") Then
			Story_MoveTo(478, 1293)
			If Map_GetMapID() = $MAP_ICE_CLIFF Then Story_Exit(-641.25, 2069.27, $MAP_EOTN)
		EndIf
	EndIf
	If $g_b_StoryPaused Then Return False
	Story_SettleCinematics(1500)
	Return Story_IsEotn() Or Map_GetMapID() = $MAP_HOM
EndFunc
