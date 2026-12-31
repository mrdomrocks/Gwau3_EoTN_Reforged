#include-once

; Against the Charr (Zaishen Mission 1003; bonus = Hard Mode), EotN quest 790 out of Longeye's Ledge.
; - Quest from the Scrying Pool (5959) in the Hall of Monuments if missing: 0x64D, then 0x316 (0x654 is past visions).
; - No Enter Mission: through Grothmar Wardowns (649) to the Vanguard Helmet (6092, 0x84); cinematic (716), mission (665).
; - East along the bottom to the Charr camp, north into the fort: Harvest Soulreign (6595); his death completes the quest.
;   Optional objectives skipped.
; - Every party member needs Search for the Ebon Vanguard's reward for the helmet to start it (wiki).

Global Const $MSN_ATC_QUEST = 790
Global Const $MSN_ATC_OUTPOST = $GC_I_MAP_ID_LONGEYES_LEDGE ; 650
Global Const $MSN_ATC_EOTN = $GC_I_MAP_ID_EYE_OF_THE_NORTH_OUTPOST ; 642
Global Const $MSN_ATC_HOM = $GC_I_MAP_ID_HALL_OF_MONUMENTS ; 646
Global Const $MSN_ATC_WARDOWNS = 649, $MSN_ATC_MAP = 665
Global Const $MSN_ATC_POOL = 5959, $MSN_ATC_POOL_X = -6662, $MSN_ATC_POOL_Y = 6584
Global Const $MSN_ATC_REFUGEE = 2036, $MSN_ATC_REFUGEE_X = -21765, $MSN_ATC_REFUGEE_Y = 11480
Global Const $MSN_ATC_HELMET = 6092, $MSN_ATC_HELMET_X = -9580, $MSN_ATC_HELMET_Y = -2860
Global Const $MSN_ATC_BOSS = 6595, $MSN_ATC_BOSS_X = 19802, $MSN_ATC_BOSS_Y = 3685
Global Const $MSN_ATC_ATTEMPTS = 2
; Eye of the North outpost to the Hall of Monuments door (last point in the door)
Global Const $g_a_MsnAtcToHom[2][2] = [[-2972, 3818], [-4873, 5284]]
; Longeye's Ledge to its Grothmar Wardowns door
Global Const $g_a_MsnAtcToWardowns[2][2] = [[-22854, 14901], [-21938, 12814]]
; Grothmar Wardowns, from the Refugee to the Vanguard Helmet
Global Const $g_a_MsnAtcToHelmet[25][2] = [ _
    [-20840, 11205], [-20202, 10839], [-19701, 10345], [-19230, 9803], [-18716, 9312], [-18213, 8816], _
    [-17720, 8302], [-17234, 7770], [-16768, 7208], [-16179, 6769], [-15654, 6287], [-15168, 5763], _
    [-14675, 5259], [-14160, 4736], [-13659, 4228], [-13190, 3696], [-12760, 3123], [-12301, 2557], _
    [-11951, 1939], [-11639, 1289], [-11328, 650], [-11037, -2], [-10606, -566], [-10296, -1217], _
    [-9916, -2350] _
]
; The mission, start to the fort
Global Const $g_a_MsnAtcRoute[58][2] = [ _
    [-9334, -3090], [-9521, -2409], [-9735, -1726], [-9825, -1016], [-9229, -641], [-8603, -286], _
    [-7971, 72], [-7267, 278], [-6588, 54], [-5915, -191], [-5227, -405], [-4532, -622], _
    [-3849, -830], [-3159, -1030], [-2518, -1318], [-1851, -1075], [-1239, -1448], [-620, -1815], _
    [-4, -2186], [624, -2528], [1266, -2855], [1978, -3205], [2576, -3602], [3288, -3802], _
    [3993, -3767], [4707, -3818], [5430, -3955], [5986, -4426], [6677, -4648], [7355, -4865], _
    [7972, -5218], [8663, -5417], [9338, -5646], [9887, -6087], [10525, -6410], [11251, -6464], _
    [11969, -6391], [12665, -6469], [13377, -6481], [14065, -6320], [14714, -5974], [15293, -5580], _
    [15852, -5133], [16428, -4690], [17033, -4329], [17651, -3939], [18234, -3513], [18508, -2862], _
    [18596, -2134], [18671, -1418], [18717, -708], [18649, 7], [18628, 708], [19313, 479], _
    [19514, 1172], [19346, 1870], [19397, 2592], [19596, 3283] _
]

; True once the mission is completed
Func Msn_RunAgainstTheCharr()
    ; After a reconnect (Wardowns or mission): carry on from the saved step
    If Msn_CarryingOn(Map_GetMapID() = $MSN_ATC_WARDOWNS ? $MSN_ATC_WARDOWNS : $MSN_ATC_MAP) Then
        Local $l_b_In = Map_GetMapID() = $MSN_ATC_MAP
        If Not $l_b_In Then $l_b_In = Msn_AtcEnter()
        If $l_b_In And Msn_AtcMission() Then
            Msn_AtcMapOut($MSN_ATC_OUTPOST)
            Return True
        EndIf
        If Msn_ShouldStop() Then Return False
        $g_s_MsnCarryOn = "" ; in the Wardowns with a mission step saved: fresh go
        If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_ATC_OUTPOST)
    EndIf
    If Not Msn_AtcGetQuest() Then Return False
    If Not Msn_TravelInto($MSN_ATC_OUTPOST, "Longeye's Ledge") Then Return False
    If Not Msn_SetMissionMode() Then Return False

    For $l_i_Attempt = 1 To Msn_Attempts($MSN_ATC_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_ATC_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        If Not Quest_GetQuestInfo($MSN_ATC_QUEST, "HasQuest") And Not Msn_AtcGetQuest() Then Return False
        Msn_Log("Against the Charr (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_ATC_ATTEMPTS) & "): out to Grothmar Wardowns.")
        If Msn_AtcEnter() Then
            If Msn_AtcMission() Then
                Msn_AtcMapOut($MSN_ATC_OUTPOST)
                Return True
            EndIf
        EndIf
        If Msn_ShouldStop() Then Return False
        If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_ATC_OUTPOST)
        If Map_GetMapID() <> $MSN_ATC_OUTPOST And Not Msn_TravelInto($MSN_ATC_OUTPOST, "Longeye's Ledge") Then Return False
        If Not Msn_SetMissionMode() Then Return False
    Next
    Return False
EndFunc

; Longeye's Ledge through Grothmar Wardowns to the Vanguard Helmet and into the mission. True once in it.
Func Msn_AtcEnter()
    If Map_GetMapID() = $MSN_ATC_OUTPOST Then
        Msn_Log("Waiting 3 s for the outpost to settle.")
        Sleep(3000)
        Msn_SaveStep(0) ; fresh go
        If Not Msn_AtcWalkInto($g_a_MsnAtcToWardowns, $MSN_ATC_WARDOWNS) Then
            Msn_Log("Didn't get out to Grothmar Wardowns.")
            Return False
        EndIf
        Sleep(1000)
    EndIf
    If Map_GetMapID() <> $MSN_ATC_WARDOWNS Then Return False
    Msn_MissionStart()
    ; Numbered steps (Msn_Step): 1-2 in the Wardowns, 3-4 in the mission
    ; The blessing ends on a map change, so it is taken again whenever this map is entered.
    If Not Msn_VanguardPatrolOn() Then Msn_AtcBlessing()
    If Msn_Step(1, "the Ascalonian Refugee") Then
        If Not Msn_VanguardPatrolOn() Then Msn_AtcBlessing()
    EndIf
    If Msn_Step(2, "to the Vanguard Helmet and into the mission") Then
        Msn_Log("To the Vanguard Helmet.")
        If Not Msn_MissionWalk($g_a_MsnAtcToHelmet, 0, UBound($g_a_MsnAtcToHelmet) - 1, "Wardowns route") Then Return False
        Return Msn_AtcHelmet()
    EndIf
    ; In the Wardowns with mission steps saved: can't carry on from here
    Return False
EndFunc

; True when Vanguard Patrol, one of its ranks, or Veteran Vanguard Patrol is on.
; The effect on the character is 2457, with ranks 2458-2460. 2578 is the other listed id.
Func Msn_VanguardPatrolOn()
    Local $l_ai[10] = [2457, 2458, 2459, 2460, 2550, 2578, 2579, 2580, 2581, 2582]
    Local $i
    For $i = 0 To 9
        If Agent_GetAgentEffectInfo(-2, $l_ai[$i], "HasEffect") Then Return True
        If Agent_GetAgentEffectInfo(-2, $l_ai[$i]) <> 0 Then Return True
    Next
    Return False
EndFunc

; The refugee by the Longeye exit gives Vanguard Patrol. 0x84 sent before the dialog opens is lost, so the talk waits and the effect is checked.
Func Msn_AtcBlessing()
    If Msn_VanguardPatrolOn() Then
        Msn_Log("Vanguard Patrol is on.")
        Return
    EndIf
    Local $l_i_Npc = $MSN_ATC_REFUGEE
    If Msn_FindNpc(2037, $MSN_ATC_REFUGEE_X, $MSN_ATC_REFUGEE_Y) <> 0 And Msn_FindNpc($MSN_ATC_REFUGEE, $MSN_ATC_REFUGEE_X, $MSN_ATC_REFUGEE_Y) = 0 Then $l_i_Npc = 2037
    Local $l_i_Try, $l_i_Wait
    For $l_i_Try = 1 To 3
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return
        If Msn_VanguardPatrolOn() Then ExitLoop
        Msn_Log('Talking to the Ascalonian Refugee for Vanguard Patrol ("For Ascalon!"), try ' & $l_i_Try & " of 3.")
        If Msn_TalkToNpc($l_i_Npc, $MSN_ATC_REFUGEE_X, $MSN_ATC_REFUGEE_Y, "Ascalonian Refugee") Then
            Sleep(1000)
            Ui_Dialog(0x84)
            For $l_i_Wait = 1 To 8
                Sleep(400)
                If Msn_VanguardPatrolOn() Then ExitLoop
            Next
        EndIf
    Next
    If Msn_VanguardPatrolOn() Then
        Msn_Log("Vanguard Patrol is on.")
    Else
        Msn_Log("Vanguard Patrol is not on.")
    EndIf
EndFunc

; Examines the Vanguard Helmet (0x84) till it takes us in. A 0x84 sent before the dialog opens is lost, so with no
; cinematic or load 15 s on it's examined again, foes fought first.
Func Msn_AtcHelmet()
    Local Const $l_i_Tries = 4
    For $l_i_Try = 1 To $l_i_Tries
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If $l_i_Try > 1 Then
            Msn_Log("The helmet didn't take us anywhere — fighting what's near and examining it again (try " & $l_i_Try & " of " & $l_i_Tries & ").")
            If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
            Msn_WalkUpTo($MSN_ATC_HELMET_X, $MSN_ATC_HELMET_Y, $l_i_Try)
        EndIf
        If Msn_TalkToNpc($MSN_ATC_HELMET, $MSN_ATC_HELMET_X, $MSN_ATC_HELMET_Y, "Vanguard Helmet") Then
            Sleep(700)
            Ui_Dialog(0x84) ; "Do you want to examine the helmet?" - "Yes."
        EndIf
        ; Cinematic (716) or mission: wait up to a minute
        Local $l_h_Wait = TimerInit(), $l_b_Going = False
        While TimerDiff($l_h_Wait) < ($l_b_Going ? 60000 : 15000)
            If Msn_ShouldStop() Then Return False
            If Game_GetGameInfo("IsCinematic") Then
                $l_b_Going = True
                Cinematic_SkipCinematic()
            EndIf
            If Map_GetInstanceInfo("IsLoading") Or Map_GetMapID() <> $MSN_ATC_WARDOWNS Then $l_b_Going = True
            If Map_GetMapID() = $MSN_ATC_MAP And Map_GetInstanceInfo("IsExplorable") And Not Map_GetInstanceInfo("IsLoading") _
                    And Not Game_GetGameInfo("IsCinematic") And Agent_GetAgentPtr(-2) <> 0 Then
                Sleep(2000)
                Return True
            EndIf
            Sleep(500)
        WEnd
        ; Somewhere else: a retry can't find the helmet
        If $l_b_Going Then ExitLoop
    Next
    Msn_Log("The helmet didn't take us into the mission (in map " & Map_GetMapID() & ").")
    Return False
EndFunc

; True once the quest's reward is given or the closing cinematic starts
Func Msn_AtcMission()
    Msn_MissionStart()
    If Msn_Step(3, "east to the Charr camp") Then
        Msn_Log("East to the Charr camp.")
        Local $l_b_Walked = Msn_MissionWalk($g_a_MsnAtcRoute, 0, UBound($g_a_MsnAtcRoute) - 1, "Charr camp route")
        If Not $l_b_Walked And Not Msn_AtcDone() Then
            $g_b_Vanquisher_TransitOnly = False
            If Msn_PartyWiped() Then Msn_Log("The party died — the mission failed.")
            Return False
        EndIf
    EndIf
    If Msn_Step(4, "Harvest Soulreign") Then
        If Not Msn_AtcDone() Then Msn_KillBoss($MSN_ATC_BOSS, $MSN_ATC_BOSS_X, $MSN_ATC_BOSS_Y, "Harvest Soulreign", $MSN_ATC_MAP, 300000)
    EndIf
    ; Keep fighting while the reward comes through
    Local $l_h_Wait = TimerInit()
    While Not Msn_AtcDone() And TimerDiff($l_h_Wait) < 30000
        If Msn_ShouldStop() Or Msn_MissionDown() Then ExitLoop
        If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        Sleep(500)
    WEnd
    $g_b_Vanquisher_TransitOnly = False
    If Not Msn_AtcDone() Then
        Msn_Log("Harvest Soulreign's down or gone, but Against the Charr isn't done.")
        Return False
    EndIf
    Msn_Log("Against the Charr done.")
    Return True
EndFunc

; The mission ends in an explorable: past the cinematic, travel to the given outpost.
; With no outpost, the older missions still leave through Embark Beach.
Func Msn_AtcMapOut($a_i_Outpost = 0)
    Local $l_h_Wait = TimerInit()
    While Game_GetGameInfo("IsCinematic") And TimerDiff($l_h_Wait) < 30000
        Cinematic_SkipCinematic()
        Sleep(1000)
    WEnd
    Sleep(1000)
    If Map_GetInstanceInfo("IsOutpost") Then Return
    If $a_i_Outpost <> 0 Then
        Msn_Log("The mission leaves us out in the explorable — travelling to the mission outpost.")
        If Not Travel_To($a_i_Outpost) Then
            Msn_Log("Couldn't travel out — resigning instead.")
            Msn_LeaveMission($a_i_Outpost)
        EndIf
        Return
    EndIf
    Msn_Log("The mission leaves us out in the explorable — travelling to Embark Beach.")
    If Not Msn_GoToEmbarkBeach() And Not Msn_AtcAwaitMap($MSN_MAP_EMBARK_BEACH, 30000) Then
        Msn_Log("Couldn't travel out — resigning instead.")
        Msn_LeaveMission($MSN_MAP_EMBARK_BEACH)
    EndIf
EndFunc

; The quest's reward given (it's gone from the log), or the closing cinematic
Func Msn_AtcDone()
    Return Game_GetGameInfo("IsCinematic") Or Not Quest_GetQuestInfo($MSN_ATC_QUEST, "HasQuest")
EndFunc

; Gets the quest from the Scrying Pool if it isn't in the log
Func Msn_AtcGetQuest()
    If Quest_GetQuestInfo($MSN_ATC_QUEST, "HasQuest") Then
        Msn_Log("Against the Charr is already in the quest log.")
        Return True
    EndIf
    Msn_Log("Against the Charr isn't in the quest log — getting it from the Scrying Pool in the Hall of Monuments.")
    If Map_GetMapID() <> $MSN_ATC_HOM Then
        If Not Msn_InMap($MSN_ATC_EOTN) Or Not Map_GetInstanceInfo("IsOutpost") Then
            Msn_Log("Travelling to Eye of the North.")
            Travel_To($MSN_ATC_EOTN)
            If Not Msn_AtcAwaitMap($MSN_ATC_EOTN, 30000) Then
                Msn_Log("Couldn't travel to Eye of the North.")
                Return False
            EndIf
            Sleep(2000) ; settled in
        EndIf
        Msn_Log("Walking into the Hall of Monuments.")
        If Not Msn_AtcWalkInto($g_a_MsnAtcToHom, $MSN_ATC_HOM) Then
            Msn_Log("Didn't get into the Hall of Monuments.")
            Return False
        EndIf
        Sleep(2000)
    EndIf
    ; Retried till the quest's in the log (a choice sent before the dialog opens is lost)
    Local Const $l_i_Tries = 4
    For $l_i_Try = 1 To $l_i_Tries
        If Msn_ShouldStop() Then Return False
        If $l_i_Try > 1 Then
            Msn_Log("The Scrying Pool didn't give Against the Charr — up to it again (try " & $l_i_Try & " of " & $l_i_Tries & ").")
            Msn_WalkUpTo($MSN_ATC_POOL_X, $MSN_ATC_POOL_Y, $l_i_Try)
        EndIf
        If Msn_TalkToNpc($MSN_ATC_POOL, $MSN_ATC_POOL_X, $MSN_ATC_POOL_Y, "Scrying Pool") Then
            Sleep(700)
            Ui_Dialog(0x64D) ; "Upon what do you seek guidance?"
            Sleep(1000)
            Ui_Dialog(0x316) ; "Against the Charr"
        EndIf
        Local $l_h_Wait = TimerInit()
        While Not Quest_GetQuestInfo($MSN_ATC_QUEST, "HasQuest") And TimerDiff($l_h_Wait) < 10000
            If Msn_ShouldStop() Then Return False
            Sleep(250)
        WEnd
        If Quest_GetQuestInfo($MSN_ATC_QUEST, "HasQuest") Then
            Msn_Log("Got Against the Charr.")
            Return True
        EndIf
    Next
    Msn_Log("The Scrying Pool didn't give Against the Charr after " & $l_i_Tries & " tries.")
    Return False
EndFunc

; Walks the points, the last one a portal, until the map loads; past the last point, keeps going further in
Func Msn_AtcWalkInto(Const ByRef $a_a_Path, $a_i_Map)
    For $l_i_Idx = 0 To UBound($a_a_Path) - 1
        Local $l_h_Walk = TimerInit()
        Msn_PathStep($a_a_Path[$l_i_Idx][0], $a_a_Path[$l_i_Idx][1])
        While Agent_GetDistanceToXY($a_a_Path[$l_i_Idx][0], $a_a_Path[$l_i_Idx][1]) > 150 And TimerDiff($l_h_Walk) < 30000
            If Msn_ShouldStop() Then Return False
            If Map_GetMapID() = $a_i_Map Or Map_GetInstanceInfo("IsLoading") Then Return Msn_AtcAwaitMap($a_i_Map, 30000)
            Sleep(250)
            Msn_PathStep($a_a_Path[$l_i_Idx][0], $a_a_Path[$l_i_Idx][1])
        WEnd
    Next
    ; Recorded paths can end well short of the portal (up to 2000+). First the game's own portal nearest the path's
    ; end (within 2500 and ahead, never the way back), logging how far short the path ended; then step in along the
    ; last heading; then any portal right by us.
    Local $l_i_Last = UBound($a_a_Path) - 1
    Local $l_f_DX = 0, $l_f_DY = 0
    If $l_i_Last > 0 Then
        $l_f_DX = $a_a_Path[$l_i_Last][0] - $a_a_Path[$l_i_Last - 1][0]
        $l_f_DY = $a_a_Path[$l_i_Last][1] - $a_a_Path[$l_i_Last - 1][1]
    EndIf
    Local $l_f_Len = Sqrt($l_f_DX ^ 2 + $l_f_DY ^ 2)
    Local $l_a_Portal = Map_GetNearestTravelPortal($a_a_Path[$l_i_Last][0], $a_a_Path[$l_i_Last][1], 0)
    If IsArray($l_a_Portal) Then
        Local $l_f_PDX = $l_a_Portal[0] - $a_a_Path[$l_i_Last][0], $l_f_PDY = $l_a_Portal[1] - $a_a_Path[$l_i_Last][1]
        Local $l_f_Short = Sqrt($l_f_PDX ^ 2 + $l_f_PDY ^ 2)
        Local $l_b_Ahead = $l_f_Short < 300 Or $l_f_Len = 0 Or ($l_f_PDX * $l_f_DX + $l_f_PDY * $l_f_DY) > 0
        If $l_f_Short < 2500 And $l_b_Ahead Then
            If $l_f_Short > 500 Then Msn_Log("The recorded path ends " & Round($l_f_Short) & " short of the map's portal at (" & _
                    Round($l_a_Portal[0]) & ", " & Round($l_a_Portal[1]) & ") — straight to it (the path's end wants moving there).")
            If Msn_AtcPushTo($l_a_Portal[0], $l_a_Portal[1], $a_i_Map, 10000) Then Return Msn_AtcAwaitMap($a_i_Map, 30000)
            If Msn_ShouldStop() Then Return False
            ; Standing on the portal coordinate does not zone. Walk through it.
            If Msn_AtcWalkThrough($l_a_Portal[0], $l_a_Portal[1], $l_f_DX, $l_f_DY, $a_i_Map) Then Return Msn_AtcAwaitMap($a_i_Map, 30000)
            If Msn_ShouldStop() Then Return False
        EndIf
    EndIf
    If $l_f_Len > 0 Then
        For $l_i_Depth = 300 To 1200 Step 300
            If Msn_AtcPushTo($a_a_Path[$l_i_Last][0] + $l_f_DX / $l_f_Len * $l_i_Depth, $a_a_Path[$l_i_Last][1] + $l_f_DY / $l_f_Len * $l_i_Depth, $a_i_Map, 6000) Then Return Msn_AtcAwaitMap($a_i_Map, 30000)
            If Msn_ShouldStop() Then Return False
        Next
    EndIf
    $l_a_Portal = Map_GetNearestTravelPortal($a_a_Path[$l_i_Last][0], $a_a_Path[$l_i_Last][1], 0)
    If IsArray($l_a_Portal) And ComputeDistance($a_a_Path[$l_i_Last][0], $a_a_Path[$l_i_Last][1], $l_a_Portal[0], $l_a_Portal[1]) < 2500 Then
        Msn_Log("Not through yet — into the map's portal at (" & Round($l_a_Portal[0]) & ", " & Round($l_a_Portal[1]) & ").")
        If Msn_AtcPushTo($l_a_Portal[0], $l_a_Portal[1], $a_i_Map, 8000) Then Return Msn_AtcAwaitMap($a_i_Map, 30000)
        If Msn_AtcWalkThrough($l_a_Portal[0], $l_a_Portal[1], $l_f_DX, $l_f_DY, $a_i_Map) Then Return Msn_AtcAwaitMap($a_i_Map, 30000)
        Local $l_a_Through = Map_GetNearestTravelPortal(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), 300)
        If IsArray($l_a_Through) And Msn_AtcPushTo($l_a_Through[0], $l_a_Through[1], $a_i_Map, 6000) Then Return Msn_AtcAwaitMap($a_i_Map, 30000)
        If IsArray($l_a_Through) And Msn_AtcWalkThrough($l_a_Through[0], $l_a_Through[1], $l_f_DX, $l_f_DY, $a_i_Map) Then Return Msn_AtcAwaitMap($a_i_Map, 30000)
    EndIf
    Return Msn_AtcAwaitMap($a_i_Map, 3000)
EndFunc

; Toward (X, Y) for up to $a_i_Ms; True as soon as map $a_i_Map is loading or loaded
Func Msn_AtcPushTo($a_f_X, $a_f_Y, $a_i_Map, $a_i_Ms)
    Local $l_h_Wait = TimerInit()
    Msn_PathStep($a_f_X, $a_f_Y)
    While TimerDiff($l_h_Wait) < $a_i_Ms
        If Msn_ShouldStop() Then Return False
        If Map_GetMapID() = $a_i_Map Or Map_GetInstanceInfo("IsLoading") Then Return True
        ; Keep the move going even inside 100. The client can stop on the portal coordinate without zoning.
        If Not Agent_GetAgentInfo(-2, "IsMoving") Then Msn_PathStep($a_f_X, $a_f_Y)
        Sleep(250)
    WEnd
    Return Map_GetMapID() = $a_i_Map Or Map_GetInstanceInfo("IsLoading")
EndFunc

; Past the portal along the approach, so the character crosses the trigger instead of stopping on its coordinate.
Func Msn_AtcWalkThrough($a_f_PortalX, $a_f_PortalY, $a_f_DX, $a_f_DY, $a_i_Map)
    Local $l_f_DX = $a_f_DX, $l_f_DY = $a_f_DY
    Local $l_f_Len = Sqrt($l_f_DX ^ 2 + $l_f_DY ^ 2)
    If $l_f_Len < 1 Then
        $l_f_DX = $a_f_PortalX - Agent_GetAgentInfo(-2, "X")
        $l_f_DY = $a_f_PortalY - Agent_GetAgentInfo(-2, "Y")
        $l_f_Len = Sqrt($l_f_DX ^ 2 + $l_f_DY ^ 2)
    EndIf
    If $l_f_Len < 1 Then Return False
    Local $l_f_ThroughX = $a_f_PortalX + $l_f_DX / $l_f_Len * 450
    Local $l_f_ThroughY = $a_f_PortalY + $l_f_DY / $l_f_Len * 450
    Msn_Log("Walking through the portal at (" & Round($a_f_PortalX) & ", " & Round($a_f_PortalY) & ") from (" & _
            Round(Agent_GetAgentInfo(-2, "X")) & ", " & Round(Agent_GetAgentInfo(-2, "Y")) & ").")
    Return Msn_AtcPushTo($l_f_ThroughX, $l_f_ThroughY, $a_i_Map, 8000)
EndFunc

; In the map, loaded, within the time. A load that finishes on another map is not this portal.
Func Msn_AtcAwaitMap($a_i_Map, $a_i_WaitMs)
    Local $l_h_Wait = TimerInit()
    Local $l_i_From = 0
    Local $l_h_Other = 0
    If Not Map_GetInstanceInfo("IsLoading") Then $l_i_From = Map_GetMapID()
    While TimerDiff($l_h_Wait) < $a_i_WaitMs
        If Msn_InMap($a_i_Map) And Not Map_GetInstanceInfo("IsLoading") And Agent_GetAgentPtr(-2) <> 0 Then Return True
        If Not Map_GetInstanceInfo("IsLoading") And Agent_GetAgentPtr(-2) <> 0 Then
            Local $l_i_Here = Map_GetMapID()
            If $l_i_Here <> 0 And Not Msn_InMap($a_i_Map) Then
                ; Left the map we started on: this portal went somewhere else.
                If $l_i_From <> 0 And $l_i_Here <> $l_i_From Then Return False
                ; Started while loading. The map id can lag the loading flag, so give it two seconds.
                If $l_i_From = 0 Then
                    If $l_h_Other = 0 Then $l_h_Other = TimerInit()
                    If TimerDiff($l_h_Other) >= 2000 Then Return False
                EndIf
            Else
                $l_h_Other = 0
            EndIf
        EndIf
        Sleep(250)
    WEnd
    Return False
EndFunc
