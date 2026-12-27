#include-once

; Destruction's Depths (Zaishen Mission 1009), EotN quest 816. From a recorded run (Normal Mode) and notes.
; - Heart of the Shiverpeaks first if it isn't handed in (Msn_HsHeart, ShiverpeaksQuest.au3). Not in the log on a
;   repeat: Scrying Pool (0x64D, 0x330 = the quest id, as G.O.L.E.M. 0x32F and A Time for Heroes 0x365).
; - King Jalis in Battledepths (right outside Central Transfer Chamber on repeats): 0x86, 0x84 takes the party in.
; - Each level starts with three G.O.L.E.M. 2.0s on standby: 0x88 each powers one (15 of our energy, checked by the
;   drop). One that powers down later is powered again (as after the Norn fight in the recorded run).
; - Level 1 (670): east to west, then south; the portal at the end: wait by it, then 200 south into it.
; - Level 2 (671): to the Norn, held there letting the Destroyers come (the recorded way) till the quest points at the
;   Asura Gate; east (a hold there too, letting what follows come), then south to the Asura Gate: wait, then 200 south.
; - Level 3 (672): the chamber cleared from the recorded stand spots, letting the groups come; every foe dead ends it
;   (cinematic, then Central Transfer Chamber with A Time for Heroes added).

Global Const $MSN_DDP_QUEST = 816, $MSN_DDP_POOL_QUEST = 0x330
Global Const $MSN_DDP_CTC = 652, $MSN_DDP_BATTLEDEPTHS = 625
Global Const $MSN_DDP_L1 = 670, $MSN_DDP_L2 = 671, $MSN_DDP_L3 = 672
Global Const $MSN_DDP_ATTEMPTS = 2, $MSN_DDP_WIPES = 3
Global Const $MSN_DDP_JALIS = 6238, $MSN_DDP_JALIS_X = -4874, $MSN_DDP_JALIS_Y = 17584
Global Const $MSN_DDP_JALIS_ALT = 6271 ; "Jalis Ironhammer" on some accounts: same spot, same dialogs
Global Const $MSN_DDP_GOLEM = 6875, $MSN_DDP_GOLEM_ON = 0x88, $MSN_DDP_GOLEM_COST = 10 ; energy drop that shows one powered
Global Const $MSN_DDP_HOLD_R = 600 ; leash at a hold spot
Global Const $MSN_DDP_QUIET_MS = 15000 ; a hold ends once nothing's come into fight range of the spot for this long
; (not a wider radius: the chamber's far groups never come and kept every hold to its limit)
Global Const $MSN_DDP_HOLD_MS = 5 * 60000
Global Const $MSN_DDP_NORN_X = 5450, $MSN_DDP_NORN_Y = -5250, $MSN_DDP_NORN_MS = 12 * 60000
Global Const $MSN_DDP_GATE_MARK_X = 15480, $MSN_DDP_GATE_MARK_Y = -18509 ; the quest's marker once the Norn fight's over
Global Const $MSN_DDP_PORTAL_MS = 90000
Global Const $MSN_DDP_CLEAR_MS = 12 * 60000

; Central Transfer Chamber out to Battledepths, and on to Jalis (the ported dungeon script's way out)
Global Const $g_a_MsnDdpCtcOut[3][2] = [[45, 4049], [-26, 4298], [-28, 5000]]
Global Const $g_a_MsnDdpToJalis[10][2] = [[-2712, 11808], [-2550, 12550], [-2550, 13300], [-2550, 14050], [-2650, 14800], _
        [-2950, 15500], [-3300, 16200], [-3600, 16900], [-3986, 17270], [-4500, 17750]]
; Inside Central Transfer Chamber: from where the party arrives to its way out, and from High Priest Alkar to that way out
Global Const $g_a_MsnDdpCtcToOut[6][2] = [[-1858, 2863], [-1600, 3600], [-1550, 4000], [-1200, 4050], [-450, 4050], [45, 4049]]
Global Const $g_a_MsnDdpAlkarToOut[13][2] = [[17, -820], [550, -250], [1000, 100], [1250, 450], [1250, 1200], [900, 1600], _
        [1150, 2300], [1550, 2700], [1550, 3450], [1550, 4000], [1000, 4050], [250, 4050], [45, 4049]]
; Level 1: past the golems, east to west, then south to the portal
Global Const $g_a_MsnDdpL1[86][2] = [[14343, -535], [14002, -834], [13574, -1003], [13090, -1022], [12605, -1016], [12163, -835], _
        [11713, -897], [11244, -1005], [10778, -950], [10335, -856], [9890, -738], [9445, -619], [9002, -502], [8563, -384], _
        [8098, -482], [7636, -560], [7172, -664], [6932, -1046], [6965, -1509], [6993, -1968], [7045, -2426], [7160, -2888], _
        [7208, -3337], [6998, -3749], [6577, -3908], [6289, -4257], [5823, -4189], [5354, -4104], [4901, -4008], [4461, -3908], _
        [4015, -3803], [3554, -3673], [3083, -3640], [2641, -3808], [2235, -4019], [1960, -4399], [1768, -4806], [1565, -5231], _
        [1519, -5702], [1523, -6162], [1071, -6108], [616, -6038], [165, -5969], [-281, -6148], [-694, -6360], [-1040, -6685], _
        [-1351, -7020], [-1787, -7181], [-2236, -7307], [-2656, -7546], [-3098, -7674], [-3568, -7759], [-4031, -7796], _
        [-4478, -7983], [-4864, -8218], [-5334, -8169], [-5406, -8288], [-5295, -8752], [-5178, -9219], [-5403, -9620], _
        [-5701, -9976], [-5763, -10442], [-6046, -10819], [-6260, -11241], [-6460, -11670], [-6634, -12116], [-6643, -12576], _
        [-6588, -13025], [-6567, -13509], [-6433, -13948], [-6601, -14393], [-6981, -14677], [-7124, -15107], [-7230, -15559], _
        [-7315, -16022], [-7410, -16479], [-7531, -16934], [-7614, -17399], [-7706, -17861], [-7714, -17954], [-7714, -17954], _
        [-7714, -17954], [-7714, -17954], [-7714, -17954], [-7714, -17954], [-7714, -17954]]
Global Const $MSN_DDP_L1_PORTAL_X = -7714, $MSN_DDP_L1_PORTAL_Y = -17954 ; wait here, then 200 south
; Level 2: past the golems to the Norn
Global Const $g_a_MsnDdpL2ToNorn[27][2] = [[2324, 2910], [2808, 2828], [3257, 2756], [3660, 2546], [4038, 2280], [4422, 2019], _
        [4837, 1797], [5236, 1581], [5623, 1295], [5776, 849], [5802, 388], [5800, -68], [5854, -555], [6139, -927], [6438, -1286], _
        [6806, -1606], [7087, -1966], [7322, -2376], [7585, -2759], [7822, -3166], [7335, -3573], [6923, -3778], [6548, -4056], _
        [6193, -4342], [5868, -4663], [5591, -5051], [5450, -5250]]
; Level 2: from the Norn east to where the recorded run held, letting what followed come
Global Const $g_a_MsnDdpL2ToEast[15][2] = [[5212, -6382], [5410, -6821], [5858, -6866], [6275, -6622], [6712, -6450], [7089, -6202], _
        [7531, -6057], [7938, -5810], [8330, -5546], [8733, -5319], [9155, -5137], [9579, -4955], [9889, -4627], [10332, -4527], _
        [10755, -4331]]
; Level 2: on east and south to the Asura Gate
Global Const $g_a_MsnDdpL2ToGate[37][2] = [[11175, -4163], [11635, -4130], [12099, -4088], [12532, -4224], [13014, -4310], _
        [13440, -4523], [13834, -4798], [14211, -5080], [14530, -5436], [14743, -5841], [14667, -6285], [14597, -6751], [14591, -7209], _
        [14681, -7668], [14863, -8099], [14951, -8550], [15088, -8987], [15152, -9455], [15222, -9922], [15293, -10389], _
        [15364, -10857], [15431, -11326], [15494, -11772], [15559, -12228], [15624, -12684], [15690, -13140], [15739, -13595], _
        [15720, -14058], [15687, -14522], [15654, -14991], [15617, -15463], [15578, -15932], [15539, -16404], [15499, -16874], _
        [15455, -17345], [15427, -17816], [15435, -18099]]
Global Const $MSN_DDP_L2_GATE_X = 15435, $MSN_DDP_L2_GATE_Y = -18099 ; wait here, then 200 south
; Level 3: the chamber, with the recorded stand spots (holds) along it
Global Const $g_a_MsnDdpL3[14][2] = [[182, 4015], [649, 4155], [1119, 4160], [1543, 3922], [1835, 3533], [2107, 3137], [1812, 2792], _
        [1625, 2367], [1252, 2053], [886, 1762], [1113, 1354], [650, 1299], [206, 1398], [-267, 1364]]
Global $g_b_MsnDdpEastDone = False ; level 2's hold east of the Norn done (this go)
Global Const $MSN_DDP_L3_STAIRS_WP = 5 ; last chamber waypoint walked (and held at); the room is pulled from the stairs after it
; Level 3's room, pulled from the top of the stairs (where the Ranged G.O.L.E.M. stood, 100 north): the bot walks alone at
; a group till it comes, runs back to the heroes flagged there; the base moves up onto ground already cleared
Global Const $MSN_DDP_STAIRS_X = 1600, $MSN_DDP_STAIRS_Y = 2440
Global Const $MSN_DDP_DISC = 6122 ; Disc of Chaos, the boss
Global Const $MSN_DDP_PULL_COMING = 300 ; a pulled foe this much nearer the base: it's coming, back to the heroes
Global Const $MSN_DDP_PULL_NEAR = 900 ; the bot walks no nearer than this to the group it pulls
Global Const $MSN_DDP_PULL_ARRIVE_MS = 20000 ; after a pull, this long for it to reach the base
Global Const $MSN_DDP_PULL_TRIES = 2 ; pulls that bring nothing before the party creeps at it instead
Global Const $MSN_DDP_CREEP_STEP = 300 ; a creep moves the base this far toward the target
Global Const $MSN_DDP_BASE_GAP = 1300 ; a base moved up stays this far from any foe still standing
Global Const $MSN_DDP_BASE_FIGHT = 800 ; foes this near the base are fought there (the room group stands ~1140 from the stairs)
Global Const $MSN_DDP_PULL_CLOSER = 200 ; each pull that brought nothing walks this much nearer (down to 500)
Global Const $MSN_DDP_LIVES = 6198 ; Destroyer of Lives: never moves, so fought where it stands
Global Const $MSN_DDP_STATIC_GROUP = 1200 ; mobile foes this near a static one are pulled first
Global Const $MSN_DDP_STATIC_NEAR = 800 ; the party walks this near a static foe before fighting it
Global Const $MSN_DDP_STATIC_MS = 3 * 60000
Global Const $MSN_DDP_STILL = 50 ; a foe moved less than this through a pull never moved
Global $g_s_MsnDdpStatic = "|" ; foes found not to move on a pull (agent ids, "|" between)
Global $g_s_MsnDdpStaticLeft = "|" ; static foes not killed in $MSN_DDP_STATIC_MS
Global $g_b_MsnDdpMoved = False ; the pulled foe moved during the pull or the wait after it
Global $g_f_MsnDdpFoeX = 0, $g_f_MsnDdpFoeY = 0
Global $g_b_MsnDdpReached = False ; the pull got within its range of the foe

; ---- Run ----

; True once Destruction's Depths is completed
Func Msn_RunDestructionsDepths()
    If Not Msn_DdpGetQuest() Then Return False
    For $l_i_Attempt = 1 To Msn_Attempts($MSN_DDP_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_DDP_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        If Not Quest_GetQuestInfo($MSN_DDP_QUEST, "HasQuest") And Not Msn_DdpGetQuest() Then Return False
        If Not Msn_DdpIn() Then
            If Msn_ShouldStop() Then Return False
            If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission(Msn_DdpHome())
            ContinueLoop
        EndIf
        Msn_MissionStart()
        $g_b_MsnFormations = True
        $g_b_MsnDdpEastDone = False
        Local $l_b_Done = False
        For $l_i_Wipe = 1 To $MSN_DDP_WIPES + 1
            $l_b_Done = Msn_DdpSteps()
            If $l_b_Done Or Msn_ShouldStop() Then ExitLoop
            If Not Msn_DdpBackFromWipe($l_i_Wipe) Then ExitLoop
        Next
        $g_i_MsnLeashR = 0
        $g_b_MsnFormations = False
        $g_b_Vanquisher_TransitOnly = False
        Msn_GcUnflagHeroes()
        If $l_b_Done Then
            Msn_Log("Destruction's Depths is done.")
            Return True
        EndIf
        If Msn_ShouldStop() Then Return False
        If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission(Msn_DdpHome())
    Next
    Return False
EndFunc

; The quest in the log: Heart of the Shiverpeaks first if that's where Against the Destroyers is, else the Scrying Pool
Func Msn_DdpGetQuest()
    Local $l_b_Have = Quest_GetQuestInfo($MSN_DDP_QUEST, "HasQuest")
    If $l_b_Have And Msn_PartyQuestLacking($MSN_DDP_QUEST) = 0 Then Return True
    If Not $l_b_Have And (Quest_GetQuestInfo($MSN_HS_QUEST, "HasQuest") Or Story_DestroyersAt() = 1) Then Return Msn_HsHeart()
    ; Handed in Heart of the Shiverpeaks without being given this one: King Jalis is asked for it
    If Not $l_b_Have And Story_DestroyersAt() = 2 And Map_GetMapID() = $MSN_DDP_BATTLEDEPTHS And Msn_DdpAskJalis() Then Return True
    Msn_Log(($l_b_Have ? "A follower doesn't have Destruction's Depths" : "Destruction's Depths isn't in the quest log") & _
            " — getting it from the Scrying Pool in the Hall of Monuments.")
    If Map_GetMapID() <> $MSN_GL_HOM Then
        If Not Msn_InMap($MSN_GL_EOTN) Or Not Map_GetInstanceInfo("IsOutpost") Then
            Travel_To($MSN_GL_EOTN)
            If Not Msn_GlAwaitMap($MSN_GL_EOTN, 30000) Then
                Msn_Log("Couldn't travel to Eye of the North.")
                Return False
            EndIf
            Sleep(2000)
        EndIf
        If Not Msn_GlWalkInto($g_a_MsnGlToHom, $MSN_GL_HOM) Then
            Msn_Log("Didn't get into the Hall of Monuments.")
            Return False
        EndIf
        Sleep(2000)
    EndIf
    For $l_i_Try = 1 To 4
        If Msn_ShouldStop() Then Return False
        If Not Quest_GetQuestInfo($MSN_DDP_QUEST, "HasQuest") And Msn_TalkToNpc($MSN_GL_POOL, $MSN_GL_POOL_X, $MSN_GL_POOL_Y, "Scrying Pool") Then
            Ui_Dialog(0x64D)
            Sleep(1000)
            Ui_Dialog($MSN_DDP_POOL_QUEST)
            Local $l_h_Wait = TimerInit()
            While Not Quest_GetQuestInfo($MSN_DDP_QUEST, "HasQuest") And TimerDiff($l_h_Wait) < 10000
                Sleep(250)
            WEnd
        EndIf
        If Quest_GetQuestInfo($MSN_DDP_QUEST, "HasQuest") Then
            Msn_Log("Got Destruction's Depths.")
            Msn_PartyQuestFetch($MSN_DDP_QUEST, $MSN_GL_POOL, $MSN_GL_POOL_X, $MSN_GL_POOL_Y, "0x64D," & $MSN_DDP_POOL_QUEST)
            Return True
        EndIf
        Msn_Log("The Scrying Pool didn't give Destruction's Depths (try " & $l_i_Try & " of 4).")
        Msn_WalkUpTo($MSN_GL_POOL_X, $MSN_GL_POOL_Y, $l_i_Try)
    Next
    Msn_Log("No Destruction's Depths from the Scrying Pool — Heart of the Shiverpeaks not done on this character?")
    Return False
EndFunc

; To King Jalis in Battledepths (already there after the Heart of the Shiverpeaks hand-in; else out of Central Transfer
; Chamber, or through Ice Cliff Chasms if that isn't open yet), then 0x86, 0x84 into level 1. True once in.
Func Msn_DdpIn()
    Local $l_i_Map = Map_GetMapID()
    If ($l_i_Map = $MSN_DDP_L1 Or $l_i_Map = $MSN_DDP_L2 Or $l_i_Map = $MSN_DDP_L3) And Map_GetInstanceInfo("IsExplorable") Then
        Msn_Log("Already in Destruction's Depths — carrying on from here.")
        Return True
    EndIf
    If Map_GetMapID() <> $MSN_DDP_BATTLEDEPTHS Or Not Map_GetInstanceInfo("IsExplorable") Then
        If Msn_TravelInto($MSN_DDP_CTC, "Central Transfer Chamber") Then
            If Not Msn_SetMissionMode() Then Return False
            Sleep(3000)
            Msn_Log("Out to Battledepths.")
            If Msn_HsPathDist($g_a_MsnDdpAlkarToOut) < Msn_HsPathDist($g_a_MsnDdpCtcToOut) Then
                If Not Msn_DdpOutpostWalk($g_a_MsnDdpAlkarToOut) Then Return False
            ElseIf Not Msn_DdpOutpostWalk($g_a_MsnDdpCtcToOut) Then
                Return False
            EndIf
            If Not Msn_AtcWalkInto($g_a_MsnDdpCtcOut, $MSN_DDP_BATTLEDEPTHS) Then
                Msn_Log("Didn't get out into Battledepths.")
                Return False
            EndIf
            Sleep(2000)
        Else
            If Msn_ShouldStop() Then Return False
            Msn_Log("Central Transfer Chamber isn't open — the long way through Ice Cliff Chasms.")
            If Not Msn_HsToBattledepths(1, "Destruction's Depths") Then Return False
        EndIf
    EndIf
    Msn_MissionStart()
    If Agent_GetDistanceToXY($MSN_DDP_JALIS_X, $MSN_DDP_JALIS_Y) > 1500 And Not Msn_DdpWalkToJalis() Then Return False
    Story_SettleCinematics(2000, 120000)
    For $l_i_Try = 1 To 4
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Game_GetGameInfo("IsCinematic") Or Story_OnCinematicMap() Then Story_SettleCinematics(2000, 120000)
        Msn_Log("King Jalis: into Destruction's Depths (try " & $l_i_Try & " of 4).")
        If Msn_TalkToNpc(Msn_DdpJalisNpc(), $MSN_DDP_JALIS_X, $MSN_DDP_JALIS_Y, "King Jalis") Then
            Sleep(1000)
            If Game_GetGameInfo("IsCinematic") Then ContinueLoop
            Ui_Dialog(0x86) ; "Our forces stand at the ready..."
            Sleep(1500)
            Ui_Dialog(0x84)
            If Msn_GlAwaitMap($MSN_DDP_L1, 30000) Then
                Msn_DdpSettle($MSN_DDP_L1)
                Return True
            EndIf
        EndIf
    Next
    Msn_Log("King Jalis didn't take us in after 4 tries.")
    Return False
EndFunc

; Where a failed go goes back to: Central Transfer Chamber once it's open, else Eye of the North
Func Msn_DdpHome()
    Return Map_IsMapUnlocked($MSN_DDP_CTC) ? $MSN_DDP_CTC : $MSN_HS_EOTN
EndFunc

; Whether we're on the way from Central Transfer Chamber to King Jalis rather than the way from Ice Cliff Chasms
Func Msn_DdpByCtcWay()
    Return Msn_HsPathDist($g_a_MsnDdpToJalis) < Msn_HsPathDist($g_a_MsnHsToJalis)
EndFunc

Func Msn_DdpWalkToJalis()
    Local $l_i_Last
    If Msn_DdpByCtcWay() Then
        $l_i_Last = UBound($g_a_MsnDdpToJalis) - 1
        Return Msn_MissionWalk($g_a_MsnDdpToJalis, Msn_NearestPoint($g_a_MsnDdpToJalis, 0, $l_i_Last), $l_i_Last, "To King Jalis")
    EndIf
    $l_i_Last = UBound($g_a_MsnHsToJalis) - 1
    Return Msn_MissionWalk($g_a_MsnHsToJalis, Msn_NearestPoint($g_a_MsnHsToJalis, 0, $l_i_Last), $l_i_Last, "To King Jalis")
EndFunc

; Walks an outpost's path from its nearest point to its end (Msn_MissionWalk only walks explorables)
Func Msn_DdpOutpostWalk(Const ByRef $a_a_Path)
    Local $l_i_Map = Map_GetMapID(), $l_i_Last = UBound($a_a_Path) - 1
    For $l_i_Idx = Msn_NearestPoint($a_a_Path, 0, $l_i_Last) To $l_i_Last
        Local $l_h_Walk = TimerInit()
        While Agent_GetDistanceToXY($a_a_Path[$l_i_Idx][0], $a_a_Path[$l_i_Idx][1]) > 150 And TimerDiff($l_h_Walk) < 20000
            If Msn_ShouldStop() Or Map_GetMapID() <> $l_i_Map Or Map_GetInstanceInfo("IsLoading") Then Return False
            Msn_PathStep($a_a_Path[$l_i_Idx][0], $a_a_Path[$l_i_Idx][1])
            Sleep(250)
        WEnd
    Next
    Return True
EndFunc

; Destruction's Depths asked of King Jalis in Battledepths. True once it's in the log.
Func Msn_DdpAskJalis()
    Msn_MissionStart()
    If Agent_GetDistanceToXY($MSN_DDP_JALIS_X, $MSN_DDP_JALIS_Y) > 1500 And Not Msn_DdpWalkToJalis() Then Return False
    For $l_i_Try = 1 To 2
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        Msn_Log("King Jalis: asking for Destruction's Depths (try " & $l_i_Try & " of 2).")
        If Not Msn_TalkToNpc(Msn_DdpJalisNpc(), $MSN_DDP_JALIS_X, $MSN_DDP_JALIS_Y, "King Jalis") Then ContinueLoop
        Sleep(1000)
        Ui_Dialog($DIALOG_DEPTHS_ACCEPT)
        Local $l_h_Wait = TimerInit()
        While Not Quest_GetQuestInfo($MSN_DDP_QUEST, "HasQuest") And TimerDiff($l_h_Wait) < 5000
            Sleep(250)
        WEnd
        If Quest_GetQuestInfo($MSN_DDP_QUEST, "HasQuest") Then Return True
    Next
    Return False
EndFunc

; Jalis's npc number on this account: 6238 or 6271, whichever is standing there
Func Msn_DdpJalisNpc()
    If Msn_FindNpc($MSN_DDP_JALIS_ALT, $MSN_DDP_JALIS_X, $MSN_DDP_JALIS_Y) <> 0 Then Return $MSN_DDP_JALIS_ALT
    Return $MSN_DDP_JALIS
EndFunc

; From wherever we are in it to the end
Func Msn_DdpSteps()
    Switch Map_GetMapID()
        Case $MSN_DDP_L1
            If Not Msn_DdpLevel1() Then Return Msn_DdpOver()
            ContinueCase
        Case $MSN_DDP_L2
            If Map_GetMapID() = $MSN_DDP_L2 And Not Msn_DdpLevel2() Then Return Msn_DdpOver()
            ContinueCase
        Case $MSN_DDP_L3
            If Map_GetMapID() = $MSN_DDP_L3 Then Return Msn_DdpLevel3()
            Return Msn_DdpOver()
    EndSwitch
    Return Msn_DdpOver()
EndFunc

; Done: the quest's gone from the log (its reward taken) or we're in Central Transfer Chamber after the end
Func Msn_DdpOver()
    If Msn_PartyWiped() Then Return False
    If Map_GetMapID() = $MSN_DDP_CTC And Not Quest_GetQuestInfo($MSN_DDP_QUEST, "HasQuest") Then Return True
    Return Map_GetInstanceInfo("IsExplorable") And Map_GetMapID() = $MSN_DDP_L3 And Not Quest_GetQuestInfo($MSN_DDP_QUEST, "HasQuest") _
            And Not Map_GetInstanceInfo("IsLoading")
EndFunc

; ---- Levels ----

; Skipping the intro cinematic reloads level 1, and the walk stops at a reload: it's walked again from the nearest
; point while we're still on level 1 and up
Func Msn_DdpLevel1()
    Local $l_i_Last = UBound($g_a_MsnDdpL1) - 1
    For $l_i_Try = 1 To 3
        If Not Msn_DdpSettle($MSN_DDP_L1) Then Return False
        Msn_DdpGolems(2000)
        If Msn_MissionWalk($g_a_MsnDdpL1, Msn_NearestPoint($g_a_MsnDdpL1, 0, $l_i_Last), $l_i_Last, "Level 1") Then _
                Return Msn_DdpPortal($MSN_DDP_L1_PORTAL_X, $MSN_DDP_L1_PORTAL_Y, $MSN_DDP_L2, "the portal to level 2")
        If Msn_ShouldStop() Or Msn_PartyWiped() Or GetIsDead(-2) Then Return False
        If Map_GetMapID() <> $MSN_DDP_L1 And Not Map_GetInstanceInfo("IsLoading") Then Return False
        Msn_Log("Level 1 walk cut short (cinematic or reload) — on from the nearest point.")
    Next
    Return False
EndFunc

; Past any cinematic and reload on this level: True once on it, explorable, with no cinematic for 5 s (max 60 s)
Func Msn_DdpSettle($a_i_Map)
    Local $l_h_Wait = TimerInit(), $l_h_Quiet = TimerInit()
    While TimerDiff($l_h_Wait) < 60000
        If Msn_ShouldStop() Then Return False
        If Game_GetGameInfo("IsCinematic") Then
            Msn_MissionSkipCinematic()
            $l_h_Quiet = TimerInit()
        ElseIf Map_GetInstanceInfo("IsLoading") Or Map_GetMapID() <> $a_i_Map Or Not Map_GetInstanceInfo("IsExplorable") _
                Or Agent_GetAgentPtr(-2) = 0 Then
            $l_h_Quiet = TimerInit()
        ElseIf TimerDiff($l_h_Quiet) > 5000 Then
            Return True
        EndIf
        Sleep(250)
    WEnd
    Msn_Log("Level didn't settle (map " & Map_GetMapID() & ") in 60 s.")
    Return Map_GetMapID() = $a_i_Map And Map_GetInstanceInfo("IsExplorable")
EndFunc

Func Msn_DdpLevel2()
    Story_QuestMapTo($MSN_DDP_QUEST)
    ; Before the Norn fight (the quest marker isn't yet at the Asura Gate)
    If Not Msn_DdpNornDone() Then
        Msn_DdpGolems(2500)
        Local $l_i_N = UBound($g_a_MsnDdpL2ToNorn) - 1
        If Not Msn_MissionWalk($g_a_MsnDdpL2ToNorn, Msn_NearestPoint($g_a_MsnDdpL2ToNorn, 0, $l_i_N), $l_i_N, "Level 2 to the Norn") Then Return False
        If Not Msn_DdpNorn() Then Return False
        Msn_DdpGolems(2500)
    EndIf
    If Not $g_b_MsnDdpEastDone And Msn_HsPathDist($g_a_MsnDdpL2ToGate) < Msn_HsPathDist($g_a_MsnDdpL2ToEast) Then $g_b_MsnDdpEastDone = True
    If Not $g_b_MsnDdpEastDone Then
        ; Raised back at the level's start after the Norn fight: the way to the Norn again
        If Msn_HsNearer($g_a_MsnDdpL2ToNorn, $g_a_MsnDdpL2ToEast, $g_a_MsnDdpL2ToGate) Then
            Local $l_i_Back = UBound($g_a_MsnDdpL2ToNorn) - 1
            If Not Msn_MissionWalk($g_a_MsnDdpL2ToNorn, Msn_NearestPoint($g_a_MsnDdpL2ToNorn, 0, $l_i_Back), $l_i_Back, "Level 2 back to the Norn") Then Return False
        EndIf
        Local $l_i_E = UBound($g_a_MsnDdpL2ToEast) - 1
        If Not Msn_MissionWalk($g_a_MsnDdpL2ToEast, Msn_NearestPoint($g_a_MsnDdpL2ToEast, 0, $l_i_E), $l_i_E, "Level 2 east") Then Return False
        If Not Msn_DdpHold($g_a_MsnDdpL2ToEast[$l_i_E][0], $g_a_MsnDdpL2ToEast[$l_i_E][1], "east of the Norn") Then Return False
        $g_b_MsnDdpEastDone = True
    EndIf
    If Msn_HsNearer($g_a_MsnDdpL2ToNorn, $g_a_MsnDdpL2ToEast, $g_a_MsnDdpL2ToGate) Then
        Local $l_i_N2 = UBound($g_a_MsnDdpL2ToNorn) - 1
        If Not Msn_MissionWalk($g_a_MsnDdpL2ToNorn, Msn_NearestPoint($g_a_MsnDdpL2ToNorn, 0, $l_i_N2), $l_i_N2, "Level 2 back to the Norn") Then Return False
    EndIf
    If Msn_HsNearer($g_a_MsnDdpL2ToEast, $g_a_MsnDdpL2ToGate, $g_a_MsnDdpL2ToGate) Then
        Local $l_i_E2 = UBound($g_a_MsnDdpL2ToEast) - 1
        If Not Msn_MissionWalk($g_a_MsnDdpL2ToEast, Msn_NearestPoint($g_a_MsnDdpL2ToEast, 0, $l_i_E2), $l_i_E2, "Level 2 east again") Then Return False
    EndIf
    Local $l_i_G = UBound($g_a_MsnDdpL2ToGate) - 1
    If Not Msn_MissionWalk($g_a_MsnDdpL2ToGate, Msn_NearestPoint($g_a_MsnDdpL2ToGate, 0, $l_i_G), $l_i_G, "Level 2 to the Asura Gate") Then Return False
    Return Msn_DdpPortal($MSN_DDP_L2_GATE_X, $MSN_DDP_L2_GATE_Y, $MSN_DDP_L3, "the Asura Gate")
EndFunc

Func Msn_DdpLevel3()
    Msn_DdpGolems(2000)
    Local $l_i_Last = $MSN_DDP_L3_STAIRS_WP
    Local $l_i_From = Msn_NearestPoint($g_a_MsnDdpL3, 0, UBound($g_a_MsnDdpL3) - 1)
    If $l_i_From <= $l_i_Last Then
        For $l_i_Pt = $l_i_From To $l_i_Last
            If Msn_DdpOver() Then Return True
            If Not Msn_MissionWalk($g_a_MsnDdpL3, $l_i_Pt, $l_i_Pt, "The chamber") Then Return Msn_DdpOver()
        Next
        If Not Msn_DdpHold($g_a_MsnDdpL3[$l_i_Last][0], $g_a_MsnDdpL3[$l_i_Last][1], "the chamber") Then Return Msn_DdpOver()
    EndIf
    Return Msn_DdpRoom()
EndFunc

; The room below the stairs, one group at a time: on the way to the Disc first, then the Disc, then the rest. Each is
; pulled to the heroes flagged at the base; one that won't come ($MSN_DDP_PULL_TRIES) is crept at, the base moving
; $MSN_DDP_CREEP_STEP toward it each time. A group down moves the base up onto where it stood (short of the next).
; A foe that never moves (a Destroyer of Lives, or one that stayed put through a pull) is fought where it stands.
Func Msn_DdpRoom()
    Local $l_f_BX = $MSN_DDP_STAIRS_X, $l_f_BY = $MSN_DDP_STAIRS_Y
    ; already down in the room (back from a wipe): the base is where we are
    If Agent_GetDistanceToXY($l_f_BX, $l_f_BY) > 1500 And Agent_GetAgentInfo(-2, "Y") < 2000 Then
        $l_f_BX = Agent_GetAgentInfo(-2, "X")
        $l_f_BY = Agent_GetAgentInfo(-2, "Y")
    EndIf
    Msn_Log("The room: pulling it from (" & Round($l_f_BX) & ", " & Round($l_f_BY) & ").")
    Local $l_i_Target = 0, $l_f_TX = 0, $l_f_TY = 0, $l_i_Fails = 0, $l_b_Still = True
    Local $l_h_Clear = TimerInit()
    $g_s_MsnDdpStatic = "|"
    $g_s_MsnDdpStaticLeft = "|"
    While TimerDiff($l_h_Clear) < $MSN_DDP_CLEAR_MS
        If Msn_DdpOver() Then Return Msn_DdpRoomEnd(True)
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return Msn_DdpRoomEnd(Msn_DdpOver())
        If Game_GetGameInfo("IsCinematic") Then
            Msn_MissionSkipCinematic()
            ContinueLoop
        EndIf
        If Map_GetMapID() <> $MSN_DDP_L3 Then
            Sleep(1000)
            ContinueLoop
        EndIf
        ; anything at the base or on us: fought there, heroes on their flags
        If Msn_FoesNear($l_f_BX, $l_f_BY, $MSN_DDP_BASE_FIGHT) > 0 Or Msn_FoesToFight(600) > 0 Then
            $g_f_MsnLeashX = $l_f_BX
            $g_f_MsnLeashY = $l_f_BY
            $g_i_MsnLeashR = $MSN_DDP_HOLD_R
            Msn_MissionFight($l_f_BX, $l_f_BY, $MSN_DDP_BASE_FIGHT)
            $g_i_MsnLeashR = 0
            $l_i_Fails = 0
            ContinueLoop
        EndIf
        ; the last target down: the base moves up onto where it stood
        If $l_i_Target <> 0 And Agent_GetAgentInfo($l_i_Target, "IsDead") Then
            Local $l_a_Up = Msn_DdpBaseUp($l_f_BX, $l_f_BY, $l_f_TX, $l_f_TY)
            If $l_a_Up[0] <> $l_f_BX Or $l_a_Up[1] <> $l_f_BY Then
                $l_f_BX = $l_a_Up[0]
                $l_f_BY = $l_a_Up[1]
                Msn_Log("That group's down — the base moves up to (" & Round($l_f_BX) & ", " & Round($l_f_BY) & ").")
                Msn_FormHold(False)
            EndIf
            $l_i_Target = 0
        EndIf
        If Agent_GetDistanceToXY($l_f_BX, $l_f_BY) > 150 Then
            Local $l_a_To[1][2] = [[$l_f_BX, $l_f_BY]]
            If Not Msn_MissionWalk($l_a_To, 0, 0, "the room's base") Then Return Msn_DdpRoomEnd(Msn_DdpOver())
            ContinueLoop
        EndIf
        Local $l_i_Next = Msn_DdpRoomNext($l_f_BX, $l_f_BY)
        If $l_i_Next = 0 Then
            Sleep(1000) ; nothing left standing: the quest's update is on its way
            ContinueLoop
        EndIf
        If $l_i_Next <> $l_i_Target Then
            $l_i_Target = $l_i_Next
            $l_f_TX = Agent_GetAgentInfo($l_i_Target, "X")
            $l_f_TY = Agent_GetAgentInfo($l_i_Target, "Y")
            $l_i_Fails = 0
            $l_b_Still = True
            Msn_Log("Next: " & (Agent_GetAgentInfo($l_i_Target, "PlayerNumber") = $MSN_DDP_DISC ? "the Disc of Chaos" : "the group") & _
                    " at (" & Round($l_f_TX) & ", " & Round($l_f_TY) & "), " & Round(Agent_GetDistanceToXY($l_f_TX, $l_f_TY)) & " away.")
        EndIf
        If Msn_DdpStatic($l_i_Target) Then
            If Not Msn_DdpFightStatic($l_i_Target) Then Return Msn_DdpRoomEnd(Msn_DdpOver())
            If Map_GetMapID() = $MSN_DDP_L3 And Not Msn_DdpOver() Then
                $l_f_BX = Agent_GetAgentInfo(-2, "X")
                $l_f_BY = Agent_GetAgentInfo(-2, "Y")
            EndIf
            $l_i_Target = 0
            $l_i_Fails = 0
            ContinueLoop
        EndIf
        ; heroes flagged at the base, facing it
        If Not ($g_b_MsnFormed And $g_b_MsnFormHeld And ComputeDistance($g_f_MsnFormX, $g_f_MsnFormY, $l_f_BX, $l_f_BY) <= 150) Then
            Msn_FormClear()
            Msn_FormSet($l_f_TX, $l_f_TY, 0, $l_f_BX, $l_f_BY, False)
            Msn_FormHold(True)
            Msn_Log("Heroes flagged at the base, facing it.")
            Sleep(2000) ; to their spots
            ContinueLoop
        EndIf
        ; won't come: the party creeps at it
        If $l_i_Fails >= $MSN_DDP_PULL_TRIES Then
            Local $l_f_D = ComputeDistance($l_f_BX, $l_f_BY, $l_f_TX, $l_f_TY)
            Local $l_f_Step = ($l_f_D - $MSN_DDP_PULL_NEAR < $MSN_DDP_CREEP_STEP) ? $l_f_D - $MSN_DDP_PULL_NEAR : $MSN_DDP_CREEP_STEP
            If $l_f_Step < 50 Then $l_f_Step = 50
            $l_f_BX += ($l_f_TX - $l_f_BX) * $l_f_Step / $l_f_D
            $l_f_BY += ($l_f_TY - $l_f_BY) * $l_f_Step / $l_f_D
            Msn_Log("It won't come — creeping " & Round($l_f_Step) & " nearer, to (" & Round($l_f_BX) & ", " & Round($l_f_BY) & ").")
            Msn_FormHold(False)
            $l_i_Fails = 0
            $l_b_Still = True
            ContinueLoop
        EndIf
        ; the pull: alone at it till it comes, then back to the heroes and wait for it there
        Msn_Log("Pulling it to the base.")
        $g_b_MsnDdpMoved = False
        $g_f_MsnDdpFoeX = Agent_GetAgentInfo($l_i_Target, "X")
        $g_f_MsnDdpFoeY = Agent_GetAgentInfo($l_i_Target, "Y")
        If Not Msn_DdpPull($l_i_Target, $l_f_BX, $l_f_BY, $l_i_Fails) Then Return Msn_DdpRoomEnd(Msn_DdpOver())
        If Msn_DdpArrive($l_f_BX, $l_f_BY, $l_i_Target) Then
            $l_b_Still = False
        Else
            $l_i_Fails += 1
            Msn_Log("Nothing followed (" & $l_i_Fails & " of " & $MSN_DDP_PULL_TRIES & ").")
            If $g_b_MsnDdpMoved Or Not $g_b_MsnDdpReached Then $l_b_Still = False
            If $l_b_Still And $l_i_Fails >= $MSN_DDP_PULL_TRIES And Agent_GetAgentInfo($l_i_Target, "PlayerNumber") <> $MSN_DDP_DISC Then
                $g_s_MsnDdpStatic &= $l_i_Target & "|"
                Msn_Log("It never moved (model " & Agent_GetAgentInfo($l_i_Target, "PlayerNumber") & ") — fighting it where it stands.")
            EndIf
        EndIf
    WEnd
    Msn_Log("The chamber isn't cleared after " & Round($MSN_DDP_CLEAR_MS / 60000) & " min.")
    Return Msn_DdpRoomEnd(Msn_DdpOver())
EndFunc

Func Msn_DdpRoomEnd($a_b_Result)
    $g_i_MsnLeashR = 0
    Msn_FormHold(False)
    Return $a_b_Result
EndFunc

; The next to pull from the base: a foe nearer the base than the Disc (on the way to it), else the Disc, else the
; nearest left. Agent ID, or 0 when none is left.
Func Msn_DdpRoomNext($a_f_BX, $a_f_BY)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Disc = 0, $l_f_Disc = 999999, $l_i_Near = 0, $l_f_Near = 999999
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        Local $l_i_ID = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID")
        If $g_s_MsnDdpStaticLeft <> "|" And StringInStr($g_s_MsnDdpStaticLeft, "|" & $l_i_ID & "|") Then ContinueLoop
        Local $l_f_D = ComputeDistance($a_f_BX, $a_f_BY, Agent_GetAgentInfo($l_i_ID, "X"), Agent_GetAgentInfo($l_i_ID, "Y"))
        If Agent_GetAgentInfo($l_i_ID, "PlayerNumber") = $MSN_DDP_DISC Then
            $l_i_Disc = $l_i_ID
            $l_f_Disc = $l_f_D
        ElseIf $l_f_D < $l_f_Near Then
            $l_i_Near = $l_i_ID
            $l_f_Near = $l_f_D
        EndIf
    Next
    ; Only skipped static foes left: tried again, as every foe must die
    If $l_i_Near = 0 And $l_i_Disc = 0 And $g_s_MsnDdpStaticLeft <> "|" Then
        $g_s_MsnDdpStaticLeft = "|"
        Local $l_i_Again = Msn_DdpRoomNext($a_f_BX, $a_f_BY)
        If $l_i_Again <> 0 Then Msn_Log("Only the foes we couldn't kill are left — trying them again.")
        Return $l_i_Again
    EndIf
    Local $l_i_Next = $l_i_Disc
    If $l_i_Near <> 0 And ($l_i_Disc = 0 Or $l_f_Near < $l_f_Disc) Then $l_i_Next = $l_i_Near
    If $l_i_Next = 0 Or Not Msn_DdpStatic($l_i_Next) Then Return $l_i_Next
    ; A static foe: the mobile ones by it first
    Local $l_f_SX = Agent_GetAgentInfo($l_i_Next, "X"), $l_f_SY = Agent_GetAgentInfo($l_i_Next, "Y")
    Local $l_i_Mobile = 0, $l_f_Mobile = 999999
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        Local $l_i_Other = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID")
        If Msn_DdpStatic($l_i_Other) Then ContinueLoop
        Local $l_f_OX = Agent_GetAgentInfo($l_i_Other, "X"), $l_f_OY = Agent_GetAgentInfo($l_i_Other, "Y")
        If ComputeDistance($l_f_SX, $l_f_SY, $l_f_OX, $l_f_OY) > $MSN_DDP_STATIC_GROUP Then ContinueLoop
        Local $l_f_OD = ComputeDistance($a_f_BX, $a_f_BY, $l_f_OX, $l_f_OY)
        If $l_f_OD < $l_f_Mobile Then
            $l_i_Mobile = $l_i_Other
            $l_f_Mobile = $l_f_OD
        EndIf
    Next
    Return $l_i_Mobile <> 0 ? $l_i_Mobile : $l_i_Next
EndFunc

Func Msn_DdpStatic($a_i_Foe)
    Local $l_i_Model = Agent_GetAgentInfo($a_i_Foe, "PlayerNumber")
    If $l_i_Model = $MSN_DDP_DISC Then Return False
    If $l_i_Model = $MSN_DDP_LIVES Then Return True
    Return $g_s_MsnDdpStatic <> "|" And StringInStr($g_s_MsnDdpStatic, "|" & $a_i_Foe & "|") > 0
EndFunc

Func Msn_DdpWatchMove($a_i_Foe)
    If $g_b_MsnDdpMoved Or Agent_GetAgentPtr($a_i_Foe) = 0 Then Return
    If ComputeDistance($g_f_MsnDdpFoeX, $g_f_MsnDdpFoeY, Agent_GetAgentInfo($a_i_Foe, "X"), Agent_GetAgentInfo($a_i_Foe, "Y")) > $MSN_DDP_STILL Then $g_b_MsnDdpMoved = True
EndFunc

; The whole party up to a foe that doesn't move, fought there till it's dead ($MSN_DDP_STATIC_MS at most).
; False if we died or were stopped.
Func Msn_DdpFightStatic($a_i_Foe)
    Local $l_s_Who = Agent_GetAgentInfo($a_i_Foe, "PlayerNumber") = $MSN_DDP_LIVES ? "the Destroyer of Lives" : "the foe that won't move"
    Msn_Log("Taking the party to " & $l_s_Who & " and fighting it where it stands.")
    Local $l_i_Leash = $g_i_MsnLeashR, $l_f_LX = $g_f_MsnLeashX, $l_f_LY = $g_f_MsnLeashY
    Local $l_b_Follow = $g_b_MsnFormFollow, $l_b_Fixed = $g_b_MsnFormFixed, $l_s_Hook = $g_s_MsnFightHook
    $g_i_MsnLeashR = 0
    $g_b_MsnFormFollow = True
    $g_b_MsnFormFixed = False
    $g_s_MsnFightHook = ""
    $g_b_MsnFormHeld = False
    $g_b_MsnFormed = False
    Msn_GcUnflagHeroes()
    $g_s_MsnMAt = $l_s_Who
    Local $l_h_Fight = TimerInit(), $l_b_Ok = True, $l_i_Near = $MSN_DDP_STATIC_NEAR
    While TimerDiff($l_h_Fight) < $MSN_DDP_STATIC_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then
            $l_b_Ok = False
            ExitLoop
        EndIf
        If Msn_DdpOver() Or Map_GetMapID() <> $MSN_DDP_L3 Then ExitLoop
        If Game_GetGameInfo("IsCinematic") Then
            Msn_MissionSkipCinematic()
            ContinueLoop
        EndIf
        If Agent_GetAgentPtr($a_i_Foe) = 0 Or Agent_GetAgentInfo($a_i_Foe, "IsDead") Then ExitLoop
        If Agent_GetDistance($a_i_Foe) > $l_i_Near Then
            Local $l_h_Walk = TimerInit()
            While Agent_GetDistance($a_i_Foe) > $l_i_Near And TimerDiff($l_h_Walk) < 15000
                If Msn_ShouldStop() Or Msn_MissionDown() Or Map_GetMapID() <> $MSN_DDP_L3 Then ExitLoop
                If Agent_GetAgentPtr($a_i_Foe) = 0 Or Agent_GetAgentInfo($a_i_Foe, "IsDead") Then ExitLoop
                ; Something else on us on the way: fought first
                If Msn_FoesToFight(500) > 0 And Agent_GetDistance($a_i_Foe) > $MSN_M_FIGHT_RANGE Then ExitLoop
                Move(Agent_GetAgentInfo($a_i_Foe, "X"), Agent_GetAgentInfo($a_i_Foe, "Y"), 0)
                Sleep(250)
            WEnd
            If Msn_ShouldStop() Or Msn_MissionDown() Then
                $l_b_Ok = False
                ExitLoop
            EndIf
            If Map_GetMapID() <> $MSN_DDP_L3 Or Agent_GetAgentPtr($a_i_Foe) = 0 Or Agent_GetAgentInfo($a_i_Foe, "IsDead") Then ExitLoop
        EndIf
        Local $l_h_Round = TimerInit()
        Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_M_FIGHT_RANGE)
        If $g_b_MsnFightGaveUp Then
            ; Given up on for now: let back into fights for a later try
            $g_s_MsnGaveUpFoes = StringReplace($g_s_MsnGaveUpFoes, "|" & $a_i_Foe & "|", "|")
            ExitLoop
        EndIf
        ; A fight that ended at once: closer in next time
        If TimerDiff($l_h_Round) < 2000 Then
            If $l_i_Near > 300 Then $l_i_Near -= 250
            Sleep(500)
        EndIf
    WEnd
    $g_i_MsnLeashR = $l_i_Leash
    $g_f_MsnLeashX = $l_f_LX
    $g_f_MsnLeashY = $l_f_LY
    $g_b_MsnFormFollow = $l_b_Follow
    $g_b_MsnFormFixed = $l_b_Fixed
    $g_s_MsnFightHook = $l_s_Hook
    Msn_FormHold(False) ; the room flags them again at its next base
    If Not $l_b_Ok Then Return False
    If Map_GetMapID() = $MSN_DDP_L3 And Not Msn_DdpOver() Then
        If Agent_GetAgentPtr($a_i_Foe) <> 0 And Not Agent_GetAgentInfo($a_i_Foe, "IsDead") Then
            $g_s_MsnDdpStaticLeft &= $a_i_Foe & "|"
            Msn_Log("Couldn't kill " & $l_s_Who & " in " & Round(TimerDiff($l_h_Fight) / 1000) & " s — leaving it.")
        Else
            Msn_Log("Killed " & $l_s_Who & ".")
        EndIf
    EndIf
    Return True
EndFunc

; The base moved up toward (ToX, ToY), where the group just killed stood, in 100 steps while every foe still
; standing stays $MSN_DDP_BASE_GAP away. [X, Y]
Func Msn_DdpBaseUp($a_f_BX, $a_f_BY, $a_f_ToX, $a_f_ToY)
    Local $l_a_At[2] = [$a_f_BX, $a_f_BY]
    Local $l_f_D = ComputeDistance($a_f_BX, $a_f_BY, $a_f_ToX, $a_f_ToY)
    If $l_f_D < 1 Then Return $l_a_At
    For $l_f_Go = 100 To $l_f_D Step 100
        Local $l_f_X = $a_f_BX + ($a_f_ToX - $a_f_BX) * $l_f_Go / $l_f_D, $l_f_Y = $a_f_BY + ($a_f_ToY - $a_f_BY) * $l_f_Go / $l_f_D
        If Msn_FoesNear($l_f_X, $l_f_Y, $MSN_DDP_BASE_GAP) > 0 Then ExitLoop
        $l_a_At[0] = $l_f_X
        $l_a_At[1] = $l_f_Y
    Next
    Return $l_a_At
EndFunc

; Walks alone at the foe till it's $MSN_DDP_PULL_COMING nearer the base (it's coming) or we're $MSN_DDP_PULL_NEAR
; from it ($MSN_DDP_PULL_CLOSER less per pull that brought nothing), 20 s at most; then runs back to the base.
; False if we died or were stopped.
Func Msn_DdpPull($a_i_Foe, $a_f_BX, $a_f_BY, $a_i_Fails)
    Local $l_f_Near = $MSN_DDP_PULL_NEAR - $MSN_DDP_PULL_CLOSER * $a_i_Fails
    If $l_f_Near < 500 Then $l_f_Near = 500
    Local $l_f_Start = ComputeDistance(Agent_GetAgentInfo($a_i_Foe, "X"), Agent_GetAgentInfo($a_i_Foe, "Y"), $a_f_BX, $a_f_BY)
    Local $l_h_Walk = TimerInit()
    $g_b_MsnDdpReached = False
    While TimerDiff($l_h_Walk) < 20000
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Agent_GetAgentInfo($a_i_Foe, "IsDead") Then ExitLoop
        Msn_DdpWatchMove($a_i_Foe)
        Local $l_f_FX = Agent_GetAgentInfo($a_i_Foe, "X"), $l_f_FY = Agent_GetAgentInfo($a_i_Foe, "Y")
        If $l_f_Start - ComputeDistance($l_f_FX, $l_f_FY, $a_f_BX, $a_f_BY) >= $MSN_DDP_PULL_COMING Then
            Msn_Log("It's coming — back to the heroes.")
            ExitLoop
        EndIf
        If Agent_GetDistance($a_i_Foe) <= $l_f_Near Then
            $g_b_MsnDdpReached = True
            ExitLoop
        EndIf
        Move($l_f_FX, $l_f_FY, 0)
        Sleep(250)
    WEnd
    Local $l_h_Back = TimerInit()
    While Agent_GetDistanceToXY($a_f_BX, $a_f_BY) > 150 And TimerDiff($l_h_Back) < 15000
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        Msn_DdpWatchMove($a_i_Foe)
        Move($a_f_BX, $a_f_BY, 0)
        Sleep(250)
    WEnd
    Return True
EndFunc

; At the base after a pull: True once something's within $MSN_DDP_BASE_FIGHT of it, or once $a_i_Foe is dead and
; nothing else is coming ($MSN_DDP_PULL_ARRIVE_MS at most)
Func Msn_DdpArrive($a_f_BX, $a_f_BY, $a_i_Foe = 0)
    Local $l_h_Wait = TimerInit(), $l_h_Quiet = 0
    While TimerDiff($l_h_Wait) < $MSN_DDP_PULL_ARRIVE_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return True ; handled by the caller
        If Msn_FoesNear($a_f_BX, $a_f_BY, $MSN_DDP_BASE_FIGHT) > 0 Then Return True
        If $a_i_Foe <> 0 Then
            If Agent_GetAgentPtr($a_i_Foe) = 0 Or Agent_GetAgentInfo($a_i_Foe, "IsDead") Then
                If Msn_DdpComing($a_f_BX, $a_f_BY) Then
                    $l_h_Quiet = 0
                ElseIf $l_h_Quiet = 0 Then
                    $l_h_Quiet = TimerInit()
                ElseIf TimerDiff($l_h_Quiet) >= 1500 Then
                    Return True
                EndIf
            Else
                Msn_DdpWatchMove($a_i_Foe)
            EndIf
        EndIf
        If Agent_GetDistanceToXY($a_f_BX, $a_f_BY) > 150 Then Move($a_f_BX, $a_f_BY, 0)
        Sleep(250)
    WEnd
    Return False
EndFunc

; A mobile foe moving within 2500 of the base
Func Msn_DdpComing($a_f_BX, $a_f_BY)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return False
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        Local $l_i_ID = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID")
        If Msn_DdpStatic($l_i_ID) Or Not Agent_GetAgentInfo($l_i_ID, "IsMoving") Then ContinueLoop
        If ComputeDistance($a_f_BX, $a_f_BY, Agent_GetAgentInfo($l_i_ID, "X"), Agent_GetAgentInfo($l_i_ID, "Y")) <= 2500 Then Return True
    Next
    Return False
EndFunc

; ---- Pieces ----

; The G.O.L.E.M. 2.0s within $a_f_Range powered (0x88), each checked by our energy dropping; one that's already on
; costs nothing and is left. Out of energy: waited for (30 s max). Not powering one doesn't stop the run.
Func Msn_DdpGolems($a_f_Range)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return
    Local $l_a_Golems[0]
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber") <> $MSN_DDP_GOLEM Or Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "IsDead") Then ContinueLoop
        If Agent_GetDistance($l_a_Agents[$l_i_Idx]) > $a_f_Range Then ContinueLoop
        _ArrayAdd($l_a_Golems, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID"))
    Next
    Local $l_i_On = 0
    For $l_i_G = 0 To UBound($l_a_Golems) - 1
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return
        Local $l_i_Golem = $l_a_Golems[$l_i_G]
        Local $l_h_Energy = TimerInit()
        While Agent_GetAgentInfo(-2, "CurrentEnergy") < 15 And TimerDiff($l_h_Energy) < 30000
            Sleep(500)
        WEnd
        For $l_i_Try = 1 To 2
            Local $l_i_Before = Agent_GetAgentInfo(-2, "CurrentEnergy")
            If Not Msn_TalkToNpc($MSN_DDP_GOLEM, Agent_GetAgentInfo($l_i_Golem, "X"), Agent_GetAgentInfo($l_i_Golem, "Y"), "G.O.L.E.M. 2.0") Then ExitLoop
            Sleep(800)
            Ui_Dialog($MSN_DDP_GOLEM_ON)
            Sleep(1500)
            If $l_i_Before - Agent_GetAgentInfo(-2, "CurrentEnergy") >= $MSN_DDP_GOLEM_COST Then
                $l_i_On += 1
                ExitLoop
            EndIf
            ; No energy spent: it was already on (its dialog has no power option), or the talk didn't land
            If $l_i_Try = 1 And Agent_GetDistance($l_i_Golem) > 250 Then ContinueLoop
            ExitLoop
        Next
    Next
    If UBound($l_a_Golems) > 0 Then Msn_Log("G.O.L.E.M.s: " & $l_i_On & " of " & UBound($l_a_Golems) & " powered up (the rest already on).")
EndFunc

; The Norn fight's over: the quest marker has moved to the Asura Gate
Func Msn_DdpNornDone()
    Return ComputeDistance(Number(Quest_GetQuestInfo($MSN_DDP_QUEST, "MarkerX")), Number(Quest_GetQuestInfo($MSN_DDP_QUEST, "MarkerY")), _
            $MSN_DDP_GATE_MARK_X, $MSN_DDP_GATE_MARK_Y) < 1500
EndFunc

; By the Norn, letting the Destroyers come (heroes fanned out by the fights), till the quest points at the Asura Gate
Func Msn_DdpNorn()
    Msn_Log("At the Norn — holding here and letting the Destroyers come.")
    $g_s_MsnMAt = "the Norn"
    $g_f_MsnLeashX = $MSN_DDP_NORN_X
    $g_f_MsnLeashY = $MSN_DDP_NORN_Y
    $g_i_MsnLeashR = $MSN_DDP_HOLD_R
    Local $l_h_Hold = TimerInit()
    While TimerDiff($l_h_Hold) < $MSN_DDP_NORN_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then
            $g_i_MsnLeashR = 0
            Return False
        EndIf
        If Msn_DdpNornDone() Then ExitLoop
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight($MSN_DDP_NORN_X, $MSN_DDP_NORN_Y)
            ContinueLoop
        EndIf
        If Agent_GetDistanceToXY($MSN_DDP_NORN_X, $MSN_DDP_NORN_Y) > 200 Then Move($MSN_DDP_NORN_X, $MSN_DDP_NORN_Y, 0)
        Sleep(500)
    WEnd
    $g_i_MsnLeashR = 0
    If Msn_DdpNornDone() Then
        Msn_Log("The Norn fight's over (" & Round(TimerDiff($l_h_Hold) / 1000) & " s) — on to the Asura Gate.")
    Else
        Msn_Log("The Norn fight isn't over after " & Round($MSN_DDP_NORN_MS / 60000) & " min — on anyway.")
    EndIf
    Return True
EndFunc

; Held at a spot letting whatever comes come, till nothing's come within fight range of it for $MSN_DDP_QUIET_MS
Func Msn_DdpHold($a_f_X, $a_f_Y, $a_s_Where)
    $g_s_MsnMAt = $a_s_Where
    $g_f_MsnLeashX = $a_f_X
    $g_f_MsnLeashY = $a_f_Y
    $g_i_MsnLeashR = $MSN_DDP_HOLD_R
    Local $l_h_Hold = TimerInit(), $l_h_Quiet = TimerInit()
    Msn_Log("Holding at " & $a_s_Where & " (" & Round($a_f_X) & ", " & Round($a_f_Y) & ") — letting what's near come.")
    While TimerDiff($l_h_Hold) < $MSN_DDP_HOLD_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then
            $g_i_MsnLeashR = 0
            Return False
        EndIf
        If Map_GetMapID() = $MSN_DDP_L3 And Msn_DdpOver() Then ExitLoop
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight($a_f_X, $a_f_Y)
            $l_h_Quiet = TimerInit()
            ContinueLoop
        EndIf
        If Msn_FoesNear($a_f_X, $a_f_Y, $MSN_M_FIGHT_RANGE) > 0 Then $l_h_Quiet = TimerInit()
        If TimerDiff($l_h_Quiet) > $MSN_DDP_QUIET_MS Then ExitLoop
        If Agent_GetDistanceToXY($a_f_X, $a_f_Y) > 200 Then Move($a_f_X, $a_f_Y, 0)
        Sleep(500)
    WEnd
    $g_i_MsnLeashR = 0
    If TimerDiff($l_h_Hold) >= $MSN_DDP_HOLD_MS Then
        Msn_Log("Held " & Round($MSN_DDP_HOLD_MS / 60000) & " min at " & $a_s_Where & " — on.")
    Else
        Msn_Log("Nothing's come for " & Round($MSN_DDP_QUIET_MS / 1000) & " s — on from " & $a_s_Where & ".")
    EndIf
    Return True
EndFunc

; A level's way on (wait a bit, then 200 south into it): stood at the spot, fighting what comes, stepping 200
; south every few seconds till the next map loads (up to $MSN_DDP_PORTAL_MS)
Func Msn_DdpPortal($a_f_X, $a_f_Y, $a_i_Map, $a_s_Name)
    Msn_Log("At " & $a_s_Name & " — waiting for it, then in (200 south).")
    $g_s_MsnMAt = $a_s_Name
    Local $l_h_Wait = TimerInit(), $l_i_Steps = 0
    While TimerDiff($l_h_Wait) < $MSN_DDP_PORTAL_MS
        If Msn_ShouldStop() Then Return False
        If Map_GetMapID() = $a_i_Map Or Map_GetInstanceInfo("IsLoading") Then
            If Not Msn_GlAwaitMap($a_i_Map, 30000) Then Return False
            Sleep(2000)
            $g_b_Vanquisher_CombatAIReady = False
            Return True
        EndIf
        If Msn_MissionDown() Then Return False
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
            ContinueLoop
        EndIf
        ; A few seconds at the spot first, then in and back out again till it takes us
        If TimerDiff($l_h_Wait) > 5000 + $l_i_Steps * 6000 Then
            $l_i_Steps += 1
            Move($a_f_X, $a_f_Y - 200, 0)
            Local $l_h_In = TimerInit()
            While TimerDiff($l_h_In) < 4000 And Map_GetMapID() <> $a_i_Map And Not Map_GetInstanceInfo("IsLoading")
                Sleep(250)
            WEnd
            ContinueLoop
        EndIf
        If Agent_GetDistanceToXY($a_f_X, $a_f_Y) > 150 Then Move($a_f_X, $a_f_Y, 0)
        Sleep(500)
    WEnd
    Msn_Log($a_s_Name & " didn't take us in " & Round($MSN_DDP_PORTAL_MS / 1000) & " s.")
    Return False
EndFunc

; After a wipe on a level: raised at the shrine, then on. False if not raised, too many wipes, or not a wipe.
Func Msn_DdpBackFromWipe($a_i_Wipe)
    Local $l_i_Map = Map_GetMapID()
    If $l_i_Map <> $MSN_DDP_L1 And $l_i_Map <> $MSN_DDP_L2 And $l_i_Map <> $MSN_DDP_L3 Then Return False
    If Not Map_GetInstanceInfo("IsExplorable") Or Not (Msn_PartyWiped() Or GetIsDead(-2)) Then Return False
    If $a_i_Wipe > $MSN_DDP_WIPES Then
        Msn_Log("The party's wiped " & $MSN_DDP_WIPES & " times — giving this go up.")
        Return False
    EndIf
    Msn_Log("The party wiped (" & $a_i_Wipe & " of " & $MSN_DDP_WIPES & ") — waiting to be raised at the resurrection shrine.")
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 60000
        If Msn_ShouldStop() Then Return False
        If Map_GetMapID() <> $l_i_Map Then Return False
        If Not Map_GetInstanceInfo("IsLoading") And Agent_GetAgentPtr(-2) <> 0 And Not GetIsDead(-2) And Not Msn_PartyWiped() Then ExitLoop
        Sleep(500)
    WEnd
    If GetIsDead(-2) Or Msn_PartyWiped() Then
        Msn_Log("Not raised after 60 s.")
        Return False
    EndIf
    Msn_Log("Raised at the shrine — carrying on from here.")
    $g_i_MsnLeashR = 0
    $g_b_Vanquisher_CombatAIReady = False
    Party_CancelAll()
    Sleep(3000)
    Return True
EndFunc
