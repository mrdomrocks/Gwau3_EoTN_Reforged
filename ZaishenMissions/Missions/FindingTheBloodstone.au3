#include-once

; Finding the Bloodstone (Zaishen Mission, EotN quest): Gadd and Livia down the three Bloodstone Caves levels.
; - With Finding Gadd (819) in the log, finish it first: Bartholos in Gadd's Encampment (638; npc 6109, 0x833304) if
;   it's still at him; Sparkfly Swamp (558) via portal (-9554,-20148); Asuran Bodyguard blessing (npc 6806, 0x84);
;   Livia (npc 5999, 0x833304); kill three Inscribed Ettins (6483-6485), Livia takes each inscription; at the
;   Inscription Stone (11795,-24125): stone, Gadd (npc 6772, 0x833304), stone "Accept" (0x833307) adds Finding the
;   Bloodstone; "Examine the inscription lock." "Yes." (0x84) enters level 1 (map 661).
; - Without it: Finding the Bloodstone (818) from the Scrying Pool (0x64D, 0x332), then the swamp, blessing, the
;   southern way to the stone and "Yes." (0x84).
; - Caves (maps 661-663, Msn_FbInside): Gadd deciphers a Sentry on levels 1-2 to open the way down; the Inscribed
;   Guardian on level 3 is pulled to the heroes. His death completes the quest and moves the party to Gadd's Encampment.
; Every step checks the quest marker first, so a step done before a disconnect only looks.

Global Const $MSN_FB_QUEST = 818
Global Const $MSN_FB_GADD_QUEST = 819
Global Const $MSN_FB_POOL_QUEST = 0x332 ; Scrying Pool choice for this quest
Global Const $MSN_FB_OUTPOST = 638 ; Gadd's Encampment
Global Const $MSN_FB_SWAMP = 558 ; Sparkfly Swamp
Global Const $MSN_FB_L1 = 661, $MSN_FB_L2 = 662, $MSN_FB_L3 = 663
Global Const $MSN_FB_ATTEMPTS = 2
Global Const $MSN_FB_TRIES = 5 ; tries for a talk or kill, moving about between
Global Const $MSN_FB_BARTHOLOS = 6109, $MSN_FB_BARTHOLOS_X = -8295, $MSN_FB_BARTHOLOS_Y = -23572
Global Const $MSN_FB_KREWE = 6806, $MSN_FB_KREWE_X = -8950, $MSN_FB_KREWE_Y = -19843
Global Const $MSN_FB_BLESSING = 2481 ; Asuran Bodyguard
Global Const $MSN_FB_LIVIA = 5999, $MSN_FB_LIVIA_X = 11881, $MSN_FB_LIVIA_Y = -23802
Global Const $MSN_FB_GADD = 6772
Global Const $MSN_FB_STONE = 15, $MSN_FB_STONE_X = 11795, $MSN_FB_STONE_Y = -24125
Global Const $MSN_FB_ETTIN_MS = 5 * 60000
Global Const $MSN_FB_INSCRIBE_MS = 20000 ; after an Ettin dies, wait this long for Livia before going to its body
Global $g_b_MsnFbDecoded = False ; Gadd decoded the inscriptions this go
Global $g_b_MsnFbRewarded = False ; Finding Gadd's reward just taken: the stone's question is open
Global $g_f_MsnFbFromX = 0, $g_f_MsnFbFromY = 0 ; spot before a level load (Msn_FbSettle waits to be away from it)
; The way out of Gadd's Encampment to the Sparkfly Swamp portal
Global Const $g_a_MsnFbToSwamp[2][2] = [[-9450, -21000], [-9554, -20148]]

; The Ettins: [model, Finding Gadd's marker while it's next (x, y), recorded death spot x, y]
Global Const $g_a_MsnFbEttins[3][5] = [ _
        [6483, 11708, -13959, 10653, -14413], _
        [6484, -5145, -13553, -4104, -13999], _
        [6485, 2643, -25347, 2266, -24635]]

; The recorded path (a point every ~500), in stretches between Livia, the Ettins and the stone
Global Const $g_a_MsnFbToLivia[49][2] = [ _
    [-9451, -19766], [-8952, -19840], [-8889, -19324], [-8389, -19203], [-7874, -19347], [-7387, -19517], _
    [-6915, -19683], [-6440, -19849], [-5944, -20033], [-5479, -20257], [-5017, -20471], [-4515, -20624], _
    [-4011, -20666], [-3519, -20537], [-3062, -20286], [-2563, -20229], [-2062, -20189], [-1582, -20345], _
    [-1092, -20540], [-601, -20674], [-99, -20668], [153, -21110], [365, -21582], [720, -21959], _
    [798, -22465], [1277, -22641], [1779, -22750], [2302, -22706], [2814, -22663], [3320, -22593], _
    [3840, -22446], [4222, -22119], [4655, -22421], [5112, -22663], [5611, -22766], [5865, -22322], _
    [6388, -22273], [6899, -22315], [7399, -22379], [7916, -22427], [8415, -22461], [8883, -22644], _
    [9353, -22828], [9820, -23011], [10314, -23145], [10844, -23180], [11317, -23359], [11762, -23591], _
    [11841, -23726] _
]
; Without Finding Gadd, the recorded way straight to the stone (further south, past the Angorodons)
Global Const $g_a_MsnFbPoolToStone[49][2] = [ _
    [-9451, -19766], [-8972, -19587], [-8574, -19241], [-8045, -19252], [-7551, -19331], [-7061, -19456], _
    [-6572, -19581], [-6085, -19706], [-5604, -19846], [-5181, -20140], [-4738, -20422], [-4351, -20777], _
    [-4081, -21239], [-3736, -21653], [-3370, -22002], [-2956, -22284], [-2657, -22698], [-2519, -23182], _
    [-2082, -23449], [-1617, -23634], [-1158, -23836], [-689, -24043], [-208, -24188], [311, -24234], _
    [810, -24151], [1291, -23998], [1822, -24037], [2325, -24154], [2803, -23990], [3274, -23820], _
    [3746, -23590], [4235, -23448], [4770, -23402], [5285, -23426], [5803, -23464], [6275, -23631], _
    [6653, -23299], [7154, -23133], [7618, -22932], [8073, -22711], [8572, -22679], [9053, -22820], _
    [9537, -22961], [10019, -23101], [10502, -23242], [10988, -23370], [11456, -23622], [11756, -24052], _
    [11767, -24072] _
]
Global Const $g_a_MsnFbToEttin1[26][2] = [ _
    [11821, -23699], [11541, -23257], [11235, -22840], [10902, -22445], [10656, -21972], [10541, -21471], _
    [10422, -20972], [10063, -20622], [9664, -20282], [9461, -19820], [9231, -19350], [9090, -18863], _
    [9064, -18349], [9012, -17848], [8969, -17347], [8941, -16842], [8913, -16341], [8937, -15799], _
    [8920, -15285], [8507, -15574], [8702, -15074], [9124, -14745], [9611, -14545], [10116, -14427], _
    [10604, -14306], [10758, -14272] _
]
Global Const $g_a_MsnFbToEttin2[31][2] = [ _
    [10710, -14279], [10205, -14292], [9703, -14287], [9179, -14282], [8669, -14298], [8154, -14341], _
    [7651, -14384], [7114, -14465], [6658, -14685], [6145, -14725], [5680, -14952], [5155, -15075], _
    [4697, -15283], [4229, -15463], [3756, -15708], [3359, -16013], [2856, -16101], [2343, -15938], _
    [1824, -15949], [1338, -15786], [829, -15663], [351, -15485], [-126, -15307], [-624, -15122], _
    [-1118, -14949], [-1617, -14766], [-2098, -14582], [-2587, -14428], [-3083, -14274], [-3585, -14176], _
    [-3963, -14140] _
]
Global Const $g_a_MsnFbToEttin3[25][2] = [ _
    [-3948, -14177], [-3686, -14625], [-3410, -15053], [-3197, -15507], [-2898, -15909], [-2620, -16341], _
    [-2362, -16773], [-2068, -17218], [-1812, -17693], [-1510, -18117], [-1218, -18527], [-928, -18935], _
    [-636, -19344], [-335, -19793], [-23, -20233], [178, -20696], [416, -21140], [660, -21593], _
    [904, -22062], [1138, -22511], [1395, -22971], [1606, -23436], [1783, -23931], [2039, -24363], _
    [2320, -24446] _
]
Global Const $g_a_MsnFbToStone[21][2] = [ _
    [2367, -24419], [2780, -24132], [3203, -23839], [3655, -23615], [4148, -23496], [4647, -23428], _
    [5174, -23357], [5672, -23211], [6155, -23069], [6644, -22934], [7139, -22801], [7631, -22697], _
    [8165, -22717], [8680, -22761], [9192, -22881], [9678, -23014], [10174, -23118], [10705, -23229], _
    [11199, -23451], [11346, -23530], [11788, -24030] _
]

; ---- The caves ----
Global Const $MSN_FB_REST_MS = 30000 ; per waypoint in the caves, max wait for the party to recover
Global Const $MSN_FB_SENTRY1 = 6483, $MSN_FB_SENTRY1_X = 15115, $MSN_FB_SENTRY1_Y = 6248
Global Const $MSN_FB_EXIT1_X = 18621, $MSN_FB_EXIT1_Y = 15927 ; level 1's way-down marker once the Sentry's deciphered
Global Const $MSN_FB_SENTRY2 = 6484, $MSN_FB_SENTRY2_X = 13705, $MSN_FB_SENTRY2_Y = -8282
Global Const $MSN_FB_EXIT2_X = 17281, $MSN_FB_EXIT2_Y = -10366
; Recorded crossing spots of the ways down: level 1 (18914,15958 / 18930,15950), level 2 (16975,-10220)
Global Const $MSN_FB_IN1_X = 18920, $MSN_FB_IN1_Y = 15955, $MSN_FB_IN2_X = 16975, $MSN_FB_IN2_Y = -10220
Global Const $MSN_FB_GUARDIAN = 6960, $MSN_FB_GUARDIAN_X = -14390, $MSN_FB_GUARDIAN_Y = -17024
Global Const $MSN_FB_HOLD_X = -11700, $MSN_FB_HOLD_Y = -16620 ; pull-to spot, ~2700 back down the way in
Global Const $MSN_FB_HOLD_RANGE = 1200 ; foes this near the hold are fought
Global Const $MSN_FB_LEASH = 1500 ; fight leash from the hold
Global Const $MSN_FB_PULLS = 3 ; pulls before going to him instead
Global Const $MSN_FB_COME_MS = 15000 ; wait at the hold this long after a pull
Global Const $MSN_FB_GUARDIAN_MS = 6 * 60000
; Forward from the hold to pull him (no further: ~1250 short of him)
Global Const $g_a_MsnFbPull[3][2] = [[-12200, -16720], [-12700, -16800], [-13150, -16850]]
; The heroes' flags, just behind the hold, spread across the corridor
Global Const $g_a_MsnFbFlags[7][2] = [[-11350, -16560], [-11300, -16400], [-11300, -16720], _
        [-11100, -16480], [-11100, -16640], [-10950, -16400], [-10950, -16560]]

Global Const $g_a_MsnFbL1ToSentry[31][2] = [ _
    [9324, 18831], [9280, 18296], [9251, 17795], [9552, 17357], [10052, 17301], [10553, 17280], _
    [11080, 17173], [11535, 16953], [12039, 16784], [12423, 16455], [12550, 15939], [12474, 15400], _
    [12473, 14885], [12670, 14415], [12992, 14000], [13282, 13588], [13713, 13279], [14034, 12891], _
    [14254, 12438], [14486, 11961], [14672, 11464], [14802, 10977], [14925, 10487], [15038, 9995], _
    [15193, 9485], [15364, 8990], [15512, 8511], [15645, 7987], [15634, 7485], [15533, 6995], _
    [15459, 6637] _
]
Global Const $g_a_MsnFbL1ToExit[21][2] = [ _
    [15441, 6591], [15532, 7113], [15638, 7613], [15733, 8106], [15832, 8616], [15930, 9113], _
    [16086, 9620], [16276, 10087], [16452, 10560], [16620, 11033], [16810, 11522], [17008, 11984], _
    [17169, 12495], [17272, 12988], [17291, 13505], [17394, 14015], [17521, 14500], [17749, 14990], _
    [17979, 15438], [18393, 15782], [18874, 15947] _
]
Global Const $g_a_MsnFbL2ToSentry[54][2] = [ _
    [913, 7998], [485, 7703], [252, 7226], [69, 6758], [-81, 6277], [-193, 5783], _
    [-195, 5250], [156, 4892], [478, 4504], [814, 4128], [1161, 3766], [1535, 3426], _
    [1916, 3097], [2362, 2808], [2880, 2881], [3399, 2986], [3865, 3186], [3398, 3414], _
    [3857, 3165], [4257, 2805], [4665, 2457], [4943, 2025], [5095, 1538], [5312, 1085], _
    [5557, 646], [5847, 235], [6319, 18], [6606, -412], [6837, -858], [7068, -1306], _
    [7310, -1774], [7538, -2223], [7911, -2575], [8351, -2293], [8685, -1901], [9073, -1585], _
    [9498, -1321], [10009, -1329], [10503, -1486], [10972, -1732], [11314, -2101], [11522, -2574], _
    [11648, -3062], [11927, -3504], [12413, -3665], [12935, -3731], [13234, -4166], [13338, -4659], _
    [13433, -5154], [13506, -5652], [13475, -6155], [13580, -6672], [13602, -7199], [13598, -7402] _
]
Global Const $g_a_MsnFbL2ToExit[10][2] = [ _
    [13597, -7444], [13700, -7942], [14025, -8334], [14456, -8619], [14902, -8876], [15350, -9135], _
    [15783, -9408], [16200, -9692], [16617, -9976], [16970, -10217] _
]
Global Const $g_a_MsnFbL3ToHold[23][2] = [ _
    [-1938, -19075], [-2407, -18856], [-2901, -18771], [-3401, -18709], [-3916, -18662], [-4421, -18680], _
    [-4923, -18673], [-5422, -18621], [-5897, -18431], [-6222, -18002], [-6509, -17590], [-6814, -17170], _
    [-7150, -16773], [-7541, -16412], [-8004, -16188], [-8508, -16131], [-9005, -16028], [-9495, -16133], _
    [-9988, -16227], [-10480, -16335], [-10971, -16445], [-11459, -16568], [-11700, -16620] _
]

; True once the quest is completed (out of its attempts or stopped: False)
Func Msn_RunFindingTheBloodstone()
    ; Back after a reconnect in Sparkfly Swamp or the caves: carry on from there
    Local $l_i_Here = Map_GetMapID()
    If $l_i_Here <> $MSN_FB_SWAMP And $l_i_Here <> $MSN_FB_L1 And $l_i_Here <> $MSN_FB_L2 And $l_i_Here <> $MSN_FB_L3 Then $l_i_Here = $MSN_FB_SWAMP
    If Msn_CarryingOn($l_i_Here) Then
        If Msn_FbFromHere() Then Return True
        If Msn_ShouldStop() Then Return False
        $g_s_MsnCarryOn = ""
        If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_FB_OUTPOST)
    EndIf

    For $l_i_Attempt = 1 To Msn_Attempts($MSN_FB_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_FB_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        ; During a load the quest log reads empty: wait, or the quest would be fetched again
        Local $l_h_Load = TimerInit()
        While (Map_GetInstanceInfo("IsLoading") Or Agent_GetAgentPtr(-2) = 0) And TimerDiff($l_h_Load) < 30000
            Sleep(500)
        WEnd
        Sleep(2000)
        If Not Msn_FbGetQuest() Then Return False
        If Not Msn_TravelInto($MSN_FB_OUTPOST, "Gadd's Encampment") Then Return False
        If Not Msn_SetMissionMode() Then Return False
        Msn_Log("Finding the Bloodstone (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_FB_ATTEMPTS) & "): out to Sparkfly Swamp.")
        Msn_Log("Waiting 3 s for the outpost to settle.")
        Sleep(3000)
        Msn_SaveStep(0) ; fresh go
        If Not Msn_FbBartholos() Then Return False
        If Msn_AtcWalkInto($g_a_MsnFbToSwamp, $MSN_FB_SWAMP) Then
            If Msn_FbFromHere() Then Return True
        Else
            Msn_Log("Didn't get out into Sparkfly Swamp.")
        EndIf
        If Msn_ShouldStop() Then Return False
        If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_FB_OUTPOST)
    Next
    Return False
EndFunc

; Quests in the log: Finding Gadd, if present, goes first and must be at a stage the bot does (Sparkfly Swamp).
; Without it, Finding the Bloodstone from the Scrying Pool. False if neither works.
Func Msn_FbGetQuest()
    If Quest_GetQuestInfo($MSN_FB_GADD_QUEST, "HasQuest") Then
        Local $l_i_To = Quest_GetQuestInfo($MSN_FB_GADD_QUEST, "MapTo")
        If $l_i_To <> $MSN_FB_SWAMP And $l_i_To <> $MSN_FB_OUTPOST Then
            Msn_Log("Finding Gadd is in the quest log, but not yet at Gadd's Encampment (the Shards of Orr come first) — the bot doesn't do that part.")
            Return False
        EndIf
        Msn_Log("Finding Gadd is in the quest log — doing it first, then Finding the Bloodstone.")
        Return True
    EndIf
    Return Msn_PoolQuest($MSN_FB_QUEST, $MSN_FB_POOL_QUEST, "Finding the Bloodstone")
EndFunc

; Finding Gadd at "Rendezvous there with Bartholos" (marker on him in Gadd's Encampment): talk (0x833304) till the
; quest's map becomes 558. True if there was nothing to do.
Func Msn_FbBartholos()
    If Not Quest_GetQuestInfo($MSN_FB_GADD_QUEST, "HasQuest") Then Return True
    If Quest_GetQuestInfo($MSN_FB_GADD_QUEST, "MapTo") <> $MSN_FB_OUTPOST Then Return True
    For $l_i_Try = 1 To $MSN_FB_TRIES
        If Msn_ShouldStop() Then Return False
        If $l_i_Try > 1 Then
            Msn_Log("Bartholos hasn't sent us on — up to him and asking again (try " & $l_i_Try & " of " & $MSN_FB_TRIES & ").")
            Msn_WalkUpTo($MSN_FB_BARTHOLOS_X, $MSN_FB_BARTHOLOS_Y, $l_i_Try)
        EndIf
        If Msn_TalkToNpc($MSN_FB_BARTHOLOS, $MSN_FB_BARTHOLOS_X, $MSN_FB_BARTHOLOS_Y, "Bartholos") Then
            Sleep(1000)
            Ui_Dialog(0x833304)
        EndIf
        Local $l_h_Wait = TimerInit()
        While Quest_GetQuestInfo($MSN_FB_GADD_QUEST, "MapTo") = $MSN_FB_OUTPOST And TimerDiff($l_h_Wait) < 5000
            Sleep(250)
        WEnd
        If Quest_GetQuestInfo($MSN_FB_GADD_QUEST, "MapTo") = $MSN_FB_SWAMP Then
            Msn_Log("Bartholos has sent us on to Sparkfly Swamp.")
            Return True
        EndIf
    Next
    Msn_Log("Bartholos never sent us on to Sparkfly Swamp.")
    Return False
EndFunc

; From wherever we are (Sparkfly Swamp, or the caves after a reconnect). True once the quest's done.
Func Msn_FbFromHere()
    Msn_MissionStart()
    $g_b_MsnFormations = True ; heroes fanned out in fights
    ; Where we are only once loaded (read mid-load, the swamp was taken for the caves and the quest "done")
    Local $l_h_Load = TimerInit()
    While (Map_GetInstanceInfo("IsLoading") Or Agent_GetAgentPtr(-2) = 0) And TimerDiff($l_h_Load) < 30000
        If Msn_ShouldStop() Then Return False
        Sleep(500)
    WEnd
    Local $l_i_Map = Map_GetMapID(), $l_b_Done = False
    If $l_i_Map = $MSN_FB_SWAMP Then
        If Msn_FbSwamp() Then $l_b_Done = Msn_FbInside()
    ElseIf $l_i_Map = $MSN_FB_L1 Or $l_i_Map = $MSN_FB_L2 Or $l_i_Map = $MSN_FB_L3 Then
        $l_b_Done = Msn_FbInside()
    Else
        Msn_Log("Not in Sparkfly Swamp or the Bloodstone Caves (map " & $l_i_Map & ") — can't carry on from here.")
    EndIf
    Party_CancelAll()
    Msn_FormHold(False)
    $g_b_MsnFormations = False
    $g_b_Vanquisher_TransitOnly = False
    If Not $l_b_Done And Msn_PartyWiped() Then Msn_Log("The party died — the quest failed.")
    Return $l_b_Done
EndFunc

; ---- Sparkfly Swamp: Finding Gadd if it's in the log, then into the caves by the Inscription Stone ----

; Steps 1-6, numbered for carrying on after a reconnect (Msn_Step); each checks Finding Gadd's marker first. True
; once in the caves' first level.
Func Msn_FbSwamp()
    If Msn_Step(1, "the Asuran Bodyguard blessing") Then Msn_FbBlessing()
    If Quest_GetQuestInfo($MSN_FB_GADD_QUEST, "HasQuest") Then
        If Msn_Step(2, "Finding Gadd: Livia") Then
            If Msn_FbGaddMarkerAt($MSN_FB_LIVIA_X, $MSN_FB_LIVIA_Y) Then
                If Not Msn_FbWalk($g_a_MsnFbToLivia, "To Livia") Then Return Msn_FbEnded()
                If Not Msn_FbTalkLivia() Then Return Msn_FbEnded()
            EndIf
        EndIf
        If Msn_Step(3, "Finding Gadd: the first Inscribed Ettin") Then
            If Not Msn_FbEttin(0, $g_a_MsnFbToEttin1) Then Return Msn_FbEnded()
        EndIf
        If Msn_Step(4, "Finding Gadd: the second Inscribed Ettin") Then
            If Not Msn_FbEttin(1, $g_a_MsnFbToEttin2) Then Return Msn_FbEnded()
        EndIf
        If Msn_Step(5, "Finding Gadd: the third Inscribed Ettin") Then
            If Not Msn_FbEttin(2, $g_a_MsnFbToEttin3) Then Return Msn_FbEnded()
        EndIf
        If Msn_Step(6, "Finding Gadd: back to the Inscription Stone") Then
            If Not Msn_FbWalk($g_a_MsnFbToStone, "Back to the Inscription Stone") Then Return Msn_FbEnded()
            If Not Msn_FbGaddReward() Then Return Msn_FbEnded()
        EndIf
    Else
        If Msn_Step(6, "to the Inscription Stone") Then
            If Not Msn_FbWalk($g_a_MsnFbPoolToStone, "To the Inscription Stone") Then Return Msn_FbEnded()
        EndIf
    EndIf
    Return Msn_FbEnterCaves()
EndFunc

; A stretch of the recorded path from the point nearest us (restarted after a fight or reconnect).
; $a_s_AtPoint: called at each waypoint (the caves rest there, Msn_FbRest).
Func Msn_FbWalk(Const ByRef $a_a_Path, $a_s_Name, $a_s_AtPoint = "")
    Local $l_i_Last = UBound($a_a_Path) - 1
    Return Msn_MissionWalk($a_a_Path, Msn_NearestPoint($a_a_Path, 0, $l_i_Last), $l_i_Last, $a_s_Name, $MSN_M_FIGHT_RANGE, $a_s_AtPoint)
EndFunc

; Finding Gadd's marker is at (X, Y)
Func Msn_FbGaddMarkerAt($a_f_X, $a_f_Y)
    If Not Quest_GetQuestInfo($MSN_FB_GADD_QUEST, "HasQuest") Then Return False
    Local $l_f_X = Number(Quest_GetQuestInfo($MSN_FB_GADD_QUEST, "MarkerX")), $l_f_Y = Number(Quest_GetQuestInfo($MSN_FB_GADD_QUEST, "MarkerY"))
    Return Abs($l_f_X - $a_f_X) < 100 And Abs($l_f_Y - $a_f_Y) < 100
EndFunc

; Up to $a_i_Ms for Finding Gadd's marker to leave (X, Y) (or the quest to leave the log). True once it has.
Func Msn_FbAwaitMarkerOff($a_f_X, $a_f_Y, $a_i_Ms)
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $a_i_Ms
        If Not Msn_FbGaddMarkerAt($a_f_X, $a_f_Y) Then Return True
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        Sleep(250)
    WEnd
    Return Not Msn_FbGaddMarkerAt($a_f_X, $a_f_Y)
EndFunc

; Weapon Krewe Member's Asuran Bodyguard (0x84), checked by its effect. Optional: not a reason to stop.
Func Msn_FbBlessing()
    For $l_i_Try = 1 To 3
        If Agent_GetAgentEffectInfo(-2, $MSN_FB_BLESSING) <> 0 Then
            Msn_Log("Asuran Bodyguard is on.")
            Return
        EndIf
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return
        If Msn_TalkToNpc($MSN_FB_KREWE, $MSN_FB_KREWE_X, $MSN_FB_KREWE_Y, "Weapon Krewe Member") Then
            Sleep(1000)
            Ui_Dialog(0x84)
            Sleep(1500)
        EndIf
    Next
    If Agent_GetAgentEffectInfo(-2, $MSN_FB_BLESSING) <> 0 Then
        Msn_Log("Asuran Bodyguard is on.")
    Else
        Msn_Log("Didn't get the Asuran Bodyguard blessing — going on without it.")
    EndIf
EndFunc

; Livia (0x833304): marker moves to the first Ettin. Retried from beside her.
Func Msn_FbTalkLivia()
    For $l_i_Try = 1 To $MSN_FB_TRIES
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If $l_i_Try > 1 Then
            Msn_Log("Livia hasn't sent us after the Ettins — up to her and asking again (try " & $l_i_Try & " of " & $MSN_FB_TRIES & ").")
            Msn_WalkUpTo($MSN_FB_LIVIA_X, $MSN_FB_LIVIA_Y, $l_i_Try)
        EndIf
        If Msn_TalkToNpc($MSN_FB_LIVIA, $MSN_FB_LIVIA_X, $MSN_FB_LIVIA_Y, "Livia") Then
            Sleep(1000)
            Ui_Dialog(0x833304)
        EndIf
        If Msn_FbAwaitMarkerOff($MSN_FB_LIVIA_X, $MSN_FB_LIVIA_Y, 5000) Then
            Msn_Log("Livia's sent us after the Inscribed Ettins.")
            Return True
        EndIf
    Next
    Return False
EndFunc

; An Inscribed Ettin with the marker on it: kill it, give Livia time to take the inscription (marker moves on); if
; she doesn't, stand by the body so she comes. True once the marker's moved.
Func Msn_FbEttin($a_i_Idx, Const ByRef $a_a_Path)
    Local $l_i_Model = $g_a_MsnFbEttins[$a_i_Idx][0]
    Local $l_f_MX = $g_a_MsnFbEttins[$a_i_Idx][1], $l_f_MY = $g_a_MsnFbEttins[$a_i_Idx][2]
    Local $l_s_Name = "Inscribed Ettin " & ($a_i_Idx + 1)
    If Not Msn_FbGaddMarkerAt($l_f_MX, $l_f_MY) Then Return True ; already taken (reconnect)
    For $l_i_Try = 1 To $MSN_FB_TRIES
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Not Msn_FbWalk($a_a_Path, "To " & $l_s_Name) Then Return False
        Msn_KillBoss($l_i_Model, $l_f_MX, $l_f_MY, $l_s_Name, $MSN_FB_SWAMP, $MSN_FB_ETTIN_MS)
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_FbAwaitMarkerOff($l_f_MX, $l_f_MY, $MSN_FB_INSCRIBE_MS) Then
            Msn_Log("Livia has " & $l_s_Name & "'s inscription.")
            Return True
        EndIf
        ; No inscription yet: to the body for Livia
        Local $l_f_BX = $g_a_MsnFbEttins[$a_i_Idx][3], $l_f_BY = $g_a_MsnFbEttins[$a_i_Idx][4]
        Local $l_i_Body = Msn_FbEttinBody($l_i_Model)
        If $l_i_Body <> 0 Then
            $l_f_BX = Agent_GetAgentInfo($l_i_Body, "X")
            $l_f_BY = Agent_GetAgentInfo($l_i_Body, "Y")
        EndIf
        Msn_Log("No inscription from " & $l_s_Name & " yet — standing by its body for Livia (try " & $l_i_Try & " of " & $MSN_FB_TRIES & ").")
        Msn_WalkUpTo($l_f_BX, $l_f_BY, $l_i_Try)
        If Msn_FbAwaitMarkerOff($l_f_MX, $l_f_MY, $MSN_FB_INSCRIBE_MS) Then
            Msn_Log("Livia has " & $l_s_Name & "'s inscription.")
            Return True
        EndIf
    Next
    Msn_Log("Livia never took " & $l_s_Name & "'s inscription.")
    Return False
EndFunc

; A dead Ettin of this model, or 0
Func Msn_FbEttinBody($a_i_Model)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber") = $a_i_Model And Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "IsDead") Then Return Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID")
    Next
    Return 0
EndFunc

; Back at the Inscription Stone: stone (marker to Gadd), Gadd (0x833304, marker back to the stone), stone "Accept"
; (0x833307) adds Finding the Bloodstone. Each part checked by marker or quest log, and retried.
Func Msn_FbGaddReward()
    For $l_i_Try = 1 To $MSN_FB_TRIES
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Not Quest_GetQuestInfo($MSN_FB_GADD_QUEST, "HasQuest") Then ExitLoop
        If Msn_FbGaddMarkerAt($MSN_FB_STONE_X, $MSN_FB_STONE_Y) And Not Msn_FbGaddDecoded() Then
            ; The stone first: hands over to Gadd
            If $l_i_Try > 1 Then Msn_WalkUpTo($MSN_FB_STONE_X, $MSN_FB_STONE_Y, $l_i_Try)
            If Msn_TalkToNpc($MSN_FB_STONE, $MSN_FB_STONE_X, $MSN_FB_STONE_Y, "Inscription Stone") Then
                If Msn_FbAwaitMarkerOff($MSN_FB_STONE_X, $MSN_FB_STONE_Y, 5000) Then Msn_Log("The stone's sent us to Gadd.")
                Ui_Dialog(0x80) ; "I'll be on my way."
                Sleep(500)
            EndIf
        EndIf
        If Not Msn_FbGaddMarkerAt($MSN_FB_STONE_X, $MSN_FB_STONE_Y) Then
            ; Gadd decodes the inscriptions, back to the stone
            Local $l_i_Gadd = Msn_FindNpc($MSN_FB_GADD, Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
            Local $l_f_GX = $MSN_FB_STONE_X, $l_f_GY = $MSN_FB_STONE_Y
            If $l_i_Gadd <> 0 Then
                $l_f_GX = Agent_GetAgentInfo($l_i_Gadd, "X")
                $l_f_GY = Agent_GetAgentInfo($l_i_Gadd, "Y")
            EndIf
            If Msn_TalkToNpc($MSN_FB_GADD, $l_f_GX, $l_f_GY, "Gadd") Then
                Sleep(1000)
                Ui_Dialog(0x833304)
                Sleep(1000)
            EndIf
            If Not Msn_FbGaddMarkerAt($MSN_FB_STONE_X, $MSN_FB_STONE_Y) Then
                Msn_Log("Gadd hasn't sent us back to the stone (try " & $l_i_Try & " of " & $MSN_FB_TRIES & ").")
                ContinueLoop
            EndIf
            Msn_Log("Gadd has decoded the inscriptions.")
            $g_b_MsnFbDecoded = True
        EndIf
        ; The stone again: Finding Gadd's reward
        If Msn_TalkToNpc($MSN_FB_STONE, $MSN_FB_STONE_X, $MSN_FB_STONE_Y, "Inscription Stone") Then
            Sleep(1000)
            Ui_Dialog(0x833307)
            Local $l_h_Wait = TimerInit()
            While Quest_GetQuestInfo($MSN_FB_GADD_QUEST, "HasQuest") And TimerDiff($l_h_Wait) < 5000
                Sleep(250)
            WEnd
        EndIf
        If Not Quest_GetQuestInfo($MSN_FB_GADD_QUEST, "HasQuest") Then ExitLoop
        Msn_Log("The Inscription Stone hasn't given Finding Gadd's reward (try " & $l_i_Try & " of " & $MSN_FB_TRIES & ").")
    Next
    $g_b_MsnFbDecoded = False
    If Quest_GetQuestInfo($MSN_FB_GADD_QUEST, "HasQuest") Then
        Msn_Log("Couldn't finish Finding Gadd at the Inscription Stone.")
        Return False
    EndIf
    Msn_Log("Finding Gadd is done.")
    $g_b_MsnFbRewarded = True
    Return True
EndFunc

; Gadd decoded the inscriptions this go (marker back on the stone for the reward, not the first visit)
Func Msn_FbGaddDecoded()
    Return $g_b_MsnFbDecoded
EndFunc

; Inscription Stone: "Examine the inscription lock." "Yes." (0x84), retried till level 1 loads. Right after Finding
; Gadd's reward the question is already open; otherwise a talk opens it.
Func Msn_FbEnterCaves()
    For $l_i_Try = 1 To $MSN_FB_TRIES
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Map_GetMapID() = $MSN_FB_L1 Then Return True
        If $l_i_Try > 1 Then
            Msn_Log("Not in the Bloodstone Caves — up to the Inscription Stone and asking again (try " & $l_i_Try & " of " & $MSN_FB_TRIES & ").")
            Msn_WalkUpTo($MSN_FB_STONE_X, $MSN_FB_STONE_Y, $l_i_Try)
        EndIf
        If $l_i_Try > 1 Or Not Msn_FbStoneAsking() Then
            If Msn_TalkToNpc($MSN_FB_STONE, $MSN_FB_STONE_X, $MSN_FB_STONE_Y, "Inscription Stone") Then Sleep(1000)
        EndIf
        Msn_FbLeaving()
        Ui_Dialog(0x84)
        Local $l_h_Wait = TimerInit()
        While TimerDiff($l_h_Wait) < 30000
            If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
            If Msn_AtcAwaitMap($MSN_FB_L1, 1000) Then
                Msn_Log("In the Bloodstone Caves.")
                Return True
            EndIf
            If Map_GetMapID() = $MSN_FB_SWAMP And Not Map_GetInstanceInfo("IsLoading") And Not Game_GetGameInfo("IsCinematic") And TimerDiff($l_h_Wait) > 8000 Then ExitLoop
        WEnd
    Next
    Return Map_GetMapID() = $MSN_FB_L1
EndFunc

; The stone's question is already open (Finding Gadd's reward just taken; once only)
Func Msn_FbStoneAsking()
    Local $l_b_Asking = $g_b_MsnFbRewarded And Agent_GetDistanceToXY($MSN_FB_STONE_X, $MSN_FB_STONE_Y) < 400
    $g_b_MsnFbRewarded = False
    Return $l_b_Asking
EndFunc

; A step failed: True only if we're in the caves anyway
Func Msn_FbEnded()
    If Msn_ShouldStop() Or Msn_PartyWiped() Then Return False
    Return Map_GetMapID() = $MSN_FB_L1
EndFunc

; ---- The Bloodstone Caves ----

; The three levels, slower and safer than the recorded run, for Hard Mode and weaker teams:
; - Each waypoint waits till the party recovers (Msn_FbRest): the Aura of the Bloodstone heals foes near each death.
; - Levels 1-2: kill the Inscribed Sentry (6483, 6484); Gadd deciphers it and the marker moves to the way down.
; - Level 3: the Inscribed Guardian (6960) is pulled back to the heroes (his Enchanted Scythes turn hostile). His
;   death gives the reward, a cinematic, and Gadd's Encampment.
; Steps 7-12 (Msn_Step), for carrying on after a reconnect.
Func Msn_FbInside()
    Local $l_i_At = Map_GetMapID()
    If $l_i_At <> $MSN_FB_L1 And $l_i_At <> $MSN_FB_L2 And $l_i_At <> $MSN_FB_L3 Then
        Msn_Log("Not in the Bloodstone Caves (map " & $l_i_At & ").")
        Return False
    EndIf
    ; The quest log reads empty during a load: settled first, then up to 10 s for the quest to show
    Local $l_h_Quest = TimerInit()
    While (Map_GetInstanceInfo("IsLoading") Or Agent_GetAgentPtr(-2) = 0 Or Not Quest_GetQuestInfo($MSN_FB_QUEST, "HasQuest")) And TimerDiff($l_h_Quest) < 40000
        If Msn_ShouldStop() Then Return False
        If Not Map_GetInstanceInfo("IsLoading") And Agent_GetAgentPtr(-2) <> 0 And TimerDiff($l_h_Quest) > 10000 And Not Quest_GetQuestInfo($MSN_FB_QUEST, "HasQuest") Then ExitLoop
        Sleep(500)
    WEnd
    If Not Quest_GetQuestInfo($MSN_FB_QUEST, "HasQuest") Then
        Msn_Log("In the Bloodstone Caves without Finding the Bloodstone in the quest log.")
        Return False
    EndIf
    If Map_GetMapID() = $MSN_FB_L1 Then
        Msn_FbSettle()
        Msn_MissionStart()
        If Msn_Step(7, "level 1: the Inscribed Sentry") Then
            If Not Msn_FbSentry($MSN_FB_SENTRY1, $MSN_FB_SENTRY1_X, $MSN_FB_SENTRY1_Y, $MSN_FB_EXIT1_X, $MSN_FB_EXIT1_Y, $g_a_MsnFbL1ToSentry, $MSN_FB_L1, "level 1") Then Return Msn_FbCavesEnded()
        EndIf
        If Msn_Step(8, "level 1: down to level 2") Then
            If Not Msn_FbDown($g_a_MsnFbL1ToExit, $MSN_FB_IN1_X, $MSN_FB_IN1_Y, $MSN_FB_L2, "Level 1, to the way down") Then Return Msn_FbCavesEnded()
        EndIf
    EndIf
    If Map_GetMapID() = $MSN_FB_L2 Then
        Msn_FbSettle()
        Msn_MissionStart()
        If Msn_Step(9, "level 2: the Inscribed Sentry") Then
            If Not Msn_FbSentry($MSN_FB_SENTRY2, $MSN_FB_SENTRY2_X, $MSN_FB_SENTRY2_Y, $MSN_FB_EXIT2_X, $MSN_FB_EXIT2_Y, $g_a_MsnFbL2ToSentry, $MSN_FB_L2, "level 2") Then Return Msn_FbCavesEnded()
        EndIf
        If Msn_Step(10, "level 2: down to level 3") Then
            If Not Msn_FbDown($g_a_MsnFbL2ToExit, $MSN_FB_IN2_X, $MSN_FB_IN2_Y, $MSN_FB_L3, "Level 2, to the way down") Then Return Msn_FbCavesEnded()
        EndIf
    EndIf
    If Map_GetMapID() <> $MSN_FB_L3 Then Return Msn_FbCavesEnded()
    Msn_FbSettle()
    Msn_MissionStart()
    If Msn_Step(11, "level 3: to the Inscribed Guardian") Then
        If Not Msn_FbWalk($g_a_MsnFbL3ToHold, "Level 3, to the Inscribed Guardian", "Msn_FbRest") Then Return Msn_FbCavesEnded()
    EndIf
    If Msn_Step(12, "level 3: the Inscribed Guardian") Then
        If Not Msn_FbGuardian() Then Return Msn_FbCavesEnded()
    EndIf
    Return Msn_FbFinish()
EndFunc

; At a waypoint: on once the party's recovered (us >= 60%, no hero dead), up to 30 s, fighting meanwhile. False only
; if we're stopped or down.
Func Msn_FbRest()
    If Msn_PartyReady($MSN_FB_REST_MS) Then Return True
    Return Not (Msn_ShouldStop() Or Msn_MissionDown())
EndFunc

; Finding the Bloodstone's marker is at (X, Y)
Func Msn_FbMarkerAt($a_f_X, $a_f_Y)
    If Not Quest_GetQuestInfo($MSN_FB_QUEST, "HasQuest") Then Return False
    Local $l_f_X = Number(Quest_GetQuestInfo($MSN_FB_QUEST, "MarkerX")), $l_f_Y = Number(Quest_GetQuestInfo($MSN_FB_QUEST, "MarkerY"))
    Return Abs($l_f_X - $a_f_X) < 150 And Abs($l_f_Y - $a_f_Y) < 150
EndFunc

; Up to $a_i_Ms for the marker to show the way down at (X, Y). True once it does.
Func Msn_FbAwaitMarkerOn($a_f_X, $a_f_Y, $a_i_Ms)
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $a_i_Ms
        If Msn_FbMarkerAt($a_f_X, $a_f_Y) Then Return True
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        Sleep(250)
    WEnd
    Return Msn_FbMarkerAt($a_f_X, $a_f_Y)
EndFunc

; A level's Inscribed Sentry: kill it, give Gadd time to decipher (marker moves to the way down); if not, stand by
; the body so Gadd comes, and look for the Sentry again. True once the marker's on the way down (at once if already).
Func Msn_FbSentry($a_i_Model, $a_f_X, $a_f_Y, $a_f_ExitX, $a_f_ExitY, Const ByRef $a_a_Path, $a_i_Map, $a_s_Level)
    If Msn_FbMarkerAt($a_f_ExitX, $a_f_ExitY) Then Return True
    Local $l_s_Name = "the Inscribed Sentry on " & $a_s_Level
    For $l_i_Try = 1 To $MSN_FB_TRIES
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Not Msn_FbWalk($a_a_Path, "To " & $l_s_Name, "Msn_FbRest") Then Return False
        Msn_KillBoss($a_i_Model, $a_f_X, $a_f_Y, $l_s_Name, $a_i_Map, $MSN_FB_ETTIN_MS)
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_FbAwaitMarkerOn($a_f_ExitX, $a_f_ExitY, $MSN_FB_INSCRIBE_MS) Then
            Msn_Log("Gadd has deciphered " & $l_s_Name & " — the way down is open.")
            Return True
        EndIf
        Local $l_f_BX = $a_f_X, $l_f_BY = $a_f_Y, $l_i_Body = Msn_FbEttinBody($a_i_Model)
        If $l_i_Body <> 0 Then
            $l_f_BX = Agent_GetAgentInfo($l_i_Body, "X")
            $l_f_BY = Agent_GetAgentInfo($l_i_Body, "Y")
        EndIf
        Msn_Log("The way down isn't open yet — standing by " & $l_s_Name & "'s body for Gadd (try " & $l_i_Try & " of " & $MSN_FB_TRIES & ").")
        Msn_WalkUpTo($l_f_BX, $l_f_BY, $l_i_Try)
        If Msn_FbAwaitMarkerOn($a_f_ExitX, $a_f_ExitY, $MSN_FB_INSCRIBE_MS) Then
            Msn_Log("Gadd has deciphered " & $l_s_Name & " — the way down is open.")
            Return True
        EndIf
    Next
    Msn_Log("The way down never opened on " & $a_s_Level & ".")
    Return False
EndFunc

; To the way down at the marker and into it till the next level loads; the last stretch retried a different way in
; each time. True once in the next level.
Func Msn_FbDown(Const ByRef $a_a_Path, $a_f_InX, $a_f_InY, $a_i_Next, $a_s_Name)
    For $l_i_Try = 1 To $MSN_FB_TRIES
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Map_GetMapID() = $a_i_Next Then Return True
        If Not Msn_FbWalk($a_a_Path, $a_s_Name, "Msn_FbRest") Then
            If Map_GetMapID() = $a_i_Next Or Map_GetInstanceInfo("IsLoading") Then Return Msn_AtcAwaitMap($a_i_Next, 30000)
            Return False
        EndIf
        ; The way in: from the path's second-last point through the crossing spot
        Local $l_i_Last = UBound($a_a_Path) - 1
        Local $l_f_DX = $a_f_InX - $a_a_Path[$l_i_Last - 1][0], $l_f_DY = $a_f_InY - $a_a_Path[$l_i_Last - 1][1]
        Local $l_f_Len = Sqrt($l_f_DX ^ 2 + $l_f_DY ^ 2)
        If $l_f_Len = 0 Then $l_f_Len = 1
        ; Shifted sideways on later tries (0, +150, -150, +300, -300)
        Local $l_f_Side = Ceiling(($l_i_Try - 1) / 2) * 150 * (Mod($l_i_Try, 2) = 0 ? 1 : -1)
        Msn_FbLeaving()
        ; The crossing spot, then on its heading, standing still at each for Gadd to open it. The trigger is near the middle,
        ; not on the marker or the left side.
        For $l_i_Depth = 0 To 900 Step 300
            Local $l_f_TX = $a_f_InX + $l_f_DX / $l_f_Len * $l_i_Depth - $l_f_DY / $l_f_Len * $l_f_Side
            Local $l_f_TY = $a_f_InY + $l_f_DY / $l_f_Len * $l_i_Depth + $l_f_DX / $l_f_Len * $l_f_Side
            If $l_i_Depth = 0 Then
                Msn_Log("Into the way down at (" & Round($l_f_TX) & ", " & Round($l_f_TY) & "), where it was crossed before — waiting there for Gadd to open it.")
            Else
                Msn_Log("Into the way down, " & $l_i_Depth & " further in — waiting there for Gadd to open it.")
            EndIf
            If Msn_FbStandIn($l_f_TX, $l_f_TY, $l_i_Depth = 0 ? 45000 : 30000, $a_i_Next) Then Return Msn_AtcAwaitMap($a_i_Next, 30000)
            If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        Next
        Msn_Log("Not down yet — the way in again (try " & $l_i_Try & " of " & $MSN_FB_TRIES & ").")
        Msn_WalkUpTo($a_f_InX, $a_f_InY, $l_i_Try)
    Next
    Return Map_GetMapID() = $a_i_Next
EndFunc

; To (X, Y) and stand up to $a_i_Ms, fighting, for Gadd to open the way down. Only moves when stopped short (moving
; every half second jittered at the portal). True once the next level's loading.
Func Msn_FbStandIn($a_f_X, $a_f_Y, $a_i_Ms, $a_i_Next)
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $a_i_Ms
        If Msn_ShouldStop() Then Return False
        If Map_GetMapID() = $a_i_Next Or Map_GetInstanceInfo("IsLoading") Then Return True
        If Msn_MissionDown() Then Return False
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        ElseIf Agent_GetDistanceToXY($a_f_X, $a_f_Y) > 100 And Not Agent_GetAgentInfo(-2, "IsMoving") Then
            Map_Move($a_f_X, $a_f_Y)
        EndIf
        Sleep(500)
    WEnd
    Return Map_GetMapID() = $a_i_Next Or Map_GetInstanceInfo("IsLoading")
EndFunc

; Heroes flagged behind the hold across the corridor, each checked and re-flagged if not there
Func Msn_FbFlagHeroes()
    Local $l_i_Heroes = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
    If $l_i_Heroes > 7 Then $l_i_Heroes = 7
    Local $l_i_Off = 0
    For $l_i_Hero = 1 To $l_i_Heroes
        Local $l_f_X = $g_a_MsnFbFlags[$l_i_Hero - 1][0], $l_f_Y = $g_a_MsnFbFlags[$l_i_Hero - 1][1]
        For $l_i_Try = 1 To 3
            Party_CommandHero($l_i_Hero, $l_f_X, $l_f_Y)
            Sleep(300)
            If ComputeDistance(Party_GetHeroFlagInfo($l_i_Hero, "FlagX"), Party_GetHeroFlagInfo($l_i_Hero, "FlagY"), $l_f_X, $l_f_Y) <= 100 Then ExitLoop
        Next
        If ComputeDistance(Party_GetHeroFlagInfo($l_i_Hero, "FlagX"), Party_GetHeroFlagInfo($l_i_Hero, "FlagY"), $l_f_X, $l_f_Y) > 100 Then $l_i_Off += 1
    Next
    Msn_Log("Heroes flagged behind the hold" & ($l_i_Off > 0 ? " — " & $l_i_Off & " flag(s) didn't take" : "") & ".")
EndFunc

; The Guardian's on his way: off his spot, or near the hold already
Func Msn_FbGuardianComing($a_p_Him)
    If $a_p_Him = 0 Then Return False
    Local $l_f_X = Agent_GetAgentInfo($a_p_Him, "X"), $l_f_Y = Agent_GetAgentInfo($a_p_Him, "Y")
    Return ComputeDistance($l_f_X, $l_f_Y, $MSN_FB_GUARDIAN_X, $MSN_FB_GUARDIAN_Y) > 400 Or _
            ComputeDistance($l_f_X, $l_f_Y, $MSN_FB_HOLD_X, $MSN_FB_HOLD_Y) <= $MSN_FB_HOLD_RANGE
EndFunc

; Straight back to the hold, not stopping to fight on the way (up to 10 s)
Func Msn_FbBackToHold()
    Local $l_h_Back = TimerInit()
    While Agent_GetDistanceToXY($MSN_FB_HOLD_X, $MSN_FB_HOLD_Y) > 120 And TimerDiff($l_h_Back) < 10000
        If Msn_ShouldStop() Or Msn_MissionDown() Or GetIsDead(-2) Then Return
        Move($MSN_FB_HOLD_X, $MSN_FB_HOLD_Y, 0)
        Sleep(200)
    WEnd
EndFunc

; A pull: forward along $g_a_MsnFbPull (no further) till the Guardian moves, then straight back. True if he came.
Func Msn_FbPull($a_i_Try)
    Msn_Log("Pulling the Inscribed Guardian: forward till he comes, then back to the heroes (try " & $a_i_Try & ").")
    Local $l_b_Coming = False
    For $l_i_Pt = 0 To UBound($g_a_MsnFbPull) - 1
        Local $l_h_Step = TimerInit()
        While Agent_GetDistanceToXY($g_a_MsnFbPull[$l_i_Pt][0], $g_a_MsnFbPull[$l_i_Pt][1]) > 120 And TimerDiff($l_h_Step) < 8000
            If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_FbOver() Then Return False
            If Msn_FbGuardianComing(Msn_LivingModel($MSN_FB_GUARDIAN)) Then
                $l_b_Coming = True
                ExitLoop 2
            EndIf
            Move($g_a_MsnFbPull[$l_i_Pt][0], $g_a_MsnFbPull[$l_i_Pt][1], 0)
            Sleep(200)
        WEnd
    Next
    If Not $l_b_Coming Then
        Local $l_h_Notice = TimerInit()
        While TimerDiff($l_h_Notice) < 3000 And Not $l_b_Coming
            $l_b_Coming = Msn_FbGuardianComing(Msn_LivingModel($MSN_FB_GUARDIAN))
            Sleep(250)
        WEnd
    EndIf
    Msn_Log($l_b_Coming ? "The Inscribed Guardian is coming — back to the heroes." : "The Inscribed Guardian hasn't moved — back to the heroes all the same.")
    Msn_FbBackToHold()
    Return $l_b_Coming
EndFunc

; Level 3's Inscribed Guardian: heroes flagged behind the hold, he's pulled there and fought on a leash. After
; $MSN_FB_PULLS pulls without him moving, flags down and the party goes to him. True once he's dead or the quest's
; over; False if we died, were stopped, or past $MSN_FB_GUARDIAN_MS.
Func Msn_FbGuardian()
    $g_s_MsnMAt = "the Inscribed Guardian"
    If Msn_FbOver() Then Return True
    Msn_FbBackToHold()
    ; Heroes held by their flags here, not fanned round us (we go out to pull)
    $g_b_MsnFormations = False
    Msn_FormHold(False)
    Msn_FbFlagHeroes()
    $g_f_MsnLeashX = $MSN_FB_HOLD_X
    $g_f_MsnLeashY = $MSN_FB_HOLD_Y
    $g_i_MsnLeashR = $MSN_FB_LEASH
    Local $l_h_Fight = TimerInit(), $l_b_Seen = False, $l_i_Pulls = 0, $l_h_Pulled = 0
    Local $l_b_Done = False
    While TimerDiff($l_h_Fight) < $MSN_FB_GUARDIAN_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then ExitLoop
        If Msn_FbOver() Then
            $l_b_Done = True
            ExitLoop
        EndIf
        Local $l_p_Him = Msn_LivingModel($MSN_FB_GUARDIAN)
        If $l_p_Him <> 0 Then
            $l_b_Seen = True
        ElseIf $l_b_Seen Then
            Msn_Log("The Inscribed Guardian is dead (" & Round(TimerDiff($l_h_Fight) / 1000) & " s).")
            $l_b_Done = True
            ExitLoop
        EndIf
        If Msn_FoesNear($MSN_FB_HOLD_X, $MSN_FB_HOLD_Y, $MSN_FB_HOLD_RANGE) > 0 Or Msn_FoesToFight(600) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_FB_HOLD_RANGE)
            ContinueLoop
        EndIf
        If Agent_GetDistanceToXY($MSN_FB_HOLD_X, $MSN_FB_HOLD_Y) > 200 Then
            Msn_FbBackToHold()
            ContinueLoop
        EndIf
        ; Nothing at the hold: pull, and give him time to come
        If $l_h_Pulled = 0 Or TimerDiff($l_h_Pulled) > $MSN_FB_COME_MS Then
            If $l_i_Pulls >= $MSN_FB_PULLS Then
                Msn_Log("The Inscribed Guardian won't leave his spot after " & $l_i_Pulls & " pulls — the heroes let go, the party goes to him.")
                Msn_GcUnflagHeroes()
                $g_i_MsnLeashR = 0
                Msn_KillBoss($MSN_FB_GUARDIAN, $MSN_FB_GUARDIAN_X, $MSN_FB_GUARDIAN_Y, "the Inscribed Guardian", $MSN_FB_L3, $MSN_FB_GUARDIAN_MS - TimerDiff($l_h_Fight))
                $l_b_Done = Msn_FbOver() Or (Msn_LivingModel($MSN_FB_GUARDIAN) = 0 And Not Msn_PartyWiped())
                ExitLoop
            EndIf
            $l_i_Pulls += 1
            Msn_FbPull($l_i_Pulls)
            $l_h_Pulled = TimerInit()
            ContinueLoop
        EndIf
        Sleep(300)
    WEnd
    $g_i_MsnLeashR = 0
    Msn_GcUnflagHeroes()
    $g_b_MsnFormations = True
    If Not $l_b_Done And Not (Msn_ShouldStop() Or Msn_MissionDown()) Then Msn_Log("Couldn't kill the Inscribed Guardian in " & Round($MSN_FB_GUARDIAN_MS / 60000) & " min.")
    Return $l_b_Done
EndFunc

; The quest's reward given (it leaves the log), or the game moved us out of the caves
Func Msn_FbOver()
    Return Not Quest_GetQuestInfo($MSN_FB_QUEST, "HasQuest") Or Map_GetMapID() <> $MSN_FB_L3
EndFunc

; The Guardian's death ends the quest (cinematic, then Gadd's Encampment). True once the quest's done.
Func Msn_FbFinish()
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 30000 And Quest_GetQuestInfo($MSN_FB_QUEST, "HasQuest")
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        Sleep(500)
    WEnd
    If Quest_GetQuestInfo($MSN_FB_QUEST, "HasQuest") Then
        Msn_Log("The Inscribed Guardian's not dead, or the quest didn't end.")
        Return False
    EndIf
    Msn_Log("Finding the Bloodstone is done.")
    $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 30000 And Not (Map_GetInstanceInfo("IsOutpost") And Not Map_GetInstanceInfo("IsLoading"))
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        Sleep(1000)
    WEnd
    If Not Map_GetInstanceInfo("IsOutpost") Then Msn_AtcMapOut()
    Return True
EndFunc

; A cave step failed: True only if the quest got done anyway. That happens only at the level 3 Guardian, so never on
; levels 1-2; elsewhere the quest must stay out of the log 5 s (it reads empty just after a level loads).
Func Msn_FbCavesEnded()
    If Msn_ShouldStop() Or Msn_PartyWiped() Then Return False
    Local $l_i_Map = Map_GetMapID()
    If $l_i_Map = $MSN_FB_L1 Or $l_i_Map = $MSN_FB_L2 Then Return False
    Local $l_h_Gone = TimerInit()
    While TimerDiff($l_h_Gone) < 5000
        If Quest_GetQuestInfo($MSN_FB_QUEST, "HasQuest") Then Return False
        Sleep(500)
    WEnd
    Return Msn_FbFinish()
EndFunc

; About to load the next level (stone's "Yes.", a way down): remember where we stand
Func Msn_FbLeaving()
    $g_f_MsnFbFromX = Agent_GetAgentInfo(-2, "X")
    $g_f_MsnFbFromY = Agent_GetAgentInfo(-2, "Y")
EndFunc

; A cave level just loaded: up to 30 s for us to be away from the pre-load spot, the level explorable and the quest
; back in the log. The map id changes before the load does, so this avoids acting on a half-loaded level.
Func Msn_FbSettle()
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 30000
        If Msn_ShouldStop() Then Return
        Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
        Local $l_b_Moved = ($g_f_MsnFbFromX = 0 And $g_f_MsnFbFromY = 0) Or ComputeDistance($l_f_X, $l_f_Y, $g_f_MsnFbFromX, $g_f_MsnFbFromY) > 2000
        If Not Map_GetInstanceInfo("IsLoading") And Map_GetInstanceInfo("IsExplorable") And Agent_GetAgentPtr(-2) <> 0 _
                And Not ($l_f_X = 0 And $l_f_Y = 0) And $l_b_Moved And Quest_GetQuestInfo($MSN_FB_QUEST, "HasQuest") Then
            $g_f_MsnFbFromX = 0
            $g_f_MsnFbFromY = 0
            Sleep(1000)
            Return
        EndIf
        Sleep(250)
    WEnd
    $g_f_MsnFbFromX = 0
    $g_f_MsnFbFromY = 0
    Msn_Log("The level hasn't settled after 30 s (still where we were, no position, or the quest isn't in the log) — going on.")
EndFunc
