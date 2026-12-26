#include-once

; Warband of Brothers (Zaishen Mission 1004), EotN quest 791: Cathedral of Flames, three levels, Maultooth killed.
; - Quest from the Scrying Pool if missing (0x64D, 0x317). Gron Fierceclaw (6644) 0x86, 0x84 takes the party in.
; - Each level: a Prison Guard (6614, runs to other groups) drops a Prison Key (25413) for a Charr Prison Lock.
;   L1: Seer Fiercereign (6651) behind the lock. L2: Cowl Fiercetongue (6652), then east past the spider cave.
;   L3: key to Roan's corridor (6653), two keys for the inner temple, then rush Maultooth (6615) before his Effigies wake.
; - Each step is checked by the quest marker: at the lock while a key's held, off it once used, to the way down
;   once the prisoner's freed (to Maultooth on L3).

Global Const $MSN_WB_QUEST = 791
Global Const $MSN_WB_OUTPOST = 648 ; Doomlore Shrine
Global Const $MSN_WB_L1 = 666, $MSN_WB_L2 = 667, $MSN_WB_L3 = 668
Global Const $MSN_WB_ATTEMPTS = 2
Global Const $MSN_WB_POOL_QUEST = 0x317 ; Scrying Pool choice (recorded)
Global Const $MSN_WB_GRON = 6644, $MSN_WB_GRON_X = -19166, $MSN_WB_GRON_Y = 17980
Global Const $MSN_WB_GUARD = 6614, $MSN_WB_KEY = 25413, $MSN_WB_LOCK_GADGET_R = 1500
Global Const $MSN_WB_SEER = 6651, $MSN_WB_COWL = 6652, $MSN_WB_ROAN = 6653
Global Const $MSN_WB_BOSS = 6615, $MSN_WB_BOSS_X = 1240, $MSN_WB_BOSS_Y = -7463
Global Const $MSN_WB_BOSS_MS = 5 * 60000
Global Const $MSN_WB_TRIES = 5 ; tries per pickup/lock/rescue, repositioning between
; Quest markers, as recorded: the way down off levels 1 and 2, and Maultooth (once Roan's freed, and after the second lock)
Global Const $MSN_WB_EXIT1_X = -19924, $MSN_WB_EXIT1_Y = 114, $MSN_WB_EXIT2_X = 17249, $MSN_WB_EXIT2_Y = 8510
Global Const $MSN_WB_MAULTOOTH_MX = 1226, $MSN_WB_MAULTOOTH_MY = -6266

; The keys: [guard's spot x, y, lock gadget, lock x, y, the marker while it's held x, y]
Global Const $g_a_MsnWbKeys[5][7] = [ _
        [-6420, 7343, 8261, -3963, 6390, -3963, 6390], _
        [-1973, 12402, 8260, -2254, 11176, -2254, 11176], _
        [16925, -4829, 8262, 17159, -6461, 17159, -6461], _
        [18117, -13661, 8264, 18147, -14974, 10034, -14899], _
        [9716, -12595, 8263, 10034, -14899, 10034, -14899]]

; Recorded path, in stretches between keys, locks and prisoners
Global Const $g_a_MsnWbL1ToGuard[44][2] = [ _
    [-18314, -8890], [-17891, -9179], [-17358, -9143], [-16869, -8958], [-16419, -8688], [-16029, -8370], _
    [-15899, -7856], [-15855, -7357], [-15811, -6854], [-15786, -6313], [-15777, -5809], [-15679, -5306], _
    [-15370, -4909], [-15019, -4547], [-14711, -4152], [-14331, -3765], [-13961, -3408], [-13547, -3084], _
    [-13217, -2678], [-12922, -2272], [-12649, -1852], [-12311, -1445], [-11935, -1073], [-11595, -699], _
    [-11223, -332], [-10812, -39], [-10717, 477], [-10522, 973], [-10461, 1510], [-10286, 2019], _
    [-9988, 2444], [-9577, 2734], [-9174, 3078], [-8803, 3445], [-8324, 3634], [-7891, 3927], _
    [-7565, 4317], [-7208, 4691], [-6935, 5145], [-6618, 5535], [-6184, 5818], [-5660, 5917], _
    [-5698, 6429], [-5582, 6772] _
]
Global Const $g_a_MsnWbL1ToSeer[19][2] = [ _
    [-4649, 6727], [-4200, 6506], [-3912, 6937], [-3455, 7153], [-3070, 7475], [-2660, 7796], _
    [-2577, 7651], [-2060, 7815], [-1524, 7833], [-1000, 7795], [-544, 7580], [-37, 7413], _
    [462, 7362], [968, 7248], [1432, 7507], [1925, 7659], [2384, 7864], [2834, 8084], _
    [2799, 8237] _
]
Global Const $MSN_WB_SEER_X = 3471, $MSN_WB_SEER_Y = 8410 ; where she's held
Global Const $g_a_MsnWbL1ToExit[47][2] = [ _
    [2759, 8236], [2254, 8221], [1730, 8306], [1221, 8273], [757, 8083], [248, 7892], _
    [-248, 7817], [-744, 7741], [-1242, 7696], [-1744, 7694], [-2241, 7635], [-2712, 7462], _
    [-3182, 7290], [-3619, 7042], [-4057, 6795], [-4577, 6693], [-5071, 6773], [-5588, 6893], _
    [-6089, 7075], [-6615, 7156], [-7067, 6938], [-7522, 6719], [-7945, 6450], [-8358, 6166], _
    [-8791, 5868], [-9221, 5593], [-9651, 5336], [-10083, 5078], [-10516, 4819], [-10945, 4562], _
    [-11378, 4304], [-11836, 4077], [-12303, 3832], [-12733, 3542], [-13155, 3265], [-13576, 2989], _
    [-13995, 2715], [-14425, 2453], [-14897, 2288], [-15413, 2173], [-15915, 2098], [-16432, 2122], _
    [-16956, 2067], [-17456, 2115], [-17742, 1960], [-18430, 1387], [-19924, 114] _
]
Global Const $g_a_MsnWbL2ToGuard[15][2] = [ _
    [-7369, 16140], [-6912, 15923], [-6392, 15817], [-5890, 15779], [-5392, 15728], [-4894, 15615], _
    [-4381, 15498], [-3891, 15333], [-3412, 15122], [-3099, 14696], [-2852, 14254], [-2552, 13847], _
    [-2298, 13414], [-2075, 12964], [-2078, 12660] _
]
Global Const $g_a_MsnWbL2ToCowl[6][2] = [[-2214, 11687], [-2066, 11206], [-2079, 10705], [-2250, 10235], [-2319, 9736], [-2411, 9205]]
Global Const $MSN_WB_COWL_X = -2421, $MSN_WB_COWL_Y = 8795
Global Const $g_a_MsnWbL2ToExit[61][2] = [ _
    [-2380, 9719], [-2256, 10218], [-2092, 10715], [-1920, 11230], [-1684, 11672], [-1217, 11887], _
    [-682, 11877], [-149, 11819], [390, 11805], [895, 11907], [1405, 11866], [1908, 11986], _
    [2407, 11877], [2726, 12316], [2912, 12782], [3090, 13250], [3241, 13730], [3487, 14206], _
    [3801, 14636], [4095, 15042], [4390, 15450], [4725, 15850], [5019, 16259], [5327, 16658], _
    [5673, 17021], [6089, 17304], [6374, 17721], [6865, 17860], [7350, 17679], [7756, 17351], _
    [8011, 16888], [7930, 16360], [7809, 15871], [7661, 15390], [7514, 14911], [7340, 14412], _
    [7380, 13893], [7492, 13388], [7906, 13052], [8399, 12961], [8933, 12921], [9439, 12890], _
    [9907, 12671], [10392, 12542], [10369, 12030], [10844, 11813], [11229, 11450], [11613, 11097], _
    [11949, 10713], [12097, 10235], [12264, 9754], [12620, 9377], [12966, 9015], [13299, 8630], _
    [13735, 8318], [14258, 8218], [14729, 8407], [15320, 8319], [15650, 8698], [16408, 8754], _
    [17249, 8510] _
]
Global Const $g_a_MsnWbL3ToGuard1[13][2] = [ _
    [17225, 493], [16856, 113], [16637, -344], [16295, -763], [15927, -1154], [15676, -1629], _
    [15584, -2130], [15766, -2599], [15949, -3069], [16131, -3535], [16315, -4005], [16498, -4471], _
    [16543, -4654] _
]
Global Const $g_a_MsnWbL3ToGuard2[16][2] = [ _
    [17088, -6099], [17246, -6597], [17416, -7097], [17265, -7601], [17249, -8127], [17240, -8630], _
    [17231, -9136], [17221, -9639], [17212, -10142], [17203, -10647], [17260, -11175], [17487, -11662], _
    [17898, -12013], [17959, -12534], [17988, -13038], [18007, -13484] _
]
Global Const $MSN_WB_ROAN_X = 18533, $MSN_WB_ROAN_Y = -12081
Global Const $g_a_MsnWbL3ToGuard3[18][2] = [ _
    [18144, -14690], [17804, -15097], [17420, -15467], [16968, -15691], [16506, -15931], [16030, -16103], _
    [15498, -16067], [15058, -15796], [14575, -15650], [14212, -15251], [13756, -15005], [13271, -14809], _
    [12757, -14681], [12304, -14464], [11819, -14251], [11323, -14123], [10859, -13887], [10426, -13661] _
]
Global Const $g_a_MsnWbL3ToBoss[28][2] = [ _
    [10181, -14376], [10045, -14861], [9591, -15085], [9166, -15353], [8765, -15654], [8363, -15984], _
    [7862, -16144], [7411, -15928], [7045, -15576], [6683, -15230], [6320, -14883], [5956, -14535], _
    [5597, -14182], [5273, -13790], [4797, -13573], [4371, -13305], [3911, -13025], [3481, -12762], _
    [3051, -12500], [2665, -12134], [2381, -11718], [2093, -11298], [1768, -10873], [1448, -10487], _
    [1110, -10088], [1075, -9568], [1103, -9034], [1138, -8584] _
]

; True once the quest is completed
Func Msn_RunWarbandOfBrothers()
    ; After a reconnect inside the Cathedral: carry on from the saved step
    Local $l_i_Here = Map_GetMapID()
    If $l_i_Here <> $MSN_WB_L1 And $l_i_Here <> $MSN_WB_L2 And $l_i_Here <> $MSN_WB_L3 Then $l_i_Here = $MSN_WB_L1
    If Msn_CarryingOn($l_i_Here) Then
        If Msn_WbInside() Then Return True
        If Msn_ShouldStop() Then Return False
        $g_s_MsnCarryOn = ""
        If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_WB_OUTPOST)
    EndIf
    If Not Msn_WbGetQuest() Then Return False
    If Not Msn_TravelInto($MSN_WB_OUTPOST, "Doomlore Shrine") Then Return False
    If Not Msn_SetMissionMode() Then Return False

    For $l_i_Attempt = 1 To Msn_Attempts($MSN_WB_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_WB_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        If Not Quest_GetQuestInfo($MSN_WB_QUEST, "HasQuest") Then
            If Not Msn_WbGetQuest() Then Return False
            If Not Msn_TravelInto($MSN_WB_OUTPOST, "Doomlore Shrine") Then Return False
        EndIf
        Msn_Log("Warband of Brothers (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_WB_ATTEMPTS) & "): to Gron Fierceclaw.")
        Msn_Log("Waiting 3 s for the outpost to settle.")
        Sleep(3000)
        If Msn_WbEnter() Then
            If Msn_WbInside() Then Return True
        Else
            Msn_Log("Gron Fierceclaw didn't take us into the Cathedral of Flames.")
        EndIf
        If Msn_ShouldStop() Then Return False
        If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_WB_OUTPOST)
        If Map_GetMapID() <> $MSN_WB_OUTPOST And Not Msn_TravelInto($MSN_WB_OUTPOST, "Doomlore Shrine") Then Return False
        If Not Msn_SetMissionMode() Then Return False
    Next
    Return False
EndFunc

; Gets the quest from the Scrying Pool if it isn't in the log
Func Msn_WbGetQuest()
    Return Msn_PoolQuest($MSN_WB_QUEST, $MSN_WB_POOL_QUEST, "Warband of Brothers")
EndFunc

; Gets an EotN quest from the Scrying Pool (0x64D, then $a_i_Choice), retried till it's in the log
Func Msn_PoolQuest($a_i_Quest, $a_i_Choice, $a_s_Name)
    If Quest_GetQuestInfo($a_i_Quest, "HasQuest") Then
        Msn_Log($a_s_Name & " is already in the quest log.")
        Return True
    EndIf
    Msn_Log($a_s_Name & " isn't in the quest log — getting it from the Scrying Pool in the Hall of Monuments.")
    If Map_GetMapID() <> $MSN_ATC_HOM Then
        If Map_GetMapID() <> $MSN_ATC_EOTN Or Not Map_GetInstanceInfo("IsOutpost") Then
            Msn_Log("Travelling to Eye of the North.")
            Travel_To($MSN_ATC_EOTN)
            If Not Msn_AtcAwaitMap($MSN_ATC_EOTN, 30000) Then
                Msn_Log("Couldn't travel to Eye of the North.")
                Return False
            EndIf
            Sleep(2000)
        EndIf
        Msn_Log("Walking into the Hall of Monuments.")
        If Not Msn_AtcWalkInto($g_a_MsnAtcToHom, $MSN_ATC_HOM) Then
            Msn_Log("Didn't get into the Hall of Monuments.")
            Return False
        EndIf
        Sleep(2000)
    EndIf
    For $l_i_Try = 1 To $MSN_WB_TRIES
        If Msn_ShouldStop() Then Return False
        If $l_i_Try > 1 Then
            Msn_Log("The Scrying Pool didn't give " & $a_s_Name & " — up to it again (try " & $l_i_Try & " of " & $MSN_WB_TRIES & ").")
            Msn_WalkUpTo($MSN_ATC_POOL_X, $MSN_ATC_POOL_Y, $l_i_Try)
        EndIf
        If Msn_TalkToNpc($MSN_ATC_POOL, $MSN_ATC_POOL_X, $MSN_ATC_POOL_Y, "Scrying Pool") Then
            Sleep(700)
            Ui_Dialog(0x64D) ; "Upon what do you seek guidance?"
            Sleep(1000)
            Ui_Dialog($a_i_Choice) ; the quest
        EndIf
        Local $l_h_Wait = TimerInit()
        While Not Quest_GetQuestInfo($a_i_Quest, "HasQuest") And TimerDiff($l_h_Wait) < 10000
            If Msn_ShouldStop() Then Return False
            Sleep(250)
        WEnd
        If Quest_GetQuestInfo($a_i_Quest, "HasQuest") Then
            Msn_Log("Got " & $a_s_Name & ".")
            Return True
        EndIf
    Next
    Msn_Log("The Scrying Pool didn't give " & $a_s_Name & " after " & $MSN_WB_TRIES & " tries.")
    Return False
EndFunc

; Gron Fierceclaw takes us in (0x86, 0x84), retried till level 1 loads
Func Msn_WbEnter()
    Msn_SaveStep(0) ; fresh go
    For $l_i_Try = 1 To $MSN_WB_TRIES
        If Msn_ShouldStop() Then Return False
        If $l_i_Try > 1 Then
            Msn_Log("Not in the Cathedral of Flames — up to Gron Fierceclaw and asking again (try " & $l_i_Try & " of " & $MSN_WB_TRIES & ").")
            If Not Msn_OutpostSettled($MSN_WB_OUTPOST, 15000) Then Return False
            Msn_WalkUpTo($MSN_WB_GRON_X, $MSN_WB_GRON_Y, $l_i_Try)
        EndIf
        If Msn_TalkToNpc($MSN_WB_GRON, $MSN_WB_GRON_X, $MSN_WB_GRON_Y, "Gron Fierceclaw") Then
            Sleep(1000)
            Ui_Dialog(0x86) ; "Warband of Brothers"
            Sleep(1000)
            Ui_Dialog(0x84) ; "Let's spring your warband."
        EndIf
        If Msn_AtcAwaitMap($MSN_WB_L1, 30000) Then Return True
    Next
    Return False
EndFunc

; ---- In the Cathedral ----

; The three levels, from whichever we're in. True once the quest's done.
Func Msn_WbInside()
    Msn_MissionStart()
    $g_b_MsnFormations = True
    Local $l_b_Done = Msn_WbSteps()
    Msn_FormHold(False)
    $g_b_MsnFormations = False
    $g_b_Vanquisher_TransitOnly = False
    If Not $l_b_Done And Msn_PartyWiped() Then Msn_Log("The party died — the quest failed.")
    Return $l_b_Done
EndFunc

; Numbered steps (Msn_Step): 1-4 level 1, 5-8 level 2, 9-15 level 3. Each checks the marker first, so done steps skip.
Func Msn_WbSteps()
    If Map_GetMapID() = $MSN_WB_L1 Then
        If Msn_Step(1, "level 1: the Prison Guard's key") Then
            If Not Msn_WbWalk($g_a_MsnWbL1ToGuard, "Level 1, to the Prison Guard") Then Return Msn_WbEnded()
            If Not Msn_WbKey(0) Then Return Msn_WbEnded()
        EndIf
        If Msn_Step(2, "level 1: the Prison Lock") Then
            If Not Msn_WbLock(0) Then Return Msn_WbEnded()
        EndIf
        If Msn_Step(3, "level 1: Seer Fiercereign") Then
            If Not Msn_WbWalk($g_a_MsnWbL1ToSeer, "Level 1, to Seer Fiercereign") Then Return Msn_WbEnded()
            If Not Msn_WbRescue("Seer Fiercereign", $MSN_WB_SEER, $MSN_WB_SEER_X, $MSN_WB_SEER_Y, $MSN_WB_EXIT1_X, $MSN_WB_EXIT1_Y) Then Return Msn_WbEnded()
        EndIf
        If Msn_Step(4, "level 1: down to level 2") Then
            If Not Msn_WbDown($g_a_MsnWbL1ToExit, "Level 1, to the way down", $MSN_WB_L2) Then Return Msn_WbEnded()
        EndIf
    EndIf
    If Map_GetMapID() = $MSN_WB_L2 Then
        Msn_MissionStart()
        If Msn_Step(5, "level 2: the Prison Guard's key") Then
            If Not Msn_WbWalk($g_a_MsnWbL2ToGuard, "Level 2, to the Prison Guard") Then Return Msn_WbEnded()
            If Not Msn_WbKey(1) Then Return Msn_WbEnded()
        EndIf
        If Msn_Step(6, "level 2: the Prison Lock") Then
            If Not Msn_WbLock(1) Then Return Msn_WbEnded()
        EndIf
        If Msn_Step(7, "level 2: Cowl Fiercetongue") Then
            If Not Msn_WbWalk($g_a_MsnWbL2ToCowl, "Level 2, to Cowl Fiercetongue") Then Return Msn_WbEnded()
            If Not Msn_WbRescue("Cowl Fiercetongue", $MSN_WB_COWL, $MSN_WB_COWL_X, $MSN_WB_COWL_Y, $MSN_WB_EXIT2_X, $MSN_WB_EXIT2_Y) Then Return Msn_WbEnded()
        EndIf
        If Msn_Step(8, "level 2: down to level 3") Then
            If Not Msn_WbDown($g_a_MsnWbL2ToExit, "Level 2, to the way down", $MSN_WB_L3) Then Return Msn_WbEnded()
        EndIf
    EndIf
    If Map_GetMapID() <> $MSN_WB_L3 Then Return Msn_WbEnded()
    Msn_MissionStart()
    If Msn_Step(9, "level 3: the first Prison Guard's key") Then
        If Not Msn_WbWalk($g_a_MsnWbL3ToGuard1, "Level 3, to the first Prison Guard") Then Return Msn_WbEnded()
        If Not Msn_WbKey(2) Then Return Msn_WbEnded()
    EndIf
    If Msn_Step(10, "level 3: the first Prison Lock") Then
        If Not Msn_WbLock(2) Then Return Msn_WbEnded()
    EndIf
    If Msn_Step(11, "level 3: Roan Fierceheart and the second key") Then
        If Not Msn_WbWalk($g_a_MsnWbL3ToGuard2, "Level 3, past Roan Fierceheart") Then Return Msn_WbEnded()
        ; Roan not seen freed: carry on, the next key's marker shows progress
        If Not Msn_WbRescue("Roan Fierceheart", $MSN_WB_ROAN, $MSN_WB_ROAN_X, $MSN_WB_ROAN_Y, $MSN_WB_MAULTOOTH_MX, $MSN_WB_MAULTOOTH_MY) Then
            If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_WbOver() Then Return Msn_WbEnded()
            Msn_Log("Going on to the second Prison Key anyway.")
        EndIf
        If Not Msn_WbKey(3) Then Return Msn_WbEnded()
    EndIf
    If Msn_Step(12, "level 3: the second Prison Lock") Then
        If Not Msn_WbLock(3) Then Return Msn_WbEnded()
    EndIf
    If Msn_Step(13, "level 3: the third Prison Guard's key") Then
        If Not Msn_WbWalk($g_a_MsnWbL3ToGuard3, "Level 3, to the third Prison Guard") Then Return Msn_WbEnded()
        If Not Msn_WbKey(4) Then Return Msn_WbEnded()
    EndIf
    If Msn_Step(14, "level 3: the inner temple's lock") Then
        If Not Msn_WbLock(4) Then Return Msn_WbEnded()
    EndIf
    If Msn_Step(15, "Flamemaster Maultooth") Then
        If Not Msn_WbWalk($g_a_MsnWbL3ToBoss, "Level 3, to Flamemaster Maultooth") Then Return Msn_WbEnded()
        ; Rushed: the Effigies are slow to wake
        Msn_KillBoss($MSN_WB_BOSS, $MSN_WB_BOSS_X, $MSN_WB_BOSS_Y, "Flamemaster Maultooth", $MSN_WB_L3, $MSN_WB_BOSS_MS)
    EndIf
    Return Msn_WbFinish()
EndFunc

; A stretch of the recorded path, whole
Func Msn_WbWalk(Const ByRef $a_a_Path, $a_s_Name)
    Return Msn_MissionWalk($a_a_Path, 0, UBound($a_a_Path) - 1, $a_s_Name, $MSN_M_FIGHT_RANGE)
EndFunc

; A walk to one spot, fighting on the way
Func Msn_WbGoTo($a_f_X, $a_f_Y, $a_s_Name)
    Local $l_a_Spot[1][2] = [[$a_f_X, $a_f_Y]]
    Return Msn_MissionWalk($l_a_Spot, 0, 0, $a_s_Name, $MSN_M_FIGHT_RANGE)
EndFunc

; The quest's marker is near (X, Y). Near, not exact: Maultooth's marker position varies by a few hundred.
Func Msn_WbMarkerAt($a_f_X, $a_f_Y)
    Local $l_f_X = Number(Quest_GetQuestInfo($MSN_WB_QUEST, "MarkerX")), $l_f_Y = Number(Quest_GetQuestInfo($MSN_WB_QUEST, "MarkerY"))
    If $l_f_X = 0 And $l_f_Y = 0 Then Return False
    If $a_f_X = $MSN_WB_MAULTOOTH_MX And $a_f_Y = $MSN_WB_MAULTOOTH_MY Then Return ComputeDistance($l_f_X, $l_f_Y, $a_f_X, $a_f_Y) < 800
    Return Abs($l_f_X - $a_f_X) < 100 And Abs($l_f_Y - $a_f_Y) < 100
EndFunc

; Waits up to $a_i_Ms for the marker to reach (X, Y) ($a_b_Off: leave it), fighting what comes
Func Msn_WbAwaitMarker($a_f_X, $a_f_Y, $a_b_Off, $a_i_Ms)
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $a_i_Ms
        If Msn_WbMarkerAt($a_f_X, $a_f_Y) <> $a_b_Off Then Return True
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        Sleep(250)
    WEnd
    Return Msn_WbMarkerAt($a_f_X, $a_f_Y) <> $a_b_Off
EndFunc

; Agent id of the nearest living foe with this model within range of us, or 0
Func Msn_WbFoeNear($a_i_Model, $a_f_Range)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Best = 0, $l_f_Best = $a_f_Range
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber") <> $a_i_Model Or Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        If Agent_GetDistance($l_a_Agents[$l_i_Idx]) >= $l_f_Best Then ContinueLoop
        $l_f_Best = Agent_GetDistance($l_a_Agents[$l_i_Idx])
        $l_i_Best = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID")
    Next
    Return $l_i_Best
EndFunc

; Agent id of a Prison Key on the ground nearest us within 3000, or 0
Func Msn_WbKeyOnGround()
    Local $l_a_Items = Item_GetItemArray()
    If Not IsArray($l_a_Items) Then Return 0
    Local $l_i_Best = 0, $l_f_Best = 3000
    For $l_i_Idx = 1 To $l_a_Items[0]
        If Item_GetItemInfoByPtr($l_a_Items[$l_i_Idx], "ModelID") <> $MSN_WB_KEY Then ContinueLoop
        Local $l_i_Agent = Item_GetItemInfoByPtr($l_a_Items[$l_i_Idx], "AgentID")
        If $l_i_Agent = 0 Or Agent_GetDistance($l_i_Agent) >= $l_f_Best Then ContinueLoop
        $l_f_Best = Agent_GetDistance($l_i_Agent)
        $l_i_Best = $l_i_Agent
    Next
    Return $l_i_Best
EndFunc

; Gets key $a_i_Key: kills its guard (chasing him if he runs) and picks up the key, checked by the marker moving.
Func Msn_WbKey($a_i_Key)
    Local $l_f_GX = $g_a_MsnWbKeys[$a_i_Key][0], $l_f_GY = $g_a_MsnWbKeys[$a_i_Key][1]
    Local $l_f_MX = $g_a_MsnWbKeys[$a_i_Key][5], $l_f_MY = $g_a_MsnWbKeys[$a_i_Key][6]
    $g_s_MsnMAt = "the Prison Key"
    For $l_i_Try = 1 To $MSN_WB_TRIES * 2
        If Msn_WbMarkerAt($l_f_MX, $l_f_MY) Then
            Msn_Log("Got the Prison Key.")
            Return True
        EndIf
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_WbOver() Then Return False
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
            ContinueLoop
        EndIf
        Local $l_i_Item = Msn_WbKeyOnGround()
        If $l_i_Item <> 0 Then
            If $l_i_Try > 1 Then Msn_Log("Picking up the Prison Key (try " & $l_i_Try & ").")
            Msn_DvPickUp($l_i_Item)
            Msn_WbAwaitMarker($l_f_MX, $l_f_MY, False, 5000)
            ContinueLoop
        EndIf
        ; The guard runs to other groups: chase him
        Local $l_i_Guard = Msn_WbFoeNear($MSN_WB_GUARD, 3000)
        If $l_i_Guard <> 0 Then
            Msn_Log("The Prison Guard is at (" & Round(Agent_GetAgentInfo($l_i_Guard, "X")) & ", " & Round(Agent_GetAgentInfo($l_i_Guard, "Y")) & ") — going after him.")
            Msn_WbGoTo(Agent_GetAgentInfo($l_i_Guard, "X"), Agent_GetAgentInfo($l_i_Guard, "Y"), "the Prison Guard")
            ContinueLoop
        EndIf
        Msn_Log("No Prison Key in sight and no Prison Guard near — to where he stood (try " & $l_i_Try & ").")
        If Agent_GetDistanceToXY($l_f_GX, $l_f_GY) > 400 Then
            Msn_WbGoTo($l_f_GX, $l_f_GY, "the Prison Guard's spot")
        Else
            Msn_WalkUpTo($l_f_GX + ($l_i_Try - 2) * 150, $l_f_GY, $l_i_Try)
            Sleep(1500)
        EndIf
    Next
    If Msn_WbMarkerAt($l_f_MX, $l_f_MY) Then Return True
    Msn_Log("Couldn't get the Prison Key.")
    Return False
EndFunc

; Opens the lock for key $a_i_Key, checked by the marker moving off; retried from alternating sides
Func Msn_WbLock($a_i_Key)
    Local $l_i_Gadget = $g_a_MsnWbKeys[$a_i_Key][2], $l_f_LX = $g_a_MsnWbKeys[$a_i_Key][3], $l_f_LY = $g_a_MsnWbKeys[$a_i_Key][4]
    Local $l_f_MX = $g_a_MsnWbKeys[$a_i_Key][5], $l_f_MY = $g_a_MsnWbKeys[$a_i_Key][6]
    $g_s_MsnMAt = "the Charr Prison Lock"
    If Not Msn_WbMarkerAt($l_f_MX, $l_f_MY) Then
        Msn_Log("The Charr Prison Lock is open already.")
        Return True
    EndIf
    If Not Msn_WbGoTo($l_f_LX, $l_f_LY, "the Charr Prison Lock") And (Msn_ShouldStop() Or Msn_MissionDown()) Then Return False
    For $l_i_Try = 1 To $MSN_WB_TRIES
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_WbOver() Then Return False
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        Local $l_i_Lock = Msn_MissionGadget($l_i_Gadget, $l_f_LX, $l_f_LY)
        If $l_i_Try > 1 Then
            Msn_Log("The Charr Prison Lock didn't open — up to it again (try " & $l_i_Try & " of " & $MSN_WB_TRIES & ").")
            Msn_WalkUpTo($l_f_LX, $l_f_LY, $l_i_Try)
        Else
            Msn_Log("Opening the Charr Prison Lock.")
        EndIf
        If $l_i_Lock <> 0 And ComputeDistance($l_f_LX, $l_f_LY, Agent_GetAgentInfo($l_i_Lock, "X"), Agent_GetAgentInfo($l_i_Lock, "Y")) <= $MSN_WB_LOCK_GADGET_R Then
            Agent_GoSignpost($l_i_Lock)
        Else
            Msn_Log("Can't see the Charr Prison Lock's gadget — walking right up to its spot.")
            Msn_WalkUpTo($l_f_LX, $l_f_LY, $l_i_Try)
        EndIf
        If Msn_WbAwaitMarker($l_f_MX, $l_f_MY, True, 10000) Then
            Msn_Log("The Charr Prison Lock is open.")
            Return True
        EndIf
    Next
    Msn_Log("The Charr Prison Lock never opened.")
    Return False
EndFunc

; Frees a prisoner (joins once reached), checked by the marker moving to (MX, MY)
Func Msn_WbRescue($a_s_Who, $a_i_Npc, $a_f_CX, $a_f_CY, $a_f_MX, $a_f_MY)
    $g_s_MsnMAt = $a_s_Who
    For $l_i_Try = 1 To $MSN_WB_TRIES
        If Msn_WbAwaitMarker($a_f_MX, $a_f_MY, False, $l_i_Try = 1 ? 5000 : 15000) Then
            Msn_Log($a_s_Who & " is freed.")
            Return True
        EndIf
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_WbOver() Then Return False
        Local $l_i_Agent = Msn_FindNpc($a_i_Npc, $a_f_CX, $a_f_CY)
        Local $l_f_X = $l_i_Agent <> 0 ? Agent_GetAgentInfo($l_i_Agent, "X") : $a_f_CX, $l_f_Y = $l_i_Agent <> 0 ? Agent_GetAgentInfo($l_i_Agent, "Y") : $a_f_CY
        Msn_Log($a_s_Who & " isn't freed yet — up to them at (" & Round($l_f_X) & ", " & Round($l_f_Y) & ") (try " & $l_i_Try & " of " & $MSN_WB_TRIES & ").")
        If Agent_GetDistanceToXY($l_f_X, $l_f_Y) > 600 Then
            Msn_WbGoTo($l_f_X, $l_f_Y, $a_s_Who)
        Else
            Msn_WalkUpTo($l_f_X, $l_f_Y, $l_i_Try)
        EndIf
    Next
    If Msn_WbMarkerAt($a_f_MX, $a_f_MY) Then Return True
    Msn_Log($a_s_Who & " was never freed.")
    Return False
EndFunc

; Walks the stretch into the portal (stepping about if it doesn't take). True once level $a_i_Map loads.
Func Msn_WbDown(Const ByRef $a_a_Path, $a_s_Name, $a_i_Map)
    Local $l_i_Last = UBound($a_a_Path) - 1
    Msn_MissionWalk($a_a_Path, 0, $l_i_Last - 1, $a_s_Name, $MSN_M_FIGHT_RANGE)
    If Map_GetMapID() = $a_i_Map Then Return Msn_AtcAwaitMap($a_i_Map, 30000)
    If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
    Local $l_a_In[2][2] = [[$a_a_Path[$l_i_Last - 1][0], $a_a_Path[$l_i_Last - 1][1]], [$a_a_Path[$l_i_Last][0], $a_a_Path[$l_i_Last][1]]]
    For $l_i_Try = 1 To $MSN_WB_TRIES
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        If $l_i_Try > 1 Then
            Msn_Log("The way down didn't take us — stepping about it and in again (try " & $l_i_Try & " of " & $MSN_WB_TRIES & ").")
            Msn_WalkUpTo($a_a_Path[$l_i_Last - 1][0], $a_a_Path[$l_i_Last - 1][1], $l_i_Try)
        EndIf
        If Msn_AtcWalkInto($l_a_In, $a_i_Map) Then
            Sleep(1500)
            Return True
        EndIf
    Next
    Msn_Log("Couldn't get down to the next level.")
    Return False
EndFunc

; Waits (fighting) for the quest to leave the log after Maultooth dies, then out to an outpost
Func Msn_WbFinish()
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 60000 And Quest_GetQuestInfo($MSN_WB_QUEST, "HasQuest") And Map_GetMapID() = $MSN_WB_L3
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_LivingModel($MSN_WB_BOSS) <> 0 Then
            Msn_KillBoss($MSN_WB_BOSS, $MSN_WB_BOSS_X, $MSN_WB_BOSS_Y, "Flamemaster Maultooth", $MSN_WB_L3, $MSN_WB_BOSS_MS)
            ContinueLoop
        EndIf
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        Sleep(500)
    WEnd
    If Quest_GetQuestInfo($MSN_WB_QUEST, "HasQuest") And Map_GetMapID() = $MSN_WB_L3 Then
        Msn_Log("Maultooth's not dead, or the quest didn't end.")
        Return False
    EndIf
    Msn_Log("Warband of Brothers is done.")
    ; The game moves us on (map 680, then Doomlore Shrine); if left in an explorable, out to Embark Beach
    $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 30000 And Not (Map_GetInstanceInfo("IsOutpost") And Not Map_GetInstanceInfo("IsLoading"))
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        Sleep(1000)
    WEnd
    If Not Map_GetInstanceInfo("IsOutpost") Then Msn_AtcMapOut($MSN_WB_OUTPOST)
    Return True
EndFunc

; The quest's over (done, or the game moved us out of the Cathedral)
Func Msn_WbOver()
    Local $l_i_Map = Map_GetMapID()
    Return Not Quest_GetQuestInfo($MSN_WB_QUEST, "HasQuest") Or ($l_i_Map <> $MSN_WB_L1 And $l_i_Map <> $MSN_WB_L2 And $l_i_Map <> $MSN_WB_L3)
EndFunc

; A step failed: True only if the quest got done anyway
Func Msn_WbEnded()
    If Msn_ShouldStop() Or Msn_PartyWiped() Then Return False
    If Not Quest_GetQuestInfo($MSN_WB_QUEST, "HasQuest") And Map_GetMapID() <> $MSN_WB_L1 And Map_GetMapID() <> $MSN_WB_L2 Then Return Msn_WbFinish()
    Return False
EndFunc
