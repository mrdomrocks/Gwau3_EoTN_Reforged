#include-once

; Blood Washes Blood (Zaishen Mission), EotN: lead the Bear Spirit into Bjora Marches to cleanse Jora's homestead.
; - Quest source: with neither it nor Flames of the Bear Spirit (800) in the log, the Scrying Pool in the Hall of
;   Monuments (0x64D, 0x38B), which skips Egil. With Flames in the log, finish that first (Egil gives it only once).
; - Sifhalla (643) to Jaga Moraine (546). Sacred Altar in the south-east: held, Arctic Nightmares killed, till taken;
;   the Bear Spirit (npc 6461) shows up. With Flames: cinematic, then Egil's reward (0x832007) adds this quest.
; - Bear Spirit: 0x84, then east into Bjora Marches, the quest's own instance (654). She has to be with the party
;   at the portal. The open map (482) means she stayed behind: back through that portal and ask her again.
; - North with the Bear Spirit (npc 6470) to her shrine; Charr round it killed; the shrine gives Ursan Aura (slot 4).
; - Barricades: Ursan Aura, Ursan Force, walk straight through. Then Jora's homestead, five Charr groups; the reward
;   comes by itself, cinematic, and we're moved to Gunnar's Hold (644).
; - Fights may cast Ursan Aura: when the bar flips to/from the bear's, the fight breaks off and rereads it (Msn_BwBearTick).
; - A wipe isn't the end: raised at the resurrection shrine, back along the recorded route and on in the same instance.
;   A dead party NPC doesn't fail it. The go is over only when the game itself ends the quest as failed.
; - The way up to the shrine fights at a shorter range and pulls packs back to the heroes; the shrine's Charr are
;   pulled one group at a time to a hold that moves up the corridor as each group falls.
; Every step is checked by the quest's objectives, the skill bar, or the map loaded.

Global Const $MSN_BW_QUEST = 907
Global Const $MSN_BW_PRE_QUEST = 800 ; Flames of the Bear Spirit
Global Const $MSN_BW_NORTHERN = 905 ; Northern Allies: held till the Norn quests are done, so Blood Washes Blood may never have been
Global Const $MSN_BW_POOL_QUEST = 0x38B ; the Scrying Pool's choice for this quest
Global Const $MSN_BW_OUTPOST = 643 ; Sifhalla
Global Const $MSN_BW_JAGA = 546, $MSN_BW_BJORA = 654, $MSN_BW_OPEN = 482, $MSN_BW_END = 644 ; Gunnar's Hold
Global Const $MSN_BW_ATTEMPTS = 2
Global Const $MSN_BW_TRIES = 5
Global Const $MSN_BW_EGIL = 6397, $MSN_BW_EGIL_X = 4546, $MSN_BW_EGIL_Y = 5923
Global Const $MSN_BW_ALTAR_X = 9600, $MSN_BW_ALTAR_Y = -21100, $MSN_BW_ALTAR_RANGE = 1500, $MSN_BW_ALTAR_MS = 10 * 60000
Global Const $MSN_BW_SPIRIT = 6461, $MSN_BW_SPIRIT_X = 9702, $MSN_BW_SPIRIT_Y = -21091
Global Const $MSN_BW_SHRINE = 15, $MSN_BW_SHRINE_X = 942, $MSN_BW_SHRINE_Y = 14172
Global Const $MSN_BW_SHRINE_HOLD_X = 1200, $MSN_BW_SHRINE_HOLD_Y = 13300, $MSN_BW_SHRINE_RANGE = 900, $MSN_BW_SHRINE_MS = 10 * 60000
Global Const $MSN_BW_SHRINE_AREA = 3000 ; foes this near the shrine's hold are the shrine's Charr
Global Const $MSN_BW_APPROACH_RANGE = 900 ; fight range on the way up to the shrine
Global Const $MSN_BW_LEASH = 200 ; how far past its fight range a careful fight may stray from where it's held
Global Const $MSN_BW_LEASH_BREAKS = 4 ; a fight broken off by the leash this often is let go further
Global Const $MSN_BW_PULL_SEEN = 2400 ; a group this near is pulled
Global Const $MSN_BW_PULL_NEAR = 950 ; the pull walks no nearer than this
Global Const $MSN_BW_PULL_CLOSER = 200 ; each pull that brought nothing walks this much nearer
Global Const $MSN_BW_PULL_COMING = 300 ; a pulled foe this much nearer the hold: it's coming
Global Const $MSN_BW_PULL_ARRIVE_MS = 10000
Global Const $MSN_BW_PULL_STALL_MS = 4000 ; nothing closing in this long: the pull brought nothing
Global Const $MSN_BW_ENGAGED = 2000 ; foes fighting us from this far are fought at once
Global Const $MSN_BW_REACH_MAX = 2200 ; the longest fight range used to reach them
Global Const $MSN_BW_PULL_OFF = 1200 ; the furthest a pull leaves the route towards its foe
Global Const $MSN_BW_OTHER_PACK = 1100 ; another pack this near the pull's way: turned back
Global Const $MSN_BW_PULL_TRIES = 2
Global Const $MSN_BW_HOLD_GAP = 1400 ; the hold moves up only while every foe stays this far from the next spot
Global Const $MSN_BW_LOOT = 900 ; loot taken after a careful fight
Global $g_h_MsnBwNoPull = 0 ; when a pull on the way up last brought nothing
Global $g_f_MsnBwFightX = 0, $g_f_MsnBwFightY = 0, $g_i_MsnBwBreaks = -1 ; the careful fight in progress; -1 none
Global $g_i_MsnBwFightR = 0 ; its range
Global $g_as_MsnBwTargets[9] ; the skill bar's own BestTarget handlers, wrapped by Msn_BwGuardBar
Global Const $MSN_BW_AURA = $GC_I_SKILL_ID_URSAN_AURA, $MSN_BW_AURA_SLOT = 4
Global Const $MSN_BW_FORCE = $GC_I_SKILL_ID_URSAN_FORCE_BLOOD_WASHES_BLOOD, $MSN_BW_STRIKE = $GC_I_SKILL_ID_URSAN_STRIKE_BLOOD_WASHES_BLOOD
; The four Charr barricades on the route (recorded Ursan Force casts and the run-through 6 s after).
; Ursan Force: 13 s, breaks wooden barricades. Each: Bear Form > Ursan Force > run through; unknown blocks the same.
Global Const $g_a_MsnBwBarricades[4][4] = [[8148, 12092, 9546, 11863], [11294, 11307, 12065, 10214], _
        [12976, 9444, 13493, 8655], [15249, 3643, 16336, 3677]]
Global $g_ab_MsnBwBroken[4] = [False, False, False, False] ; this go: broken already
Global $g_h_MsnBwForce = 0 ; when Ursan Force was last cast
Global Const $MSN_BW_FINISH_MS = 8 * 60000
; The objectives' lines that show a step's done
Global Const $MSN_BW_OBJ_LIT = "Prevent the arctic nightmares" ; Flames: the flame lit
Global Const $MSN_BW_OBJ_FLAMES_DONE = "See Egil Fireteller" ; Flames: done
Global Const $MSN_BW_OBJ_SHRINE = "Defeat the Charr forces" ; at the shrine
Global Const $MSN_BW_OBJ_BLESSING = "Receive the Ursan Blessing from the Shrine" ; the Charr round the shrine dead
Global Const $MSN_BW_OBJ_BARRICADES = "Ursan Force" ; the shrine's skill taken
Global $g_h_MsnBwAsked = 0 ; when a quest was last made active (its objectives sent)
Global $g_b_MsnBwBear = False ; the bar's the bear's, last looked
Global $g_i_MsnBwMap = 0 ; the map this part of the go is on
Global $g_b_MsnBwWiped = False ; a wipe seen; stays set till Msn_BwBackFromWipe has handled it
Global $g_b_MsnBwFailed = False ; the game ended the quest as failed
Global $g_i_MsnBwStep = 0 ; Bjora Marches step in progress (1-4, 5 the finish)
Global $g_i_MsnBwRejoin = 0 ; the last stretch of the route to be walked through before carrying on after a wipe
Global $g_b_MsnBwAltarTaken = False
Global $g_b_MsnBwRaised = False ; raised after a wipe on this map

; Sifhalla, the spawn to the Jaga Moraine portal
Global Const $g_a_MsnBwToJaga[3][2] = [[14800, 22958], [15811, 22952], [16643, 22917]]
; Jaga Moraine, the arrival north to the middle (recorded)
Global Const $g_a_MsnBwToMiddle[63][2] = [ _
        [-11949, -23710], [-11435, -23629], [-10955, -23489], [-10482, -23317], [-10002, -23116], [-9524, -22940], [-9114, -22629], _
        [-9002, -22103], [-8794, -21644], [-8579, -21146], [-8381, -20685], [-8221, -20182], [-8036, -19713], [-7831, -19219], _
        [-7637, -18753], [-7445, -18290], [-7265, -17814], [-7090, -17342], [-6900, -16879], [-6687, -16386], [-6391, -15979], _
        [-6279, -15458], [-6049, -14991], [-5838, -14537], [-5625, -14080], [-5414, -13626], [-5217, -13166], [-5003, -12670], _
        [-4800, -12200], [-4578, -11723], [-4387, -11228], [-4156, -10784], [-3914, -10344], [-3660, -9881], [-3416, -9438], _
        [-3160, -8973], [-3010, -8473], [-2918, -7977], [-2850, -7476], [-2412, -7232], [-2012, -6889], [-1630, -6552], _
        [-1252, -6218], [-840, -5914], [-503, -5542], [-140, -5191], [165, -4758], [417, -4323], [669, -3868], [903, -3424], _
        [1114, -2958], [1323, -2500], [1551, -2035], [1768, -1559], [1992, -1100], [2209, -638], [2427, -172], [2648, 299], _
        [2868, 769], [3086, 1236], [3303, 1698], [3466, 2180], [3351, 2697]]
; The middle up to Egil's house (and back down it)
Global Const $g_a_MsnBwToEgil[7][2] = [[3150, 3161], [3415, 3607], [3713, 4022], [4012, 4437], [4291, 4856], [4442, 5339], [4530, 5832]]
; The middle south-east to the Sacred Altar
Global Const $g_a_MsnBwToAltar[48][2] = [ _
        [3353, 1594], [3295, 1095], [3180, 600], [3049, 111], [2911, -408], [2931, -920], [3191, -1389], [3484, -1800], _
        [3776, -2210], [4065, -2619], [4351, -3031], [4639, -3446], [4938, -3877], [5219, -4293], [5516, -4706], [5786, -5132], _
        [6070, -5548], [6375, -5969], [6656, -6388], [6949, -6825], [7236, -7237], [7585, -7600], [7939, -7954], [8301, -8329], _
        [8655, -8719], [8993, -9090], [9333, -9464], [9632, -9865], [9895, -10294], [10157, -10720], [10431, -11167], _
        [10695, -11597], [10961, -12031], [11249, -12491], [11456, -12985], [11663, -13441], [11726, -13941], [11791, -14463], _
        [11769, -15002], [11601, -15495], [11327, -15920], [11149, -16397], [11048, -16888], [11178, -17392], [11072, -17891], _
        [10862, -18368], [10850, -18889], [10871, -19416]]
Global Const $g_a_MsnBwAltarIn[4][2] = [[10671, -19883], [10432, -20324], [10088, -20698], [9706, -21029]]
; The altar east into Bjora Marches. The last point is the recorded exit (15589, -20504); the game portal sits just east of it.
Global Const $g_a_MsnBwToBjora[11][2] = [[10118, -20713], [10480, -20350], [10953, -20186], [11489, -20160], [11995, -20031], [12533, -20054], [13040, -20131], [13573, -20186], [13996, -20482], [14795, -20496], [15589, -20504]]
Global Const $MSN_BW_SPIRIT_NEAR = 1800 ; the Bear Spirit this close is coming with us
; Bjora Marches, the arrival north to the corridor below the Shrine of the Bear Spirit
Global Const $g_a_MsnBwToShrine[41][2] = [ _
        [-970, -6705], [-663, -6269], [-364, -5867], [-43, -5481], [279, -5093], [600, -4707], [855, -4271], [686, -3759], _
        [368, -3323], [19, -2962], [-367, -2639], [-291, -2139], [-531, -1700], [-674, -1218], [-933, -764], [-1212, -348], _
        [-1492, 72], [-1771, 489], [-2061, 906], [-2342, 1325], [-2151, 1798], [-2045, 2308], [-1651, 2621], [-1255, 2985], _
        [-943, 3380], [-609, 3795], [-283, 4175], [46, 4558], [372, 4938], [700, 5320], [1015, 5712], [1234, 6202], [1195, 6716], _
        [1004, 7190], [817, 7655], [690, 8143], [688, 8644], [718, 9146], [748, 9649], [780, 10176], [810, 10676]]
; Up the corridor to the shrine's hold, one stop at a time as the Charr ahead are pulled and killed
Global Const $g_a_MsnBwShrineHolds[6][2] = [[810, 10676], [840, 11178], [1206, 11535], [1300, 12050], [1280, 12650], [1200, 13300]]
; Round the shrine from its hold and back, for Charr that won't come to it
Global Const $g_a_MsnBwShrineRound[8][2] = [[1200, 13300], [2000, 12800], [2300, 13700], [1600, 14450], [700, 15100], [350, 14300], [500, 13000], [1200, 13300]]
; The shrine east along the north to before the barricade
Global Const $g_a_MsnBwToBarricade[19][2] = [ _
        [1717, 13535], [2213, 13425], [2725, 13317], [3257, 13205], [3787, 13094], [4278, 12972], [4763, 12849], [5284, 12736], _
        [5802, 12678], [6304, 12614], [6795, 12502], [7323, 12446], [7819, 12327], [8238, 12028], [8736, 11975], [9261, 11907], _
        [9789, 11827], [10302, 11730], [10791, 11620]]
; On towards the homestead
Global Const $g_a_MsnBwThrough[3][2] = [[11269, 11367], [11574, 10956], [11902, 10533]]
; Beyond it, south-east through Jora's homestead and its five groups
Global Const $g_a_MsnBwHomestead[34][2] = [ _
        [12197, 10088], [12554, 9691], [13007, 9432], [13269, 8978], [13685, 8689], [14211, 8709], [14698, 8840], [15231, 8848], _
        [15769, 8815], [16029, 8374], [16366, 7992], [16158, 7525], [15752, 7231], [15302, 6985], [15120, 6491], [15143, 5982], _
        [14994, 5500], [14660, 5096], [14551, 4590], [14775, 4117], [15070, 3696], [15514, 3447], [16024, 3467], [16463, 3777], _
        [16920, 3987], [17447, 4017], [17964, 3957], [18457, 3800], [18015, 3512], [17873, 3022], [17991, 2535], [18021, 2029], _
        [17253, 1339], [16415, -364]]

; True once the quest is completed (out of attempts or stopped: False)
Func Msn_RunBloodWashesBlood()
    ; Back after a reconnect in Bjora Marches: on from its step
    If Msn_CarryingOn($MSN_BW_BJORA) Then
        If Msn_BwInside() Then Return True
        If Msn_ShouldStop() Then Return False
        $g_s_MsnCarryOn = ""
        If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_BW_OUTPOST)
    EndIf
    ; Neither quest held: the Scrying Pool's Blood Washes Blood (skips Egil). Egil gives Flames only once.
    If Not Msn_BwPoolFirst() Then Return False
    ; Already in Jaga, the quest instance, or the open Bjora Marches: stay. A trip to Sifhalla leaves the Bear Spirit unspoken.
    If Map_GetMapID() = $MSN_BW_OPEN Then Msn_BwLeaveOpenBjora()
    If Not Msn_BwStayInQuest() Then
        If Map_GetMapID() <> $MSN_BW_OUTPOST And Not Msn_TravelInto($MSN_BW_OUTPOST, "Sifhalla") Then Return False
        If Not Msn_SetMissionMode() Then Return False
    EndIf

    For $l_i_Attempt = 1 To Msn_Attempts($MSN_BW_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_BW_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        If Not Msn_BwPoolFirst() Then Return False
        If Map_GetMapID() = $MSN_BW_BJORA Then
            If Msn_BwInside() Then Return True
        Else
            If Map_GetMapID() = $MSN_BW_OPEN Then Msn_BwLeaveOpenBjora()
            If Not Msn_BwStayInQuest() Then
                If Map_GetMapID() <> $MSN_BW_OUTPOST And Not Msn_TravelInto($MSN_BW_OUTPOST, "Sifhalla") Then Return False
            EndIf
            If Map_GetMapID() = $MSN_BW_JAGA Then
                Msn_Log("Blood Washes Blood (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_BW_ATTEMPTS) & "): still in Jaga Moraine, speaking with the Bear Spirit.")
            Else
                Msn_Log("Blood Washes Blood (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_BW_ATTEMPTS) & "): out to Jaga Moraine.")
                Msn_Log("Waiting 3 s for the outpost to settle.")
                Sleep(3000)
            EndIf
            Local $l_i_Got = Msn_BwEnter()
            If $l_i_Got = 1 Then
                If Msn_BwInside() Then Return True
            ElseIf $l_i_Got = 2 Then
                ; Egil wouldn't give Flames and the quest wasn't held: the Scrying Pool, then back
                If Msn_ShouldStop() Then Return False
                If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_BW_OUTPOST)
                If Not Msn_PoolQuest($MSN_BW_QUEST, $MSN_BW_POOL_QUEST, "Blood Washes Blood") Then Return False
            Else
                Msn_Log("Didn't get into Bjora Marches with the Bear Spirit.")
            EndIf
        EndIf
        If Msn_ShouldStop() Then Return False
        ; Failed: back to Sifhalla for another go
        If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_BW_OUTPOST)
        If Map_GetMapID() <> $MSN_BW_OUTPOST And Not Msn_TravelInto($MSN_BW_OUTPOST, "Sifhalla") Then Return False
        If Not Msn_SetMissionMode() Then Return False
    Next
    Return False
EndFunc

; The quest's objectives hold this line; the quest is made active now and then so the game sends them.
Func Msn_BwObjective($a_i_Quest, $a_s_Line)
    If $g_h_MsnBwAsked = 0 Or TimerDiff($g_h_MsnBwAsked) > 5000 Then
        Ui_ActiveQuest($a_i_Quest)
        $g_h_MsnBwAsked = TimerInit()
        Sleep(300)
    EndIf
    Return StringInStr(Quest_GetQuestInfo($a_i_Quest, "Objectives"), $a_s_Line) > 0
EndFunc

; ---- Jaga Moraine ----

; Out to Jaga Moraine, quest got if missing (Flames first), altar taken, Bear Spirit led into Bjora Marches.
; 1 once in the quest instance, 2 if Egil wouldn't give Flames (to the Scrying Pool), 0 failed.
; Neither quest held: with Northern Allies in the log, Egil's Flames (Msn_BwJaga: he won't give it if it's done, then
; the Scrying Pool); without, the Scrying Pool, and Egil if it won't give it (never done before).
Func Msn_BwPoolFirst()
    If Quest_GetQuestInfo($MSN_BW_QUEST, "HasQuest") Or Quest_GetQuestInfo($MSN_BW_PRE_QUEST, "HasQuest") Then Return True
    If Quest_GetQuestInfo($MSN_BW_NORTHERN, "HasQuest") Then
        Msn_Log("Northern Allies is in the quest log — Flames of the Bear Spirit from Egil Fireteller in Jaga Moraine.")
        Return True
    EndIf
    If Msn_PoolQuest($MSN_BW_QUEST, $MSN_BW_POOL_QUEST, "Blood Washes Blood") Then Return True
    If Msn_ShouldStop() Then Return False
    Msn_Log("No Blood Washes Blood from the Scrying Pool — Flames of the Bear Spirit from Egil Fireteller instead.")
    Return True
EndFunc

Func Msn_BwEnter()
    Msn_SaveStep(0) ; a fresh go: no step done yet
    If Map_GetMapID() = $MSN_BW_OUTPOST Then
        Msn_Log("Walking out to Jaga Moraine.")
        If Not Msn_AtcWalkInto($g_a_MsnBwToJaga, $MSN_BW_JAGA) Then
            Msn_Log("Didn't get out to Jaga Moraine.")
            Return 0
        EndIf
        Sleep(1500)
    EndIf
    If Map_GetMapID() = $MSN_BW_OPEN And Not Msn_BwLeaveOpenBjora() Then Return 0
    If Map_GetMapID() <> $MSN_BW_JAGA Then Return 0
    Msn_MissionStart()
    $g_b_MsnFormations = True
    $g_s_MsnFightTick = "Msn_BwBearTick"
    $g_b_MsnBwBear = Msn_BwIsBear()
    Msn_BwResetWipe()
    $g_s_MsnDownHook = "Msn_BwDown"
    Local $l_i_Got = 0
    While 1
        $l_i_Got = Msn_BwJaga()
        If $l_i_Got = 1 Or Msn_ShouldStop() Then ExitLoop
        If Not Msn_BwBackFromWipe($MSN_BW_JAGA) Then ExitLoop
    WEnd
    If $l_i_Got <> 1 And ($g_b_MsnBwFailed Or $g_b_MsnBwWiped) Then $l_i_Got = 0
    $g_i_MsnLeashR = 0
    $g_s_MsnFightHook = ""
    $g_s_MsnFightTick = ""
    $g_s_MsnDownHook = ""
    Msn_FormHold(False)
    $g_b_MsnFormations = False
    Return $l_i_Got
EndFunc

; True when the party is already in Jaga Moraine, the quest's Bjora Marches, or the open Bjora Marches, so the run must not leave.
Func Msn_BwStayInQuest()
    Local $l_i_Map = Map_GetMapID()
    Return ($l_i_Map = $MSN_BW_JAGA Or $l_i_Map = $MSN_BW_BJORA Or $l_i_Map = $MSN_BW_OPEN) And Map_GetInstanceInfo("IsExplorable") And Not Map_GetInstanceInfo("IsLoading")
EndFunc

Func Msn_BwJaga()
    ; Raised after the altar was taken: back to the Bear Spirit by the recorded route
    If $g_b_MsnBwAltarTaken Then
        If Msn_BwNearestStretch($MSN_BW_JAGA) = 4 Then Msn_BwWalkBack($g_a_MsnBwToBjora, "Back to the Bear Spirit")
        If Msn_ShouldStop() Or Msn_BwDown() Then Return 0
        If Quest_GetQuestInfo($MSN_BW_PRE_QUEST, "HasQuest") And Not Msn_BwFlamesReward() Then Return 0
        Return Msn_BwIntoBjora() ? 1 : 0
    EndIf
    ; Flames of the Bear Spirit hands in at the altar. The Bear Spirit is already there: speak to her now.
    If Quest_GetQuestInfo($MSN_BW_QUEST, "HasQuest") And Msn_BwSpiritHere() Then
        Msn_Log("The Bear Spirit is at the altar. Speaking with her.")
        $g_b_MsnBwAltarTaken = True
        $g_i_MsnBwRejoin = 3
        Return Msn_BwIntoBjora() ? 1 : 0
    EndIf
    If $g_i_MsnBwRejoin < 1 Then Msn_BwWalk($g_a_MsnBwToMiddle, "Jaga Moraine, north to the middle")
    If Msn_ShouldStop() Or Msn_BwDown() Then Return 0
    If $g_i_MsnBwRejoin < 1 Then $g_i_MsnBwRejoin = 1
    Local $l_b_Flames = False
    If Not Quest_GetQuestInfo($MSN_BW_QUEST, "HasQuest") Then
        If Not Quest_GetQuestInfo($MSN_BW_PRE_QUEST, "HasQuest") Then
            Msn_BwWalk($g_a_MsnBwToEgil, "Up to Egil Fireteller's house")
            If Not Msn_BwTakeFlames() Then Return 2
        EndIf
        $l_b_Flames = True
        If Not $g_b_MsnBwRaised Or Msn_BwStretchDist($g_a_MsnBwToEgil) < 1500 Then Msn_BwWalkBack($g_a_MsnBwToEgil, "Back down from Egil's house")
        If Msn_ShouldStop() Or Msn_BwDown() Then Return 0
    EndIf
    If $g_i_MsnBwRejoin < 2 Then Msn_BwWalk($g_a_MsnBwToAltar, "South-east to the Sacred Altar")
    If Msn_ShouldStop() Or Msn_BwDown() Then Return 0
    If $g_i_MsnBwRejoin < 2 Then $g_i_MsnBwRejoin = 2
    If $g_i_MsnBwRejoin < 3 Then Msn_BwWalk($g_a_MsnBwAltarIn, "Up to the Sacred Altar")
    If Msn_ShouldStop() Or Msn_BwDown() Then Return 0
    $g_i_MsnBwRejoin = 3
    If Not Msn_BwAltar($l_b_Flames) Then Return 0
    $g_b_MsnBwAltarTaken = True
    If $l_b_Flames And Not Msn_BwFlamesReward() Then Return 0
    Return Msn_BwIntoBjora() ? 1 : 0
EndFunc

; Egil's Flames of the Bear Spirit, asked again till it's in the log. False if he won't give it.
Func Msn_BwTakeFlames()
    $g_s_MsnMAt = "Egil Fireteller"
    For $l_i_Try = 1 To 3
        If Msn_ShouldStop() Or Msn_BwDown() Then Return False
        If $l_i_Try > 1 Then
            Msn_Log("No Flames of the Bear Spirit yet — up to Egil again (try " & $l_i_Try & " of 3).")
            Msn_BwUpTo($MSN_BW_EGIL, $MSN_BW_EGIL_X, $MSN_BW_EGIL_Y, $l_i_Try)
        EndIf
        If Msn_BwTalk($MSN_BW_EGIL, $MSN_BW_EGIL_X, $MSN_BW_EGIL_Y, "Egil Fireteller") Then
            Sleep(1000)
            Ui_Dialog(0x832003) ; "Flames of the Bear Spirit"
            Sleep(1000)
            Ui_Dialog(0x832001) ; "I will be glad to aid Jora."
        EndIf
        Local $l_h_Wait = TimerInit()
        While Not Quest_GetQuestInfo($MSN_BW_PRE_QUEST, "HasQuest") And TimerDiff($l_h_Wait) < 8000
            Sleep(250)
        WEnd
        If Quest_GetQuestInfo($MSN_BW_PRE_QUEST, "HasQuest") Then
            Msn_Log("Got Flames of the Bear Spirit from Egil.")
            Return True
        EndIf
    Next
    Msn_Log("Egil didn't give Flames of the Bear Spirit (it needs Curse of the Nornbear done; or it's done already) — the Scrying Pool for Blood Washes Blood.")
    Return False
EndFunc

; The Sacred Altar held, Arctic Nightmares killed, till taken (the Bear Spirit shows). Egil fetched if away and the
; flame's unlit.
Func Msn_BwAltar($a_b_Flames)
    $g_s_MsnMAt = "the Sacred Altar"
    $g_f_MsnLeashX = $MSN_BW_ALTAR_X
    $g_f_MsnLeashY = $MSN_BW_ALTAR_Y
    $g_i_MsnLeashR = $MSN_BW_ALTAR_RANGE
    Local $l_h_Wait = TimerInit(), $l_h_Egil = TimerInit(), $l_b_Done = False
    While TimerDiff($l_h_Wait) < $MSN_BW_ALTAR_MS
        If Msn_ShouldStop() Or Msn_BwDown() Then ExitLoop
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        If $a_b_Flames And Msn_BwObjective($MSN_BW_PRE_QUEST, $MSN_BW_OBJ_FLAMES_DONE) Then
            $l_b_Done = True
            ExitLoop
        EndIf
        If Not $a_b_Flames And Msn_BwSpiritHere() Then
            $l_b_Done = True
            ExitLoop
        EndIf
        If Msn_FoesNear($MSN_BW_ALTAR_X, $MSN_BW_ALTAR_Y, $MSN_BW_ALTAR_RANGE) > 0 Or Msn_FoesToFight(600) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_BW_ALTAR_RANGE)
            ContinueLoop
        EndIf
        ; Flames: lit once Egil's here; not lit in 2 min and he's away, he's fetched
        If $a_b_Flames And TimerDiff($l_h_Egil) > 120000 And Not Msn_BwObjective($MSN_BW_PRE_QUEST, $MSN_BW_OBJ_LIT) Then
            Local $l_i_Egil = Msn_FindNpc($MSN_BW_EGIL, $MSN_BW_ALTAR_X, $MSN_BW_ALTAR_Y)
            If $l_i_Egil <> 0 And Agent_GetDistanceToXY(Agent_GetAgentInfo($l_i_Egil, "X"), Agent_GetAgentInfo($l_i_Egil, "Y")) > 1500 Then
                Msn_Log("The flame isn't lit and Egil's not here — going to fetch him.")
                $g_i_MsnLeashR = 0
                Msn_BwGoTo(Agent_GetAgentInfo($l_i_Egil, "X"), Agent_GetAgentInfo($l_i_Egil, "Y"), "Egil Fireteller")
                Msn_BwGoTo($MSN_BW_ALTAR_X, $MSN_BW_ALTAR_Y, "the Sacred Altar")
                $g_i_MsnLeashR = $MSN_BW_ALTAR_RANGE
                $g_s_MsnMAt = "the Sacred Altar"
            EndIf
            $l_h_Egil = TimerInit()
            ContinueLoop
        EndIf
        If Agent_GetDistanceToXY($MSN_BW_ALTAR_X, $MSN_BW_ALTAR_Y) > 250 Then
            Move($MSN_BW_ALTAR_X, $MSN_BW_ALTAR_Y, 0)
            Sleep(500)
            ContinueLoop
        EndIf
        Sleep(500)
    WEnd
    $g_i_MsnLeashR = 0
    If Not $l_b_Done Then
        If Not (Msn_ShouldStop() Or Msn_BwDown()) Then Msn_Log("The Sacred Altar wasn't taken in " & Round($MSN_BW_ALTAR_MS / 60000) & " min.")
        Return False
    EndIf
    Msn_Log("The Sacred Altar is taken (" & Round(TimerDiff($l_h_Wait) / 1000) & " s).")
    Local $l_h_Cine = TimerInit()
    While TimerDiff($l_h_Cine) < 15000
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        If Msn_BwSpiritHere() And Not Game_GetGameInfo("IsCinematic") Then ExitLoop
        Sleep(500)
    WEnd
    Return True
EndFunc

; The Bear Spirit by the altar
Func Msn_BwSpiritHere()
    Local $l_i_Spirit = Msn_FindNpc($MSN_BW_SPIRIT, $MSN_BW_SPIRIT_X, $MSN_BW_SPIRIT_Y)
    If $l_i_Spirit = 0 Then Return False
    Return ComputeDistance($MSN_BW_SPIRIT_X, $MSN_BW_SPIRIT_Y, Agent_GetAgentInfo($l_i_Spirit, "X"), Agent_GetAgentInfo($l_i_Spirit, "Y")) < 3000
EndFunc

; Flames' reward from Egil (0x832007), which adds Blood Washes Blood; asked again till it's in the log
Func Msn_BwFlamesReward()
    $g_s_MsnMAt = "Egil Fireteller"
    For $l_i_Try = 1 To $MSN_BW_TRIES
        If Msn_ShouldStop() Or Msn_BwDown() Then Return False
        If Quest_GetQuestInfo($MSN_BW_QUEST, "HasQuest") Then ExitLoop
        If $l_i_Try > 1 Then
            Msn_Log("No Blood Washes Blood yet — up to Egil for Flames' reward again (try " & $l_i_Try & " of " & $MSN_BW_TRIES & ").")
            Msn_BwUpTo($MSN_BW_EGIL, $MSN_BW_ALTAR_X, $MSN_BW_ALTAR_Y, $l_i_Try)
        EndIf
        If Msn_BwTalk($MSN_BW_EGIL, $MSN_BW_ALTAR_X, $MSN_BW_ALTAR_Y, "Egil Fireteller") Then
            Sleep(1000)
            Ui_Dialog(0x832007) ; Flames of the Bear Spirit: "Accept"
        EndIf
        Local $l_h_Wait = TimerInit()
        While Not Quest_GetQuestInfo($MSN_BW_QUEST, "HasQuest") And TimerDiff($l_h_Wait) < 8000
            Sleep(250)
        WEnd
    Next
    If Not Quest_GetQuestInfo($MSN_BW_QUEST, "HasQuest") Then
        Msn_Log("Egil didn't hand over Blood Washes Blood.")
        Return False
    EndIf
    Msn_Log("Flames of the Bear Spirit handed in — got Blood Washes Blood.")
    Agent_ClearTarget()
    Return True
EndFunc

; The Bear Spirit's 0x84, then east into Bjora Marches. Her quest instance (654), not the open map, shows she's
; coming. The open map is walked back to Jaga Moraine and she is asked again. True once in the quest instance.
Func Msn_BwIntoBjora()
    For $l_i_Try = 1 To $MSN_BW_TRIES
        If Msn_ShouldStop() Or Msn_BwDown() Then Return False
        If Map_GetMapID() = $MSN_BW_OPEN Then
            Msn_Log("Into the open Bjora Marches — the Bear Spirit stayed behind.")
            If Not Msn_BwLeaveOpenBjora() Then Return False
        EndIf
        If Map_GetMapID() <> $MSN_BW_JAGA Then
            Msn_Log("Into map " & Map_GetMapID() & " instead of the Bear Spirit's Bjora Marches.")
            Return False
        EndIf
        If $l_i_Try > 1 Then
            Msn_Log("Asking the Bear Spirit again (try " & $l_i_Try & " of " & $MSN_BW_TRIES & ").")
            Msn_BwWalkBack($g_a_MsnBwToBjora, "Back to the Bear Spirit")
        EndIf
        If Not Msn_BwAskSpirit() Then
            Msn_Log("The Bear Spirit didn't agree to come.")
            ContinueLoop
        EndIf
        If Msn_ShouldStop() Or Msn_BwDown() Then Return False
        Local $l_i_Last = UBound($g_a_MsnBwToBjora) - 1
        Msn_BwWalked(Msn_MissionWalk($g_a_MsnBwToBjora, 0, $l_i_Last - 1, "East to Bjora Marches", $MSN_M_FIGHT_RANGE))
        If Map_GetMapID() = $MSN_BW_OPEN Then ContinueLoop
        If Map_GetMapID() = $MSN_BW_JAGA And (Msn_ShouldStop() Or Msn_BwDown()) Then Return False
        ; The walk can finish with the position still reading back at the altar. Step to the portal approach before zoning.
        If Not Msn_BwAtPortalApproach() Then
            Msn_Log("Not at the Bjora Marches portal yet — walking the east path again.")
            Msn_BwWalked(Msn_MissionWalk($g_a_MsnBwToBjora, 0, $l_i_Last - 1, "East to Bjora Marches", $MSN_M_FIGHT_RANGE))
        EndIf
        ; She may wait at the altar. If she has started after us and fallen behind, let her catch up before the portal.
        If Map_GetMapID() = $MSN_BW_JAGA And Msn_BwSpiritBehind() Then
            Msn_Log("The Bear Spirit is behind us — waiting for her before the portal.")
            Msn_BwWaitSpirit(12000)
        EndIf
        If Map_GetMapID() <> $MSN_BW_JAGA Then ContinueLoop
        Local $l_a_In[2][2] = [[$g_a_MsnBwToBjora[$l_i_Last - 1][0], $g_a_MsnBwToBjora[$l_i_Last - 1][1]], [$g_a_MsnBwToBjora[$l_i_Last][0], $g_a_MsnBwToBjora[$l_i_Last][1]]]
        Msn_AtcWalkInto($l_a_In, $MSN_BW_BJORA)
        If Map_GetMapID() = $MSN_BW_BJORA And Msn_AtcAwaitMap($MSN_BW_BJORA, 15000) Then
            Sleep(1500)
            Return True
        EndIf
    Next
    If Map_GetMapID() = $MSN_BW_OPEN Then Msn_BwLeaveOpenBjora()
    Return False
EndFunc

; Talk to the Bear Spirit and take "The Charr are as good as dead." She may stay at the altar until we zone.
Func Msn_BwAskSpirit()
    For $l_i_Try = 1 To 3
        If Msn_ShouldStop() Or Msn_BwDown() Then Return False
        If $l_i_Try > 1 Then Msn_Log("The Bear Spirit again (try " & $l_i_Try & " of 3).")
        If Msn_BwTalk($MSN_BW_SPIRIT, $MSN_BW_SPIRIT_X, $MSN_BW_SPIRIT_Y, "the Bear Spirit") Then
            Sleep(1000)
            Ui_Dialog(0x84) ; "The Charr are as good as dead."
            Sleep(1500)
            Agent_ClearTarget()
            Return True
        EndIf
    Next
    Return False
EndFunc

; True when the Bear Spirit has left the altar and is more than a short way behind us.
Func Msn_BwSpiritBehind()
    Local $l_i_Spirit = Msn_FindNpc($MSN_BW_SPIRIT, $MSN_BW_SPIRIT_X, $MSN_BW_SPIRIT_Y)
    If $l_i_Spirit = 0 Then $l_i_Spirit = Msn_FindNpc($MSN_BW_SPIRIT, Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
    If $l_i_Spirit = 0 Then Return False
    If ComputeDistance($MSN_BW_SPIRIT_X, $MSN_BW_SPIRIT_Y, Agent_GetAgentInfo($l_i_Spirit, "X"), Agent_GetAgentInfo($l_i_Spirit, "Y")) < 500 Then Return False
    Return Agent_GetDistance($l_i_Spirit) > $MSN_BW_SPIRIT_NEAR
EndFunc

; Wait until the Bear Spirit is close, or the time runs out. She may already be at the altar.
Func Msn_BwWaitSpirit($a_i_Ms)
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $a_i_Ms
        If Msn_ShouldStop() Or Msn_BwDown() Then Return False
        If Map_GetMapID() <> $MSN_BW_JAGA Then Return False
        If Not Msn_BwSpiritBehind() Then Return True
        Sleep(250)
    WEnd
    Return Not Msn_BwSpiritBehind()
EndFunc

; True once we are near the last approach point of the east path.
Func Msn_BwAtPortalApproach()
    Local $l_i_Last = UBound($g_a_MsnBwToBjora) - 1
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 15000
        If Msn_ShouldStop() Or Msn_BwDown() Then Return False
        If Map_GetMapID() <> $MSN_BW_JAGA Then Return Map_GetMapID() = $MSN_BW_BJORA
        If Agent_GetDistanceToXY($g_a_MsnBwToBjora[$l_i_Last][0], $g_a_MsnBwToBjora[$l_i_Last][1]) < 900 Then Return True
        If Agent_GetDistanceToXY($g_a_MsnBwToBjora[$l_i_Last - 1][0], $g_a_MsnBwToBjora[$l_i_Last - 1][1]) < 900 Then Return True
        Msn_PathStep($g_a_MsnBwToBjora[$l_i_Last][0], $g_a_MsnBwToBjora[$l_i_Last][1])
        Sleep(250)
    WEnd
    Return Agent_GetDistanceToXY($g_a_MsnBwToBjora[$l_i_Last - 1][0], $g_a_MsnBwToBjora[$l_i_Last - 1][1]) < 1500
EndFunc

; Open Bjora Marches (482): back through the portal we came in by, to Jaga Moraine.
Func Msn_BwLeaveOpenBjora()
    Local $l_h_Load = TimerInit()
    While Map_GetInstanceInfo("IsLoading") And TimerDiff($l_h_Load) < 30000
        Sleep(250)
    WEnd
    If Map_GetMapID() = $MSN_BW_JAGA Then Return True
    If Map_GetMapID() <> $MSN_BW_OPEN Then Return False
    Msn_Log("Walking back through the portal to Jaga Moraine.")
    Local $l_a_Portal = Map_GetNearestTravelPortal(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), 0)
    If Not IsArray($l_a_Portal) Then
        Msn_Log("Can't see the portal back to Jaga Moraine.")
        Return False
    EndIf
    Local $l_a_Back[2][2] = [[Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y")], [$l_a_Portal[0], $l_a_Portal[1]]]
    If Agent_GetDistanceToXY($l_a_Portal[0], $l_a_Portal[1]) > 400 Then
        Msn_MissionWalk($l_a_Back, 1, 1, "Back to the Jaga Moraine portal", $MSN_M_FIGHT_RANGE)
    EndIf
    Msn_AtcWalkInto($l_a_Back, $MSN_BW_JAGA)
    If Map_GetMapID() = $MSN_BW_JAGA And Msn_AtcAwaitMap($MSN_BW_JAGA, 15000) Then
        Sleep(1500)
        Msn_Log("Back in Jaga Moraine.")
        Return True
    EndIf
    Msn_Log("Didn't get back to Jaga Moraine from the open Bjora Marches.")
    Return False
EndFunc

; ---- Bjora Marches ----

; The shrine, its skill, the barricade, and Jora's homestead. True once the quest's done.
Func Msn_BwInside()
    Msn_MissionStart()
    $g_b_MsnFormations = True
    ; 654 has no Pathfinder map file, so the path check would pull every hero onto one spot
    Local $l_b_NoCheck = $g_b_MsnFormNoCheck, $l_s_Shape = $g_s_MsnFormShape
    $g_b_MsnFormNoCheck = True
    $g_s_MsnFormShape = "Narrow"
    $g_s_MsnFightTick = "Msn_BwBearTick"
    $g_s_MsnBarHook = "Msn_BwGuardBar"
    $g_b_MsnBwBear = Msn_BwIsBear()
    $g_h_MsnBwForce = 0
    For $l_i_B = 0 To UBound($g_ab_MsnBwBroken) - 1
        $g_ab_MsnBwBroken[$l_i_B] = False
    Next
    $g_h_MsnBwAsked = 0
    Msn_BwResetWipe()
    $g_s_MsnDownHook = "Msn_BwDown"
    Local $l_b_Done = False
    While 1
        $l_b_Done = Msn_BwSteps()
        If $l_b_Done Or Msn_ShouldStop() Then ExitLoop
        If Not Msn_BwBackFromWipe($MSN_BW_BJORA) Then ExitLoop
    WEnd
    $g_i_MsnLeashR = 0
    $g_b_MsnFormFixed = False
    $g_i_MsnAheadTo = -1
    $g_i_MsnAheadSkip = -1
    $g_s_MsnFightTick = ""
    $g_s_MsnBarHook = ""
    Msn_BwUnguardBar()
    $g_s_MsnDownHook = ""
    Msn_FormHold(False)
    $g_b_MsnFormations = False
    $g_b_MsnFormNoCheck = $l_b_NoCheck
    $g_s_MsnFormShape = $l_s_Shape
    $g_b_Vanquisher_TransitOnly = False
    $g_b_Vanquisher_CombatAIReady = False ; bar reread next time
    Return $l_b_Done
EndFunc

; The steps, numbered for carrying on after a reconnect (Msn_Step). After a wipe, steps already done stay done.
Func Msn_BwSteps()
    If Msn_ShouldStop() Or Msn_BwDown() Then Return False
    If $g_i_MsnBwStep <= 1 And Msn_Step(1, "north to the Shrine of the Bear Spirit, its Charr killed") Then
        $g_i_MsnBwStep = 1
        If Not Msn_BwObjective($MSN_BW_QUEST, $MSN_BW_OBJ_BLESSING) And Not Msn_BwObjective($MSN_BW_QUEST, $MSN_BW_OBJ_BARRICADES) Then
            If $g_i_MsnBwRejoin < 1 And Msn_BwStretchDist($g_a_MsnBwShrineHolds) >= Msn_BwStretchDist($g_a_MsnBwToShrine) Then _
                    Msn_BwApproach("Bjora Marches, north to the Shrine of the Bear Spirit")
            If Msn_ShouldStop() Or Msn_BwDown() Then Return False
            $g_i_MsnBwRejoin = 1
            If Not Msn_BwShrineFight() Then Return Msn_BwEnded()
            Msn_BwUpToShrine()
            If Msn_ShouldStop() Or Msn_BwDown() Then Return False
        EndIf
    EndIf
    If $g_i_MsnBwStep <= 2 And Msn_Step(2, "the shrine's Ursan Aura, into skill slot 4") Then
        $g_i_MsnBwStep = 2
        $g_i_MsnBwRejoin = 1
        If Not Msn_BwTakeAura() Then Return Msn_BwEnded()
    EndIf
    If $g_i_MsnBwStep <= 3 And Msn_Step(3, "the barricade, broken as the bear") Then
        $g_i_MsnBwStep = 3
        If $g_i_MsnBwRejoin < 1 Then $g_i_MsnBwRejoin = 1
        ; Still west of the barricade (carried on from beyond it, it's skipped)
        If Agent_GetAgentInfo(-2, "X") < 11300 Or $g_i_MsnBwRejoin = 2 Then
            If $g_i_MsnBwRejoin < 2 And Not Msn_BwWalkBreaking($g_a_MsnBwToBarricade, "East over the barricade") Then Return Msn_BwEnded()
            $g_i_MsnBwRejoin = 2
            If Not Msn_BwWalkBreaking($g_a_MsnBwThrough, "On to Jora's homestead") Then Return Msn_BwEnded()
        EndIf
    EndIf
    If $g_i_MsnBwStep <= 4 And Msn_Step(4, "Jora's homestead, its five Charr groups") Then
        $g_i_MsnBwStep = 4
        $g_i_MsnBwRejoin = 3
        If Not Msn_BwWalkBreaking($g_a_MsnBwHomestead, "Through Jora's homestead") Then Return Msn_BwEnded()
    EndIf
    $g_i_MsnBwStep = 5
    $g_i_MsnBwRejoin = 4
    Return Msn_BwFinish()
EndFunc

; A stretch of the recorded path, from the point nearest us
Func Msn_BwWalk(Const ByRef $a_a_Path, $a_s_Name)
    If Msn_BwDown() Then Return False
    Local $l_i_Last = UBound($a_a_Path) - 1
    Return Msn_BwWalked(Msn_MissionWalk($a_a_Path, Msn_NearestPoint($a_a_Path, 0, $l_i_Last), $l_i_Last, $a_s_Name, $MSN_M_FIGHT_RANGE))
EndFunc

; A stretch walked the other way, from the point nearest us back to its start
Func Msn_BwWalkBack(Const ByRef $a_a_Path, $a_s_Name)
    If Msn_BwDown() Then Return False
    Local $l_i_Last = UBound($a_a_Path) - 1
    Return Msn_BwWalked(Msn_MissionWalk($a_a_Path, Msn_NearestPoint($a_a_Path, $l_i_Last, 0), 0, $a_s_Name, $MSN_M_FIGHT_RANGE))
EndFunc

; A walk to one spot, fighting on the way
Func Msn_BwGoTo($a_f_X, $a_f_Y, $a_s_Name)
    If Msn_BwDown() Then Return False
    Local $l_a_Spot[1][2] = [[$a_f_X, $a_f_Y]]
    Return Msn_BwWalked(Msn_MissionWalk($l_a_Spot, 0, 0, $a_s_Name, $MSN_M_FIGHT_RANGE))
EndFunc

; A walk cut short by a wipe is remembered, even where the caller ignores the walk's result
Func Msn_BwWalked($a_b_Walked)
    If $a_b_Walked Then Return True
    If Not Msn_ShouldStop() Then Msn_BwDown()
    Return False
EndFunc

; An NPC talked to wherever it's moved to near its spot
Func Msn_BwTalk($a_i_Npc, $a_f_X, $a_f_Y, $a_s_Who)
    If Msn_BwDown() Then Return False
    Local $l_i_Agent = Msn_FindNpc($a_i_Npc, $a_f_X, $a_f_Y)
    If $l_i_Agent <> 0 Then
        $a_f_X = Agent_GetAgentInfo($l_i_Agent, "X")
        $a_f_Y = Agent_GetAgentInfo($l_i_Agent, "Y")
    EndIf
    Return Msn_BwTalkAt($a_i_Npc, $a_f_X, $a_f_Y, $a_s_Who)
EndFunc

Func Msn_BwTalkAt($a_i_Npc, $a_f_X, $a_f_Y, $a_s_Who)
    If Msn_BwDown() Then Return False
    Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
    Local $l_b_Talked = Msn_TalkToNpc($a_i_Npc, $a_f_X, $a_f_Y, $a_s_Who)
    If Msn_BwDown() Then Return False
    ; Raised at a shrine while the talk waited: further from the NPC than we started
    If Not $l_b_Talked And Agent_GetDistanceToXY($a_f_X, $a_f_Y) > ComputeDistance($l_f_X, $l_f_Y, $a_f_X, $a_f_Y) + 2000 Then
        $g_b_MsnBwWiped = True
        Return False
    EndIf
    Return $l_b_Talked
EndFunc

Func Msn_BwUpTo($a_i_Npc, $a_f_X, $a_f_Y, $a_i_Try)
    If Msn_BwDown() Then Return
    Local $l_i_Agent = Msn_FindNpc($a_i_Npc, $a_f_X, $a_f_Y)
    If $l_i_Agent <> 0 Then
        Msn_WalkUpTo(Agent_GetAgentInfo($l_i_Agent, "X"), Agent_GetAgentInfo($l_i_Agent, "Y"), $a_i_Try)
    Else
        Msn_WalkUpTo($a_f_X, $a_f_Y, $a_i_Try)
    EndIf
    Msn_BwDown()
EndFunc

; The bar's the bear's (Ursan Aura on)
; The bear's bar slot holding Ursan Force, or 0
Func Msn_BwForceSlot()
    For $l_i_Slot = 1 To 8
        If Skill_GetSkillbarInfo($l_i_Slot, "SkillID") = $MSN_BW_FORCE Then Return $l_i_Slot
    Next
    Return 0
EndFunc

; The bar's skill ids, for the log
Func Msn_BwBarText()
    Local $l_s_Bar = ""
    For $l_i_Slot = 1 To 8
        $l_s_Bar &= ($l_i_Slot > 1 ? " " : "") & $l_i_Slot & ":" & Skill_GetSkillbarInfo($l_i_Slot, "SkillID")
    Next
    Return $l_s_Bar
EndFunc

Func Msn_BwIsBear()
    Return Skill_GetSkillbarInfo(1, "SkillID") = $MSN_BW_STRIKE Or Msn_BwForceSlot() <> 0
EndFunc

; Each fight turn: the bar flipped to/from the bear's: fight broken off, the next rereads the bar
Func Msn_BwBearTick()
    If Msn_BwDown() Then Return True
    If Map_GetMapID() = $MSN_BW_BJORA And $g_i_MsnBwStep >= 3 Then Msn_BwPassedBarricades()
    Local $l_b_Bear = Msn_BwIsBear()
    If $l_b_Bear = $g_b_MsnBwBear Then Return False
    $g_b_MsnBwBear = $l_b_Bear
    $g_b_Vanquisher_CombatAIReady = False
    Msn_Log($l_b_Bear ? "In the bear's form — the fight reads the bear's skills." : "Out of the bear's form — the fight reads the bar again.")
    Return True
EndFunc

; Before a fight: each slot's BestTarget handler goes through Msn_BwSlotTarget, which notices a form change mid-turn
Func Msn_BwGuardBar()
    Local $l_b_Bear = Msn_BwIsBear()
    If Msn_BwCachedBear() <> $l_b_Bear And Skill_GetSkillbarInfo(1, "SkillID") <> 0 Then Cache_SkillBar()
    $g_b_MsnBwBear = $l_b_Bear
    For $l_i_Slot = 1 To 8
        Local $l_s_Guard = "Msn_BwSlot" & $l_i_Slot
        If $g_as_BestTargetCache[$l_i_Slot] = $l_s_Guard Then ContinueLoop
        $g_as_MsnBwTargets[$l_i_Slot] = $g_as_BestTargetCache[$l_i_Slot]
        If IsString($g_as_MsnBwTargets[$l_i_Slot]) And $g_as_MsnBwTargets[$l_i_Slot] <> "" Then $g_as_BestTargetCache[$l_i_Slot] = $l_s_Guard
    Next
EndFunc

; Puts the skill bar's own BestTarget handlers back
Func Msn_BwUnguardBar()
    For $l_i_Slot = 1 To 8
        If $g_as_BestTargetCache[$l_i_Slot] = "Msn_BwSlot" & $l_i_Slot Then $g_as_BestTargetCache[$l_i_Slot] = $g_as_MsnBwTargets[$l_i_Slot]
    Next
EndFunc

; The cached bar is the bear's
Func Msn_BwCachedBear()
    For $l_i_Slot = 1 To 8
        Local $l_i_Skill = UAI_GetStaticSkillInfo($l_i_Slot, $GC_UAI_STATIC_SKILL_SkillID)
        If $l_i_Skill = $MSN_BW_STRIKE Or $l_i_Skill = $MSN_BW_FORCE Then Return True
    Next
    Return False
EndFunc

; The form flipped: the bar is read again and this slot waits for the next turn
Func Msn_BwSlotTarget($a_i_Slot, $a_f_Range)
    Local $l_b_Bear = Msn_BwIsBear()
    If $l_b_Bear <> Msn_BwCachedBear() And Skill_GetSkillbarInfo(1, "SkillID") <> 0 Then
        Cache_SkillBar()
        UAI_CacheDynamicSkillbarInfo()
        Msn_BwGuardBar()
        Msn_Log($l_b_Bear ? "In the bear's form — the fight reads the bear's skills." : "Out of the bear's form — the fight reads the bar again.")
        Return 0
    EndIf
    Local $l_i_Target = Call($g_as_MsnBwTargets[$a_i_Slot], $a_f_Range), $l_i_Ext = @extended
    Return SetExtended($l_i_Ext, $l_i_Target)
EndFunc

Func Msn_BwSlot1($a_f_Range)
    Local $l_i_Target = Msn_BwSlotTarget(1, $a_f_Range), $l_i_Ext = @extended
    Return SetExtended($l_i_Ext, $l_i_Target)
EndFunc

Func Msn_BwSlot2($a_f_Range)
    Local $l_i_Target = Msn_BwSlotTarget(2, $a_f_Range), $l_i_Ext = @extended
    Return SetExtended($l_i_Ext, $l_i_Target)
EndFunc

Func Msn_BwSlot3($a_f_Range)
    Local $l_i_Target = Msn_BwSlotTarget(3, $a_f_Range), $l_i_Ext = @extended
    Return SetExtended($l_i_Ext, $l_i_Target)
EndFunc

Func Msn_BwSlot4($a_f_Range)
    Local $l_i_Target = Msn_BwSlotTarget(4, $a_f_Range), $l_i_Ext = @extended
    Return SetExtended($l_i_Ext, $l_i_Target)
EndFunc

Func Msn_BwSlot5($a_f_Range)
    Local $l_i_Target = Msn_BwSlotTarget(5, $a_f_Range), $l_i_Ext = @extended
    Return SetExtended($l_i_Ext, $l_i_Target)
EndFunc

Func Msn_BwSlot6($a_f_Range)
    Local $l_i_Target = Msn_BwSlotTarget(6, $a_f_Range), $l_i_Ext = @extended
    Return SetExtended($l_i_Ext, $l_i_Target)
EndFunc

Func Msn_BwSlot7($a_f_Range)
    Local $l_i_Target = Msn_BwSlotTarget(7, $a_f_Range), $l_i_Ext = @extended
    Return SetExtended($l_i_Ext, $l_i_Target)
EndFunc

Func Msn_BwSlot8($a_f_Range)
    Local $l_i_Target = Msn_BwSlotTarget(8, $a_f_Range), $l_i_Ext = @extended
    Return SetExtended($l_i_Ext, $l_i_Target)
EndFunc

; The way up to the shrine: a shorter fight range, each fight leashed where it starts, and packs ahead pulled back
Func Msn_BwApproach($a_s_Name)
    If Msn_BwDown() Then Return False
    Local $l_i_Last = UBound($g_a_MsnBwToShrine) - 1
    $g_h_MsnBwNoPull = 0
    $g_i_MsnBwBreaks = -1
    $g_s_MsnFightHook = "Msn_BwCarefulFight"
    Local $l_b_Walked = Msn_BwWalked(Msn_MissionWalk($g_a_MsnBwToShrine, Msn_NearestPoint($g_a_MsnBwToShrine, 0, $l_i_Last), $l_i_Last, _
            $a_s_Name, $MSN_BW_APPROACH_RANGE, "Msn_BwPullAhead"))
    $g_s_MsnFightHook = ""
    $g_i_MsnLeashR = 0
    $g_i_MsnBwBreaks = -1
    $g_i_MsnBwFightR = 0
    Msn_FormHold(False)
    Return $l_b_Walked
EndFunc

; Fight hook on the way up: held near where the fight started, so the party doesn't chase into the next pack
Func Msn_BwCarefulFight($a_f_X, $a_f_Y, $a_i_Range)
    If $g_i_MsnBwBreaks < 0 Or Agent_GetDistanceToXY($g_f_MsnBwFightX, $g_f_MsnBwFightY) > $g_i_MsnBwFightR + $MSN_BW_LEASH + 600 Then
        $g_f_MsnBwFightX = $a_f_X
        $g_f_MsnBwFightY = $a_f_Y
        $g_i_MsnBwBreaks = 0
        $g_i_MsnBwFightR = 0
    EndIf
    If $g_i_MsnBwFightR > $a_i_Range Then $a_i_Range = $g_i_MsnBwFightR
    $g_s_MsnFightHook = ""
    Msn_BwHeldFight($g_f_MsnBwFightX, $g_f_MsnBwFightY, $a_i_Range)
    $g_s_MsnFightHook = "Msn_BwCarefulFight"
    If Msn_ShouldStop() Or Msn_BwDown() Then Return
    If Msn_FoesToFight($a_i_Range) = 0 Then
        $g_i_MsnBwBreaks = -1
        Msn_BwLoot($a_i_Range)
    EndIf
EndFunc

; A fight leashed to (X, Y); broken off by the leash, back to that spot before fighting on
Func Msn_BwHeldFight($a_f_X, $a_f_Y, $a_i_Range)
    $g_f_MsnLeashX = $a_f_X
    $g_f_MsnLeashY = $a_f_Y
    $g_i_MsnBwFightR = $a_i_Range
    $g_i_MsnLeashR = $a_i_Range + ($g_i_MsnBwBreaks >= $MSN_BW_LEASH_BREAKS ? $MSN_BW_LEASH * 3 : $MSN_BW_LEASH)
    $g_b_MsnFormFixed = True
    Msn_MissionFight($a_f_X, $a_f_Y, $a_i_Range)
    $g_b_MsnFormFixed = False
    Local $l_b_Broke = Agent_GetDistanceToXY($a_f_X, $a_f_Y) > $g_i_MsnLeashR
    $g_i_MsnLeashR = 0
    If Not $l_b_Broke Or Msn_ShouldStop() Or Msn_BwDown() Then Return
    If Msn_FoesToFight($a_i_Range) = 0 Then Return
    If $g_i_MsnBwBreaks >= 0 Then $g_i_MsnBwBreaks += 1
    Msn_BwStepTo($a_f_X, $a_f_Y, 5000)
EndFunc

; A foe hurt, attacking or casting: already in a fight
Func Msn_BwFoeEngaged($a_i_Foe)
    If Agent_GetAgentInfo($a_i_Foe, "HP") < 0.98 Then Return True
    Return Agent_GetAgentInfo($a_i_Foe, "IsAttacking") Or Agent_GetAgentInfo($a_i_Foe, "IsCasting")
EndFunc

; The nearest foe within $a_f_Range of (X, Y) already fighting, or 0
Func Msn_BwEngagedNear($a_f_X, $a_f_Y, $a_f_Range = $MSN_BW_ENGAGED)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Best = 0, $l_f_Best = $a_f_Range
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        Local $l_i_Id = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID")
        If StringInStr($g_s_MsnGaveUpFoes, "|" & $l_i_Id & "|") Then ContinueLoop
        Local $l_f_D = ComputeDistance($a_f_X, $a_f_Y, Agent_GetAgentInfo($l_i_Id, "X"), Agent_GetAgentInfo($l_i_Id, "Y"))
        If $l_f_D > $l_f_Best Or Not Msn_BwFoeEngaged($l_i_Id) Then ContinueLoop
        $l_f_Best = $l_f_D
        $l_i_Best = $l_i_Id
    Next
    Return $l_i_Best
EndFunc

; A fight range from (X, Y) that reaches the foe
Func Msn_BwReach($a_f_X, $a_f_Y, $a_i_Foe, $a_i_Range)
    Local $l_i_Reach = Round(ComputeDistance($a_f_X, $a_f_Y, Agent_GetAgentInfo($a_i_Foe, "X"), Agent_GetAgentInfo($a_i_Foe, "Y"))) + 300
    If $l_i_Reach > $MSN_BW_REACH_MAX Then $l_i_Reach = $MSN_BW_REACH_MAX
    If $l_i_Reach < $a_i_Range Then $l_i_Reach = $a_i_Range
    Return $l_i_Reach
EndFunc

; Fights the foes that came to a hold, reaching as far as they stand
Func Msn_BwFightPulled($a_f_HX, $a_f_HY, $a_i_Range, $a_i_Base)
    $g_f_MsnBwFightX = $a_f_HX
    $g_f_MsnBwFightY = $a_f_HY
    $g_i_MsnBwBreaks = 0
    $g_i_MsnBwFightR = $a_i_Range
    Local $l_s_Hook = $g_s_MsnFightHook
    $g_s_MsnFightHook = ""
    Local $l_i_Turns = 0
    While Msn_FoesToFight($a_i_Range) > 0 And $l_i_Turns < 20 And Not (Msn_ShouldStop() Or Msn_BwDown() Or Msn_BwOver())
        $l_i_Turns += 1
        Local $l_h_Turn = TimerInit()
        Msn_BwHeldFight($a_f_HX, $a_f_HY, $a_i_Range)
        If TimerDiff($l_h_Turn) < 1000 And $l_i_Turns > 2 Then ExitLoop
        Local $l_i_Foe = Msn_BwEngagedNear($a_f_HX, $a_f_HY)
        If $l_i_Foe <> 0 Then
            $a_i_Range = Msn_BwReach($a_f_HX, $a_f_HY, $l_i_Foe, $a_i_Base)
        ElseIf Msn_BwFoeNear($a_f_HX, $a_f_HY, $a_i_Base, $a_f_HX, $a_f_HY, $a_i_Base) <> 0 Then
            $a_i_Range = $a_i_Base
            ; UAI's fight ends at once when we're further than its range from the hold
            If Agent_GetDistanceToXY($a_f_HX, $a_f_HY) > $a_i_Base Then Msn_BwStepTo($a_f_HX, $a_f_HY, 5000)
        Else
            ExitLoop
        EndIf
    WEnd
    $g_s_MsnFightHook = $l_s_Hook
    $g_i_MsnBwBreaks = -1
    $g_i_MsnBwFightR = 0
EndFunc

Func Msn_BwLoot($a_i_Range)
    If Msn_ShouldStop() Or Msn_BwDown() Or Msn_FoesToFight($a_i_Range) > 0 Then Return
    If Not $g_b_MsnNoLoot Then PickUpLootInRange($MSN_BW_LOOT)
    Msn_PickGold()
EndFunc

; Straight to a spot near by, till there or $a_i_Ms
Func Msn_BwStepTo($a_f_X, $a_f_Y, $a_i_Ms = 10000)
    Local $l_h_Go = TimerInit()
    While Agent_GetDistanceToXY($a_f_X, $a_f_Y) > 150 And TimerDiff($l_h_Go) < $a_i_Ms
        If Msn_ShouldStop() Or Msn_BwDown() Then Return False
        Move($a_f_X, $a_f_Y, 0)
        Sleep(250)
    WEnd
    Return True
EndFunc

; Each waypoint on the way up: a pack ahead is pulled back along the route to the heroes held here
Func Msn_BwPullAhead()
    If Msn_BwDown() Or Msn_BwOver() Then Return False
    $g_i_MsnBwBreaks = -1
    $g_i_MsnBwFightR = 0
    If Msn_FoesToFight($MSN_BW_APPROACH_RANGE) > 0 Then Return True
    Local $l_f_HX = Agent_GetAgentInfo(-2, "X"), $l_f_HY = Agent_GetAgentInfo(-2, "Y")
    ; Foes already fighting from further off: fought now, not pulled
    Local $l_i_Fighting = Msn_BwEngagedNear($l_f_HX, $l_f_HY)
    If $l_i_Fighting <> 0 Then
        Msn_Log("Foes already fighting near " & $g_s_MsnMAt & " — fighting them.")
        Msn_BwFightPulled($l_f_HX, $l_f_HY, Msn_BwReach($l_f_HX, $l_f_HY, $l_i_Fighting, $MSN_BW_APPROACH_RANGE), $MSN_BW_APPROACH_RANGE)
        Msn_FormHold(False)
        Msn_BwLoot($MSN_BW_APPROACH_RANGE)
        Return Not (Msn_ShouldStop() Or Msn_BwDown())
    EndIf
    Msn_PickGold()
    If $g_h_MsnBwNoPull <> 0 And TimerDiff($g_h_MsnBwNoPull) < 30000 Then Return True
    Local $l_i_Last = UBound($g_a_MsnBwToShrine) - 1
    Local $l_i_Here = Msn_NearestPoint($g_a_MsnBwToShrine, 0, $l_i_Last)
    Local $l_i_Ahead = $l_i_Here + 3
    If $l_i_Ahead > $l_i_Last Then $l_i_Ahead = $l_i_Last
    If $l_i_Ahead = $l_i_Here Then Return True
    $l_f_HX = Agent_GetAgentInfo(-2, "X")
    $l_f_HY = Agent_GetAgentInfo(-2, "Y")
    Local $l_i_Foe = Msn_BwFoeNear($g_a_MsnBwToShrine[$l_i_Ahead][0], $g_a_MsnBwToShrine[$l_i_Ahead][1], 1000, $l_f_HX, $l_f_HY, $MSN_BW_PULL_SEEN)
    If $l_i_Foe = 0 Or Msn_BwFoeEngaged($l_i_Foe) Then Return True
    Local $l_f_FX = Agent_GetAgentInfo($l_i_Foe, "X"), $l_f_FY = Agent_GetAgentInfo($l_i_Foe, "Y")
    Local $l_i_Pack = Msn_FoesNear($l_f_FX, $l_f_FY, 800)
    If $l_i_Pack < 3 Then Return True
    ; Along the route only as far as it leads towards that foe
    Local $l_i_To = $l_i_Here
    For $l_i_K = $l_i_Here + 1 To $l_i_Ahead
        If ComputeDistance($g_a_MsnBwToShrine[$l_i_K][0], $g_a_MsnBwToShrine[$l_i_K][1], $l_f_FX, $l_f_FY) >= _
                ComputeDistance($g_a_MsnBwToShrine[$l_i_To][0], $g_a_MsnBwToShrine[$l_i_To][1], $l_f_FX, $l_f_FY) Then ExitLoop
        $l_i_To = $l_i_K
    Next
    Local $l_s_At = $g_s_MsnMAt
    Msn_Log("A pack of " & $l_i_Pack & " ahead of " & $l_s_At & " — heroes held here, pulling it back.")
    Msn_FormHold(False)
    Party_CommandAll($l_f_HX, $l_f_HY)
    Local $l_b_Ok = Msn_BwPull($g_a_MsnBwToShrine, $l_i_Here, $l_i_To, $l_i_Foe, $l_f_HX, $l_f_HY, 0, $MSN_BW_PULL_OFF)
    Local $l_i_Came = 0
    If $l_b_Ok Then $l_i_Came = Msn_BwArrive($l_f_HX, $l_f_HY, $MSN_BW_APPROACH_RANGE, $l_i_Foe)
    Party_CancelAll()
    If Msn_ShouldStop() Or Msn_BwDown() Then Return False
    If $l_i_Came > 0 Then
        Msn_BwFightPulled($l_f_HX, $l_f_HY, $l_i_Came, $MSN_BW_APPROACH_RANGE)
        Msn_FormHold(False)
        Msn_BwLoot($MSN_BW_APPROACH_RANGE)
    ElseIf Agent_GetAgentPtr($l_i_Foe) = 0 Or GetIsDead($l_i_Foe) Then
        Msn_Log("The pulled foe is dead — on.")
    Else
        $g_h_MsnBwNoPull = TimerInit()
        Msn_Log("The pack didn't follow — on.")
    EndIf
    $g_s_MsnMAt = $l_s_At
    Return Not (Msn_ShouldStop() Or Msn_BwDown())
EndFunc

; The foe nearest (FromX, FromY) within $a_f_From of it that also stands within $a_f_Area of (X, Y); 0 if none
Func Msn_BwFoeNear($a_f_X, $a_f_Y, $a_f_Area, $a_f_FromX, $a_f_FromY, $a_f_From)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Best = 0, $l_f_Best = $a_f_From
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        Local $l_i_Id = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID")
        If StringInStr($g_s_MsnGaveUpFoes, "|" & $l_i_Id & "|") Then ContinueLoop
        Local $l_f_FX = Agent_GetAgentInfo($l_i_Id, "X"), $l_f_FY = Agent_GetAgentInfo($l_i_Id, "Y")
        If ComputeDistance($a_f_X, $a_f_Y, $l_f_FX, $l_f_FY) > $a_f_Area Then ContinueLoop
        Local $l_f_D = ComputeDistance($a_f_FromX, $a_f_FromY, $l_f_FX, $l_f_FY)
        If $l_f_D <= $l_f_Best Then
            $l_f_Best = $l_f_D
            $l_i_Best = $l_i_Id
        EndIf
    Next
    Return $l_i_Best
EndFunc

; Alone up the path from $a_i_From towards $a_i_To, then at most $a_f_Off straight at the foe, till it comes or
; we're near it; back the same way to the hold. False if down or stopped.
Func Msn_BwPull(Const ByRef $a_a_Path, $a_i_From, $a_i_To, $a_i_Foe, $a_f_HX, $a_f_HY, $a_i_Fails, $a_f_Off)
    Local $l_f_Near = $MSN_BW_PULL_NEAR - $MSN_BW_PULL_CLOSER * $a_i_Fails
    If $l_f_Near < 550 Then $l_f_Near = 550
    Local $l_f_Start = ComputeDistance(Agent_GetAgentInfo($a_i_Foe, "X"), Agent_GetAgentInfo($a_i_Foe, "Y"), $a_f_HX, $a_f_HY)
    Local $l_i_Step = $a_i_To >= $a_i_From ? 1 : -1
    Local $l_i_Idx = $a_i_From, $l_f_OX = $a_f_HX, $l_f_OY = $a_f_HY, $l_b_Off = False
    Local $l_h_Walk = TimerInit(), $l_h_Moved = TimerInit()
    Local $l_f_LX = $a_f_HX, $l_f_LY = $a_f_HY
    While TimerDiff($l_h_Walk) < 15000
        If Msn_ShouldStop() Or Msn_BwDown() Then Return False
        If Agent_GetAgentPtr($a_i_Foe) = 0 Or GetIsDead($a_i_Foe) Then ExitLoop
        If Agent_GetDistanceToXY($l_f_LX, $l_f_LY) > 50 Then
            $l_f_LX = Agent_GetAgentInfo(-2, "X")
            $l_f_LY = Agent_GetAgentInfo(-2, "Y")
            $l_h_Moved = TimerInit()
        ElseIf TimerDiff($l_h_Moved) > 2000 Then
            ExitLoop ; the way to the foe is blocked
        EndIf
        Local $l_f_FX = Agent_GetAgentInfo($a_i_Foe, "X"), $l_f_FY = Agent_GetAgentInfo($a_i_Foe, "Y")
        If Msn_BwEngagedNear($l_f_FX, $l_f_FY, 800) <> 0 Then ExitLoop
        If $l_f_Start - ComputeDistance($l_f_FX, $l_f_FY, $a_f_HX, $a_f_HY) >= $MSN_BW_PULL_COMING And Agent_GetDistance($a_i_Foe) < 1300 Then ExitLoop
        If Msn_FoesToFight($l_f_Near) > 0 Then ExitLoop
        If Msn_BwOtherPack($l_f_FX, $l_f_FY) Then
            Msn_Log("Another pack near the pull's way — turning back.")
            ExitLoop
        EndIf
        If Not $l_b_Off And $l_i_Idx <> $a_i_To Then
            Local $l_i_Next = $l_i_Idx + $l_i_Step
            ; The route leads away from the foe from here: off it towards the foe
            If ComputeDistance($a_a_Path[$l_i_Next][0], $a_a_Path[$l_i_Next][1], $l_f_FX, $l_f_FY) > Agent_GetDistance($a_i_Foe) Then
                $a_i_To = $l_i_Idx
                $l_f_OX = Agent_GetAgentInfo(-2, "X")
                $l_f_OY = Agent_GetAgentInfo(-2, "Y")
                ContinueLoop
            EndIf
            Move($a_a_Path[$l_i_Next][0], $a_a_Path[$l_i_Next][1], 0)
            If Agent_GetDistanceToXY($a_a_Path[$l_i_Next][0], $a_a_Path[$l_i_Next][1]) <= 150 Then
                $l_i_Idx = $l_i_Next
                $l_f_OX = $a_a_Path[$l_i_Idx][0]
                $l_f_OY = $a_a_Path[$l_i_Idx][1]
            EndIf
        Else
            If $a_f_Off <= 0 Or Agent_GetDistanceToXY($l_f_OX, $l_f_OY) >= $a_f_Off - 100 Then ExitLoop
            If Not $l_b_Off Then
                $l_f_OX = Agent_GetAgentInfo(-2, "X")
                $l_f_OY = Agent_GetAgentInfo(-2, "Y")
            EndIf
            $l_b_Off = True
            Local $l_f_D = ComputeDistance($l_f_OX, $l_f_OY, $l_f_FX, $l_f_FY)
            If $l_f_D > $a_f_Off Then
                Move($l_f_OX + ($l_f_FX - $l_f_OX) * $a_f_Off / $l_f_D, $l_f_OY + ($l_f_FY - $l_f_OY) * $a_f_Off / $l_f_D, 0)
            Else
                Move($l_f_FX, $l_f_FY, 0)
            EndIf
        EndIf
        Sleep(200)
    WEnd
    If $l_b_Off And Not Msn_BwStepTo($l_f_OX, $l_f_OY) Then Return False
    While $l_i_Idx <> $a_i_From
        If Not Msn_BwStepTo($a_a_Path[$l_i_Idx][0], $a_a_Path[$l_i_Idx][1]) Then Return False
        $l_i_Idx -= $l_i_Step
    WEnd
    Return Msn_BwStepTo($a_f_HX, $a_f_HY)
EndFunc

; A foe of another pack (well away from the one at (FX, FY)) close to us
Func Msn_BwOtherPack($a_f_FX, $a_f_FY)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return False
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        Local $l_f_X = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), $l_f_Y = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y")
        If Agent_GetDistanceToXY($l_f_X, $l_f_Y) > $MSN_BW_OTHER_PACK Then ContinueLoop
        If ComputeDistance($a_f_FX, $a_f_FY, $l_f_X, $l_f_Y) > 1000 Then Return True
    Next
    Return False
EndFunc

; At the hold after a pull: the fight range to meet the foes that came or are fighting from range; 0 if none came
Func Msn_BwArrive($a_f_HX, $a_f_HY, $a_f_Range, $a_i_Foe = 0)
    Local $l_h_Wait = TimerInit(), $l_h_Closing = TimerInit(), $l_f_Best = 999999
    Local $l_f_HP = Agent_GetAgentInfo(-2, "HP")
    While TimerDiff($l_h_Wait) < $MSN_BW_PULL_ARRIVE_MS
        If Msn_ShouldStop() Or Msn_BwDown() Or Msn_BwOver() Then Return 0
        If Msn_BwFoeNear($a_f_HX, $a_f_HY, $a_f_Range, $a_f_HX, $a_f_HY, $a_f_Range) <> 0 Then Return $a_f_Range
        Local $l_i_Fighting = Msn_BwEngagedNear($a_f_HX, $a_f_HY)
        If $l_i_Fighting <> 0 Then Return Msn_BwReach($a_f_HX, $a_f_HY, $l_i_Fighting, $a_f_Range)
        Local $l_i_Near = Msn_BwFoeNear($a_f_HX, $a_f_HY, $MSN_BW_PULL_SEEN, $a_f_HX, $a_f_HY, $MSN_BW_PULL_SEEN)
        If $l_i_Near = 0 Then Return 0
        Local $l_f_D = ComputeDistance($a_f_HX, $a_f_HY, Agent_GetAgentInfo($l_i_Near, "X"), Agent_GetAgentInfo($l_i_Near, "Y"))
        If $l_f_D <= $MSN_BW_ENGAGED And Agent_GetAgentInfo(-2, "HP") < $l_f_HP - 0.02 Then Return Msn_BwReach($a_f_HX, $a_f_HY, $l_i_Near, $a_f_Range)
        If $a_i_Foe <> 0 And (Agent_GetAgentPtr($a_i_Foe) = 0 Or GetIsDead($a_i_Foe)) Then Return 0
        If $l_f_D < $l_f_Best - 100 Then
            $l_f_Best = $l_f_D
            $l_h_Closing = TimerInit()
        ElseIf TimerDiff($l_h_Closing) > $MSN_BW_PULL_STALL_MS Then
            Return 0
        EndIf
        If Agent_GetDistanceToXY($a_f_HX, $a_f_HY) > 150 Then Move($a_f_HX, $a_f_HY, 0)
        Sleep(250)
    WEnd
    Return 0
EndFunc

; Below the shrine, its Charr pulled one group at a time to a hold that moves up the corridor as they fall,
; till the next objective shows
Func Msn_BwShrineFight()
    If Agent_GetAgentInfo(-2, "Y") < $g_a_MsnBwShrineHolds[0][1] And Msn_BwStretchDist($g_a_MsnBwShrineHolds) > 1500 Then _
            Msn_BwApproach("On to the Shrine of the Bear Spirit")
    $g_s_MsnMAt = "the Shrine of the Bear Spirit"
    Local $l_i_Last = UBound($g_a_MsnBwShrineHolds) - 1
    Local $l_i_Hold = Msn_NearestPoint($g_a_MsnBwShrineHolds, 0, $l_i_Last)
    Local $l_h_Wait = TimerInit(), $l_b_Done = False, $l_i_Fails = 0, $l_i_Target = 0, $l_i_Round = 0
    $g_i_MsnBwBreaks = -1
    Msn_Log("Holding at (" & $g_a_MsnBwShrineHolds[$l_i_Hold][0] & ", " & $g_a_MsnBwShrineHolds[$l_i_Hold][1] & ") to pull the shrine's Charr.")
    While TimerDiff($l_h_Wait) < $MSN_BW_SHRINE_MS
        If Msn_ShouldStop() Or Msn_BwDown() Or Msn_BwOver() Then ExitLoop
        If Msn_BwObjective($MSN_BW_QUEST, $MSN_BW_OBJ_BLESSING) Or Msn_BwObjective($MSN_BW_QUEST, $MSN_BW_OBJ_BARRICADES) Then
            $l_b_Done = True
            ExitLoop
        EndIf
        Local $l_f_HX = $g_a_MsnBwShrineHolds[$l_i_Hold][0], $l_f_HY = $g_a_MsnBwShrineHolds[$l_i_Hold][1]
        If $l_i_Round > 0 Then
            $l_f_HX = $g_a_MsnBwShrineRound[$l_i_Round][0]
            $l_f_HY = $g_a_MsnBwShrineRound[$l_i_Round][1]
        EndIf
        If Msn_BwFoeNear($l_f_HX, $l_f_HY, $MSN_BW_SHRINE_RANGE, $l_f_HX, $l_f_HY, $MSN_BW_SHRINE_RANGE) <> 0 Or Msn_FoesToFight(600) > 0 Then
            If $g_i_MsnBwBreaks < 0 Then $g_i_MsnBwBreaks = 0
            ; Caught on the way to the hold: fought where we are
            If Agent_GetDistanceToXY($l_f_HX, $l_f_HY) > $MSN_BW_SHRINE_RANGE Then
                Msn_BwHeldFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_BW_SHRINE_RANGE)
            Else
                Msn_BwHeldFight($l_f_HX, $l_f_HY, $MSN_BW_SHRINE_RANGE)
            EndIf
            $l_i_Fails = 0
            ContinueLoop
        EndIf
        ; Charr fighting from further off, or left hurt: fought at once with a range that reaches them
        Local $l_f_MX = Agent_GetAgentInfo(-2, "X"), $l_f_MY = Agent_GetAgentInfo(-2, "Y")
        Local $l_i_Fighting = Msn_BwEngagedNear($l_f_MX, $l_f_MY)
        If $l_i_Fighting <> 0 Then
            Local $l_f_AX = $l_f_HX, $l_f_AY = $l_f_HY
            If Agent_GetDistanceToXY($l_f_HX, $l_f_HY) > $MSN_BW_SHRINE_RANGE Then
                $l_f_AX = $l_f_MX
                $l_f_AY = $l_f_MY
            EndIf
            Local $l_h_Fought = TimerInit()
            Msn_BwFightPulled($l_f_AX, $l_f_AY, Msn_BwReach($l_f_AX, $l_f_AY, $l_i_Fighting, $MSN_BW_SHRINE_RANGE), $MSN_BW_SHRINE_RANGE)
            If TimerDiff($l_h_Fought) >= 2000 Or Agent_GetAgentPtr($l_i_Fighting) = 0 Or GetIsDead($l_i_Fighting) Then
                Msn_BwLoot($MSN_BW_SHRINE_RANGE)
                $l_i_Fails = 0
                ContinueLoop
            EndIf
        EndIf
        If $g_i_MsnBwBreaks >= 0 Then
            $g_i_MsnBwBreaks = -1
            $g_i_MsnBwFightR = 0
            Msn_BwLoot($MSN_BW_SHRINE_RANGE)
        EndIf
        If Agent_GetDistanceToXY($l_f_HX, $l_f_HY) > 200 Then
            Msn_BwStepTo($l_f_HX, $l_f_HY, 1500)
            ContinueLoop
        EndIf
        Local $l_i_Foe = Msn_BwFoeNear($MSN_BW_SHRINE_HOLD_X, $MSN_BW_SHRINE_HOLD_Y, $MSN_BW_SHRINE_AREA, $l_f_HX, $l_f_HY, $MSN_BW_PULL_SEEN)
        If $l_i_Round > 0 Then
            ; Going round the shrine: on to the next spot once this one's clear or its group won't come
            If $l_i_Foe = 0 Or $l_i_Fails >= $MSN_BW_PULL_TRIES Then
                Msn_FormHold(False)
                $l_i_Fails = 0
                $l_i_Round += 1
                If $l_i_Round >= UBound($g_a_MsnBwShrineRound) - 1 Then $l_i_Round = 0
                ContinueLoop
            EndIf
        ElseIf $l_i_Hold < $l_i_Last Then
            Local $l_b_Up = $l_i_Foe = 0 Or $l_i_Fails >= $MSN_BW_PULL_TRIES
            ; Nothing near the next stop: take that ground first
            If Not $l_b_Up And $l_i_Fails = 0 And _
                    Msn_FoesNear($g_a_MsnBwShrineHolds[$l_i_Hold + 1][0], $g_a_MsnBwShrineHolds[$l_i_Hold + 1][1], $MSN_BW_HOLD_GAP) = 0 Then $l_b_Up = True
            If $l_b_Up Then
                Msn_FormHold(False)
                $l_i_Hold += 1
                $l_i_Fails = 0
                Msn_Log("Moving the hold up to (" & $g_a_MsnBwShrineHolds[$l_i_Hold][0] & ", " & $g_a_MsnBwShrineHolds[$l_i_Hold][1] & ").")
                ContinueLoop
            EndIf
        ElseIf $l_i_Foe = 0 Or $l_i_Fails >= $MSN_BW_PULL_TRIES Then
            If Msn_BwFoeNear($MSN_BW_SHRINE_HOLD_X, $MSN_BW_SHRINE_HOLD_Y, $MSN_BW_SHRINE_AREA, $l_f_HX, $l_f_HY, $MSN_BW_SHRINE_AREA) = 0 Then
                Sleep(500)
                ContinueLoop
            EndIf
            Msn_FormHold(False)
            $l_i_Fails = 0
            $l_i_Round = 1
            Msn_Log("Charr left round the shrine — going round it a stop at a time.")
            ContinueLoop
        EndIf
        Local $l_f_FX = Agent_GetAgentInfo($l_i_Foe, "X"), $l_f_FY = Agent_GetAgentInfo($l_i_Foe, "Y")
        ; Hurt beyond reach: taken as a pull that brought nothing, so the hold moves on
        If Msn_BwFoeEngaged($l_i_Foe) Then
            $l_i_Fails = $MSN_BW_PULL_TRIES
            ContinueLoop
        EndIf
        If $l_i_Foe <> $l_i_Target Then
            $l_i_Target = $l_i_Foe
            Msn_Log("Pulling the Charr at (" & Round($l_f_FX) & ", " & Round($l_f_FY) & ") back to the hold.")
        EndIf
        If Party_GetMyPartyInfo("ArrayHeroPartyMemberSize") > 0 And Not ($g_b_MsnFormed And $g_b_MsnFormHeld) Then
            Msn_FormClear()
            ; These spots were checked against Bjora Marches' mesh
            Msn_FormSet($l_f_FX, $l_f_FY, 0, $l_f_HX, $l_f_HY, False)
            Msn_FormHold(True)
            Sleep(1500) ; to their spots
            ContinueLoop
        EndIf
        Local $l_b_Pulled
        If $l_i_Round > 0 Then
            $l_b_Pulled = Msn_BwPull($g_a_MsnBwShrineRound, $l_i_Round, $l_i_Round, $l_i_Foe, $l_f_HX, $l_f_HY, $l_i_Fails, 800)
        Else
            ; Up the corridor to the stop nearest the foe, then a little way off it
            Local $l_i_To = $l_i_Hold
            For $l_i_K = $l_i_Hold + 1 To $l_i_Last
                If ComputeDistance($g_a_MsnBwShrineHolds[$l_i_K][0], $g_a_MsnBwShrineHolds[$l_i_K][1], $l_f_FX, $l_f_FY) >= _
                        ComputeDistance($g_a_MsnBwShrineHolds[$l_i_To][0], $g_a_MsnBwShrineHolds[$l_i_To][1], $l_f_FX, $l_f_FY) Then ExitLoop
                $l_i_To = $l_i_K
            Next
            $l_b_Pulled = Msn_BwPull($g_a_MsnBwShrineHolds, $l_i_Hold, $l_i_To, $l_i_Foe, $l_f_HX, $l_f_HY, $l_i_Fails, $MSN_BW_PULL_OFF)
        EndIf
        If Not $l_b_Pulled Then ExitLoop
        Local $l_i_Came = Msn_BwArrive($l_f_HX, $l_f_HY, $MSN_BW_SHRINE_RANGE, $l_i_Foe)
        If $l_i_Came > 0 Then
            Msn_BwFightPulled($l_f_HX, $l_f_HY, $l_i_Came, $MSN_BW_SHRINE_RANGE)
            Msn_BwLoot($MSN_BW_SHRINE_RANGE)
            $l_i_Fails = 0
        ElseIf Agent_GetAgentPtr($l_i_Foe) = 0 Or GetIsDead($l_i_Foe) Then
            Msn_Log("The pulled Charr is dead.")
            $l_i_Fails = 0
        Else
            $l_i_Fails += 1
            Msn_Log("Nothing followed (" & $l_i_Fails & " of " & $MSN_BW_PULL_TRIES & ").")
        EndIf
    WEnd
    $g_i_MsnLeashR = 0
    $g_i_MsnBwBreaks = -1
    $g_i_MsnBwFightR = 0
    Msn_FormHold(False)
    If $l_b_Done Then
        Msn_Log("The Charr round the shrine are dead.")
        Msn_BwLoot($MSN_BW_SHRINE_RANGE)
    ElseIf Not (Msn_ShouldStop() Or Msn_BwDown()) Then
        Msn_Log("The Charr round the shrine weren't beaten in " & Round($MSN_BW_SHRINE_MS / 60000) & " min.")
    EndIf
    Return $l_b_Done
EndFunc

; To the shrine's hold along the corridor's stops, or back round the shrine
Func Msn_BwUpToShrine()
    If Msn_ShouldStop() Or Msn_BwDown() Or Msn_BwOver() Then Return
    Local $l_f_D = Agent_GetDistanceToXY($MSN_BW_SHRINE_HOLD_X, $MSN_BW_SHRINE_HOLD_Y)
    If $l_f_D < 1000 Or $l_f_D > 4000 Then Return
    Local $l_i_Last = UBound($g_a_MsnBwShrineHolds) - 1
    Local $l_i_End = UBound($g_a_MsnBwShrineRound) - 1
    If Msn_BwStretchDist($g_a_MsnBwShrineRound) < Msn_BwStretchDist($g_a_MsnBwShrineHolds) Then
        Msn_BwWalked(Msn_MissionWalk($g_a_MsnBwShrineRound, Msn_NearestPoint($g_a_MsnBwShrineRound, 1, $l_i_End), $l_i_End, "Back to the Shrine of the Bear Spirit"))
    ElseIf Agent_GetAgentInfo(-2, "Y") < $MSN_BW_SHRINE_HOLD_Y And Agent_GetAgentInfo(-2, "X") < 3000 Then
        Msn_BwWalked(Msn_MissionWalk($g_a_MsnBwShrineHolds, Msn_NearestPoint($g_a_MsnBwShrineHolds, 0, $l_i_Last), $l_i_Last, "Up to the Shrine of the Bear Spirit"))
    EndIf
EndFunc

; The shrine's Ursan Aura into slot 4 (slot sent as Skill_SkillForQuest does); talked to again till the bar has it
Func Msn_BwTakeAura()
    Msn_BwUpToShrine()
    $g_s_MsnMAt = "the Shrine of the Bear Spirit"
    If Skill_GetSkillbarInfo($MSN_BW_AURA_SLOT, "SkillID") = $MSN_BW_AURA Or Msn_BwIsBear() Then
        Msn_Log("Ursan Aura's in slot " & $MSN_BW_AURA_SLOT & " already.")
        Return True
    EndIf
    For $l_i_Try = 1 To $MSN_BW_TRIES
        If Msn_ShouldStop() Or Msn_BwDown() Or Msn_BwOver() Then Return False
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        If $l_i_Try > 1 Then
            Msn_Log("No Ursan Aura in slot " & $MSN_BW_AURA_SLOT & " (it holds skill " & Skill_GetSkillbarInfo($MSN_BW_AURA_SLOT, "SkillID") & ") — the shrine again (try " & $l_i_Try & " of " & $MSN_BW_TRIES & ").")
            Msn_WalkUpTo($MSN_BW_SHRINE_X, $MSN_BW_SHRINE_Y, $l_i_Try)
        EndIf
        If Msn_BwTalkAt($MSN_BW_SHRINE, $MSN_BW_SHRINE_X, $MSN_BW_SHRINE_Y, "the Shrine of the Bear Spirit") Then
            Sleep(1000)
            If $l_i_Try > 1 Then
                Ui_Dialog(0x1) ; "Receive Skill", in case it asks
                Sleep(1000)
            EndIf
            Skill_SkillForQuest($MSN_BW_AURA_SLOT)
            Sleep(1500)
        EndIf
        If Skill_GetSkillbarInfo($MSN_BW_AURA_SLOT, "SkillID") = $MSN_BW_AURA Then
            Msn_Log("Ursan Aura in slot " & $MSN_BW_AURA_SLOT & ".")
            Agent_ClearTarget()
            $g_b_Vanquisher_CombatAIReady = False ; fights reread the bar, the aura with it
            Return True
        EndIf
    Next
    Msn_Log("The shrine didn't give Ursan Aura.")
    Return False
EndFunc

; Walk a stretch point by point, breaking every barricade: at each recorded one, and wherever the walk is blocked
; short of a point. False only if stopped or down; True once walked (or the quest's done).
Func Msn_BwWalkBreaking(Const ByRef $a_a_Path, $a_s_Name)
    Local $l_i_Last = UBound($a_a_Path) - 1
    Local $l_i_Idx = Msn_NearestPoint($a_a_Path, 0, $l_i_Last)
    While $l_i_Idx <= $l_i_Last
        If Msn_ShouldStop() Or Msn_BwDown() Then Return False
        If Msn_BwOver() Then Return True
        Msn_BwPassedBarricades()
        ; At a recorded barricade: through it, then on from the nearest point
        Local $l_i_B = Msn_BwBarricadeHere()
        If $l_i_B >= 0 Then
            $g_ab_MsnBwBroken[$l_i_B] = Msn_BwCharge($g_a_MsnBwBarricades[$l_i_B][2], $g_a_MsnBwBarricades[$l_i_B][3], "barricade " & ($l_i_B + 1) & " of 4")
            If Msn_ShouldStop() Or Msn_BwDown() Then Return False
            If $g_ab_MsnBwBroken[$l_i_B] Then
                Local $l_i_On = Msn_NearestPoint($a_a_Path, $l_i_Idx, $l_i_Last)
                If $l_i_On > $l_i_Idx Then $l_i_Idx = $l_i_On
            EndIf
        EndIf
        Local $l_f_X = $a_a_Path[$l_i_Idx][0], $l_f_Y = $a_a_Path[$l_i_Idx][1]
        ; A fight may carry us on along the route, no further than the next unbroken barricade
        $g_i_MsnAheadTo = Msn_BwBarricadeAhead($a_a_Path, $l_i_Idx)
        $g_i_MsnAheadSkip = -1
        $g_b_MsnPointReached = False
        Msn_BwWalked(Msn_MissionWalk($a_a_Path, $l_i_Idx, $l_i_Idx, $a_s_Name, $MSN_M_FIGHT_RANGE))
        $g_i_MsnAheadTo = -1
        Local $l_i_Skip = $g_i_MsnAheadSkip
        $g_i_MsnAheadSkip = -1
        If Msn_ShouldStop() Or Msn_BwDown() Then Return False
        If $l_i_Skip > $l_i_Idx Then
            $l_i_Idx = Msn_MissionAhead($a_a_Path, $l_i_Skip, Msn_BwBarricadeAhead($a_a_Path, $l_i_Skip), 1)
            ContinueLoop
        EndIf
        ; Blocked short of the point: a barricade (recorded and unbroken, or unknown). Reached and then looting isn't.
        Local $l_i_Try = 0
        While Not $g_b_MsnPointReached And Agent_GetDistanceToXY($l_f_X, $l_f_Y) > 300 And $l_i_Try < 3 And Not Msn_BwOver()
            $l_i_Try += 1
            Msn_Log("Blocked " & Round(Agent_GetDistanceToXY($l_f_X, $l_f_Y)) & " short of " & $a_s_Name & " waypoint " & ($l_i_Idx + 1) & " — Bear Form, Ursan Force, run through (try " & $l_i_Try & " of 3).")
            Msn_BwCharge($l_f_X, $l_f_Y, $a_s_Name & " waypoint " & ($l_i_Idx + 1))
            If Msn_ShouldStop() Or Msn_BwDown() Then Return False
        WEnd
        Msn_BwHeroesFighting()
        $l_i_Idx += 1
    WEnd
    Return True
EndFunc

; A hero left behind fighting a pack we walked past: back to that fight
Func Msn_BwHeroesFighting()
    If Msn_ShouldStop() Or Msn_BwDown() Or Msn_BwOver() Then Return
    For $l_i_Hero = 1 To Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
        Local $l_i_Agent = Party_GetMyPartyHeroInfo($l_i_Hero, "AgentID")
        If $l_i_Agent = 0 Or Agent_GetAgentInfo($l_i_Agent, "IsDead") Or Agent_GetDistance($l_i_Agent) < 1000 Then ContinueLoop
        Local $l_f_X = Agent_GetAgentInfo($l_i_Agent, "X"), $l_f_Y = Agent_GetAgentInfo($l_i_Agent, "Y")
        Local $l_i_Foe = Msn_BwEngagedNear($l_f_X, $l_f_Y, 1000)
        If $l_i_Foe = 0 Or Agent_GetDistance($l_i_Foe) > 2500 Then ContinueLoop
        Msn_Log("A hero is still fighting behind us — going back to help.")
        Msn_BwStepTo($l_f_X, $l_f_Y, 3000)
        If Msn_ShouldStop() Or Msn_BwDown() Then Return
        Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        Return
    Next
EndFunc

; The last point of the path a fight may carry us on to from $a_i_From: the one at the next unbroken barricade
Func Msn_BwBarricadeAhead(Const ByRef $a_a_Path, $a_i_From)
    Local $l_i_Last = UBound($a_a_Path) - 1
    For $l_i_Idx = $a_i_From To $l_i_Last
        For $l_i_B = 0 To UBound($g_a_MsnBwBarricades) - 1
            If $g_ab_MsnBwBroken[$l_i_B] Then ContinueLoop
            If ComputeDistance($a_a_Path[$l_i_Idx][0], $a_a_Path[$l_i_Idx][1], $g_a_MsnBwBarricades[$l_i_B][0], $g_a_MsnBwBarricades[$l_i_B][1]) < 450 Then Return $l_i_Idx
        Next
    Next
    Return $l_i_Last
EndFunc

; A barricade whose far side we've stood by is broken already
Func Msn_BwPassedBarricades()
    For $l_i_B = 0 To UBound($g_a_MsnBwBarricades) - 1
        If $g_ab_MsnBwBroken[$l_i_B] Then ContinueLoop
        If Agent_GetDistanceToXY($g_a_MsnBwBarricades[$l_i_B][2], $g_a_MsnBwBarricades[$l_i_B][3]) > 400 Then ContinueLoop
        $g_ab_MsnBwBroken[$l_i_B] = True
        Msn_Log("Past barricade " & ($l_i_B + 1) & " of 4 already.")
    Next
EndFunc

; The recorded barricade whose cast spot we're at (within 450), not yet broken this go; -1 if none
Func Msn_BwBarricadeHere()
    For $l_i_B = 0 To UBound($g_a_MsnBwBarricades) - 1
        If $g_ab_MsnBwBroken[$l_i_B] Then ContinueLoop
        If Agent_GetDistanceToXY($g_a_MsnBwBarricades[$l_i_B][0], $g_a_MsnBwBarricades[$l_i_B][1]) < 450 Then Return $l_i_B
    Next
    Return -1
EndFunc

; Through a barricade to (X, Y): foes here killed, Bear Form if not in it (slot 4, waited for if recharging),
; Ursan Force (waited for if cast under 13 s ago), straight on. True once there.
Func Msn_BwCharge($a_f_X, $a_f_Y, $a_s_What)
    $g_s_MsnMAt = "the barricade"
    While Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0
        If Msn_ShouldStop() Or Msn_BwDown() Then Return False
        Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
    WEnd
    Local $l_i_Slot = 0
    For $l_i_Form = 1 To 2
        If Not Msn_BwIsBear() Then
            Local $l_h_Aura = TimerInit()
            While Not Msn_BwIsBear() And TimerDiff($l_h_Aura) < 45000
                If Msn_ShouldStop() Or Msn_BwDown() Then Return False
                If Skill_GetSkillbarInfo($MSN_BW_AURA_SLOT, "SkillID") = $MSN_BW_AURA Then Skill_UseSkill($MSN_BW_AURA_SLOT)
                Sleep(1500)
            WEnd
            If Not Msn_BwIsBear() Then
                Msn_Log("Couldn't take the bear's form for the barricade (bar: " & Msn_BwBarText() & ").")
                Return False
            EndIf
        EndIf
        If Not $g_b_MsnBwBear Or Not Msn_BwCachedBear() Then
            $g_b_MsnBwBear = True
            $g_b_Vanquisher_CombatAIReady = False
        EndIf
        $l_i_Slot = Msn_BwForceSlot()
        If $l_i_Slot = 0 Then
            Msn_Log("Ursan Force isn't on the bear's bar (" & Msn_BwBarText() & ").")
            Return False
        EndIf
        ; Fights cast Ursan Force too: its own recharge and the effect left are read
        Local $l_h_Force = TimerInit()
        While Skill_GetSkillbarInfo($l_i_Slot, "RechargeTime") > 0 And Msn_BwForceLeft() < 8000 And TimerDiff($l_h_Force) < 15000
            If Msn_ShouldStop() Or Msn_BwDown() Then Return False
            If Not Msn_BwIsBear() Then ExitLoop
            Sleep(250)
        WEnd
        If Msn_BwIsBear() Then ExitLoop
        If $l_i_Form = 2 Then
            Msn_Log("Out of the bear's form before Ursan Force.")
            Return False
        EndIf
        Msn_Log("Out of the bear's form before Ursan Force — taking it again.")
    Next
    Local $l_i_Left = Msn_BwForceLeft()
    If $l_i_Left >= 8000 Then
        Msn_Log("The barricade before " & $a_s_What & ": Ursan Force still on, straight through.")
    Else
        Msn_Log("The barricade before " & $a_s_What & ": Ursan Force from slot " & $l_i_Slot & " and straight through.")
        Skill_UseSkill($l_i_Slot)
        $g_h_MsnBwForce = TimerInit()
        ; An effect still running from before has to be renewed before we go
        Local $l_h_On = TimerInit()
        While Msn_BwForceLeft() <= $l_i_Left And TimerDiff($l_h_On) < 1500
            Sleep(100)
        WEnd
        If Msn_BwForceLeft() <= $l_i_Left Then Msn_Log("Ursan Force didn't show as renewed — running through anyway.")
    EndIf
    Local $l_h_Walk = TimerInit()
    While Agent_GetDistanceToXY($a_f_X, $a_f_Y) > 150 And TimerDiff($l_h_Walk) < 10000
        If Msn_ShouldStop() Or Msn_BwDown() Then Return False
        If Not Agent_GetAgentInfo(-2, "IsMoving") Then Map_Move($a_f_X, $a_f_Y)
        Sleep(250)
    WEnd
    If Agent_GetDistanceToXY($a_f_X, $a_f_Y) <= 300 Then
        Msn_Log("Through the barricade.")
        Return True
    EndIf
    Msn_Log("Not through the barricade (" & Round(Agent_GetDistanceToXY($a_f_X, $a_f_Y)) & " short).")
    Return False
EndFunc

; Milliseconds of Ursan Force left on us, 0 if none
Func Msn_BwForceLeft()
    If Agent_GetAgentEffectInfo(-2, $MSN_BW_FORCE) = 0 Then Return 0
    Local $l_i_Left = Agent_GetAgentEffectInfo(-2, $MSN_BW_FORCE, "TimeRemaining")
    If $l_i_Left < 0 Then Return 0
    Return $l_i_Left
EndFunc

; The nearest living foe within range, or 0
Func Msn_BwNearestFoe($a_f_Range)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Best = 0, $l_f_Best = $a_f_Range
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        Local $l_f_D = Agent_GetDistanceToXY(Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y"))
        If $l_f_D <= $l_f_Best Then
            $l_f_Best = $l_f_D
            $l_i_Best = $l_a_Agents[$l_i_Idx]
        EndIf
    Next
    Return $l_i_Best
EndFunc

; Jora's homestead: remaining groups hunted till the quest leaves the log, then the cinematic and Gunnar's Hold.
; True once the quest's done.
Func Msn_BwFinish()
    $g_s_MsnMAt = "Jora's homestead"
    If Msn_ShouldStop() Or Msn_BwDown() Then Return False
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $MSN_BW_FINISH_MS And Quest_GetQuestInfo($MSN_BW_QUEST, "HasQuest") And Map_GetMapID() = $MSN_BW_BJORA
        If Msn_ShouldStop() Or Msn_BwDown() Then Return False
        If Game_GetGameInfo("IsCinematic") Then ExitLoop
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
            ContinueLoop
        EndIf
        Local $l_i_Foe = Msn_BwNearestFoe(6000)
        If $l_i_Foe <> 0 Then
            Msn_BwGoTo(Agent_GetAgentInfo($l_i_Foe, "X"), Agent_GetAgentInfo($l_i_Foe, "Y"), "the Charr left")
            ContinueLoop
        EndIf
        Sleep(500)
    WEnd
    If $g_b_MsnBwWiped Or $g_b_MsnBwFailed Then Return False
    Local $l_h_End = TimerInit()
    While TimerDiff($l_h_End) < 15000 And Quest_GetQuestInfo($MSN_BW_QUEST, "HasQuest") And Map_GetMapID() = $MSN_BW_BJORA And Not Game_GetGameInfo("IsCinematic")
        If Msn_ShouldStop() Or Msn_BwDown() Then Return False
        Sleep(500)
    WEnd
    If Quest_GetQuestInfo($MSN_BW_QUEST, "HasQuest") And Map_GetMapID() = $MSN_BW_BJORA And Not Game_GetGameInfo("IsCinematic") Then
        Msn_Log("Jora's homestead isn't clear, or the quest didn't end.")
        Return False
    EndIf
    ; Moved out of Bjora Marches with the quest still held: the game ended it as failed
    If Map_GetMapID() <> $MSN_BW_BJORA Or Map_GetInstanceInfo("IsLoading") Then
        $l_h_End = TimerInit()
        While (Map_GetInstanceInfo("IsLoading") Or Agent_GetAgentPtr(-2) = 0) And TimerDiff($l_h_End) < 30000
            Sleep(500)
        WEnd
        If Map_GetMapID() <> $MSN_BW_BJORA And Map_GetMapID() <> $MSN_BW_END And Quest_GetQuestInfo($MSN_BW_QUEST, "HasQuest") _
                And Not Quest_GetQuestInfo($MSN_BW_QUEST, "IsCompleted") Then
            Msn_BwFail("The game moved us out of Bjora Marches with Blood Washes Blood still in the log — the quest failed.")
            Return False
        EndIf
    EndIf
    Msn_Log("Blood Washes Blood is done.")
    ; The cinematic, then the game takes the party to Gunnar's Hold (recorded)
    $l_h_End = TimerInit()
    While TimerDiff($l_h_End) < 45000 And Not (Map_GetInstanceInfo("IsOutpost") And Not Map_GetInstanceInfo("IsLoading"))
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        Sleep(1000)
    WEnd
    If Not Map_GetInstanceInfo("IsOutpost") Then Msn_AtcMapOut()
    Return True
EndFunc

; The quest's over (done, or the game moved us out of Bjora Marches)
Func Msn_BwOver()
    Return Not Quest_GetQuestInfo($MSN_BW_QUEST, "HasQuest") Or Game_GetGameInfo("IsCinematic") Or Map_GetMapID() <> $MSN_BW_BJORA
EndFunc

; A step failed: True only if the quest got done anyway
Func Msn_BwEnded()
    If Msn_ShouldStop() Or Msn_BwDown() Then Return False
    If Not Quest_GetQuestInfo($MSN_BW_QUEST, "HasQuest") Or Game_GetGameInfo("IsCinematic") Then Return Msn_BwFinish()
    Return False
EndFunc

; ---- Wipes and failure ----

Func Msn_BwResetWipe()
    $g_i_MsnBwMap = Map_GetMapID()
    $g_b_MsnBwWiped = False
    $g_b_MsnBwFailed = False
    $g_b_MsnBwRaised = False
    $g_b_MsnBwAltarTaken = False
    $g_i_MsnBwStep = 0
    $g_i_MsnBwRejoin = 0
EndFunc

; Msn_MissionDown for this quest: a wipe is remembered till Msn_BwBackFromWipe; True also once the quest has failed
Func Msn_BwDown()
    If $g_b_MsnBwFailed Or $g_b_MsnBwWiped Then Return True
    If Map_GetInstanceInfo("IsLoading") Then Return False
    If Msn_BwFailed() Then Return True
    If Not GetIsDead(-2) And Not Msn_PartyWiped() Then Return False
    Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
    If Not Msn_PartyWiped() Then
        Msn_Log("Dead — waiting for a hero to resurrect us.")
        Local $l_h_Dead = TimerInit()
        While GetIsDead(-2) And Not Msn_PartyWiped() And TimerDiff($l_h_Dead) < 120000
            If Msn_ShouldStop() Then Return True
            If Msn_BwFailed() Then Return True
            Sleep(500)
        WEnd
        If Not GetIsDead(-2) And Not Msn_PartyWiped() And Agent_GetDistanceToXY($l_f_X, $l_f_Y) < 2000 Then
            Msn_Log("Resurrected after " & Round(TimerDiff($l_h_Dead) / 1000) & " s — carrying on.")
            Return False
        EndIf
    EndIf
    $g_b_MsnBwWiped = True
    Return True
EndFunc

Func Msn_BwFail($a_s_Why)
    If Not $g_b_MsnBwFailed Then Msn_Log($a_s_Why)
    $g_b_MsnBwFailed = True
    Return True
EndFunc

; The game ended the quest: the party defeated for good, or moved out of Bjora Marches with the quest still held
Func Msn_BwFailed()
    If $g_b_MsnBwFailed Then Return True
    If $g_i_MsnBwMap = 0 Or Map_GetInstanceInfo("IsLoading") Or Game_GetGameInfo("IsCinematic") Then Return False
    If Map_GetMapID() <> $g_i_MsnBwMap Then
        If $g_i_MsnBwMap = $MSN_BW_BJORA And Map_GetMapID() <> $MSN_BW_END And Quest_GetQuestInfo($MSN_BW_QUEST, "HasQuest") _
                And Not Quest_GetQuestInfo($MSN_BW_QUEST, "IsCompleted") Then
            Return Msn_BwFail("The game moved us out of Bjora Marches with Blood Washes Blood still in the log — the quest failed.")
        EndIf
        Return False
    EndIf
    If $g_i_MsnBwMap = $MSN_BW_BJORA And Not Quest_GetQuestInfo($MSN_BW_QUEST, "HasQuest") Then Return False
    If GetPartyDefeated() Then Return Msn_BwFail("The party is defeated for good — the quest failed.")
    Return False
EndFunc

; After a wipe: waits to be raised at the resurrection shrine, then walks the recorded route back to where we were.
; False when there's no wipe to come back from, the quest has failed, or we were never raised.
Func Msn_BwBackFromWipe($a_i_Map)
    If Msn_ShouldStop() Or Msn_BwFailed() Then Return False
    If Not $g_b_MsnBwWiped And Not (Msn_PartyWiped() Or GetIsDead(-2)) Then Return False
    $g_b_MsnBwWiped = True
    While 1
        Local $l_h_Load = TimerInit()
        While Map_GetInstanceInfo("IsLoading") And TimerDiff($l_h_Load) < 30000
            Sleep(500)
        WEnd
        If Msn_BwFailed() Or Map_GetMapID() <> $a_i_Map Or Not Map_GetInstanceInfo("IsExplorable") Then Return False
        Msn_Log("The party wiped — waiting to be raised at the resurrection shrine.")
        $g_i_MsnLeashR = 0
        Local $l_h_Wait = TimerInit()
        While TimerDiff($l_h_Wait) < 180000
            If Msn_ShouldStop() Then Return False
            If Not Map_GetInstanceInfo("IsLoading") Then
                If Msn_BwFailed() Then Return False
                If Map_GetMapID() <> $a_i_Map Then Return False
                If Agent_GetAgentPtr(-2) <> 0 And Not GetIsDead(-2) And Not Msn_PartyWiped() Then ExitLoop
            EndIf
            Sleep(500)
        WEnd
        If GetIsDead(-2) Or Msn_PartyWiped() Then
            Msn_Log("Not raised after 3 min.")
            Return False
        EndIf
        $g_b_MsnBwWiped = False
        $g_b_MsnBwRaised = True
        Msn_FormHold(False)
        Party_CancelAll()
        Sleep(3000) ; let the party gather
        $g_b_Vanquisher_CombatAIReady = False ; recache the bar
        $g_b_MsnBwBear = Msn_BwIsBear()
        $g_s_MsnFightTick = "Msn_BwBearTick"
        $g_h_MsnBwAsked = 0
        Msn_Log("Raised at the shrine — back along the route from the nearest point.")
        If Msn_BwRejoin($a_i_Map) Then Return True
        If Msn_ShouldStop() Or Msn_BwFailed() Or Not $g_b_MsnBwWiped Then Return False
    WEnd
EndFunc

; From the stretch nearest us, through each stretch up to $g_i_MsnBwRejoin, so the bot doesn't cut across the map
Func Msn_BwRejoin($a_i_Map)
    If Msn_BwDown() Then Return False
    Local $l_i_From = Msn_BwNearestStretch($a_i_Map)
    If $a_i_Map = $MSN_BW_JAGA Then
        ; Up by Egil's house: down that spur first, unless Egil's still to be seen
        Local $l_a_Near = Msn_BwStretch($a_i_Map, $l_i_From)
        If Msn_BwStretchDist($g_a_MsnBwToEgil) < Msn_BwStretchDist($l_a_Near) Then
            If $g_i_MsnBwRejoin = 1 And Not Quest_GetQuestInfo($MSN_BW_QUEST, "HasQuest") And Not Quest_GetQuestInfo($MSN_BW_PRE_QUEST, "HasQuest") Then Return True
            Msn_BwWalkBack($g_a_MsnBwToEgil, "Back down from Egil's house")
            $l_i_From = 2
        EndIf
    EndIf
    For $l_i_S = $l_i_From To $g_i_MsnBwRejoin
        If Msn_ShouldStop() Or Msn_BwDown() Then Return False
        If $a_i_Map = $MSN_BW_BJORA And Msn_BwOver() Then Return True
        Local $l_a_Path = Msn_BwStretch($a_i_Map, $l_i_S)
        If $a_i_Map = $MSN_BW_BJORA And $l_i_S > 1 Then
            Msn_BwWalkBreaking($l_a_Path, "Back along the route")
        ElseIf $a_i_Map = $MSN_BW_BJORA Then
            If Msn_BwStretchDist($g_a_MsnBwShrineHolds) >= Msn_BwStretchDist($g_a_MsnBwToShrine) Then Msn_BwApproach("Back along the route")
            If $g_i_MsnBwStep > 1 Then Msn_BwUpToShrine()
        Else
            Msn_BwWalk($l_a_Path, "Back along the route")
        EndIf
    Next
    Return Not (Msn_ShouldStop() Or Msn_BwDown())
EndFunc

; The route's stretches in order on each map
Func Msn_BwStretch($a_i_Map, $a_i_S)
    If $a_i_Map = $MSN_BW_JAGA Then
        Switch $a_i_S
            Case 1
                Return $g_a_MsnBwToMiddle
            Case 2
                Return $g_a_MsnBwToAltar
            Case 3
                Return $g_a_MsnBwAltarIn
            Case Else
                Return $g_a_MsnBwToBjora
        EndSwitch
    EndIf
    Switch $a_i_S
        Case 1
            Return $g_a_MsnBwToShrine
        Case 2
            Return $g_a_MsnBwToBarricade
        Case 3
            Return $g_a_MsnBwThrough
        Case Else
            Return $g_a_MsnBwHomestead
    EndSwitch
EndFunc

Func Msn_BwStretchDist(Const ByRef $a_a_Path)
    Local $l_i_Idx = Msn_NearestPoint($a_a_Path, 0, UBound($a_a_Path) - 1)
    Return Agent_GetDistanceToXY($a_a_Path[$l_i_Idx][0], $a_a_Path[$l_i_Idx][1])
EndFunc

; The stretch nearest us, of those reached so far and the one in progress
Func Msn_BwNearestStretch($a_i_Map)
    Local $l_i_Upto = $g_i_MsnBwRejoin + 1
    If $l_i_Upto > 4 Then $l_i_Upto = 4
    Local $l_i_Best = 1, $l_f_Best = -1
    For $l_i_S = 1 To $l_i_Upto
        Local $l_a_Path = Msn_BwStretch($a_i_Map, $l_i_S)
        Local $l_f_D = Msn_BwStretchDist($l_a_Path)
        If $a_i_Map = $MSN_BW_BJORA And $l_i_S = 1 And Msn_BwStretchDist($g_a_MsnBwShrineHolds) < $l_f_D Then $l_f_D = Msn_BwStretchDist($g_a_MsnBwShrineHolds)
        If $l_f_Best < 0 Or $l_f_D < $l_f_Best Then
            $l_f_Best = $l_f_D
            $l_i_Best = $l_i_S
        EndIf
    Next
    Return $l_i_Best
EndFunc
