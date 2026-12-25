#include-once

; Blood Washes Blood (Zaishen Mission), EotN: lead the Bear Spirit into Bjora Marches to cleanse Jora's homestead.
; - Quest source: with neither it nor Flames of the Bear Spirit (800) in the log, the Scrying Pool in the Hall of
;   Monuments (0x64D, 0x38B), which skips Egil. With Flames in the log, finish that first (Egil gives it only once).
; - Sifhalla (643) to Jaga Moraine (546). Sacred Altar in the south-east: held, Arctic Nightmares killed, till taken;
;   the Bear Spirit (npc 6461) shows up. With Flames: cinematic, then Egil's reward (0x832007) adds this quest.
; - Bear Spirit: 0x84, then east into Bjora Marches, the quest's own instance (654).
; - North with the Bear Spirit (npc 6470) to her shrine; Charr round it killed; the shrine gives Ursan Aura (slot 4).
; - Barricades: Ursan Aura, Ursan Force, walk straight through. Then Jora's homestead, five Charr groups; the reward
;   comes by itself, cinematic, and we're moved to Gunnar's Hold (644).
; - Fights may cast Ursan Aura: when the bar flips to/from the bear's, the fight breaks off and rereads it (Msn_BwBearTick).
; Every step is checked by the quest's objectives, the skill bar, or the map loaded.

Global Const $MSN_BW_QUEST = 907
Global Const $MSN_BW_PRE_QUEST = 800 ; Flames of the Bear Spirit
Global Const $MSN_BW_NORTHERN = 905 ; Northern Allies: held till the Norn quests are done, so Blood Washes Blood may never have been
Global Const $MSN_BW_POOL_QUEST = 0x38B ; the Scrying Pool's choice for this quest
Global Const $MSN_BW_OUTPOST = 643 ; Sifhalla
Global Const $MSN_BW_JAGA = 546, $MSN_BW_BJORA = 654, $MSN_BW_END = 644 ; Gunnar's Hold
Global Const $MSN_BW_ATTEMPTS = 2
Global Const $MSN_BW_TRIES = 5
Global Const $MSN_BW_EGIL = 6397, $MSN_BW_EGIL_X = 4546, $MSN_BW_EGIL_Y = 5923
Global Const $MSN_BW_ALTAR_X = 9600, $MSN_BW_ALTAR_Y = -21100, $MSN_BW_ALTAR_RANGE = 1500, $MSN_BW_ALTAR_MS = 10 * 60000
Global Const $MSN_BW_SPIRIT = 6461, $MSN_BW_SPIRIT_X = 9702, $MSN_BW_SPIRIT_Y = -21091
Global Const $MSN_BW_SHRINE = 15, $MSN_BW_SHRINE_X = 942, $MSN_BW_SHRINE_Y = 14172
Global Const $MSN_BW_SHRINE_HOLD_X = 1200, $MSN_BW_SHRINE_HOLD_Y = 13300, $MSN_BW_SHRINE_RANGE = 1800, $MSN_BW_SHRINE_MS = 5 * 60000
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
; The altar east into Bjora Marches; the last point is the portal itself (16242, -20629), past where the recording stopped
Global Const $g_a_MsnBwToBjora[11][2] = [[10118, -20713], [10480, -20350], [10953, -20186], [11489, -20160], [11995, -20031], [12533, -20054], [13040, -20131], [13573, -20186], [13996, -20482], [14795, -20496], [16242, -20629]]
; Bjora Marches, the arrival north to the Shrine of the Bear Spirit
Global Const $g_a_MsnBwToShrine[45][2] = [ _
        [-970, -6705], [-663, -6269], [-364, -5867], [-43, -5481], [279, -5093], [600, -4707], [855, -4271], [686, -3759], _
        [368, -3323], [19, -2962], [-367, -2639], [-291, -2139], [-531, -1700], [-674, -1218], [-933, -764], [-1212, -348], _
        [-1492, 72], [-1771, 489], [-2061, 906], [-2342, 1325], [-2151, 1798], [-2045, 2308], [-1651, 2621], [-1255, 2985], _
        [-943, 3380], [-609, 3795], [-283, 4175], [46, 4558], [372, 4938], [700, 5320], [1015, 5712], [1234, 6202], [1195, 6716], _
        [1004, 7190], [817, 7655], [690, 8143], [688, 8644], [718, 9146], [748, 9649], [780, 10176], [810, 10676], [840, 11178], _
        [1206, 11535], [1423, 11998], [1200, 13300]]
; The shrine east along the north to before the barricade
Global Const $g_a_MsnBwToBarricade[20][2] = [ _
        [1717, 13535], [2213, 13425], [2725, 13317], [3257, 13205], [3787, 13094], [4278, 12972], [4763, 12849], [5284, 12736], _
        [5802, 12678], [6304, 12614], [6795, 12502], [7323, 12446], [7819, 12327], [8238, 12028], [8736, 11975], [9261, 11907], _
        [9789, 11827], [10302, 11730], [10791, 11620], [10791, 11620]]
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
    If Map_GetMapID() <> $MSN_BW_OUTPOST And Not Msn_TravelInto($MSN_BW_OUTPOST, "Sifhalla") Then Return False
    If Not Msn_SetMissionMode() Then Return False

    For $l_i_Attempt = 1 To Msn_Attempts($MSN_BW_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_BW_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        If Not Msn_BwPoolFirst() Then Return False
        If Map_GetMapID() <> $MSN_BW_OUTPOST And Not Msn_TravelInto($MSN_BW_OUTPOST, "Sifhalla") Then Return False
        Msn_Log("Blood Washes Blood (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_BW_ATTEMPTS) & "): out to Jaga Moraine.")
        Msn_Log("Waiting 3 s for the outpost to settle.")
        Sleep(3000)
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
    If Map_GetMapID() <> $MSN_BW_JAGA Then Return 0
    Msn_MissionStart()
    $g_b_MsnFormations = True
    $g_s_MsnFightTick = "Msn_BwBearTick"
    $g_b_MsnBwBear = Msn_BwIsBear()
    Local $l_i_Got = Msn_BwJaga()
    Msn_FormHold(False)
    $g_b_MsnFormations = False
    Return $l_i_Got
EndFunc

Func Msn_BwJaga()
    Msn_BwWalk($g_a_MsnBwToMiddle, "Jaga Moraine, north to the middle")
    If Msn_ShouldStop() Or Msn_MissionDown() Then Return 0
    Local $l_b_Flames = False
    If Not Quest_GetQuestInfo($MSN_BW_QUEST, "HasQuest") Then
        If Not Quest_GetQuestInfo($MSN_BW_PRE_QUEST, "HasQuest") Then
            Msn_BwWalk($g_a_MsnBwToEgil, "Up to Egil Fireteller's house")
            If Not Msn_BwTakeFlames() Then Return 2
        EndIf
        $l_b_Flames = True
        Msn_BwWalkBack($g_a_MsnBwToEgil, "Back down from Egil's house")
    EndIf
    Msn_BwWalk($g_a_MsnBwToAltar, "South-east to the Sacred Altar")
    Msn_BwWalk($g_a_MsnBwAltarIn, "Up to the Sacred Altar")
    If Msn_ShouldStop() Or Msn_MissionDown() Then Return 0
    If Not Msn_BwAltar($l_b_Flames) Then Return 0
    If $l_b_Flames And Not Msn_BwFlamesReward() Then Return 0
    Return Msn_BwIntoBjora() ? 1 : 0
EndFunc

; Egil's Flames of the Bear Spirit, asked again till it's in the log. False if he won't give it.
Func Msn_BwTakeFlames()
    $g_s_MsnMAt = "Egil Fireteller"
    For $l_i_Try = 1 To 3
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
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
        If Msn_ShouldStop() Or Msn_MissionDown() Then ExitLoop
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
        If Not (Msn_ShouldStop() Or Msn_MissionDown()) Then Msn_Log("The Sacred Altar wasn't taken in " & Round($MSN_BW_ALTAR_MS / 60000) & " min.")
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
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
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
    Return True
EndFunc

; The Bear Spirit's 0x84, then east into Bjora Marches. Her quest instance (654), not the open map, shows she's
; coming; asked again otherwise. True once in it.
Func Msn_BwIntoBjora()
    For $l_i_Try = 1 To $MSN_BW_TRIES
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Map_GetMapID() <> $MSN_BW_JAGA Then
            ; Into the open Bjora Marches: she didn't come. Going back isn't scripted, so this go's over.
            Msn_Log("Into map " & Map_GetMapID() & " instead of the Bear Spirit's Bjora Marches.")
            Return False
        EndIf
        If $l_i_Try > 1 Then
            Msn_Log("Asking the Bear Spirit again (try " & $l_i_Try & " of " & $MSN_BW_TRIES & ").")
            Msn_BwWalkBack($g_a_MsnBwToBjora, "Back to the Bear Spirit")
        EndIf
        If Msn_BwTalk($MSN_BW_SPIRIT, $MSN_BW_SPIRIT_X, $MSN_BW_SPIRIT_Y, "the Bear Spirit") Then
            Sleep(1000)
            Ui_Dialog(0x84) ; "The Charr are as good as dead."
            Sleep(1000)
        EndIf
        Local $l_i_Last = UBound($g_a_MsnBwToBjora) - 1
        Msn_MissionWalk($g_a_MsnBwToBjora, 0, $l_i_Last - 1, "East to Bjora Marches", $MSN_M_FIGHT_RANGE)
        Local $l_a_In[2][2] = [[$g_a_MsnBwToBjora[$l_i_Last - 1][0], $g_a_MsnBwToBjora[$l_i_Last - 1][1]], [$g_a_MsnBwToBjora[$l_i_Last][0], $g_a_MsnBwToBjora[$l_i_Last][1]]]
        Msn_AtcWalkInto($l_a_In, $MSN_BW_BJORA)
        If Map_GetMapID() = $MSN_BW_BJORA And Msn_AtcAwaitMap($MSN_BW_BJORA, 15000) Then
            Sleep(1500)
            Return True
        EndIf
    Next
    Return False
EndFunc

; ---- Bjora Marches ----

; The shrine, its skill, the barricade, and Jora's homestead. True once the quest's done.
Func Msn_BwInside()
    Msn_MissionStart()
    $g_b_MsnFormations = True
    $g_s_MsnFightTick = "Msn_BwBearTick"
    $g_b_MsnBwBear = Msn_BwIsBear()
    $g_h_MsnBwForce = 0
    For $l_i_B = 0 To UBound($g_ab_MsnBwBroken) - 1
        $g_ab_MsnBwBroken[$l_i_B] = False
    Next
    $g_h_MsnBwAsked = 0
    Local $l_b_Done = Msn_BwSteps()
    $g_i_MsnLeashR = 0
    $g_s_MsnFightTick = ""
    Msn_FormHold(False)
    $g_b_MsnFormations = False
    $g_b_Vanquisher_TransitOnly = False
    $g_b_Vanquisher_CombatAIReady = False ; bar reread next time
    If Not $l_b_Done And Msn_PartyWiped() Then Msn_Log("The party died — the quest failed.")
    Return $l_b_Done
EndFunc

; The steps, numbered for carrying on after a reconnect (Msn_Step)
Func Msn_BwSteps()
    If Msn_Step(1, "north to the Shrine of the Bear Spirit, its Charr killed") Then
        If Not Msn_BwObjective($MSN_BW_QUEST, $MSN_BW_OBJ_BLESSING) And Not Msn_BwObjective($MSN_BW_QUEST, $MSN_BW_OBJ_BARRICADES) Then
            Msn_BwWalk($g_a_MsnBwToShrine, "Bjora Marches, north to the Shrine of the Bear Spirit")
            If Not Msn_BwShrineFight() Then Return Msn_BwEnded()
        EndIf
    EndIf
    If Msn_Step(2, "the shrine's Ursan Aura, into skill slot 4") Then
        If Not Msn_BwTakeAura() Then Return Msn_BwEnded()
    EndIf
    If Msn_Step(3, "the barricade, broken as the bear") Then
        ; Still west of the barricade (carried on from beyond it, it's skipped)
        If Agent_GetAgentInfo(-2, "X") < 11300 Then
            If Not Msn_BwWalkBreaking($g_a_MsnBwToBarricade, "East over the barricade") Then Return Msn_BwEnded()
            If Not Msn_BwWalkBreaking($g_a_MsnBwThrough, "On to Jora's homestead") Then Return Msn_BwEnded()
        EndIf
    EndIf
    If Msn_Step(4, "Jora's homestead, its five Charr groups") Then
        If Not Msn_BwWalkBreaking($g_a_MsnBwHomestead, "Through Jora's homestead") Then Return Msn_BwEnded()
    EndIf
    Return Msn_BwFinish()
EndFunc

; A stretch of the recorded path, from the point nearest us
Func Msn_BwWalk(Const ByRef $a_a_Path, $a_s_Name)
    Local $l_i_Last = UBound($a_a_Path) - 1
    Return Msn_MissionWalk($a_a_Path, Msn_NearestPoint($a_a_Path, 0, $l_i_Last), $l_i_Last, $a_s_Name, $MSN_M_FIGHT_RANGE)
EndFunc

; A stretch walked the other way, from the point nearest us back to its start
Func Msn_BwWalkBack(Const ByRef $a_a_Path, $a_s_Name)
    Local $l_i_Last = UBound($a_a_Path) - 1
    Return Msn_MissionWalk($a_a_Path, Msn_NearestPoint($a_a_Path, $l_i_Last, 0), 0, $a_s_Name, $MSN_M_FIGHT_RANGE)
EndFunc

; A walk to one spot, fighting on the way
Func Msn_BwGoTo($a_f_X, $a_f_Y, $a_s_Name)
    Local $l_a_Spot[1][2] = [[$a_f_X, $a_f_Y]]
    Return Msn_MissionWalk($l_a_Spot, 0, 0, $a_s_Name, $MSN_M_FIGHT_RANGE)
EndFunc

; An NPC talked to wherever it's moved to near its spot
Func Msn_BwTalk($a_i_Npc, $a_f_X, $a_f_Y, $a_s_Who)
    Local $l_i_Agent = Msn_FindNpc($a_i_Npc, $a_f_X, $a_f_Y)
    If $l_i_Agent <> 0 Then Return Msn_TalkToNpc($a_i_Npc, Agent_GetAgentInfo($l_i_Agent, "X"), Agent_GetAgentInfo($l_i_Agent, "Y"), $a_s_Who)
    Return Msn_TalkToNpc($a_i_Npc, $a_f_X, $a_f_Y, $a_s_Who)
EndFunc

Func Msn_BwUpTo($a_i_Npc, $a_f_X, $a_f_Y, $a_i_Try)
    Local $l_i_Agent = Msn_FindNpc($a_i_Npc, $a_f_X, $a_f_Y)
    If $l_i_Agent <> 0 Then
        Msn_WalkUpTo(Agent_GetAgentInfo($l_i_Agent, "X"), Agent_GetAgentInfo($l_i_Agent, "Y"), $a_i_Try)
    Else
        Msn_WalkUpTo($a_f_X, $a_f_Y, $a_i_Try)
    EndIf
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
    Local $l_b_Bear = Msn_BwIsBear()
    If $l_b_Bear = $g_b_MsnBwBear Then Return False
    $g_b_MsnBwBear = $l_b_Bear
    $g_b_Vanquisher_CombatAIReady = False
    Msn_Log($l_b_Bear ? "In the bear's form — the fight reads the bear's skills." : "Out of the bear's form — the fight reads the bar again.")
    Return True
EndFunc

; At the shrine, the Charr round it killed till the next objective shows
Func Msn_BwShrineFight()
    $g_s_MsnMAt = "the Shrine of the Bear Spirit"
    $g_f_MsnLeashX = $MSN_BW_SHRINE_HOLD_X
    $g_f_MsnLeashY = $MSN_BW_SHRINE_HOLD_Y
    $g_i_MsnLeashR = $MSN_BW_SHRINE_RANGE
    Local $l_h_Wait = TimerInit(), $l_b_Done = False
    While TimerDiff($l_h_Wait) < $MSN_BW_SHRINE_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_BwOver() Then ExitLoop
        If Msn_BwObjective($MSN_BW_QUEST, $MSN_BW_OBJ_BLESSING) Or Msn_BwObjective($MSN_BW_QUEST, $MSN_BW_OBJ_BARRICADES) Then
            $l_b_Done = True
            ExitLoop
        EndIf
        If Msn_FoesNear($MSN_BW_SHRINE_HOLD_X, $MSN_BW_SHRINE_HOLD_Y, $MSN_BW_SHRINE_RANGE) > 0 Or Msn_FoesToFight(600) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_BW_SHRINE_RANGE)
            ContinueLoop
        EndIf
        ; Nothing near and not done: the next Charr hunted down
        Local $l_i_Foe = Msn_BwNearestFoe(3000)
        If $l_i_Foe <> 0 Then
            Msn_BwGoTo(Agent_GetAgentInfo($l_i_Foe, "X"), Agent_GetAgentInfo($l_i_Foe, "Y"), "the Charr round the shrine")
            ContinueLoop
        EndIf
        If Agent_GetDistanceToXY($MSN_BW_SHRINE_HOLD_X, $MSN_BW_SHRINE_HOLD_Y) > 300 Then Move($MSN_BW_SHRINE_HOLD_X, $MSN_BW_SHRINE_HOLD_Y, 0)
        Sleep(500)
    WEnd
    $g_i_MsnLeashR = 0
    If $l_b_Done Then
        Msn_Log("The Charr round the shrine are dead.")
    ElseIf Not (Msn_ShouldStop() Or Msn_MissionDown()) Then
        Msn_Log("The Charr round the shrine weren't beaten in " & Round($MSN_BW_SHRINE_MS / 60000) & " min.")
    EndIf
    Return $l_b_Done
EndFunc

; The shrine's Ursan Aura into slot 4 (slot sent as Skill_SkillForQuest does); talked to again till the bar has it
Func Msn_BwTakeAura()
    $g_s_MsnMAt = "the Shrine of the Bear Spirit"
    If Skill_GetSkillbarInfo($MSN_BW_AURA_SLOT, "SkillID") = $MSN_BW_AURA Or Msn_BwIsBear() Then
        Msn_Log("Ursan Aura's in slot " & $MSN_BW_AURA_SLOT & " already.")
        Return True
    EndIf
    For $l_i_Try = 1 To $MSN_BW_TRIES
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_BwOver() Then Return False
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        If $l_i_Try > 1 Then
            Msn_Log("No Ursan Aura in slot " & $MSN_BW_AURA_SLOT & " (it holds skill " & Skill_GetSkillbarInfo($MSN_BW_AURA_SLOT, "SkillID") & ") — the shrine again (try " & $l_i_Try & " of " & $MSN_BW_TRIES & ").")
            Msn_WalkUpTo($MSN_BW_SHRINE_X, $MSN_BW_SHRINE_Y, $l_i_Try)
        EndIf
        If Msn_TalkToNpc($MSN_BW_SHRINE, $MSN_BW_SHRINE_X, $MSN_BW_SHRINE_Y, "the Shrine of the Bear Spirit") Then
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
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_BwOver() Then Return True
        ; At a recorded barricade: through it, then on from the nearest point
        Local $l_i_B = Msn_BwBarricadeHere()
        If $l_i_B >= 0 Then
            $g_ab_MsnBwBroken[$l_i_B] = Msn_BwCharge($g_a_MsnBwBarricades[$l_i_B][2], $g_a_MsnBwBarricades[$l_i_B][3], "barricade " & ($l_i_B + 1) & " of 4")
            If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
            If $g_ab_MsnBwBroken[$l_i_B] Then
                Local $l_i_On = Msn_NearestPoint($a_a_Path, $l_i_Idx, $l_i_Last)
                If $l_i_On > $l_i_Idx Then $l_i_Idx = $l_i_On
            EndIf
        EndIf
        Local $l_f_X = $a_a_Path[$l_i_Idx][0], $l_f_Y = $a_a_Path[$l_i_Idx][1]
        Msn_MissionWalk($a_a_Path, $l_i_Idx, $l_i_Idx, $a_s_Name, $MSN_M_FIGHT_RANGE)
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        ; Blocked short of the point: a barricade (recorded and unbroken, or unknown)
        Local $l_i_Try = 0
        While Agent_GetDistanceToXY($l_f_X, $l_f_Y) > 300 And $l_i_Try < 3 And Not Msn_BwOver()
            $l_i_Try += 1
            Msn_Log("Blocked " & Round(Agent_GetDistanceToXY($l_f_X, $l_f_Y)) & " short of " & $a_s_Name & " waypoint " & ($l_i_Idx + 1) & " — Bear Form, Ursan Force, run through (try " & $l_i_Try & " of 3).")
            Msn_BwCharge($l_f_X, $l_f_Y, $a_s_Name & " waypoint " & ($l_i_Idx + 1))
            If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        WEnd
        $l_i_Idx += 1
    WEnd
    Return True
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
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
    WEnd
    If Not Msn_BwIsBear() Then
        Local $l_h_Aura = TimerInit()
        While Not Msn_BwIsBear() And TimerDiff($l_h_Aura) < 45000
            If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
            If Skill_GetSkillbarInfo($MSN_BW_AURA_SLOT, "SkillID") = $MSN_BW_AURA Then Skill_UseSkill($MSN_BW_AURA_SLOT)
            Sleep(1500)
        WEnd
        If Not Msn_BwIsBear() Then
            Msn_Log("Couldn't take the bear's form for the barricade (bar: " & Msn_BwBarText() & ").")
            Return False
        EndIf
    EndIf
    $g_b_MsnBwBear = True
    $g_b_Vanquisher_CombatAIReady = False
    If $g_h_MsnBwForce <> 0 Then
        While TimerDiff($g_h_MsnBwForce) < 13000
            If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
            Sleep(250)
        WEnd
    EndIf
    Local $l_i_Slot = Msn_BwForceSlot()
    If $l_i_Slot = 0 Then
        Msn_Log("Ursan Force isn't on the bear's bar (" & Msn_BwBarText() & ").")
        Return False
    EndIf
    Msn_Log("The barricade before " & $a_s_What & ": Ursan Force from slot " & $l_i_Slot & " and straight through.")
    Skill_UseSkill($l_i_Slot)
    $g_h_MsnBwForce = TimerInit()
    Sleep(500)
    Local $l_h_Walk = TimerInit()
    While Agent_GetDistanceToXY($a_f_X, $a_f_Y) > 150 And TimerDiff($l_h_Walk) < 10000
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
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
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $MSN_BW_FINISH_MS And Quest_GetQuestInfo($MSN_BW_QUEST, "HasQuest") And Map_GetMapID() = $MSN_BW_BJORA
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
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
    Local $l_h_End = TimerInit()
    While TimerDiff($l_h_End) < 15000 And Quest_GetQuestInfo($MSN_BW_QUEST, "HasQuest") And Map_GetMapID() = $MSN_BW_BJORA And Not Game_GetGameInfo("IsCinematic")
        If Msn_ShouldStop() Then Return False
        Sleep(500)
    WEnd
    If Quest_GetQuestInfo($MSN_BW_QUEST, "HasQuest") And Map_GetMapID() = $MSN_BW_BJORA And Not Game_GetGameInfo("IsCinematic") Then
        Msn_Log("Jora's homestead isn't clear, or the quest didn't end.")
        Return False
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
    If Msn_ShouldStop() Or Msn_PartyWiped() Then Return False
    If Not Quest_GetQuestInfo($MSN_BW_QUEST, "HasQuest") Or Game_GetGameInfo("IsCinematic") Then Return Msn_BwFinish()
    Return False
EndFunc
