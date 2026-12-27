#include-once

; A Gate Too Far (Zaishen Mission, EotN quest 813): the Raven Shrine's three levels, then the Asura Undergate.
; - Vision of the Raven Spirit (814) in the log: done first at Raven's Point (Olaf 0x832E04, 0x85, kill the attackers,
;   "Accept" 0x832E07 adds 813). Otherwise 813 from the Scrying Pool (0x64D, 0x32D).
; - Olaf in Olafstead (0x81, 0x86) takes the party to level 1; at Raven's Point only right after Vision.
; - Level 1: hold the Shrine of the Raven Spirit (heroes fanned out) till cleansed; Raven Blessing skipped; Tremor trail down.
; - Level 2: through the Vaettirs to the way down.
; - Level 3: south slowly (hidden Tremors), resting after fights. Leave the Undergate while its ~10 Destroyers come
;   out, then destroy it; that ends the quest and returns the party to Olafstead.
; Tremors are priority targets inside; Olaf's death doesn't fail the quest. Steps verified by objectives or map load.

Global Const $MSN_GT_QUEST = 813
Global Const $MSN_GT_PRE_QUEST = 814 ; Vision of the Raven Spirit
Global Const $MSN_GT_POOL_QUEST = 0x32D ; Scrying Pool choice (the quest id)
Global Const $MSN_GT_OUTPOST = 645 ; Olafstead
Global Const $MSN_GT_FELLS = 553 ; Varajar Fells
Global Const $MSN_GT_L1 = 655, $MSN_GT_L2 = 656, $MSN_GT_L3 = 657
Global Const $MSN_GT_ATTEMPTS = 2
Global Const $MSN_GT_TRIES = 5
Global Const $MSN_GT_OLAF_TOWN = 6403, $MSN_GT_OLAF_TOWN_X = 90, $MSN_GT_OLAF_TOWN_Y = -749
Global Const $MSN_GT_OLAF = 6403, $MSN_GT_OLAF_X = -15696, $MSN_GT_OLAF_Y = 8732
Global Const $MSN_GT_SHRINE_X = -6250, $MSN_GT_SHRINE_Y = 5500, $MSN_GT_SHRINE_RANGE = 1800, $MSN_GT_SHRINE_MS = 6 * 60000
; Where the recorded run crossed into each way down (the paths end short of the portal)
Global Const $MSN_GT_IN1_X = -19487, $MSN_GT_IN1_Y = 9691, $MSN_GT_IN2_X = 3977, $MSN_GT_IN2_Y = 17404
Global Const $MSN_GT_TREMOR = 6131
Global Const $MSN_GT_GATE = 5919, $MSN_GT_GATE_X = 7584, $MSN_GT_GATE_Y = 2776
Global Const $MSN_GT_HOLD_X = 7469, $MSN_GT_HOLD_Y = 3965, $MSN_GT_HOLD_RANGE = 1500 ; hold spot before the gate
Global Const $MSN_GT_SPAWNS_QUIET_MS = 30000, $MSN_GT_SPAWNS_MS = 8 * 60000
Global Const $MSN_GT_REST_MS = 30000
; Objective lines that show a step is done
Global Const $MSN_GT_OBJ_ATTACKED = "Defeat the attacking Destroyers" ; Vision: discussion started
Global Const $MSN_GT_OBJ_REWARD = "See Olaf Olafson" ; Vision: attackers dead
Global Const $MSN_GT_OBJ_CLEANSED = "Receive the Raven Blessing" ; shrine cleansed
Global $g_h_MsnGtAsked = 0 ; last time a quest was made active (so its objectives are sent)

; Olafstead spawn to the Varajar Fells portal
Global Const $g_a_MsnGtToFells[3][2] = [[-620, 1158], [-1099, 1244], [-1600, 1180]]
; Varajar Fells, west to Olaf at Raven's Point. Each hop is walked straight, so it stays on the walkable ground.
Global Const $g_a_MsnGtToOlaf[58][2] = [ _
        [-2252, 831], [-2484, 427], [-2706, 23], [-2930, -383], [-3147, -788], [-3364, -1200], [-3391, -1677], [-3253, -2111], _
        [-3081, -2539], [-2909, -2966], [-2620, -3389], [-2895, -3837], [-3140, -4223], [-3358, -4574], [-3817, -4525], _
        [-4120, -4147], [-4185, -3691], [-4249, -3236], [-4314, -2777], [-4379, -2323], [-4265, -1873], [-4362, -1392], _
        [-4428, -913], [-4541, -468], [-4655, -20], [-4768, 426], [-4880, 867], [-4996, 1323], [-4650, 1738], [-4747, 2190], _
        [-4966, 2607], [-5191, 3025], [-5409, 3429], [-5628, 3836], [-6019, 4120], [-6153, 4552], [-6594, 4711], [-7029, 4868], _
        [-7466, 5040], [-7892, 5207], [-8315, 5384], [-8752, 5259], [-9198, 5147], [-9652, 5083], [-10117, 5089], _
        [-10577, 5097], [-11030, 5208], [-11392, 5524], [-11740, 5828], [-12075, 6144], [-12409, 6460], [-12745, 6778], _
        [-13080, 7094], [-13405, 7446], [-13763, 7736], [-14200, 8100], [-14750, 8400], [-15322, 8714]]
; Level 1, start north to the shrine
Global Const $g_a_MsnGtL1ToShrine[38][2] = [ _
        [-7511, -7587], [-7898, -7301], [-8150, -6897], [-8304, -6465], [-8315, -6006], [-8326, -5543], [-8337, -5084], _
        [-8285, -4599], [-8245, -4142], [-8024, -3710], [-7650, -3454], [-7228, -3267], [-6773, -3139], [-6318, -3011], _
        [-5883, -2888], [-5439, -2763], [-4996, -2639], [-4568, -2466], [-4321, -2078], [-4203, -1605], [-4164, -1128], _
        [-4218, -675], [-4257, -207], [-4245, 255], [-4376, 695], [-4705, 1003], [-5158, 1136], [-5610, 1272], [-5997, 1534], _
        [-6143, 1997], [-6193, 2455], [-6208, 2911], [-6221, 3380], [-6219, 3852], [-6215, 4323], [-6211, 4812], [-6255, 5263], _
        [-6284, 5751]]
; Level 1, Tremor trail from the shrine to the way down
Global Const $g_a_MsnGtL1ToExit[48][2] = [ _
        [-6168, 4987], [-6222, 4534], [-6253, 4077], [-6222, 3590], [-6253, 3105], [-6256, 2640], [-6311, 2163], [-6358, 1690], _
        [-6716, 1401], [-7150, 1273], [-7596, 1142], [-8003, 928], [-8439, 765], [-8901, 762], [-9366, 737], [-9826, 729], _
        [-10285, 728], [-10743, 676], [-11199, 704], [-11650, 610], [-12100, 517], [-12431, 848], [-12721, 1215], _
        [-12892, 1653], [-13147, 2027], [-13603, 2102], [-14058, 2177], [-14522, 2321], [-14852, 2632], [-14960, 3090], _
        [-14988, 3552], [-15016, 4008], [-15037, 4485], [-15036, 4953], [-15056, 5426], [-15073, 5894], [-15129, 6347], _
        [-15291, 6788], [-15476, 7230], [-15648, 7648], [-15921, 8020], [-16358, 8227], [-16791, 8387], [-17208, 8578], _
        [-17597, 8818], [-17990, 9050], [-18763, 9552], [-19237, 9673]]
; Level 2, start to the way down
Global Const $g_a_MsnGtL2ToExit[53][2] = [ _
        [19732, 2843], [19305, 3056], [19001, 3399], [18827, 3824], [18540, 4222], [18279, 4600], [17956, 4942], [17736, 5336], _
        [17524, 5765], [17297, 6189], [17111, 6609], [16845, 6980], [16498, 7321], [16101, 7569], [15774, 7887], [15461, 8223], _
        [15193, 8595], [15081, 9042], [15030, 9502], [14978, 9979], [14926, 10449], [14706, 10848], [14325, 11139], _
        [13917, 11351], [13480, 11500], [13045, 11642], [12609, 11786], [12173, 11931], [11724, 12090], [11438, 12479], _
        [11287, 12915], [11039, 13302], [10582, 13266], [10109, 13373], [9643, 13473], [9165, 13482], [8694, 13490], _
        [8221, 13499], [7760, 13536], [7297, 13613], [6830, 13573], [6382, 13683], [5932, 13597], [6178, 13982], _
        [6263, 14435], [6264, 14914], [6164, 15373], [5920, 15782], [5600, 16151], [5249, 16453], [4902, 16753], _
        [4540, 17039], [4152, 17291]]
; Level 3, start south to the gate room
Global Const $g_a_MsnGtL3ToRoom[29][2] = [ _
        [5469, 19115], [5613, 18677], [5755, 18230], [5939, 17815], [6311, 17540], [6440, 17092], [6191, 16671], [5882, 16330], _
        [5572, 15987], [5265, 15647], [4954, 15303], [4685, 14933], [4546, 14505], [4497, 14049], [4549, 13580], [4791, 13198], _
        [5059, 12824], [5329, 12448], [5620, 12072], [5912, 11724], [6022, 11274], [6136, 10811], [6252, 10349], [6339, 9874], _
        [6422, 9421], [6504, 8969], [6596, 8504], [6689, 8046], [6826, 7597]]
; Level 3, through the gate room (hidden Tremors halfway and in front of the gate)
Global Const $g_a_MsnGtL3ToGate[9][2] = [[6896, 7114], [6970, 6649], [7105, 6211], [7016, 5739], [7228, 5321], [7331, 4867], [7424, 4417], [7469, 3965], [7555, 3520]]

; True once the quest is completed
Func Msn_RunAGateTooFar()
    ; After a reconnect inside: carry on in whichever level we're in
    Local $l_i_Here = Map_GetMapID()
    If $l_i_Here <> $MSN_GT_L1 And $l_i_Here <> $MSN_GT_L2 And $l_i_Here <> $MSN_GT_L3 Then $l_i_Here = $MSN_GT_L1
    If Msn_CarryingOn($l_i_Here) Then
        If Msn_GtInside() Then Return True
        If Msn_ShouldStop() Then Return False
        $g_s_MsnCarryOn = ""
        If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_GT_OUTPOST)
    EndIf
    If Not Msn_GtHaveQuest() Then
        If Not Msn_PoolQuest($MSN_GT_QUEST, $MSN_GT_POOL_QUEST, "A Gate Too Far") Then Return False
    EndIf
    If Not Msn_GtAtRavensPoint() Then
        If Map_GetMapID() <> $MSN_GT_OUTPOST And Not Msn_TravelInto($MSN_GT_OUTPOST, "Olafstead") Then Return False
        If Not Msn_SetMissionMode() Then Return False
    EndIf

    For $l_i_Attempt = 1 To Msn_Attempts($MSN_GT_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_GT_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        If Not Msn_GtHaveQuest() Then
            If Not Msn_PoolQuest($MSN_GT_QUEST, $MSN_GT_POOL_QUEST, "A Gate Too Far") Then Return False
            If Map_GetMapID() <> $MSN_GT_OUTPOST And Not Msn_TravelInto($MSN_GT_OUTPOST, "Olafstead") Then Return False
        EndIf
        Msn_Log("A Gate Too Far (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_GT_ATTEMPTS) & "): to Olaf Olafson.")
        If Map_GetMapID() = $MSN_GT_FELLS Then
            Msn_Log("Still at Raven's Point — Olaf takes us in from here.")
            Sleep(1000)
        Else
            Msn_Log("Waiting 3 s for the outpost to settle.")
            Sleep(3000)
        EndIf
        If Msn_GtEnter() Then
            If Msn_GtInside() Then Return True
        Else
            Msn_Log("Olaf Olafson didn't take us into the Raven Shrine.")
        EndIf
        If Msn_ShouldStop() Then Return False
        If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_GT_OUTPOST)
        If Map_GetMapID() <> $MSN_GT_OUTPOST And Not Msn_TravelInto($MSN_GT_OUTPOST, "Olafstead") Then Return False
        If Not Msn_SetMissionMode() Then Return False
    Next
    Return False
EndFunc

; A Gate Too Far or Vision of the Raven Spirit (whose reward gives it) in the log
Func Msn_GtHaveQuest()
    If Quest_GetQuestInfo($MSN_GT_QUEST, "HasQuest") Then Return True
    If Quest_GetQuestInfo($MSN_GT_PRE_QUEST, "HasQuest") Then
        Msn_Log("Vision of the Raven Spirit is in the quest log — doing it first; its reward brings A Gate Too Far.")
        Return True
    EndIf
    Return False
EndFunc

; In Varajar Fells with A Gate Too Far and Olaf at Raven's Point (right after Vision of the Raven Spirit)
Func Msn_GtAtRavensPoint()
    If Map_GetMapID() <> $MSN_GT_FELLS Or Map_GetInstanceInfo("IsLoading") Then Return False
    If Not Quest_GetQuestInfo($MSN_GT_QUEST, "HasQuest") Then Return False
    If Agent_GetDistanceToXY($MSN_GT_OLAF_X, $MSN_GT_OLAF_Y) > 3000 Then Return False
    Return Msn_FindNpc($MSN_GT_OLAF, $MSN_GT_OLAF_X, $MSN_GT_OLAF_Y) <> 0
EndFunc

; Quest objectives contain this line. Made the active quest every 5 s so the game sends them.
Func Msn_GtObjective($a_i_Quest, $a_s_Line)
    If $g_h_MsnGtAsked = 0 Or TimerDiff($g_h_MsnGtAsked) > 5000 Then
        Ui_ActiveQuest($a_i_Quest)
        $g_h_MsnGtAsked = TimerInit()
        Sleep(300)
    EndIf
    Return StringInStr(Quest_GetQuestInfo($a_i_Quest, "Objectives"), $a_s_Line) > 0
EndFunc

; ---- The way in ----

; Gets into level 1: via Olaf in Olafstead when the quest is held, else Vision at Raven's Point first.
Func Msn_GtEnter()
    Msn_SaveStep(0)
    ; Quest held: Olaf in Olafstead takes us in (at Raven's Point there's only Olrun then)
    If Map_GetMapID() = $MSN_GT_OUTPOST And Quest_GetQuestInfo($MSN_GT_QUEST, "HasQuest") Then
        If Msn_GtTownOlaf() Then Return True
        If Msn_ShouldStop() Or Map_GetMapID() <> $MSN_GT_OUTPOST Then Return False
        Msn_Log("Olaf in Olafstead didn't take us in — out to Raven's Point instead.")
    EndIf
    If Map_GetMapID() = $MSN_GT_OUTPOST Then
        If Quest_GetQuestInfo($MSN_GT_PRE_QUEST, "HasQuest") And Msn_TalkToNpc($MSN_GT_OLAF_TOWN, $MSN_GT_OLAF_TOWN_X, $MSN_GT_OLAF_TOWN_Y, "Olaf Olafson") Then
            Sleep(1000)
            Ui_Dialog(0x832E05) ; "Vision of the Raven Spirit" (harmless here)
            Sleep(1000)
        EndIf
        Msn_Log("Walking out to Varajar Fells.")
        If Not Msn_AtcWalkInto($g_a_MsnGtToFells, $MSN_GT_FELLS) Then
            Msn_Log("Didn't get out to Varajar Fells.")
            Return False
        EndIf
        Sleep(1500)
    EndIf
    If Map_GetMapID() <> $MSN_GT_FELLS Then Return False
    Msn_MissionStart()
    $g_b_MsnFormations = True
    Local $l_b_In = Msn_GtFells()
    Msn_FormHold(False)
    $g_b_MsnFormations = False
    Return $l_b_In
EndFunc

; Varajar Fells: to Olaf, Vision if held, then into the shrine
Func Msn_GtFells()
    Msn_GtWalk($g_a_MsnGtToOlaf, "Varajar Fells, west to Olaf at Raven's Point")
    If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
    If Not Quest_GetQuestInfo($MSN_GT_QUEST, "HasQuest") Then
        If Not Quest_GetQuestInfo($MSN_GT_PRE_QUEST, "HasQuest") Then Return False
        If Not Msn_GtVision() Then Return False
    EndIf
    For $l_i_Try = 1 To $MSN_GT_TRIES
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        ; No Olaf here (only Olrun): give up this go rather than retry forever
        If Msn_FindNpc($MSN_GT_OLAF, $MSN_GT_OLAF_X, $MSN_GT_OLAF_Y) = 0 Then
            Msn_Log("Olaf Olafson isn't at Raven's Point.")
            Return False
        EndIf
        If $l_i_Try > 1 Then
            Msn_Log("Not in the Raven Shrine — up to Olaf and asking again (try " & $l_i_Try & " of " & $MSN_GT_TRIES & ").")
            Msn_GtUpToOlaf($l_i_Try)
        EndIf
        If Msn_GtTalkOlaf() Then
            Sleep(1000)
            Ui_Dialog(0x81) ; "I'm ready to journey into the Raven Shrine"
            Sleep(1000)
            Ui_Dialog(0x86) ; "Let me at them!"
        EndIf
        If Msn_AtcAwaitMap($MSN_GT_L1, 30000) Then
            Sleep(1500)
            Return True
        EndIf
    Next
    Return False
EndFunc

; Olaf in Olafstead (0x81, 0x86), verified by level 1 loading. True once in level 1.
Func Msn_GtTownOlaf()
    For $l_i_Try = 1 To $MSN_GT_TRIES
        If Msn_ShouldStop() Or Map_GetMapID() <> $MSN_GT_OUTPOST Then ExitLoop
        If $l_i_Try = 1 Then
            Msn_Log("A Gate Too Far's in the log — Olaf in Olafstead takes us in.")
        Else
            Msn_Log("Not in the Raven Shrine — up to Olaf in Olafstead and asking again (try " & $l_i_Try & " of " & $MSN_GT_TRIES & ").")
            Msn_WalkUpTo($MSN_GT_OLAF_TOWN_X, $MSN_GT_OLAF_TOWN_Y, $l_i_Try)
        EndIf
        If Msn_TalkToNpc($MSN_GT_OLAF_TOWN, $MSN_GT_OLAF_TOWN_X, $MSN_GT_OLAF_TOWN_Y, "Olaf Olafson") Then
            Sleep(1000)
            Ui_Dialog(0x81) ; "I'm ready to journey into the Raven Shrine"
            Sleep(1000)
            Ui_Dialog(0x86) ; "Let me at them!"
        EndIf
        If Msn_AtcAwaitMap($MSN_GT_L1, 30000) Then
            Sleep(1500)
            Return True
        EndIf
    Next
    Return Map_GetMapID() = $MSN_GT_L1
EndFunc

; Olaf, wherever he's moved to near Raven's Point
Func Msn_GtTalkOlaf()
    Local $l_i_Agent = Msn_FindNpc($MSN_GT_OLAF, $MSN_GT_OLAF_X, $MSN_GT_OLAF_Y)
    Local $l_f_X = $l_i_Agent <> 0 ? Agent_GetAgentInfo($l_i_Agent, "X") : $MSN_GT_OLAF_X, $l_f_Y = $l_i_Agent <> 0 ? Agent_GetAgentInfo($l_i_Agent, "Y") : $MSN_GT_OLAF_Y
    Return Msn_TalkToNpc($MSN_GT_OLAF, $l_f_X, $l_f_Y, "Olaf Olafson")
EndFunc

Func Msn_GtUpToOlaf($a_i_Try)
    Local $l_i_Agent = Msn_FindNpc($MSN_GT_OLAF, $MSN_GT_OLAF_X, $MSN_GT_OLAF_Y)
    Local $l_f_X = $l_i_Agent <> 0 ? Agent_GetAgentInfo($l_i_Agent, "X") : $MSN_GT_OLAF_X, $l_f_Y = $l_i_Agent <> 0 ? Agent_GetAgentInfo($l_i_Agent, "Y") : $MSN_GT_OLAF_Y
    Msn_WalkUpTo($l_f_X, $l_f_Y, $a_i_Try)
EndFunc

; Vision of the Raven Spirit: discussion (0x832E04, 0x85), kill the attackers, "Accept" (0x832E07).
; True once A Gate Too Far is in the log.
Func Msn_GtVision()
    $g_s_MsnMAt = "Olaf Olafson"
    ; Discussion verified by its next objective
    If Not Msn_GtObjective($MSN_GT_PRE_QUEST, $MSN_GT_OBJ_ATTACKED) And Not Msn_GtObjective($MSN_GT_PRE_QUEST, $MSN_GT_OBJ_REWARD) Then
        Local $l_b_Started = False
        For $l_i_Try = 1 To $MSN_GT_TRIES
            If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
            If $l_i_Try > 1 Then
                Msn_Log("Olaf's discussion hasn't started — up to him again (try " & $l_i_Try & " of " & $MSN_GT_TRIES & ").")
                Msn_GtUpToOlaf($l_i_Try)
            EndIf
            If Msn_GtTalkOlaf() Then
                Sleep(1000)
                Ui_Dialog(0x832E04) ; "Vision of the Raven Spirit"
                Sleep(1000)
                Ui_Dialog(0x85) ; "I'm always ready to talk."
            EndIf
            Local $l_h_Wait = TimerInit()
            While TimerDiff($l_h_Wait) < 8000
                $g_h_MsnGtAsked = 0
                If Msn_GtObjective($MSN_GT_PRE_QUEST, $MSN_GT_OBJ_ATTACKED) Or Msn_GtObjective($MSN_GT_PRE_QUEST, $MSN_GT_OBJ_REWARD) Then
                    $l_b_Started = True
                    ExitLoop
                EndIf
                Sleep(1000)
            WEnd
            If $l_b_Started Then ExitLoop
        Next
        If Not $l_b_Started Then
            Msn_Log("Olaf never started Vision of the Raven Spirit's discussion.")
            Return False
        EndIf
    EndIf
    Msn_Log("Destroyers attack — fighting them by Olaf.")
    $g_f_MsnLeashX = $MSN_GT_OLAF_X
    $g_f_MsnLeashY = $MSN_GT_OLAF_Y
    $g_i_MsnLeashR = 1500
    Local $l_h_Fight = TimerInit(), $l_b_Done = False
    While TimerDiff($l_h_Fight) < 4 * 60000
        If Msn_ShouldStop() Or Msn_MissionDown() Then ExitLoop
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        If Msn_GtObjective($MSN_GT_PRE_QUEST, $MSN_GT_OBJ_REWARD) Then
            $l_b_Done = True
            ExitLoop
        EndIf
        If Msn_FoesNear($MSN_GT_OLAF_X, $MSN_GT_OLAF_Y, 1800) > 0 Or Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), 1800)
            ContinueLoop
        EndIf
        If Agent_GetDistanceToXY($MSN_GT_OLAF_X, $MSN_GT_OLAF_Y) > 500 Then Move($MSN_GT_OLAF_X + 300, $MSN_GT_OLAF_Y, 0)
        Sleep(500)
    WEnd
    $g_i_MsnLeashR = 0
    If Not $l_b_Done Then
        Msn_Log("The attacking Destroyers weren't beaten.")
        Return False
    EndIf
    Msn_Log("The attacking Destroyers are dead.")
    Local $l_h_Cine = TimerInit()
    While TimerDiff($l_h_Cine) < 10000
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        Sleep(500)
    WEnd
    For $l_i_Try = 1 To $MSN_GT_TRIES
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If $l_i_Try > 1 Then
            Msn_Log("No A Gate Too Far yet — up to Olaf for Vision of the Raven Spirit's reward again (try " & $l_i_Try & " of " & $MSN_GT_TRIES & ").")
            Msn_GtUpToOlaf($l_i_Try)
        EndIf
        If Msn_GtTalkOlaf() Then
            Sleep(1000)
            Ui_Dialog(0x832E07) ; Vision of the Raven Spirit: "Accept"
        EndIf
        Local $l_h_Got = TimerInit()
        While Not Quest_GetQuestInfo($MSN_GT_QUEST, "HasQuest") And TimerDiff($l_h_Got) < 8000
            Sleep(250)
        WEnd
        If Quest_GetQuestInfo($MSN_GT_QUEST, "HasQuest") Then
            Msn_Log("Vision of the Raven Spirit handed in — got A Gate Too Far.")
            Return True
        EndIf
    Next
    Msn_Log("Olaf didn't hand over A Gate Too Far.")
    Return False
EndFunc

; ---- In the Raven Shrine ----

; The three levels, from whichever we're in. True once the quest is done.
Func Msn_GtInside()
    $g_h_MsnGtAsked = 0
    Local $l_b_Done = Msn_GtSteps()
    $g_i_MsnLeashR = 0
    Local $l_a_None[0]
    $g_a_Vanquisher_IgnoreModels = $l_a_None
    $g_a_MsnPriorityModels = $l_a_None
    Msn_FormHold(False)
    $g_b_MsnFormations = False
    $g_b_Vanquisher_TransitOnly = False
    If Not $l_b_Done And Msn_PartyWiped() Then Msn_Log("The party died — the quest failed.")
    Return $l_b_Done
EndFunc

; Per-level setup: formations, Tremors as priority
Func Msn_GtLevelStart()
    Msn_MissionStart()
    $g_b_MsnFormations = True
    Local $l_a_Tremor[1] = [$MSN_GT_TREMOR]
    $g_a_MsnPriorityModels = $l_a_Tremor
EndFunc

; Steps (for reconnect carry-on): 1-2 level 1, 3 level 2, 4-5 level 3
Func Msn_GtSteps()
    If Map_GetMapID() = $MSN_GT_L1 Then
        Msn_GtLevelStart()
        If Msn_Step(1, "level 1: the Shrine of the Raven Spirit cleansed") Then
            If Not Msn_GtObjective($MSN_GT_QUEST, $MSN_GT_OBJ_CLEANSED) Then
                Msn_GtWalk($g_a_MsnGtL1ToShrine, "Level 1, to the Shrine of the Raven Spirit")
                If Not Msn_GtShrine() Then Return Msn_GtEnded()
            EndIf
        EndIf
        If Msn_Step(2, "level 1: the Tremor trail to the way down") Then
            If Not Msn_GtDown($g_a_MsnGtL1ToExit, "Level 1, the Tremor trail", $MSN_GT_L2, $MSN_GT_IN1_X, $MSN_GT_IN1_Y) Then Return Msn_GtEnded()
        EndIf
    EndIf
    If Map_GetMapID() = $MSN_GT_L2 Then
        Msn_GtLevelStart()
        If Msn_Step(3, "level 2: through the Vaettirs to the way down") Then
            If Not Msn_GtDown($g_a_MsnGtL2ToExit, "Level 2, to the way down", $MSN_GT_L3, $MSN_GT_IN2_X, $MSN_GT_IN2_Y) Then Return Msn_GtEnded()
        EndIf
    EndIf
    If Map_GetMapID() <> $MSN_GT_L3 Then Return Msn_GtEnded()
    Msn_GtLevelStart()
    Local $l_a_Gate[1] = [$MSN_GT_GATE]
    $g_a_Vanquisher_IgnoreModels = $l_a_Gate ; left alone till its Destroyers stop
    If Msn_Step(4, "level 3: south to the gate room, slowly") Then
        Msn_GtWalk($g_a_MsnGtL3ToRoom, "Level 3, south to the gate room", "Msn_GtRest")
        Msn_GtWalk($g_a_MsnGtL3ToGate, "Level 3, through the gate room", "Msn_GtRest")
    EndIf
    If Msn_Step(5, "level 3: the Asura Undergate, its Destroyers first") Then
        If Not Msn_GtGate() Then Return Msn_GtEnded()
    EndIf
    Return Msn_GtFinish()
EndFunc

; Walks the path from the point nearest us
Func Msn_GtWalk(Const ByRef $a_a_Path, $a_s_Name, $a_s_AtPoint = "")
    Local $l_i_Last = UBound($a_a_Path) - 1
    Return Msn_MissionWalk($a_a_Path, Msn_NearestPoint($a_a_Path, 0, $l_i_Last), $l_i_Last, $a_s_Name, $MSN_M_FIGHT_RANGE, $a_s_AtPoint)
EndFunc

; Level 3 waypoint hook: rest the party (hidden Tremors ahead)
Func Msn_GtRest()
    If Msn_PartyReady($MSN_GT_REST_MS) Then Return True
    Return Not (Msn_ShouldStop() Or Msn_MissionDown())
EndFunc

; Holds the shrine against the waves till cleansed (next objective appears)
Func Msn_GtShrine()
    $g_s_MsnMAt = "the Shrine of the Raven Spirit"
    $g_f_MsnLeashX = $MSN_GT_SHRINE_X
    $g_f_MsnLeashY = $MSN_GT_SHRINE_Y
    $g_i_MsnLeashR = $MSN_GT_SHRINE_RANGE
    Local $l_h_Wait = TimerInit(), $l_b_Done = False
    While TimerDiff($l_h_Wait) < $MSN_GT_SHRINE_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_GtOver() Then ExitLoop
        If Msn_GtObjective($MSN_GT_QUEST, $MSN_GT_OBJ_CLEANSED) Then
            Msn_Log("The Shrine of the Raven Spirit is cleansed (" & Round(TimerDiff($l_h_Wait) / 1000) & " s).")
            $l_b_Done = True
            ExitLoop
        EndIf
        If Msn_FoesNear($MSN_GT_SHRINE_X, $MSN_GT_SHRINE_Y, $MSN_GT_SHRINE_RANGE) > 0 Or Msn_FoesToFight(600) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_GT_SHRINE_RANGE)
            ContinueLoop
        EndIf
        If Agent_GetDistanceToXY($MSN_GT_SHRINE_X, $MSN_GT_SHRINE_Y) > 250 Then
            Move($MSN_GT_SHRINE_X, $MSN_GT_SHRINE_Y, 0)
            Sleep(500)
            ContinueLoop
        EndIf
        Sleep(500)
    WEnd
    $g_i_MsnLeashR = 0
    If Not $l_b_Done And Not (Msn_ShouldStop() Or Msn_MissionDown()) Then Msn_Log("The shrine wasn't cleansed in " & Round($MSN_GT_SHRINE_MS / 60000) & " min.")
    Return $l_b_Done
EndFunc

; Walks to the way down and into the portal, sidestepping on retries. True once $a_i_Map has loaded.
Func Msn_GtDown(Const ByRef $a_a_Path, $a_s_Name, $a_i_Map, $a_f_InX, $a_f_InY)
    Local $l_i_Last = UBound($a_a_Path) - 1
    Msn_MissionWalk($a_a_Path, Msn_NearestPoint($a_a_Path, 0, $l_i_Last), $l_i_Last, $a_s_Name, $MSN_M_FIGHT_RANGE)
    If Map_GetMapID() = $a_i_Map Or Map_GetInstanceInfo("IsLoading") Then Return Msn_AtcAwaitMap($a_i_Map, 30000)
    If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
    ; Direction: path end through the recorded crossing point
    Local $l_f_DX = $a_f_InX - $a_a_Path[$l_i_Last][0], $l_f_DY = $a_f_InY - $a_a_Path[$l_i_Last][1]
    Local $l_f_Len = Sqrt($l_f_DX ^ 2 + $l_f_DY ^ 2)
    If $l_f_Len < 1 Then $l_f_Len = 1
    For $l_i_Try = 1 To $MSN_GT_TRIES
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        ; Sideways offset per try: 0, +150, -150, +300, -300
        Local $l_f_Side = Ceiling(($l_i_Try - 1) / 2) * 150 * (Mod($l_i_Try, 2) = 0 ? 1 : -1)
        For $l_i_Depth = 0 To 900 Step 300
            Local $l_f_TX = $a_f_InX + $l_f_DX / $l_f_Len * $l_i_Depth - $l_f_DY / $l_f_Len * $l_f_Side
            Local $l_f_TY = $a_f_InY + $l_f_DY / $l_f_Len * $l_i_Depth + $l_f_DX / $l_f_Len * $l_f_Side
            If $l_i_Depth = 0 Then
                Msn_Log("Into the way down at (" & Round($l_f_TX) & ", " & Round($l_f_TY) & "), where it was crossed (try " & $l_i_Try & " of " & $MSN_GT_TRIES & ").")
            Else
                Msn_Log("Not down yet — " & $l_i_Depth & " further in.")
            EndIf
            Local $l_h_Wait = TimerInit()
            While TimerDiff($l_h_Wait) < 8000
                If Msn_ShouldStop() Then Return False
                If Map_GetMapID() = $a_i_Map Or Map_GetInstanceInfo("IsLoading") Then
                    If Not Msn_AtcAwaitMap($a_i_Map, 30000) Then Return False
                    Sleep(1500)
                    Return True
                EndIf
                If Msn_MissionDown() Then Return False
                If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then
                    Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
                ElseIf Agent_GetDistanceToXY($l_f_TX, $l_f_TY) > 100 And Not Agent_GetAgentInfo(-2, "IsMoving") Then
                    Map_Move($l_f_TX, $l_f_TY)
                EndIf
                Sleep(250)
            WEnd
        Next
        Msn_WalkUpTo($a_a_Path[$l_i_Last][0], $a_a_Path[$l_i_Last][1], $l_i_Try)
    Next
    Msn_Log("Couldn't get down to the next level.")
    Return Map_GetMapID() = $a_i_Map
EndFunc

; Holds before the gate killing its Destroyers (~10); after 30 s with none (or 8 min), destroys the gate.
Func Msn_GtGate()
    $g_s_MsnMAt = "the Asura Undergate"
    If Msn_GtOver() Then Return True
    Msn_Log("At the Asura Undergate: killing its Destroyers as they come out, the gate left till they stop.")
    $g_f_MsnLeashX = $MSN_GT_HOLD_X
    $g_f_MsnLeashY = $MSN_GT_HOLD_Y
    $g_i_MsnLeashR = $MSN_GT_HOLD_RANGE
    Local $l_h_Wait = TimerInit(), $l_h_Quiet = TimerInit(), $l_i_Fights = 0
    While TimerDiff($l_h_Wait) < $MSN_GT_SPAWNS_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_GtOver() Then ExitLoop
        If Msn_FoesNear($MSN_GT_HOLD_X, $MSN_GT_HOLD_Y, $MSN_GT_HOLD_RANGE) - Msn_GtGateUp() > 0 Or Msn_FoesToFight(600) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_GT_HOLD_RANGE)
            $l_i_Fights += 1
            $l_h_Quiet = TimerInit()
            ContinueLoop
        EndIf
        If TimerDiff($l_h_Quiet) > $MSN_GT_SPAWNS_QUIET_MS Then
            Msn_Log("No Destroyer out of the gate for " & Round($MSN_GT_SPAWNS_QUIET_MS / 1000) & " s (" & $l_i_Fights & " fights) — destroying it.")
            ExitLoop
        EndIf
        If Agent_GetDistanceToXY($MSN_GT_HOLD_X, $MSN_GT_HOLD_Y) > 250 Then
            Move($MSN_GT_HOLD_X, $MSN_GT_HOLD_Y, 0)
            Sleep(500)
            ContinueLoop
        EndIf
        Sleep(500)
    WEnd
    $g_i_MsnLeashR = 0
    If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
    If TimerDiff($l_h_Wait) >= $MSN_GT_SPAWNS_MS Then Msn_Log("Destroyers still coming after " & Round($MSN_GT_SPAWNS_MS / 60000) & " min — going for the gate anyway.")
    Local $l_a_None[0]
    $g_a_Vanquisher_IgnoreModels = $l_a_None
    Local $l_a_Gate[1] = [$MSN_GT_GATE]
    $g_a_MsnPriorityModels = $l_a_Gate
    Msn_KillBoss($MSN_GT_GATE, $MSN_GT_GATE_X, $MSN_GT_GATE_Y, "the Asura Undergate", $MSN_GT_L3, 5 * 60000)
    Return Msn_GtOver() Or (Msn_LivingModel($MSN_GT_GATE) = 0 And Not Msn_PartyWiped())
EndFunc

; 1 while the gate stands in hold range (subtracted from the foe count), else 0
Func Msn_GtGateUp()
    Local $l_i_Gate = Msn_LivingModel($MSN_GT_GATE)
    If $l_i_Gate = 0 Then Return 0
    Return ComputeDistance($MSN_GT_HOLD_X, $MSN_GT_HOLD_Y, Agent_GetAgentInfo($l_i_Gate, "X"), Agent_GetAgentInfo($l_i_Gate, "Y")) <= $MSN_GT_HOLD_RANGE ? 1 : 0
EndFunc

; Waits for the quest to end after the gate dies (cinematic, then back to Olafstead). True once done.
Func Msn_GtFinish()
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 60000 And Quest_GetQuestInfo($MSN_GT_QUEST, "HasQuest") And Map_GetMapID() = $MSN_GT_L3 And Not Game_GetGameInfo("IsCinematic")
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_LivingModel($MSN_GT_GATE) <> 0 Then
            Msn_KillBoss($MSN_GT_GATE, $MSN_GT_GATE_X, $MSN_GT_GATE_Y, "the Asura Undergate", $MSN_GT_L3, 3 * 60000)
            ContinueLoop
        EndIf
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        Sleep(500)
    WEnd
    If Quest_GetQuestInfo($MSN_GT_QUEST, "HasQuest") And Map_GetMapID() = $MSN_GT_L3 And Not Game_GetGameInfo("IsCinematic") Then
        Msn_Log("The Asura Undergate's not destroyed, or the quest didn't end.")
        Return False
    EndIf
    Msn_Log("A Gate Too Far is done.")
    ; Cinematic (map 694), then back to Olafstead
    $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 45000 And Not (Map_GetInstanceInfo("IsOutpost") And Not Map_GetInstanceInfo("IsLoading"))
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        Sleep(1000)
    WEnd
    If Not Map_GetInstanceInfo("IsOutpost") Then Msn_AtcMapOut()
    Return True
EndFunc

; Quest over (done, or moved out of the shrine)
Func Msn_GtOver()
    Local $l_i_Map = Map_GetMapID()
    Return Not Quest_GetQuestInfo($MSN_GT_QUEST, "HasQuest") Or Game_GetGameInfo("IsCinematic") Or ($l_i_Map <> $MSN_GT_L1 And $l_i_Map <> $MSN_GT_L2 And $l_i_Map <> $MSN_GT_L3)
EndFunc

; A step failed: True only if the quest got done anyway
Func Msn_GtEnded()
    If Msn_ShouldStop() Or Msn_PartyWiped() Then Return False
    If Not Quest_GetQuestInfo($MSN_GT_QUEST, "HasQuest") Or Game_GetGameInfo("IsCinematic") Then Return Msn_GtFinish()
    Return False
EndFunc
