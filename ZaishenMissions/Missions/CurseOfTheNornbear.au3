#include-once

; Curse of the Nornbear (Zaishen Mission): EotN quest from Sifhalla, Svanir tracked through the caves above Drakkar Lake
; and killed. The wiki's "Shortcut":
; - Quest 806 must be in the log; otherwise taken from the Scrying Pool in the Hall of Monuments (Msn_PoolQuest, 0x326).
; - Sifhalla (643): Sif Shadowhunter (npc 6398, 14380,23968), 0x81 then 0x86, takes the party in (map 653). Jora and Sif
;   come along. The party stays together.
; - No Wolf Shrine or Volfen Blessing: straight to the Nornbear's three spots. At the first (-6184,16121, npc 6466) and
;   second (7851,14124, npc 6467) he's only seen: we and the heroes move away so nobody fights him.
; - At the third (4895,7125, npc 6465) he's walked up to (not hostile at first) and killed, ending the quest; the game
;   returns the party to Sifhalla.

Global Const $MSN_CN_QUEST = 806
Global Const $MSN_CN_POOL_QUEST = 0x326
Global Const $MSN_CN_OUTPOST = 643 ; Sifhalla
Global Const $MSN_CN_MAP = 653
Global Const $MSN_CN_ATTEMPTS = 2
Global Const $MSN_CN_SIF = 6398, $MSN_CN_SIF_X = 14380, $MSN_CN_SIF_Y = 23968
Global Const $MSN_CN_BEAR1 = 6466, $MSN_CN_BEAR1_X = -6184, $MSN_CN_BEAR1_Y = 16121
Global Const $MSN_CN_BEAR2 = 6467, $MSN_CN_BEAR2_X = 7851, $MSN_CN_BEAR2_Y = 14124
Global Const $MSN_CN_BEAR3 = 6465, $MSN_CN_BEAR3_X = 4895, $MSN_CN_BEAR3_Y = 7125
Global Const $MSN_CN_SEEN_R = 2000 ; the Nornbear this near his spot is there
Global Const $MSN_CN_SEEN_MS = 15000 ; at his spot this long without him: looked for about it
Global Const $MSN_CN_CLEAR_R = 1500 ; us and every hero this far from him: out of reach, heroes released
Global Const $MSN_CN_AWAY_MS = 45000
Global Const $MSN_CN_BOSS_MS = 5 * 60000
Global Const $MSN_CN_TRIES = 5
; Where we and the heroes go to get away from him at the first two spots: back the way the next stretch goes
Global Const $MSN_CN_AWAY1_X = -3549, $MSN_CN_AWAY1_Y = 15955
Global Const $MSN_CN_AWAY2_X = 5283, $MSN_CN_AWAY2_Y = 15623

; The recorded path (a point every ~500), in stretches between the Nornbear's spots
Global Const $g_a_MsnCnToSpawn1[43][2] = [ _
    [9363, 23688], [8849, 23545], [8378, 23369], [7826, 23279], [7330, 23213], [6832, 23147], _
    [6314, 23066], [5808, 22968], [5284, 22843], [4777, 22715], [4260, 22602], [3744, 22525], _
    [3225, 22380], [2983, 21918], [2883, 21427], [2801, 20896], [2725, 20397], [2649, 19899], _
    [2566, 19360], [2504, 18855], [2536, 18356], [2596, 17859], [2622, 17352], [2611, 16849], _
    [2461, 16347], [2006, 16094], [1517, 15967], [1022, 15840], [534, 15715], [43, 15613], _
    [-489, 15668], [-998, 15752], [-1507, 15782], [-2012, 15847], [-2520, 15849], [-3048, 15903], _
    [-3549, 15955], [-4047, 16007], [-4548, 16025], [-5048, 15964], [-5589, 15960], [-6090, 16041], _
    [-6452, 15946] _
]
Global Const $g_a_MsnCnToSpawn2[31][2] = [ _
    [-6480, 15941], [-6031, 15705], [-5503, 15715], [-5000, 15747], [-4485, 15870], [-3998, 16002], _
    [-3471, 16017], [-2973, 15966], [-2472, 15915], [-1976, 15829], [-1480, 15740], [-987, 15651], _
    [-468, 15581], [35, 15621], [534, 15682], [1026, 15792], [1518, 15902], [2020, 16046], _
    [2518, 15976], [3022, 15969], [3526, 15962], [4034, 15955], [4569, 15887], [5054, 15757], _
    [5523, 15570], [5975, 15353], [6418, 15117], [6861, 14881], [7307, 14645], [7750, 14409], _
    [8028, 14257] _
]
Global Const $g_a_MsnCnToSpawn3[43][2] = [ _
    [8053, 14239], [7991, 14125], [7528, 14384], [7085, 14664], [6660, 14933], _
    [6234, 15202], [5793, 15442], [5283, 15623], [4809, 15791], [4342, 15600], [4442, 15108], _
    [4756, 14691], [5022, 14263], [5125, 13761], [5115, 13257], [5202, 12755], [5334, 12264], _
    [4977, 11908], [4504, 11731], [4000, 11555], [3498, 11589], [2975, 11645], [2472, 11682], _
    [1973, 11719], [1483, 11526], [1161, 11143], [1046, 10629], [1014, 10115], [1204, 9646], _
    [1475, 9220], [1899, 8921], [2066, 8424], [2121, 7927], [2171, 7425], [2172, 6922], _
    [2367, 6435], [2726, 6066], [3212, 5938], [3714, 5917], [4230, 6080], [4687, 6319], _
    [4917, 6788], [5014, 6919] _
]

; True once completed; False when out of attempts or stopped
Func Msn_RunCurseOfTheNornbear()
    If Msn_CarryingOn($MSN_CN_MAP) Then
        If Msn_CnInside() Then Return True
        If Msn_ShouldStop() Then Return False
        $g_s_MsnCarryOn = ""
        If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_CN_OUTPOST)
    EndIf
    If Not Msn_PoolQuest($MSN_CN_QUEST, $MSN_CN_POOL_QUEST, "Curse of the Nornbear") Then Return False
    If Not Msn_TravelInto($MSN_CN_OUTPOST, "Sifhalla") Then Return False
    If Not Msn_SetMissionMode() Then Return False

    For $l_i_Attempt = 1 To Msn_Attempts($MSN_CN_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_CN_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        If Not Quest_GetQuestInfo($MSN_CN_QUEST, "HasQuest") Then
            If Not Msn_PoolQuest($MSN_CN_QUEST, $MSN_CN_POOL_QUEST, "Curse of the Nornbear") Then Return False
            If Not Msn_TravelInto($MSN_CN_OUTPOST, "Sifhalla") Then Return False
        EndIf
        Msn_Log("Curse of the Nornbear (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_CN_ATTEMPTS) & "): to Sif Shadowhunter.")
        Msn_Log("Waiting 3 s for the outpost to settle.")
        Sleep(3000)
        If Msn_CnEnter() Then
            If Msn_CnInside() Then Return True
        Else
            Msn_Log("Sif Shadowhunter didn't take us to the Nornbear's caves.")
        EndIf
        If Msn_ShouldStop() Then Return False
        If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_CN_OUTPOST)
        If Map_GetMapID() <> $MSN_CN_OUTPOST And Not Msn_TravelInto($MSN_CN_OUTPOST, "Sifhalla") Then Return False
        If Not Msn_SetMissionMode() Then Return False
    Next
    Return False
EndFunc

; Sif Shadowhunter takes us in (0x81, 0x86), asked again from beside her till the caves load. True once in.
Func Msn_CnEnter()
    Msn_SaveStep(0) ; a fresh go: no step done yet
    For $l_i_Try = 1 To $MSN_CN_TRIES
        If Msn_ShouldStop() Then Return False
        If $l_i_Try > 1 Then
            Msn_Log("Not in the caves — up to Sif Shadowhunter and asking again (try " & $l_i_Try & " of " & $MSN_CN_TRIES & ").")
            If Not Msn_OutpostSettled($MSN_CN_OUTPOST, 15000) Then Return False
            Msn_WalkUpTo($MSN_CN_SIF_X, $MSN_CN_SIF_Y, $l_i_Try)
        EndIf
        If Msn_TalkToNpc($MSN_CN_SIF, $MSN_CN_SIF_X, $MSN_CN_SIF_Y, "Sif Shadowhunter") Then
            Sleep(1000)
            Ui_Dialog(0x81) ; "I'm ready to face the Nornbear."
            Sleep(1000)
            Ui_Dialog(0x86) ; "Yes."
        EndIf
        If Msn_AtcAwaitMap($MSN_CN_MAP, 30000) Then Return True
    Next
    Return False
EndFunc

; In the caves. True once the Nornbear's dead and the quest's done.
Func Msn_CnInside()
    Msn_MissionStart()
    $g_b_MsnFormations = True ; the heroes fanned out in the fights
    ; The Nornbear at the first two spots is never fought: left out of every fight
    Local $l_a_Leave[2] = [$MSN_CN_BEAR1, $MSN_CN_BEAR2], $l_a_None[0]
    $g_a_Vanquisher_IgnoreModels = $l_a_Leave
    Local $l_b_Done = Msn_CnSteps()
    $g_a_Vanquisher_IgnoreModels = $l_a_None
    Party_CancelAll()
    Msn_FormHold(False)
    $g_b_MsnFormations = False
    $g_b_Vanquisher_TransitOnly = False
    If Not $l_b_Done And Msn_PartyWiped() Then Msn_Log("The party died — the quest failed.")
    Return $l_b_Done
EndFunc

; Steps, numbered for reconnects (Msn_Step)
Func Msn_CnSteps()
    If Msn_Step(1, "to the Nornbear's first spot") Then
        If Not Msn_CnWalk($g_a_MsnCnToSpawn1, "To the Nornbear's first spot") Then Return Msn_CnEnded()
        If Not Msn_CnSeeAndLeave($MSN_CN_BEAR1, $MSN_CN_BEAR1_X, $MSN_CN_BEAR1_Y, $MSN_CN_AWAY1_X, $MSN_CN_AWAY1_Y, "first") Then Return Msn_CnEnded()
    EndIf
    If Msn_Step(2, "to the Nornbear's second spot") Then
        If Not Msn_CnWalk($g_a_MsnCnToSpawn2, "To the Nornbear's second spot") Then Return Msn_CnEnded()
        If Not Msn_CnSeeAndLeave($MSN_CN_BEAR2, $MSN_CN_BEAR2_X, $MSN_CN_BEAR2_Y, $MSN_CN_AWAY2_X, $MSN_CN_AWAY2_Y, "second") Then Return Msn_CnEnded()
    EndIf
    If Msn_Step(3, "the Nornbear") Then
        If Not Msn_CnWalk($g_a_MsnCnToSpawn3, "To the Nornbear's third spot") Then Return Msn_CnEnded()
        If Not Msn_CnKill() Then Return Msn_CnEnded()
    EndIf
    Return Msn_CnFinish()
EndFunc

; A stretch of the recorded path, whole (its last point is the Nornbear's spot)
Func Msn_CnWalk(Const ByRef $a_a_Path, $a_s_Name)
    Return Msn_MissionWalk($a_a_Path, 0, UBound($a_a_Path) - 1, $a_s_Name, $MSN_M_FIGHT_RANGE)
EndFunc

; Agent id of a living Nornbear of this model within range of the spot (any allegiance), or 0
Func Msn_CnBear($a_i_Model, $a_f_X, $a_f_Y, $a_f_Range)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber") <> $a_i_Model Or Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "IsDead") Then ContinueLoop
        If ComputeDistance($a_f_X, $a_f_Y, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y")) > $a_f_Range Then ContinueLoop
        Return Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID")
    Next
    Return 0
EndFunc

; First or second spot: see the Nornbear (searched round the spot if slow), then leave. We walk away and flag the heroes
; away together so nobody fights him; once all are $MSN_CN_CLEAR_R from him (or he's gone), flags down. False if dead
; or stopped.
Func Msn_CnSeeAndLeave($a_i_Model, $a_f_X, $a_f_Y, $a_f_AwayX, $a_f_AwayY, $a_s_Which)
    $g_s_MsnMAt = "the Nornbear's " & $a_s_Which & " spot"
    Local $l_i_Bear = 0
    For $l_i_Try = 1 To $MSN_CN_TRIES
        Local $l_h_Wait = TimerInit()
        While TimerDiff($l_h_Wait) < $MSN_CN_SEEN_MS
            If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
            $l_i_Bear = Msn_CnBear($a_i_Model, $a_f_X, $a_f_Y, $MSN_CN_SEEN_R)
            If $l_i_Bear <> 0 Then ExitLoop 2
            If Agent_GetDistanceToXY($a_f_X, $a_f_Y) > 400 Then Move($a_f_X, $a_f_Y, 0)
            Sleep(250)
        WEnd
        Msn_Log("No Nornbear at his " & $a_s_Which & " spot yet — about it to look (try " & $l_i_Try & " of " & $MSN_CN_TRIES & ").")
        Msn_WalkUpTo($a_f_X + ($l_i_Try - 3) * 200, $a_f_Y, $l_i_Try)
    Next
    If $l_i_Bear = 0 Then
        Msn_Log("The Nornbear never showed at his " & $a_s_Which & " spot — going on.")
        Return Not (Msn_ShouldStop() Or Msn_MissionDown())
    EndIf
    Msn_Log("The Nornbear is at his " & $a_s_Which & " spot — leaving him, the heroes flagged away with us.")
    Msn_FormHold(False)
    Party_CommandAll($a_f_AwayX, $a_f_AwayY)
    Local $l_h_Away = TimerInit()
    While TimerDiff($l_h_Away) < $MSN_CN_AWAY_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then
            Party_CancelAll()
            Return False
        EndIf
        If Msn_CnClearOf($l_i_Bear) Then ExitLoop
        If Agent_GetDistanceToXY($a_f_AwayX, $a_f_AwayY) > 150 Then Move($a_f_AwayX, $a_f_AwayY, 0)
        Sleep(250)
    WEnd
    Party_CancelAll()
    If Msn_CnClearOf($l_i_Bear) Then
        Msn_Log("Out of the Nornbear's reach — the heroes follow again.")
    Else
        Msn_Log("Still near the Nornbear after " & Round($MSN_CN_AWAY_MS / 1000) & " s — the heroes follow again, on all the same.")
    EndIf
    Return True
EndFunc

; We and every living hero at least $MSN_CN_CLEAR_R from him, or he's gone
Func Msn_CnClearOf($a_i_Bear)
    If Agent_GetAgentPtr($a_i_Bear) = 0 Or Agent_GetAgentInfo($a_i_Bear, "IsDead") Then Return True
    Local $l_f_BX = Agent_GetAgentInfo($a_i_Bear, "X"), $l_f_BY = Agent_GetAgentInfo($a_i_Bear, "Y")
    If Agent_GetDistanceToXY($l_f_BX, $l_f_BY) < $MSN_CN_CLEAR_R Then Return False
    For $l_i_Hero = 1 To Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
        Local $l_i_Agent = Party_GetMyPartyHeroInfo($l_i_Hero, "AgentID")
        If $l_i_Agent = 0 Or Agent_GetAgentInfo($l_i_Agent, "IsDead") Then ContinueLoop
        If ComputeDistance($l_f_BX, $l_f_BY, Agent_GetAgentInfo($l_i_Agent, "X"), Agent_GetAgentInfo($l_i_Agent, "Y")) < $MSN_CN_CLEAR_R Then Return False
    Next
    Return True
EndFunc

; Third spot: walk up and click the Nornbear (not hostile at first), fight once he turns, re-click from a step aside every
; 8 s till he does. True once he's dead or the quest's over.
Func Msn_CnKill()
    $g_s_MsnMAt = "the Nornbear"
    Msn_Log("To the Nornbear at his third spot.")
    Local $l_h_Kill = TimerInit(), $l_h_Click = 0, $l_i_Clicks = 0, $l_b_Seen = False
    While TimerDiff($l_h_Kill) < $MSN_CN_BOSS_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_CnOver() Then Return True
        Local $l_i_Bear = Msn_CnBear($MSN_CN_BEAR3, $MSN_CN_BEAR3_X, $MSN_CN_BEAR3_Y, 5000)
        If $l_i_Bear = 0 Then
            If $l_b_Seen Then
                Msn_Log("The Nornbear is dead (" & Round(TimerDiff($l_h_Kill) / 1000) & " s).")
                Return True
            EndIf
            If Agent_GetDistanceToXY($MSN_CN_BEAR3_X, $MSN_CN_BEAR3_Y) > 300 Then
                Move($MSN_CN_BEAR3_X, $MSN_CN_BEAR3_Y, 0)
            ElseIf Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then
                Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
            EndIf
            Sleep(300)
            ContinueLoop
        EndIf
        $l_b_Seen = True
        If EnemyFilter($l_i_Bear) Or Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
            ContinueLoop
        EndIf
        ; Not hostile yet: up to him and click
        If $l_h_Click = 0 Or TimerDiff($l_h_Click) > 8000 Then
            $l_i_Clicks += 1
            If $l_i_Clicks > 1 Then
                Msn_Log("The Nornbear hasn't turned on us — up to him again and clicking him (try " & $l_i_Clicks & ").")
                Msn_WalkUpTo(Agent_GetAgentInfo($l_i_Bear, "X"), Agent_GetAgentInfo($l_i_Bear, "Y"), $l_i_Clicks)
            EndIf
            Agent_ChangeTarget($l_i_Bear)
            Agent_GoNPC($l_i_Bear)
            $l_h_Click = TimerInit()
        EndIf
        Sleep(300)
    WEnd
    Msn_Log("Couldn't kill the Nornbear in " & Round($MSN_CN_BOSS_MS / 60000) & " min.")
    Return Msn_CnOver()
EndFunc

; The quest's reward given (it leaves the log), or the game moved us out of the caves
Func Msn_CnOver()
    Return Not Quest_GetQuestInfo($MSN_CN_QUEST, "HasQuest") Or Map_GetMapID() <> $MSN_CN_MAP
EndFunc

; The Nornbear's death ends the quest (back to Sifhalla). True once the quest's done.
Func Msn_CnFinish()
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 30000 And Not Msn_CnOver()
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        Sleep(500)
    WEnd
    If Not Msn_CnOver() Then
        Msn_Log("The Nornbear's not dead, or the quest didn't end.")
        Return False
    EndIf
    Msn_Log("Curse of the Nornbear is done.")
    $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 30000 And Not (Map_GetInstanceInfo("IsOutpost") And Not Map_GetInstanceInfo("IsLoading"))
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        Sleep(1000)
    WEnd
    If Not Map_GetInstanceInfo("IsOutpost") Then Msn_AtcMapOut()
    Return True
EndFunc

; A step failed: True only if the quest got done anyway
Func Msn_CnEnded()
    If Msn_ShouldStop() Or Msn_PartyWiped() Then Return False
    If Msn_CnOver() Then Return Msn_CnFinish()
    Return False
EndFunc
