#include-once

; Dasha Vestibule (Zaishen Mission). Lock of Ahdashim enters (0x81, 0x84); Margrid required, Goren must survive.
; Every fight: stop as soon as a foe is in range and let them come (keeps us short of the corridor traps); no hero
; flags; Ruby Djinn first.
; - Trial of Eternity: guardians in the recorded order; the Ruby of Ahdashim drops the Ruby Key (bonus).
; - Trial of Divinity: Diamond Key, six riddles (right answer always 0x85), Diamond chest.
; - Trial of Wisdom: kill the Thunders first (Quake destroys a carried key), Crystal Keys to Pedestals 35 and 6,
;   Sapphire Key, Ruby chest.
; - Sapphire chest back in Eternity. Each chest: gather the party first; three Djinn pop up on opening.
; - Bosses: Kormab, Hajok, Shakor, each creep-pulled alone, heroes spread. The third's death ends the mission.

Global Const $MSN_DV_MAP = 434 ; outpost and mission
Global Const $MSN_DV_ATTEMPTS = 2
Global Const $MSN_DV_LOCK = 4646, $MSN_DV_LOCK_X = -401, $MSN_DV_LOCK_Y = -19250 ; in the outpost (0x81, 0x84)
Global Const $MSN_DV_ENTER_TRIES = 4
Global Const $MSN_DV_OBJ_ETERNITY = 556, $MSN_DV_OBJ_DIVINITY = 557, $MSN_DV_OBJ_WISDOM = 558, $MSN_DV_OBJ_TREASURES = 563
Global Const $MSN_DV_GOREN = 4486
Global Const $MSN_DV_GUARDIAN = 4646 ; Eternal and Divine Guardians alike
Global Const $MSN_DV_RIGHT_ANSWER = 0x85
Global Const $g_a_MsnDvRiddles[6][2] = [[-10389, -10003], [-10391, -9693], [-10382, -9396], [-10385, -9110], [-10385, -8840], [-10375, -8543]]
Global Const $MSN_DV_THUNDER = 4645
Global Const $MSN_DV_KORMAB = 4651, $MSN_DV_HAJOK = 4652, $MSN_DV_SHAKOR = 4653
; Each key always drops from its own boss (Ruby/Diamond/Sapphire of Ahdashim), but they patrol: a run's Ruby of Ahdashim
; walked into the Trial of Eternity fight and died 3300 from where it died in the recording. So the boss is hunted
; wherever it is in sight; these spots (where each died in the recording) are only for when it isn't.
Global Const $MSN_DV_RUBYKEY_X = 2862, $MSN_DV_RUBYKEY_Y = -7029
Global Const $MSN_DV_DIAMONDKEY_X = -8898, $MSN_DV_DIAMONDKEY_Y = -11370
Global Const $MSN_DV_SAPPHIREKEY_X = 13096, $MSN_DV_SAPPHIREKEY_Y = -8733
Global Const $MSN_DV_RUBYKEY = 19177, $MSN_DV_DIAMONDKEY = 19175, $MSN_DV_SAPPHIREKEY = 19176 ; item models
Global Const $MSN_DV_RUBYBOSS = 4721, $MSN_DV_DIAMONDBOSS = 4722, $MSN_DV_SAPPHIREBOSS = 4724 ; their carriers
Global Const $MSN_DV_KEY_SIGHT = 5000, $MSN_DV_KEY_MS = 4 * 60000
; Chest gadget ids and spots
Global Const $MSN_DV_DIAMOND_CHEST = 7174, $MSN_DV_RUBY_CHEST = 7176, $MSN_DV_SAPPHIRE_CHEST = 7175
Global Const $MSN_DV_DIAMOND_X = -6562, $MSN_DV_DIAMOND_Y = -6561, $MSN_DV_RUBY_X = 14637, $MSN_DV_RUBY_Y = -5254
Global Const $MSN_DV_SAPPHIRE_X = -1007, $MSN_DV_SAPPHIRE_Y = -8907
Global Const $MSN_DV_CHEST_TRIES = 4
Global Const $MSN_DV_GATHER = 700, $MSN_DV_GATHER_MS = 30000 ; heroes this near before a chest is opened
; Crystal Keys lie by the Thunders' spot; Pedestal 35, then 6
Global Const $MSN_DV_CRYSTAL_X = 13450, $MSN_DV_CRYSTAL_Y = -10300, $MSN_DV_CRYSTAL_R = 1500
Global Const $MSN_DV_CRYSTAL_KEY = 15538, $MSN_DV_TREASURE = 19178 ; item models: only these are picked up
Global Const $g_a_MsnDvPedestals[2][4] = [[6005, 14143, -9503, 35], [6000, 13009, -8892, 6]]
Global Const $MSN_DV_PUZZLE_TRIES = 3
; Fight leash from where it started
Global Const $MSN_DV_HOLD_R = 500
; Corridor traps (timer traps sticking into the path; Goren died in the Wisdom ones): centre X, Y, then a safe spot on
; each side to fight from (the nearer one's used). Wisdom is estimated from where Goren died; Divinity is the two traps
; in its long hallway, at -892, -11517 and -1644, -11776
Global Const $MSN_DV_TRAP_NEAR = 1300 ; a fight starting this near the traps is pulled back to a safe spot first
Global Const $MSN_DV_TRAP_PULLS = 3 ; pulls that bring nothing before the foes by the traps are fought where they are
Global $g_i_MsnDvTrapPulls = 0, $g_b_MsnDvTrapsOff = False
Global Const $g_a_MsnDvTraps[2][6] = [ _
        [3450, -11850, 2484, -13353, 4811, -11769], _   ; Trial of Wisdom, first turn (water)
        [-1270, -11650, -55, -12061, -3055, -11602]]    ; Trial of Divinity, long hallway (both traps)
Global Const $MSN_DV_STEP = 250 ; boss-room creep step
Global Const $MSN_DV_BOSS_MS = 5 * 60000
; The recorded path (~500 apart), in stretches between the stops
Global Const $g_a_MsnDvEntrance[24][2] = [[1426, -18887], [968, -18611], [469, -18578], [10, -18373], [-156, -17890], [-139, -17387], _
        [-51, -16882], [-33, -16378], [12, -15880], [-407, -16171], [-756, -16567], [-493, -16117], _
        [-351, -15634], [-264, -15140], [192, -14877], [679, -14758], [1140, -14550], [1119, -14038], _
        [1218, -13516], [1232, -13012], [1223, -12510], [1208, -11982], [1204, -11465], [1205, -11102]]
Global Const $g_a_MsnDvEternity[17][2] = [[1205, -11102], [1226, -10577], [1165, -10079], [658, -9943], [283, -9605], [-95, -9231], _
        [-559, -8978], [-668, -8475], [-548, -7989], [-346, -7514], [91, -7262], [587, -7100], _
        [1128, -7105], [1629, -7141], [2153, -7101], [2652, -7051], [2694, -7046]]
Global Const $g_a_MsnDvEthers[3][2] = [[2694, -7046], [3208, -7126], [3291, -7326]]
Global Const $g_a_MsnDvDivinity[50][2] = [[3291, -7326], [3323, -7847], [3308, -8379], [3145, -8890], [2808, -9269], [2437, -9620], _
        [2065, -9971], [1694, -10322], [1332, -10715], [1181, -11230], [1193, -11748], [1204, -12251], _
        [1207, -12755], [1203, -13255], [1211, -13757], [1187, -14301], [910, -14748], [389, -14783], _
        [-33, -14509], [-7, -14008], [3, -13489], [5, -12985], [-52, -12485], [-104, -11976], _
        [-498, -11658], [-1008, -11656], [-1524, -11639], [-2036, -11621], [-2546, -11604], [-3055, -11602], _
        [-3565, -11555], [-4083, -11690], [-4586, -11706], [-5069, -11547], [-5293, -11082], [-5125, -10575], _
        [-5068, -11088], [-5440, -10738], [-5528, -10244], [-5626, -9751], [-5950, -9322], [-6480, -9271], _
        [-6983, -9366], [-7449, -9615], [-7860, -9908], [-8188, -10315], [-8206, -10851], [-8206, -11381], _
        [-8739, -11442], [-8781, -11444]]
Global Const $g_a_MsnDvToRiddles[5][2] = [[-8781, -11444], [-9301, -11486], [-9802, -11528], [-10213, -11216], [-10156, -10793]]
Global Const $g_a_MsnDvDiamondChest[10][2] = [[-10254, -8643], [-9963, -8234], [-9531, -7905], [-9027, -7787], [-8528, -7722], [-8029, -7657], _
        [-7522, -7591], [-7082, -7324], [-6781, -6882], [-6612, -6634]]
Global Const $g_a_MsnDvWisdom[68][2] = [[-6612, -6634], [-6849, -7101], [-7106, -7554], [-7557, -7773], [-8090, -7816], [-8590, -7859], _
        [-9131, -7860], [-9631, -8055], [-9668, -8554], [-9638, -9055], [-9236, -9357], [-8730, -9348], _
        [-8213, -9337], [-7670, -9327], [-7165, -9317], [-6627, -9291], [-6095, -9340], [-5675, -9623], _
        [-5454, -10105], [-5286, -10585], [-5118, -11065], [-4949, -11545], [-4469, -11742], [-3968, -11704], _
        [-3457, -11682], [-2955, -11685], [-2451, -11689], [-1949, -11693], [-1446, -11697], [-943, -11701], _
        [-407, -11676], [-55, -12061], [14, -12590], [-23, -13123], [34, -13662], [66, -14165], _
        [170, -14658], [670, -14682], [1174, -14716], [1689, -14760], [2216, -14774], [2521, -14356], _
        [2502, -13853], [2484, -13353], [2508, -12851], [2454, -12321], [2796, -11948], [3303, -11825], _
        [3806, -11813], [4310, -11806], [4811, -11769], [5183, -11434], [5474, -10984], [5913, -10743], _
        [6119, -10270], [6616, -10208], [7117, -10158], [7620, -10059], [8120, -9993], [8634, -10042], _
        [9125, -9896], [9628, -9887], [10131, -9933], [10637, -9998], [11072, -10250], [11514, -10488], _
        [11944, -10751], [11997, -10786]]
Global Const $g_a_MsnDvThunders[6][2] = [[11997, -10786], [12504, -10883], [12881, -10496], [13175, -10072], [13652, -9910], [14094, -10068]]
Global Const $g_a_MsnDvRubyChest[10][2] = [[13008, -9039], [12778, -8588], [13158, -8212], [13461, -7767], [13674, -7312], [13894, -6862], _
        [14106, -6403], [14318, -5945], [14541, -5462], [14579, -5379]]
Global Const $g_a_MsnDvSapphireChest[55][2] = [[14579, -5379], [14617, -5908], [14554, -6437], [14455, -6931], [14348, -7420], [14241, -7912], _
        [14075, -8423], [13821, -8863], [13569, -9299], [13318, -9733], [13065, -10171], [12813, -10607], _
        [12485, -10991], [12004, -11165], [11583, -10833], [11184, -10527], [10786, -10221], [10387, -9915], _
        [9919, -9690], [9408, -9774], [8918, -9881], [8427, -9989], [7937, -10096], [7445, -10204], _
        [6953, -10308], [6437, -10386], [6027, -10680], [5608, -10981], [5201, -11274], [4795, -11571], _
        [4318, -11798], [3801, -11842], [3300, -11848], [2782, -11947], [2615, -12419], [2495, -12913], _
        [2451, -13414], [2401, -13915], [2320, -14411], [2026, -14833], [1537, -14716], [1143, -14379], _
        [1138, -13838], [1163, -13335], [1187, -12835], [1213, -12323], [1169, -11822], [1064, -11329], _
        [940, -10841], [704, -10395], [408, -9949], [65, -9570], [-361, -9253], [-808, -9013], _
        [-918, -8954]]
Global Const $g_a_MsnDvBosses[11][2] = [[-918, -8954], [-751, -8449], [-534, -7997], [-304, -7550], [98, -7214], [603, -7036], _
        [1089, -6908], [1466, -6575], [1507, -6054], [1483, -5553], [1568, -5408]]

; True once the mission is completed
Func Msn_RunDashaVestibule()
    If Not Msn_TravelInto($MSN_DV_MAP, "Dasha Vestibule") Then Return False
    If Not Msn_SetMissionMode() Then Return False

    For $l_i_Attempt = 1 To Msn_Attempts($MSN_DV_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_DV_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        Msn_Log("Entering Dasha Vestibule (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_DV_ATTEMPTS) & ").")
        Msn_Log("Waiting 3 s for the outpost to settle.")
        Sleep(3000)
        If Not Msn_DvEnter() Then
            Msn_Log("Didn't get into the mission.")
            Return False
        EndIf
        Sleep(2000)
        If Msn_DvMission() Then Return True
        If Msn_ShouldStop() Then Return False
        Msn_LeaveMission($MSN_DV_MAP)
    Next
    Return False
EndFunc

; Enters via the Lock of Ahdashim (0x81, 0x84), retried till the mission loads
Func Msn_DvEnter()
    For $l_i_Try = 1 To $MSN_DV_ENTER_TRIES
        If $l_i_Try > 1 Then Msn_Log("The Lock of Ahdashim didn't take us in — up to it and asking again (try " & $l_i_Try & " of " & $MSN_DV_ENTER_TRIES & ").")
        If Msn_EnterByNpc($MSN_DV_LOCK, $MSN_DV_LOCK_X, $MSN_DV_LOCK_Y, "the Lock of Ahdashim") Then Return True
        If Msn_ShouldStop() Or Not Core_IsIngame() Then Return False
        Local $l_h_Load = TimerInit()
        While Map_GetInstanceInfo("IsLoading") And TimerDiff($l_h_Load) < 60000
            If Msn_ShouldStop() Then Return False
            Sleep(500)
        WEnd
        If Map_GetInstanceInfo("IsExplorable") Then Return True
        If Not Msn_OutpostSettled($MSN_DV_MAP, 15000) Then
            Msn_Log("Not in a settled outpost to ask the Lock of Ahdashim again.")
            Return False
        EndIf
    Next
    Return False
EndFunc

; True once the mission has ended.
Func Msn_DvMission()
    Msn_MissionStart()
    $g_i_MsnDvTrapPulls = 0
    $g_b_MsnDvTrapsOff = False
    Local $l_a_Ruby[2] = [4721, 4723] ; Ruby Djinn, Ruby of Ahdashim
    $g_a_MsnPriorityModels = $l_a_Ruby
    $g_s_MsnFightHook = "Msn_DvFight"
    Local $l_b_Done = Msn_DvSteps()
    $g_s_MsnFightHook = ""
    $g_i_MsnLeashR = 0
    Msn_FormHold(False)
    $g_b_Vanquisher_TransitOnly = False
    If Not $l_b_Done And Msn_PartyWiped() Then Msn_Log("The party died — the mission failed.")
    Return $l_b_Done
EndFunc

Func Msn_DvSteps()
    ; Trial of Eternity
    If Not Msn_DvWalk($g_a_MsnDvEntrance, "Entrance hall") Then Return Msn_DvEnded()
    If Not Msn_DvWalk($g_a_MsnDvEternity, "Trial of Eternity") Then Return Msn_DvEnded()
    If Not Msn_DvTrial($MSN_DV_OBJ_ETERNITY, "Trial of Eternity", $MSN_DV_GUARDIAN, 1200, -9000, 3500, "Eternal Guardian") Then Return Msn_DvEnded()
    If Not Msn_DvKey($MSN_DV_RUBYKEY, $MSN_DV_RUBYBOSS, $MSN_DV_RUBYKEY_X, $MSN_DV_RUBYKEY_Y, "Ruby Key") Then Return Msn_DvEnded()
    If Not Msn_DvWalk($g_a_MsnDvEthers, "Trial of Eternity") Then Return Msn_DvEnded()
    ; Trial of Divinity
    If Not Msn_DvWalk($g_a_MsnDvDivinity, "Trial of Divinity") Then Return Msn_DvEnded()
    If Not Msn_DvKey($MSN_DV_DIAMONDKEY, $MSN_DV_DIAMONDBOSS, $MSN_DV_DIAMONDKEY_X, $MSN_DV_DIAMONDKEY_Y, "Diamond Key") Then Return Msn_DvEnded()
    If Not Msn_DvWalk($g_a_MsnDvToRiddles, "Trial of Divinity") Then Return Msn_DvEnded()
    If Not Msn_DvRiddles() Then Return Msn_DvEnded()
    If Not Msn_DvWalk($g_a_MsnDvDiamondChest, "Diamond chest") Then Return Msn_DvEnded()
    If Not Msn_DvChest($MSN_DV_DIAMONDKEY, $MSN_DV_DIAMOND_CHEST, $MSN_DV_DIAMOND_X, $MSN_DV_DIAMOND_Y, "the Diamond chest") Then Return Msn_DvEnded()
    ; Trial of Wisdom
    If Not Msn_DvWalk($g_a_MsnDvWisdom, "Trial of Wisdom") Then Return Msn_DvEnded()
    If Not Msn_DvWalk($g_a_MsnDvThunders, "Trial of Wisdom") Then Return Msn_DvEnded()
    If Not Msn_DvPuzzle() Then Return Msn_DvEnded()
    If Not Msn_DvKey($MSN_DV_SAPPHIREKEY, $MSN_DV_SAPPHIREBOSS, $MSN_DV_SAPPHIREKEY_X, $MSN_DV_SAPPHIREKEY_Y, "Sapphire Key") Then Return Msn_DvEnded()
    If Not Msn_DvWalk($g_a_MsnDvRubyChest, "Ruby chest") Then Return Msn_DvEnded()
    If Not Msn_DvChest($MSN_DV_RUBYKEY, $MSN_DV_RUBY_CHEST, $MSN_DV_RUBY_X, $MSN_DV_RUBY_Y, "the Ruby chest") Then Return Msn_DvEnded()
    ; The last treasure, then the bosses
    If Not Msn_DvWalk($g_a_MsnDvSapphireChest, "Sapphire chest") Then Return Msn_DvEnded()
    If Not Msn_DvChest($MSN_DV_SAPPHIREKEY, $MSN_DV_SAPPHIRE_CHEST, $MSN_DV_SAPPHIRE_X, $MSN_DV_SAPPHIRE_Y, "the Sapphire chest") Then Return Msn_DvEnded()
    If Not Msn_DvBosses() Then Return Msn_DvEnded()
    Return Msn_AwaitMissionEnd() Or Msn_DvEnded()
EndFunc

Func Msn_DvWalk(Const ByRef $a_a_Path, $a_s_Name)
    Return Msn_MissionWalk($a_a_Path, 0, UBound($a_a_Path) - 1, $a_s_Name, $MSN_M_FIGHT_RANGE)
EndFunc

Func Msn_DvGoTo($a_f_X, $a_f_Y, $a_s_Name)
    Local $l_a_Spot[1][2] = [[$a_f_X, $a_f_Y]]
    Return Msn_MissionWalk($l_a_Spot, 0, 0, $a_s_Name, $MSN_M_FIGHT_RANGE)
EndFunc

; Fight hook: leashed to where it started, so we don't walk into the next group or the corridor traps
Func Msn_DvFight($a_f_X, $a_f_Y, $a_i_Range)
    Msn_DvAwayFromTraps()
    $g_f_MsnLeashX = Agent_GetAgentInfo(-2, "X")
    $g_f_MsnLeashY = Agent_GetAgentInfo(-2, "Y")
    $g_i_MsnLeashR = $MSN_DV_HOLD_R
    $g_s_MsnFightHook = ""
    Msn_MissionFight($a_f_X, $a_f_Y, $a_i_Range)
    $g_s_MsnFightHook = "Msn_DvFight"
    $g_i_MsnLeashR = 0
EndFunc

; A fight starting near a trap turn: back to the nearer safe spot first, so the foes follow us out of the traps
; (wiki: pull the Djinn away from the traps; Goren stood in one and died)
Func Msn_DvAwayFromTraps()
    ; Fighting them where they stand only till that lot's dead
    If $g_b_MsnDvTrapsOff And Msn_FoesToFight(2500) = 0 Then $g_b_MsnDvTrapsOff = False
    If $g_b_MsnDvTrapsOff Then Return
    For $l_i_Trap = 0 To UBound($g_a_MsnDvTraps) - 1
        If Agent_GetDistanceToXY($g_a_MsnDvTraps[$l_i_Trap][0], $g_a_MsnDvTraps[$l_i_Trap][1]) > $MSN_DV_TRAP_NEAR Then ContinueLoop
        Local $l_f_X = $g_a_MsnDvTraps[$l_i_Trap][2], $l_f_Y = $g_a_MsnDvTraps[$l_i_Trap][3]
        If Agent_GetDistanceToXY($g_a_MsnDvTraps[$l_i_Trap][4], $g_a_MsnDvTraps[$l_i_Trap][5]) < Agent_GetDistanceToXY($l_f_X, $l_f_Y) Then
            $l_f_X = $g_a_MsnDvTraps[$l_i_Trap][4]
            $l_f_Y = $g_a_MsnDvTraps[$l_i_Trap][5]
        EndIf
        If Agent_GetDistanceToXY($l_f_X, $l_f_Y) > 300 Then
            Msn_Log("Foes by the corridor traps — pulling them back to " & Round($l_f_X) & ", " & Round($l_f_Y) & ".")
            Msn_WalkUpTo($l_f_X, $l_f_Y)
        EndIf
        ; They have to notice us to follow (backing off before they did had the bot walking up and back forever): a
        ; moment for them to come, else out toward the nearest till one does, and back. After $MSN_DV_TRAP_PULLS that
        ; bring nothing, they're fought where they are.
        If Msn_DvComeTo($l_f_X, $l_f_Y, 6000) Then
            $g_i_MsnDvTrapPulls = 0
            Return
        EndIf
        If $g_i_MsnDvTrapPulls >= $MSN_DV_TRAP_PULLS Then
            Msn_Log("The foes by the traps won't come out after " & $g_i_MsnDvTrapPulls & " pulls — fighting them where they are.")
            $g_i_MsnDvTrapPulls = 0
            $g_b_MsnDvTrapsOff = True
            Return
        EndIf
        $g_i_MsnDvTrapPulls += 1
        Local $l_i_Foe = Msn_DsFoeNear(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), 2500)
        If $l_i_Foe = 0 Then Return
        Msn_Log("Out toward the foes by the traps till they notice (pull " & $g_i_MsnDvTrapPulls & " of " & $MSN_DV_TRAP_PULLS & ").")
        Local $l_h_Out = TimerInit()
        While TimerDiff($l_h_Out) < 15000 And Msn_FoesToFight(1000) = 0
            If Msn_ShouldStop() Or Msn_MissionDown() Then Return
            If Agent_GetAgentPtr($l_i_Foe) = 0 Or Agent_GetAgentInfo($l_i_Foe, "IsDead") Then ExitLoop
            Move(Agent_GetAgentInfo($l_i_Foe, "X"), Agent_GetAgentInfo($l_i_Foe, "Y"), 0)
            Sleep(250)
        WEnd
        Msn_WalkUpTo($l_f_X, $l_f_Y)
        If Msn_DvComeTo($l_f_X, $l_f_Y, 6000) Then $g_i_MsnDvTrapPulls = 0
        Return
    Next
EndFunc

; Waits at (X, Y) up to $a_i_Ms for a foe to come within fight range. True if one did.
Func Msn_DvComeTo($a_f_X, $a_f_Y, $a_i_Ms)
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $a_i_Ms
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Return True
        Sleep(250)
    WEnd
    Return False
EndFunc

; Agent of the living foe with this model nearest (X, Y) within range, or 0
Func Msn_DvFoeModel($a_i_Model, $a_f_X, $a_f_Y, $a_f_Range)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_p_Best = 0, $l_f_Best = $a_f_Range
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber") <> $a_i_Model Or Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        Local $l_f_Dist = ComputeDistance($a_f_X, $a_f_Y, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y"))
        If $l_f_Dist >= $l_f_Best Then ContinueLoop
        $l_f_Best = $l_f_Dist
        $l_p_Best = $l_a_Agents[$l_i_Idx]
    Next
    Return $l_p_Best
EndFunc

; Kills every living foe of this model within $a_f_R of (X, Y), up to 4 min. True once none is left.
Func Msn_DvKillAll($a_i_Model, $a_f_X, $a_f_Y, $a_f_R, $a_s_Foe)
    Local $l_h_Kill = TimerInit()
    While TimerDiff($l_h_Kill) < 240000
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_DvEnded() Then Return False
        Local $l_p_Foe = Msn_DvFoeModel($a_i_Model, $a_f_X, $a_f_Y, $a_f_R)
        If $l_p_Foe = 0 Then Return True
        Msn_Log("A " & $a_s_Foe & " is left at (" & Round(Agent_GetAgentInfo($l_p_Foe, "X")) & ", " & Round(Agent_GetAgentInfo($l_p_Foe, "Y")) & ") — going to it.")
        If Not Msn_DvGoTo(Agent_GetAgentInfo($l_p_Foe, "X"), Agent_GetAgentInfo($l_p_Foe, "Y"), $a_s_Foe) Then Return False
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Msn_DvFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_M_FIGHT_RANGE)
    WEnd
    Msn_Log("Still a " & $a_s_Foe & " left after 4 min.")
    Return False
EndFunc

; Kill-objective trial: kill the model's foes, wait for the objective, up to 3 rounds. True once done.
Func Msn_DvTrial($a_i_Obj, $a_s_Name, $a_i_Model, $a_f_X, $a_f_Y, $a_f_R, $a_s_Foe)
    For $l_i_Round = 1 To 3
        If Msn_KcObjDone($a_i_Obj) = 1 Then
            Msn_Log($a_s_Name & " done.")
            Return True
        EndIf
        If $l_i_Round > 1 Then Msn_Log($a_s_Name & " is not done yet — looking for what is left (round " & $l_i_Round & " of 3).")
        If Not Msn_DvKillAll($a_i_Model, $a_f_X, $a_f_Y, $a_f_R, $a_s_Foe) And (Msn_ShouldStop() Or Msn_MissionDown() Or Msn_DvEnded()) Then Return False
        Local $l_h_Wait = TimerInit()
        While TimerDiff($l_h_Wait) < 10000 And Msn_KcObjDone($a_i_Obj) <> 1
            Sleep(250)
        WEnd
    Next
    If Msn_KcObjDone($a_i_Obj) = 1 Then Return True
    Msn_Log($a_s_Name & " still is not done.")
    Return False
EndFunc

; Items on the ground within range of (X, Y): agent ids, nearest first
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

; Items of model $a_i_Model on the ground within range of (X, Y): item agent ids
Func Msn_DvModelItemsNear($a_f_X, $a_f_Y, $a_f_Range, $a_i_Model)
    Local $l_a_Out[0]
    Local $l_a_Items = Msn_DvItemsNear($a_f_X, $a_f_Y, $a_f_Range)
    For $l_i_Idx = 0 To UBound($l_a_Items) - 1
        If Item_GetItemInfoByAgentID($l_a_Items[$l_i_Idx], "ModelID") = $a_i_Model Then _ArrayAdd($l_a_Out, $l_a_Items[$l_i_Idx])
    Next
    Return $l_a_Out
EndFunc

; Picks up an item, verified by it leaving the ground (3 tries)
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

; Verified by the key (model $a_i_Model) being in the bags, up to $MSN_DV_KEY_MS. Each turn, the first of: the key on
; the ground in sight, walked to and picked up; its boss ($a_i_Boss) alive in sight, gone after wherever it's patrolled
; to and killed; else to where it died in the recording ($a_f_X, $a_f_Y) to look again.
Func Msn_DvKey($a_i_Model, $a_i_Boss, $a_f_X, $a_f_Y, $a_s_Key)
    $g_s_MsnMAt = "the " & $a_s_Key
    Local $l_h_Key = TimerInit(), $l_s_Said = ""
    While TimerDiff($l_h_Key) < $MSN_DV_KEY_MS
        If GetItemCountByModelID($a_i_Model) > 0 Then
            Msn_Log("Got the " & $a_s_Key & ".")
            Return True
        EndIf
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_DvEnded() Then Return False
        Local $l_i_Key = Msn_EgmGroundItem($a_i_Model, 0, $MSN_DV_KEY_SIGHT)
        If $l_i_Key <> 0 Then
            Local $l_f_KX = Agent_GetAgentInfo($l_i_Key, "X"), $l_f_KY = Agent_GetAgentInfo($l_i_Key, "Y")
            If $l_s_Said <> "key" Then Msn_Log("The " & $a_s_Key & " is on the ground at (" & Round($l_f_KX) & ", " & Round($l_f_KY) & "), " & _
                    Round(Agent_GetDistance($l_i_Key)) & " away — picking it up.")
            $l_s_Said = "key"
            If Agent_GetDistance($l_i_Key) > 150 And Not Msn_DvGoTo($l_f_KX, $l_f_KY, "the " & $a_s_Key) Then Return Msn_DvEnded()
            Msn_DvPickUp($l_i_Key)
            Sleep(500)
            ContinueLoop
        EndIf
        Local $l_p_Boss = Msn_LivingModel($a_i_Boss)
        If $l_p_Boss <> 0 And Agent_GetDistance($l_p_Boss) <= $MSN_DV_KEY_SIGHT Then
            Local $l_f_BX = Agent_GetAgentInfo($l_p_Boss, "X"), $l_f_BY = Agent_GetAgentInfo($l_p_Boss, "Y")
            If $l_s_Said <> "boss" Then Msn_Log("The " & $a_s_Key & "'s carrier is at (" & Round($l_f_BX) & ", " & Round($l_f_BY) & "), " & _
                    Round(Agent_GetDistance($l_p_Boss)) & " away — after it.")
            $l_s_Said = "boss"
            If Not Msn_DvGoTo($l_f_BX, $l_f_BY, "the " & $a_s_Key & "'s carrier") Then Return Msn_DvEnded()
            ContinueLoop
        EndIf
        If $l_s_Said <> "spot" Then Msn_Log("Neither the " & $a_s_Key & " nor its carrier in sight — to where it fell in the recording.")
        $l_s_Said = "spot"
        If Not Msn_DvGoTo($a_f_X, $a_f_Y, "the " & $a_s_Key) Then Return Msn_DvEnded()
        Sleep(2000)
    WEnd
    If GetItemCountByModelID($a_i_Model) > 0 Then
        Msn_Log("Got the " & $a_s_Key & ".")
        Return True
    EndIf
    Msn_Log("No " & $a_s_Key & " in " & Round($MSN_DV_KEY_MS / 60000) & " min — on without it (its chest and the bonus are lost).")
    Return True
EndFunc

; Any of the three keys we don't hold that's lying in sight: walked to and picked up. A carrier can die well after its
; key's step (a run's Sapphire Key fell in the Ruby chest's fight, after the key step had gone on).
Func Msn_DvKeysInSight()
    Local $l_a_Keys[3][2] = [[$MSN_DV_RUBYKEY, "Ruby Key"], [$MSN_DV_DIAMONDKEY, "Diamond Key"], [$MSN_DV_SAPPHIREKEY, "Sapphire Key"]]
    For $l_i_K = 0 To 2
        For $l_i_Try = 1 To 2
            If GetItemCountByModelID($l_a_Keys[$l_i_K][0]) > 0 Then ExitLoop
            If Msn_ShouldStop() Or Msn_MissionDown() Then Return
            Local $l_i_Key = Msn_EgmGroundItem($l_a_Keys[$l_i_K][0], 0, $MSN_DV_KEY_SIGHT)
            If $l_i_Key = 0 Then ExitLoop
            Local $l_f_KX = Agent_GetAgentInfo($l_i_Key, "X"), $l_f_KY = Agent_GetAgentInfo($l_i_Key, "Y")
            Msn_Log("The " & $l_a_Keys[$l_i_K][1] & " is on the ground at (" & Round($l_f_KX) & ", " & Round($l_f_KY) & ") — picking it up.")
            If Agent_GetDistance($l_i_Key) > 150 And Not Msn_DvGoTo($l_f_KX, $l_f_KY, "the " & $l_a_Keys[$l_i_K][1]) Then Return
            Msn_DvPickUp($l_i_Key)
            Sleep(500)
            If GetItemCountByModelID($l_a_Keys[$l_i_K][0]) > 0 Then Msn_Log("Got the " & $l_a_Keys[$l_i_K][1] & ".")
        Next
    Next
EndFunc

; ---- Trial of Divinity ----

; Answers the six Divine Guardians (0x85), up to 3 rounds; foes (wrong answers spawn some) fought first.
Func Msn_DvRiddles()
    For $l_i_Round = 1 To 3
        If Msn_KcObjDone($MSN_DV_OBJ_DIVINITY) = 1 Then Return True
        If $l_i_Round > 1 Then Msn_Log("The Trial of Divinity isn't done — asking the Divine Guardians again (round " & $l_i_Round & " of 3).")
        For $l_i_G = 0 To UBound($g_a_MsnDvRiddles) - 1
            If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_DvEnded() Then Return False
            If Msn_KcObjDone($MSN_DV_OBJ_DIVINITY) = 1 Then ExitLoop
            While Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0
                If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
                Msn_DvFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_M_FIGHT_RANGE)
            WEnd
            $g_s_MsnMAt = "Divine Guardian " & ($l_i_G + 1)
            Msn_TalkToNpc($MSN_DV_GUARDIAN, $g_a_MsnDvRiddles[$l_i_G][0], $g_a_MsnDvRiddles[$l_i_G][1], "Divine Guardian " & ($l_i_G + 1))
            Sleep(1000)
            Ui_Dialog($MSN_DV_RIGHT_ANSWER)
            Sleep(1500)
        Next
        Local $l_h_Wait = TimerInit()
        While TimerDiff($l_h_Wait) < 5000 And Msn_KcObjDone($MSN_DV_OBJ_DIVINITY) <> 1
            Sleep(250)
        WEnd
    Next
    If Msn_KcObjDone($MSN_DV_OBJ_DIVINITY) = 1 Then Return True
    Msn_Log("The Trial of Divinity isn't done after 3 rounds of the riddles.")
    Return False
EndFunc

; ---- The chests ----

; Treasures found (0 before the counter appears)
Func Msn_DvTreasures()
    Local $l_i_N = Msn_KcObjNumber($MSN_DV_OBJ_TREASURES)
    Return $l_i_N < 0 ? 0 : $l_i_N
EndFunc

; Waits (fighting) till every living hero is within $MSN_DV_GATHER, up to $MSN_DV_GATHER_MS
Func Msn_DvGather($a_s_Why)
    Local $l_h_Wait = TimerInit(), $l_b_Logged = False
    While TimerDiff($l_h_Wait) < $MSN_DV_GATHER_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then
            Msn_DvFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_M_FIGHT_RANGE)
            ContinueLoop
        EndIf
        Local $l_i_Far = 0
        For $l_i_Hero = 1 To Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
            Local $l_i_Agent = Party_GetMyPartyHeroInfo($l_i_Hero, "AgentID")
            If $l_i_Agent = 0 Or Agent_GetAgentInfo($l_i_Agent, "IsDead") Then ContinueLoop
            If Agent_GetDistance($l_i_Agent) > $MSN_DV_GATHER Then $l_i_Far += 1
        Next
        If $l_i_Far = 0 Then Return
        If Not $l_b_Logged Then Msn_Log("Waiting for " & $l_i_Far & " hero(es) to catch up before " & $a_s_Why & ".")
        $l_b_Logged = True
        Sleep(500)
    WEnd
EndFunc

; Opens a chest with its key (model $a_i_Key), kills its Djinn, picks up the treasure; verified by the treasure count
; going up by one. No key: skipped. Missing it only loses the bonus; False only if we died or were stopped.
Func Msn_DvChest($a_i_Key, $a_i_Gadget, $a_f_X, $a_f_Y, $a_s_Name)
    $g_s_MsnMAt = $a_s_Name
    Msn_DvKeysInSight()
    If GetItemCountByModelID($a_i_Key) = 0 Then
        Msn_Log("No key for " & $a_s_Name & " — on without it.")
        Return True
    EndIf
    Local $a_i_N = Msn_DvTreasures() + 1
    For $l_i_Try = 1 To $MSN_DV_CHEST_TRIES
        If Msn_DvTreasures() >= $a_i_N Then
            Msn_Log("Treasure from " & $a_s_Name & " (" & Msn_DvTreasures() & " of 3).")
            Return True
        EndIf
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_DvEnded() Then Return False
        Msn_DvGather("opening " & $a_s_Name)
        Local $l_i_Chest = Msn_MissionGadget($a_i_Gadget, $a_f_X, $a_f_Y)
        If $l_i_Chest = 0 Or ComputeDistance($a_f_X, $a_f_Y, Agent_GetAgentInfo($l_i_Chest, "X"), Agent_GetAgentInfo($l_i_Chest, "Y")) > 1500 Then
            Msn_Log("Can't see " & $a_s_Name & " — walking up to it (try " & $l_i_Try & " of " & $MSN_DV_CHEST_TRIES & ").")
            If Not Msn_DvGoTo($a_f_X, $a_f_Y, $a_s_Name) Then Return Msn_DvEnded()
            ContinueLoop
        EndIf
        Msn_Log("Opening " & $a_s_Name & " (try " & $l_i_Try & " of " & $MSN_DV_CHEST_TRIES & ").")
        Agent_GoSignpost($l_i_Chest)
        Local $l_h_Open = TimerInit()
        While TimerDiff($l_h_Open) < 8000 And Agent_GetDistanceToXY($a_f_X, $a_f_Y) > 200
            Sleep(250)
        WEnd
        Sleep(2000)
        Local $l_h_Fight = TimerInit()
        While Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 And TimerDiff($l_h_Fight) < 120000
            If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
            Msn_DvFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_M_FIGHT_RANGE)
        WEnd
        Msn_DvKeysInSight() ; a key carrier can be among the chest's Djinn or join their fight
        Local $l_a_Items = Msn_DvModelItemsNear($a_f_X, $a_f_Y, 400, $MSN_DV_TREASURE)
        For $l_i_Idx = 0 To UBound($l_a_Items) - 1
            Msn_DvPickUp($l_a_Items[$l_i_Idx])
            If Msn_DvTreasures() >= $a_i_N Then ExitLoop
        Next
        Local $l_h_Wait = TimerInit()
        While TimerDiff($l_h_Wait) < 3000 And Msn_DvTreasures() < $a_i_N
            Sleep(250)
        WEnd
    Next
    If Msn_DvTreasures() >= $a_i_N Then Return True
    Msn_Log("No treasure from " & $a_s_Name & " after " & $MSN_DV_CHEST_TRIES & " tries (" & Msn_DvTreasures() & " of 3) — on without it.")
    Return True
EndFunc

; ---- Trial of Wisdom ----

; Holding a Crystal Key (its item model; any other bundle doesn't count)
Func Msn_DvHolding()
    Return Item_GetInventoryInfo("BundlePtr") <> 0 And Item_GetInventoryInfo("BundleModelID") = $MSN_DV_CRYSTAL_KEY
EndFunc

; Picks up the Crystal Key (its item model only) by the Thunders' spot
Func Msn_DvCrystalKey()
    If Msn_DvHolding() Then Return True
    For $l_i_Try = 1 To 3
        Local $l_a_Items = Msn_DvModelItemsNear($MSN_DV_CRYSTAL_X, $MSN_DV_CRYSTAL_Y, $MSN_DV_CRYSTAL_R, $MSN_DV_CRYSTAL_KEY)
        For $l_i_Idx = 0 To UBound($l_a_Items) - 1
            If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
            Msn_DvPickUp($l_a_Items[$l_i_Idx])
            If Msn_DvHolding() Then Return True
        Next
        Msn_Log("No Crystal Key found on the ground (try " & $l_i_Try & " of 3).")
        Sleep(3000)
    Next
    Return Msn_DvHolding()
EndFunc

; Crystal Keys to Pedestals 35 and 6 (each verified by the key leaving our hands), redone if the puzzle resets.
Func Msn_DvPuzzle()
    For $l_i_Round = 1 To $MSN_DV_PUZZLE_TRIES
        If Msn_KcObjDone($MSN_DV_OBJ_WISDOM) = 1 Then Return True
        ; Thunders first: their Quake destroys a carried key
        If Not Msn_DvKillAll($MSN_DV_THUNDER, $MSN_DV_CRYSTAL_X, $MSN_DV_CRYSTAL_Y, 3000, "Thunder of Ahdashim") And _
                (Msn_ShouldStop() Or Msn_MissionDown() Or Msn_DvEnded()) Then Return False
        For $l_i_P = 0 To UBound($g_a_MsnDvPedestals) - 1
            If Msn_KcObjDone($MSN_DV_OBJ_WISDOM) = 1 Then ExitLoop
            $g_s_MsnMAt = "Pedestal " & $g_a_MsnDvPedestals[$l_i_P][3]
            If Not Msn_DvCrystalKey() Then
                Msn_Log("No Crystal Key to put on Pedestal " & $g_a_MsnDvPedestals[$l_i_P][3] & ".")
                ExitLoop
            EndIf
            Local $l_i_Gadget = Msn_MissionGadget($g_a_MsnDvPedestals[$l_i_P][0], $g_a_MsnDvPedestals[$l_i_P][1], $g_a_MsnDvPedestals[$l_i_P][2])
            Msn_Log("The Crystal Key to Pedestal " & $g_a_MsnDvPedestals[$l_i_P][3] & ".")
            For $l_i_Try = 1 To 3
                Msn_WalkUpTo($g_a_MsnDvPedestals[$l_i_P][1], $g_a_MsnDvPedestals[$l_i_P][2], $l_i_Try)
                If $l_i_Gadget <> 0 Then Agent_GoSignpost($l_i_Gadget)
                Local $l_h_Wait = TimerInit()
                While Msn_DvHolding() And TimerDiff($l_h_Wait) < 6000
                    Sleep(250)
                WEnd
                If Not Msn_DvHolding() Then ExitLoop
                Msn_Log("The key's still in hand — at Pedestal " & $g_a_MsnDvPedestals[$l_i_P][3] & " again (try " & ($l_i_Try + 1) & ").")
            Next
        Next
        Local $l_h_Done = TimerInit()
        While TimerDiff($l_h_Done) < 5000 And Msn_KcObjDone($MSN_DV_OBJ_WISDOM) <> 1
            Sleep(250)
        WEnd
        If Msn_KcObjDone($MSN_DV_OBJ_WISDOM) <> 1 Then Msn_Log("The Trial of Wisdom isn't done — the puzzle again (round " & ($l_i_Round + 1) & ").")
    Next
    If Msn_KcObjDone($MSN_DV_OBJ_WISDOM) = 1 Then Return True
    Msn_Log("The crystal key puzzle isn't done after " & $MSN_DV_PUZZLE_TRIES & " rounds.")
    Return False
EndFunc

; ---- The bosses ----

; Kormab, Hajok, Shakor, each creep-pulled alone; heroes fanned out (Kormab's AoE). True once the third is dead.
Func Msn_DvBosses()
    $g_b_MsnFormations = True
    $g_s_MsnFormShape = "Wide"
    ; Along the corridor and up the stairs first: a straight creep from the Sapphire chest walked into the wall
    Msn_Log("To the top of the stairs before the boss room.")
    If Not Msn_DvWalk($g_a_MsnDvBosses, "Boss room stairs") Then Return Msn_DvEnded()
    Local $l_a_Bosses[3][4] = [[$MSN_DV_KORMAB, 1640, -4637, "Kormab, Burning Heart"], [$MSN_DV_HAJOK, 959, -3906, "Hajok Earthguardian"], _
            [$MSN_DV_SHAKOR, 2496, -3409, "Shakor Firespear"]]
    For $l_i_B = 0 To 2
        If $l_i_B = 2 And Msn_DvTreasures() < 3 Then Msn_Log("Only " & Msn_DvTreasures() & " of 3 treasures before the last boss — the bonus is lost.")
        If Not Msn_DvBoss($l_a_Bosses[$l_i_B][0], $l_a_Bosses[$l_i_B][1], $l_a_Bosses[$l_i_B][2], $l_a_Bosses[$l_i_B][3]) Then Return Msn_DvEnded()
        If Msn_DvEnded() Then Return True
    Next
    Return True
EndFunc

Func Msn_DvBoss($a_i_Model, $a_f_X, $a_f_Y, $a_s_Name)
    $g_s_MsnMAt = $a_s_Name
    Msn_Log("Pulling " & $a_s_Name & ": up a little at a time till it's in range, then letting it come.")
    Local $l_h_Boss = TimerInit(), $l_b_Seen = False, $l_i_Blocked = 0, $l_i_Side = 1
    While TimerDiff($l_h_Boss) < $MSN_DV_BOSS_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_DvEnded() Then Return True
        Local $l_p_Boss = Msn_LivingModel($a_i_Model)
        Local $l_f_TX = $a_f_X, $l_f_TY = $a_f_Y
        If $l_p_Boss <> 0 Then
            $l_b_Seen = True
            $l_f_TX = Agent_GetAgentInfo($l_p_Boss, "X")
            $l_f_TY = Agent_GetAgentInfo($l_p_Boss, "Y")
        ElseIf $l_b_Seen Then
            Msn_Log($a_s_Name & " is dead (" & Round(TimerDiff($l_h_Boss) / 1000) & " s).")
            Return True
        EndIf
        If Msn_FoesToFight($GC_I_RANGE_EARSHOT) > 0 Then
            Msn_DvFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_M_FIGHT_RANGE)
            ContinueLoop
        EndIf
        If $g_b_MsnFormed And Not $g_b_MsnFormHeld Then Msn_FormClear() ; heroes follow while creeping
        Local $l_f_D = Agent_GetDistanceToXY($l_f_TX, $l_f_TY)
        If $l_f_D > 100 Then
            Local $l_f_MX = Agent_GetAgentInfo(-2, "X"), $l_f_MY = Agent_GetAgentInfo(-2, "Y")
            Local $l_f_K = ($l_f_D > $MSN_DV_STEP ? $MSN_DV_STEP : $l_f_D) / $l_f_D
            Msn_MissionStepTo($l_f_MX + ($l_f_TX - $l_f_MX) * $l_f_K, $l_f_MY + ($l_f_TY - $l_f_MY) * $l_f_K)
            ; Blocked (a wall in the straight line): a step to one side, alternating, then on again
            If Agent_GetDistanceToXY($l_f_MX, $l_f_MY) < 30 Then
                $l_i_Blocked += 1
                If $l_i_Blocked = 1 Then Msn_Log("Blocked on the way to " & $a_s_Name & " — stepping round.")
                Local $l_f_DX = ($l_f_TX - $l_f_MX) / $l_f_D, $l_f_DY = ($l_f_TY - $l_f_MY) / $l_f_D
                Local $l_f_Out = 300 * (1 + Int(($l_i_Blocked - 1) / 2))
                Msn_MissionStepTo($l_f_MX - $l_f_DY * $l_f_Out * $l_i_Side, $l_f_MY + $l_f_DX * $l_f_Out * $l_i_Side)
                $l_i_Side = -$l_i_Side
            Else
                $l_i_Blocked = 0
            EndIf
        EndIf
        Sleep(700) ; let it aggro before the next step
    WEnd
    Msn_Log("Couldn't kill " & $a_s_Name & " in " & Round($MSN_DV_BOSS_MS / 60000) & " min.")
    Return False
EndFunc

; Mission over (closing cinematic or off its map)
Func Msn_DvEnded()
    If Msn_PartyWiped() Then Return False
    If Game_GetGameInfo("IsCinematic") Then Return True
    Return Map_GetMapID() <> $MSN_DV_MAP Or Not Map_GetInstanceInfo("IsExplorable")
EndFunc
