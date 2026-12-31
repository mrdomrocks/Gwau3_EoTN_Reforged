#include-once

; The Elusive Golemancer (Zaishen Mission 1001), EotN quest 807 out of Rata Sum, through Oola's lab (maps 658-660).
; - Quest from the Scrying Pool if missing (0x64D, 0x327). Rata Sum to Magus Stones; Experiment Krewe blessing (0x84),
;   walk to Blimm (0x86, 0x84). His cinematic opens a bridge: over it into the portal (level 1).
; - Level 1: the far-left Worker Golem, "Go pull that lever" (0x81). It walks to the lever; it deactivates (never dies)
;   if the party strays, then it's talked to again, at most once per 20 s. Then the Golem Disabling Lever, the exit.
; - Level 2: Crystalline Key from the first keyholder to the second (the golems can't be hurt while it's held; jammed
;   in the doorway, back off so they follow, then through). Fire room: beside the Worker Golem, never ahead of it,
;   no fighting, heroes on Guard; at its turnaround, away to the stairs. Then two Worker Golems led onto two plates
;   (walked through so they stop on them). Indestructible Golem never attacked: Flux Matrix charged at the Energy Storage, dropped by him,
;   till he's dead.
; - Level 3: straight to Oola; her cinematic ends the quest (back in Rata Sum).
; Each stage is checked by the quest marker, so a stage already done is skipped.
; - Lab Space (the quest before, taken from Lork in Vlox's Falls by the player) in the log instead: done first, from a
;   recorded run. Blimm in Rata Sum (0x832C04), again by Magus Stones' start (0x832C04), the usual way to the bridge,
;   the Timberland Guardian killed and its Vine Seed (item 24628) picked up, then Blimm wherever he is (0x832C07): Lab
;   Space rewarded, the Golemancer added, and in the same talk 0x86, 0x84 for the bridge cinematic.

Global Const $MSN_EGM_QUEST = 807
Global Const $MSN_EGM_POOL_QUEST = 0x327
Global Const $MSN_EGM_OUTPOST = 640 ; Rata Sum
Global Const $MSN_EGM_MAGUS = 569, $MSN_EGM_L1 = 658, $MSN_EGM_L2 = 659, $MSN_EGM_L3 = 660
Global Const $MSN_EGM_ATTEMPTS = 2
; Lab Space (quest 812)
Global Const $MSN_EGM_LAB = 812
Global Const $MSN_EGM_LAB_TALK = 0x832C04, $MSN_EGM_LAB_DONE = 0x832C07
Global Const $MSN_EGM_LAB_RATA_X = 16024, $MSN_EGM_LAB_RATA_Y = 18468 ; Blimm in Rata Sum (recorded)
Global Const $MSN_EGM_LAB_START_X = 10228, $MSN_EGM_LAB_START_Y = 11488 ; Blimm by Magus Stones' start (recorded)
Global Const $MSN_EGM_GUARDIAN = 6296, $MSN_EGM_GUARDIAN_X = -17452, $MSN_EGM_GUARDIAN_Y = 15077
Global Const $MSN_EGM_VINE = 24628 ; the Vine Seed (item model)
Global Const $MSN_EGM_LAB_TRIES = 3, $MSN_EGM_GUARDIAN_MS = 3 * 60000
Global $g_b_MsnEgmLab = False ; Lab Space to do this go
Global Const $MSN_EGM_AGGRO = 800 ; golems everywhere: only those this near are fought
Global Const $MSN_EGM_WIPES = 3 ; wipes (raised at a shrine, on from there) before a go is given up
Global Const $MSN_EGM_KREWE = 6826, $MSN_EGM_KREWE_X = 14778, $MSN_EGM_KREWE_Y = 13178
Global Const $MSN_EGM_BLESSING = 2481 ; Asuran Bodyguard
Global Const $MSN_EGM_BLIMM = 6776, $MSN_EGM_BLIMM_X = -17451, $MSN_EGM_BLIMM_Y = 14953
Global Const $MSN_EGM_WORKER = 6880
Global Const $MSN_EGM_INDESTRUCTIBLE = 6878
; Level 1
Global Const $MSN_EGM_L1_WORKER_X = -14542, $MSN_EGM_L1_WORKER_Y = 12237
Global Const $MSN_EGM_L1_TALK_MS = 20000, $MSN_EGM_L1_TALKS = 6 ; worker talks: at least this far apart, at most this many
Global Const $MSN_EGM_L1_IDLE_MS = 8000 ; worker standing this long (no foes by it): deactivated
Global Const $MSN_EGM_L1_NEAR = 600 ; kept this near the worker, fights leashed to it
Global Const $MSN_EGM_LEVER = 8356, $MSN_EGM_LEVER_X = -11737, $MSN_EGM_LEVER_Y = -3710
Global Const $MSN_EGM_L1_EXIT_X = -16893, $MSN_EGM_L1_EXIT_Y = -675
; Level 2
Global Const $MSN_EGM_KEY = 22781
Global Const $MSN_EGM_HOLDER1 = 8360, $MSN_EGM_HOLDER1_X = 15979, $MSN_EGM_HOLDER1_Y = -17531
Global Const $MSN_EGM_HOLDER2 = 8361, $MSN_EGM_HOLDER2_X = 15551, $MSN_EGM_HOLDER2_Y = -13705
Global Const $MSN_EGM_FIRE_WORKER_X = 13625, $MSN_EGM_FIRE_WORKER_Y = -13114
Global Const $MSN_EGM_FIRE_END_X = 3102, $MSN_EGM_FIRE_END_Y = -9870 ; the stairs past the darts
; Where the worker turns back (recorded ~5550,-10450 both runs); within TURN_R of it we run for the stairs
Global Const $MSN_EGM_FIRE_TURN_X = 5600, $MSN_EGM_FIRE_TURN_Y = -10480, $MSN_EGM_FIRE_TURN_R = 500
Global Const $MSN_EGM_FIRE_SIDE = 90 ; how far out to its side we walk
; The recorded run from the turnaround to the stairs
Global Const $g_a_MsnEgmFireRun[5][2] = [[5129, -9903], [4539, -9739], [3843, -9552], [3199, -9491], [3102, -9870]]
Global Const $MSN_EGM_FIRE_MS = 8 * 60000
Global Const $MSN_EGM_WORKER_A_X = -229, $MSN_EGM_WORKER_A_Y = -12033
Global Const $MSN_EGM_WORKER_B_X = -2639, $MSN_EGM_WORKER_B_Y = -15247
Global Const $g_a_MsnEgmPlates[2][2] = [[3331, -16441], [2961, -16852]]
Global Const $MSN_EGM_PLACED_X = 3833, $MSN_EGM_PLACED_Y = -16855 ; the Worker Golem already on the third plate
Global Const $MSN_EGM_PLATE_PAST = 250 ; walked this far past a plate so the golem behind stops on it
Global Const $MSN_EGM_PLATE_ON = 120
Global Const $MSN_EGM_PLATES_MS = 6 * 60000
Global Const $MSN_EGM_MATRIX = 22782, $MSN_EGM_MATRIX_CHARGED = 25738
Global Const $MSN_EGM_MATRIX_X = 7512, $MSN_EGM_MATRIX_Y = -19115 ; Flux Matrix on the ground by the golem (recorded)
Global Const $MSN_EGM_STORAGE = 8362, $MSN_EGM_STORAGE_X = 5356, $MSN_EGM_STORAGE_Y = -19374
Global Const $MSN_EGM_DROP_NEAR = 120
Global Const $MSN_EGM_DROPS = 10
Global Const $MSN_EGM_GOLEM_MS = 12 * 60000
Global Const $MSN_EGM_L2_EXIT_X = 6628, $MSN_EGM_L2_EXIT_Y = -21336
; Level 3
Global Const $MSN_EGM_OOLA_X = -17553, $MSN_EGM_OOLA_Y = 13754
; Quest markers, one per stage
Global Const $MSN_EGM_MARK_FIRE_X = 2375, $MSN_EGM_MARK_FIRE_Y = -9782
Global Const $MSN_EGM_MARK_PLATES_X = 4532, $MSN_EGM_MARK_PLATES_Y = -17099
Global $g_a_MsnEgmBehav[8] = [-1, -1, -1, -1, -1, -1, -1, -1] ; heroes' behaviour before the fire room
Global $g_i_MsnEgmWorker = 0 ; level 1's worker, for the fight tick

; Rata Sum's south exit. 16407, 13739 is the portal Lab Space already walked through.
Global Const $g_a_MsnEgmToMagus[2][2] = [[16532, 14408], [16407, 13739]]
Global Const $g_a_MsnEgmToBlimm[77][2] = [ _
    [14806, 13118], [14692, 12616], [14250, 12357], [13862, 12013], [13485, 11647], [13121, 11292], [12849, 10824], _
    [12585, 10392], [12194, 10026], [11747, 9801], [11474, 9378], [10972, 9275], [10455, 9336], [9993, 9129], _
    [9494, 9183], [9107, 9500], [8663, 9733], [8225, 10020], [7806, 10298], [7736, 10808], [7220, 10944], _
    [6717, 10931], [6201, 10919], [5689, 10919], [5191, 10970], [4769, 11246], [4347, 11526], [3946, 11867], _
    [3633, 12278], [3269, 12623], [2866, 12927], [2423, 13243], [2014, 13533], [1607, 13828], [1154, 14093], _
    [641, 14181], [198, 13911], [-182, 13582], [-560, 13254], [-941, 12924], [-1393, 12705], [-1896, 12633], _
    [-2411, 12548], [-2938, 12561], [-3392, 12771], [-3603, 12901], [-4099, 12732], [-4608, 12583], _
    [-5097, 12720], [-5247, 13213], [-5769, 13257], [-6237, 13519], [-6692, 13773], [-7136, 14022], [-7583, 14271], _
    [-8055, 14478], [-8502, 14716], [-8939, 14961], [-9377, 15207], [-9813, 15452], [-10268, 15715], [-10783, 15774], _
    [-11151, 16156], [-11508, 15785], [-11515, 15272], [-11992, 15484], [-12317, 15067], [-12854, 14999], [-13393, 15025], _
    [-13872, 14872], [-14376, 14746], [-14876, 14705], [-15396, 14705], [-15899, 14748], [-16398, 14790], [-16895, 14869], _
    [-17225, 14922]]
; Over the bridge Blimm's cinematic opens and on to the game's portal (the recording's last point was ~1000 short;
; the bot's own run loaded between (-20150, 15150) and the portal)
Global Const $g_a_MsnEgmToBridge[11][2] = [ _
    [-17570, 15282], [-17779, 15544], [-17986, 15812], [-18204, 16064], [-18466, 16270], [-18727, 16222], [-19044, 16095], _
    [-19260, 15922], [-19679, 15550], [-20150, 15150], [-20156, 14599]]
Global Const $g_a_MsnEgmL1ToWorker[10][2] = [ _
    [-11381, 15598], [-11773, 15270], [-12158, 14946], [-12528, 14607], [-12882, 14252], [-13237, 13896], [-13597, 13543], _
    [-13976, 13174], [-14254, 12723], [-14339, 12579]]
Global Const $g_a_MsnEgmL1ToLever[28][2] = [ _
    [-16872, 8367], [-17240, 7994], [-17464, 7530], [-17359, 7035], [-17254, 6545], [-17090, 6072], [-16915, 5599], _
    [-16742, 5097], [-16549, 4591], [-16342, 4132], [-16129, 3678], [-15887, 3238], [-15621, 2809], [-15352, 2374], _
    [-15098, 1938], [-14824, 1487], [-14487, 1117], [-14256, 673], [-13991, 246], [-13732, -186], [-13472, -617], _
    [-13345, -1142], [-13068, -1605], [-12827, -2044], [-12603, -2496], [-12379, -2947], [-12058, -3340], [-11775, -3644]]
Global Const $g_a_MsnEgmL1ToExit[13][2] = [ _
    [-11856, -3192], [-12581, -3387], [-13369, -3580], [-14046, -3937], [-14432, -3819], [-14705, -3524], [-14993, -3231], _
    [-15242, -2894], [-15486, -2535], [-15751, -2221], [-15961, -1847], [-16071, -1443], [-16227, -1247]]
; The exit marker, then the game's portal 621 on (the walk-in reported the gap)
Global Const $g_a_MsnEgmL1Portal[2][2] = [[$MSN_EGM_L1_EXIT_X, $MSN_EGM_L1_EXIT_Y], [-17508, -588]]
Global Const $g_a_MsnEgmL2ToKey[10][2] = [ _
    [18755, -19827], [18505, -19514], [18217, -19215], [17847, -18968], [17497, -18745], [17142, -18520], [16787, -18297], _
    [16526, -17971], [16209, -17665], [16174, -17645]]
; The key's way round to the second keyholder (the recorded run)
Global Const $g_a_MsnEgmL2KeyRun[23][2] = [ _
    [16137, -17623], [16330, -17380], [16610, -17192], [16852, -16970], [17035, -16691], [17217, -16439], [17422, -16176], _
    [17611, -15904], [17783, -15613], [17936, -15318], [18075, -15012], [18180, -14694], [18230, -14363], [18221, -14041], _
    [18087, -13731], [17940, -13432], [17728, -13193], [17424, -13122], [17113, -13155], [16800, -13188], [16516, -13320], _
    [16242, -13444], [16047, -13518]]
Global Const $g_a_MsnEgmL2ToWorker[5][2] = [ _
    [15656, -13665], [15280, -13480], [14855, -13369], [14441, -13260], [14116, -13196]]
Global Const $g_a_MsnEgmL2ToWorkerA[16][2] = [ _
    [3178, -9571], [3079, -9962], [3281, -10321], [3444, -10700], [3488, -11127], [3203, -11416], [2799, -11441], _
    [2377, -11399], [1948, -11397], [1534, -11313], [1592, -11726], [1629, -12130], [1548, -12536], [1251, -12844], _
    [834, -12733], [498, -12499]]
Global Const $g_a_MsnEgmL2ToWorkerB[10][2] = [ _
    [-9, -12229], [-410, -12311], [-603, -12677], [-848, -13007], [-1160, -13290], [-1471, -13588], _
    [-1732, -13948], [-1969, -14275], [-2206, -14601], [-2300, -14950]]
Global Const $g_a_MsnEgmL2ToPlates[18][2] = [ _
    [-2299, -15389], [-2006, -15562], [-1712, -15726], [-1422, -15890], _
    [-1104, -15975], [-776, -16039], [-441, -16105], [-113, -16169], [214, -16234], [531, -16290], [862, -16349], _
    [1193, -16400], [1525, -16436], [1842, -16427], [2167, -16499], [2400, -16350], [2702, -16300], [2900, -16300]]
Global Const $g_a_MsnEgmL2ToGolem[11][2] = [ _
    [3498, -16871], [3863, -17071], [4249, -17223], [4626, -17406], [4933, -17674], [5173, -18016], [5401, -18369], _
    [5613, -18729], [5866, -19056], [6209, -19277], [6453, -19310]]
Global Const $g_a_MsnEgmL2ToExit[6][2] = [ _
    [7395, -19220], [7331, -19419], [7288, -19630], [7215, -19849], [7176, -19968], [$MSN_EGM_L2_EXIT_X, $MSN_EGM_L2_EXIT_Y]]
Global Const $g_a_MsnEgmL3ToOola[25][2] = [ _
    [-14728, 8556], [-14353, 8825], [-13979, 9093], [-13367, 9531], [-12960, 9764], [-12565, 10019], _
    [-12249, 10410], [-12130, 10847], [-12192, 11308], [-12253, 11761], [-12319, 12239], [-12315, 12724], _
    [-12485, 13156], [-12716, 13554], [-12955, 13965], [-13353, 14175], [-13649, 14530], [-13936, 14881], [-14249, 15220], _
    [-14574, 15544], [-15025, 15627], [-15486, 15637], [-16061, 15341], [-16888, 14564], [-17250, 14000]] ; last three from the bot's own run (Oola's cinematic at -16888,14564)

; True once completed; False when out of attempts or stopped
Func Msn_RunElusiveGolemancer()
    For $l_i_Attempt = 1 To Msn_Attempts($MSN_EGM_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_EGM_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        Local $l_h_Load = TimerInit()
        While (Map_GetInstanceInfo("IsLoading") Or Agent_GetAgentPtr(-2) = 0) And TimerDiff($l_h_Load) < 30000
            Sleep(500)
        WEnd
        Sleep(2000)
        $g_b_MsnEgmLab = Not Quest_GetQuestInfo($MSN_EGM_QUEST, "HasQuest") And Quest_GetQuestInfo($MSN_EGM_LAB, "HasQuest")
        ; Already in Magus Stones with the quest, as right after Lab Space's hand-in to Blimm: on from here.
        If $l_i_Attempt = 1 And Map_GetMapID() = $MSN_EGM_MAGUS And Map_GetInstanceInfo("IsExplorable") And Quest_GetQuestInfo($MSN_EGM_QUEST, "HasQuest") Then
            Msn_Log("The Elusive Golemancer (go 1 of " & Msn_Attempts($MSN_EGM_ATTEMPTS) & "): carrying on in Magus Stones.")
            If Msn_EgmFromHere() Then Return True
            If Msn_ShouldStop() Then Return False
            If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_EGM_OUTPOST)
            ContinueLoop
        EndIf
        If $g_b_MsnEgmLab Then
            Msn_Log("Lab Space is in the quest log — doing it first, then The Elusive Golemancer.")
        ElseIf Not Msn_PoolQuest($MSN_EGM_QUEST, $MSN_EGM_POOL_QUEST, "The Elusive Golemancer") Then
            Msn_Log("No Elusive Golemancer from the Scrying Pool — it needs Lab Space done first (from Lork in Vlox's Falls).")
            Return False
        EndIf
        If Not Msn_TravelInto($MSN_EGM_OUTPOST, "Rata Sum") Then Return False
        If Not Msn_SetMissionMode() Then Return False
        If $g_b_MsnEgmLab Then
            ; Seed picked up on an earlier go (the quest complete, not handed in): handed in to Blimm here
            If Msn_EgmLabReady() Then
                If Msn_EgmLabHandIn() Then $g_b_MsnEgmLab = False
            Else
                Msn_EgmLabTalk($MSN_EGM_LAB_RATA_X, $MSN_EGM_LAB_RATA_Y, "Blimm in Rata Sum")
            EndIf
        EndIf
        Msn_Log("The Elusive Golemancer (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_EGM_ATTEMPTS) & "): out to Magus Stones from " & _
                Round(Agent_GetAgentInfo(-2, "X")) & ", " & Round(Agent_GetAgentInfo(-2, "Y")) & ".")
        Sleep(3000)
        If Msn_AtcWalkInto($g_a_MsnEgmToMagus, $MSN_EGM_MAGUS) Then
            If Msn_EgmFromHere() Then Return True
        Else
            Msn_Log("Didn't get out into Magus Stones.")
        EndIf
        If Msn_ShouldStop() Then Return False
        If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_EGM_OUTPOST)
    Next
    Return False
EndFunc

; From wherever we are (Magus Stones or a level). True once the quest's done.
Func Msn_EgmFromHere()
    Msn_MissionStart()
    Local $l_a_Leave[1] = [$MSN_EGM_INDESTRUCTIBLE], $l_a_None[0]
    $g_a_Vanquisher_IgnoreModels = $l_a_Leave
    $g_b_MsnFormations = True ; heroes fanned out in every fight (HM Wind Rider packs on the way in)
    ; A wipe here isn't the end: Magus Stones and the levels are explorable, the party's raised at a shrine and goes on
    Local $l_b_Done = False
    For $l_i_Wipe = 1 To $MSN_EGM_WIPES + 1
        $l_b_Done = Msn_EgmLevels()
        If $l_b_Done Or Msn_ShouldStop() Then ExitLoop
        If Not Msn_EgmBackFromWipe($l_i_Wipe) Then ExitLoop
    Next
    $g_a_Vanquisher_IgnoreModels = $l_a_None
    $g_s_MsnFightTick = ""
    $g_i_MsnLeashR = 0
    Msn_EgmHeroesBack()
    Party_CancelAll()
    Msn_FormHold(False)
    $g_b_MsnFormations = False
    $g_b_Vanquisher_TransitOnly = False
    If Not $l_b_Done And Msn_PartyWiped() Then Msn_Log("The party wiped.")
    Return $l_b_Done
EndFunc

; After a failed step: if it was a wipe in Magus Stones or a level, up to 60 s to be raised at the shrine, then True
; (on from where we are: stages are checked by the marker, walks join at the nearest point). False otherwise, or
; after $MSN_EGM_WIPES wipes.
Func Msn_EgmBackFromWipe($a_i_Wipe)
    Local $l_i_Map = Map_GetMapID()
    If $l_i_Map <> $MSN_EGM_MAGUS And $l_i_Map <> $MSN_EGM_L1 And $l_i_Map <> $MSN_EGM_L2 And $l_i_Map <> $MSN_EGM_L3 Then Return False
    If Not Map_GetInstanceInfo("IsExplorable") Or Not (Msn_PartyWiped() Or GetIsDead(-2)) Then Return False
    If $a_i_Wipe > $MSN_EGM_WIPES Then
        Msn_Log("The party's wiped " & $MSN_EGM_WIPES & " times — giving this go up.")
        Return False
    EndIf
    Msn_Log("The party wiped (" & $a_i_Wipe & " of " & $MSN_EGM_WIPES & ") — waiting to be raised at the resurrection shrine.")
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 60000
        If Msn_ShouldStop() Then Return False
        If Not Map_GetInstanceInfo("IsLoading") And Agent_GetAgentPtr(-2) <> 0 And Not GetIsDead(-2) And Not Msn_PartyWiped() Then ExitLoop
        Sleep(500)
    WEnd
    If GetIsDead(-2) Or Msn_PartyWiped() Then
        Msn_Log("Not raised after 60 s.")
        Return False
    EndIf
    Msn_Log("Raised at the shrine — carrying on from here.")
    $g_s_MsnFightTick = ""
    $g_i_MsnLeashR = 0
    $g_b_Vanquisher_CombatAIReady = False ; recache the bar
    Party_CancelAll()
    Msn_FormHold(False)
    Sleep(3000) ; let the party gather
    Return True
EndFunc

; Formations in the lab: every spot failed the walkable check on all three levels and all the heroes were pulled onto
; us (658/659 have no Pathfinder map file; 660's is there but fails too). So in the lab the check is skipped and the
; narrow shape used (tight corridors).
Func Msn_EgmFormFor($a_i_Map)
    #forceref $a_i_Map
    $g_b_MsnFormNoCheck = True
    $g_s_MsnFormShape = "Narrow"
EndFunc

Func Msn_EgmLevels()
    If Map_GetMapID() = $MSN_EGM_MAGUS Then
        If Not Msn_EgmMagus() Then Return Msn_EgmEnded()
    EndIf
    If Map_GetMapID() = $MSN_EGM_L1 Then
        Msn_EgmSettle(-11381, 15598)
        Msn_EgmFormFor($MSN_EGM_L1)
        If Not Msn_EgmLevel1() Then Return Msn_EgmEnded()
    EndIf
    If Map_GetMapID() = $MSN_EGM_L2 Then
        Msn_EgmSettle(18755, -19827)
        Msn_EgmFormFor($MSN_EGM_L2)
        If Not Msn_EgmLevel2() Then Return Msn_EgmEnded()
    EndIf
    If Map_GetMapID() = $MSN_EGM_L3 Then
        Msn_EgmSettle(-14728, 8556)
        Msn_EgmFormFor($MSN_EGM_L3)
        Return Msn_EgmLevel3()
    EndIf
    Return Msn_EgmEnded()
EndFunc

; A level just loaded: up to 30 s for it to be explorable, the quest back in the log and us within 2000 of the
; level's spawn. The map id changes before the load does (the bridge walk passed a check on distance walked while
; still in Magus Stones), and mid-load the quest log reads empty (read as "done" before). Not at the spawn after
; 30 s (a reconnect mid-level): on anyway.
Func Msn_EgmSettle($a_f_SpawnX, $a_f_SpawnY)
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 30000
        If Msn_ShouldStop() Then Return
        Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
        If Not Map_GetInstanceInfo("IsLoading") And Map_GetInstanceInfo("IsExplorable") And Agent_GetAgentPtr(-2) <> 0 _
                And ComputeDistance($l_f_X, $l_f_Y, $a_f_SpawnX, $a_f_SpawnY) < 2000 And Quest_GetQuestInfo($MSN_EGM_QUEST, "HasQuest") Then
            Sleep(1000)
            Return
        EndIf
        Sleep(250)
    WEnd
    Msn_Log("Not at the level's spawn after 30 s (" & Round(Agent_GetAgentInfo(-2, "X")) & ", " & Round(Agent_GetAgentInfo(-2, "Y")) & ") — going on.")
EndFunc

Func Msn_EgmWalk(Const ByRef $a_a_Path, $a_s_Name, $a_i_Aggro = $MSN_EGM_AGGRO)
    Local $l_i_Last = UBound($a_a_Path) - 1
    Return Msn_MissionWalk($a_a_Path, Msn_NearestPoint($a_a_Path, 0, $l_i_Last), $l_i_Last, $a_s_Name, $a_i_Aggro)
EndFunc

Func Msn_EgmMarkerAt($a_f_X, $a_f_Y, $a_f_Range = 300)
    If Not Quest_GetQuestInfo($MSN_EGM_QUEST, "HasQuest") Then Return False
    Return ComputeDistance(Number(Quest_GetQuestInfo($MSN_EGM_QUEST, "MarkerX")), Number(Quest_GetQuestInfo($MSN_EGM_QUEST, "MarkerY")), $a_f_X, $a_f_Y) < $a_f_Range
EndFunc

; Foes within range of us, the Indestructible Golem not counted
Func Msn_EgmFoes($a_f_Range = $MSN_EGM_AGGRO)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Count = 0
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Or Agent_GetDistance($l_a_Agents[$l_i_Idx]) > $a_f_Range Then ContinueLoop
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber") = $MSN_EGM_INDESTRUCTIBLE Then ContinueLoop
        $l_i_Count += 1
    Next
    Return $l_i_Count
EndFunc

; The Indestructible Golem put on the walk's given-up list (it'd stop every walk otherwise). Also a waypoint hook.
Func Msn_EgmSkipGolem()
    Local $l_i_Golem = Msn_LivingModel($MSN_EGM_INDESTRUCTIBLE)
    If $l_i_Golem = 0 Then Return True
    Local $l_s_ID = "|" & Agent_GetAgentInfo($l_i_Golem, "ID") & "|"
    If Not StringInStr($g_s_MsnGaveUpFoes, $l_s_ID) Then $g_s_MsnGaveUpFoes &= StringTrimLeft($l_s_ID, 1)
    Return True
EndFunc

Func Msn_EgmFight()
    If Map_GetMapID() = $MSN_EGM_L2 Then Msn_EgmSkipGolem()
    If Msn_EgmFoes() = 0 Then Return
    Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_EGM_AGGRO)
EndFunc

Func Msn_EgmBundle()
    Return Item_GetInventoryInfo("BundleModelID")
EndFunc

; ---- Magus Stones ----

Func Msn_EgmMagus()
    ; The blessing only from the start (not walked back to after a wipe). Wait until the position is the Magus Stones one:
    ; a 0, 0 read is thousands from the Krewe, and the blessing was skipped.
    Local $l_b_Here = Msn_EgmPositionReady()
    If $l_b_Here And Agent_GetDistanceToXY($MSN_EGM_KREWE_X, $MSN_EGM_KREWE_Y) < 3000 Then Msn_EgmBlessing()
    $g_h_MsnEgmHeld = 0
    ; Lab Space: Blimm by the start first (he then makes his own way to the bridge). From the start only, as the
    ; blessing: he stands ~4600 from the Krewe, so a range from his own spot missed him.
    If $g_b_MsnEgmLab And $l_b_Here And Agent_GetDistanceToXY($MSN_EGM_KREWE_X, $MSN_EGM_KREWE_Y) < 3000 Then _
            Msn_EgmLabTalk($MSN_EGM_LAB_START_X, $MSN_EGM_LAB_START_Y, "Blimm by Magus Stones' start")
    Local $l_i_From = 0
    If $l_b_Here Then $l_i_From = Msn_NearestPoint($g_a_MsnEgmToBlimm, 0, UBound($g_a_MsnEgmToBlimm) - 1)
    ; Beside Blimm at the bridge already, after Lab Space's hand-in: straight to his talk.
    Local $l_p_Blimm = Msn_LivingModel($MSN_EGM_BLIMM)
    Local $l_b_AtBlimm = $l_b_Here And Not $g_b_MsnEgmLab And $l_p_Blimm <> 0 And Agent_GetDistance($l_p_Blimm) < 1500 _
            And Agent_GetDistanceToXY($MSN_EGM_BLIMM_X, $MSN_EGM_BLIMM_Y) < 3000
    If Not $l_b_AtBlimm And Not Msn_MissionWalk($g_a_MsnEgmToBlimm, $l_i_From, _
            UBound($g_a_MsnEgmToBlimm) - 1, "To Blimm", $MSN_EGM_AGGRO, "Msn_EgmHoldForPack") Then Return False
    If $g_b_MsnEgmLab Then
        If Not Msn_EgmLabFinish() Then Return False
        ; Its last talk played the bridge cinematic
        Msn_Log("Over the bridge into Oola's lab.")
        If Msn_AtcWalkInto($g_a_MsnEgmToBridge, $MSN_EGM_L1) Then Return True
        If Msn_ShouldStop() Then Return False
    EndIf
    For $l_i_Try = 1 To 3
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If $l_i_Try > 1 Then Msn_Log("Not into Oola's lab — back to Blimm and asking again (try " & $l_i_Try & " of 3).")
        If Not Msn_EgmBlimm() Then ContinueLoop
        Msn_Log("Over the bridge into Oola's lab.")
        If Msn_AtcWalkInto($g_a_MsnEgmToBridge, $MSN_EGM_L1) Then Return True
        If Msn_ShouldStop() Then Return False
        Msn_WalkUpTo($MSN_EGM_BLIMM_X, $MSN_EGM_BLIMM_Y, $l_i_Try)
    Next
    Msn_Log("Didn't get into Oola's lab.")
    Return False
EndFunc

; Waypoint hook on the way to Blimm: a pack ($MSN_EGM_PACK+ foes within $MSN_EGM_PACK_SEEN, none on us yet; the HM
; Wind Riders) is pulled: heroes flagged where we stand, we walk at it till the first is within $MSN_EGM_PULL_NEAR,
; then run back past the heroes; the flag comes off once they're on us and it's fought there, fanned out. A pull
; that brought nothing isn't repeated for a minute.
Global Const $MSN_EGM_PACK = 5, $MSN_EGM_PACK_SEEN = 3000, $MSN_EGM_PACK_MS = 45000
Global Const $MSN_EGM_PULL_NEAR = 1000, $MSN_EGM_PULL_MS = 20000
Global $g_h_MsnEgmHeld = 0
Func Msn_EgmHoldForPack()
    If $g_h_MsnEgmHeld <> 0 And TimerDiff($g_h_MsnEgmHeld) < 60000 Then Return True
    If Msn_EgmFoes($MSN_EGM_AGGRO) > 0 Or Msn_EgmFoes($MSN_EGM_PACK_SEEN) < $MSN_EGM_PACK Then Return True
    Local $l_f_HX = Agent_GetAgentInfo(-2, "X"), $l_f_HY = Agent_GetAgentInfo(-2, "Y")
    Msn_Log("A pack of " & Msn_EgmFoes($MSN_EGM_PACK_SEEN) & " foes ahead — heroes held here, pulling them back.")
    $g_s_MsnMAt = "the pack on the way to Blimm"
    Party_CommandAll($l_f_HX, $l_f_HY)
    ; Out to the nearest of them till one's close
    Local $l_h_Pull = TimerInit()
    While TimerDiff($l_h_Pull) < $MSN_EGM_PULL_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return Msn_EgmPullOff(False)
        If Msn_EgmFoes($MSN_EGM_PULL_NEAR) > 0 Then ExitLoop
        Local $l_i_Foe = Msn_EgmNearestFoe($MSN_EGM_PACK_SEEN)
        If $l_i_Foe = 0 Then ExitLoop
        Move(Agent_GetAgentInfo($l_i_Foe, "X"), Agent_GetAgentInfo($l_i_Foe, "Y"), 0)
        Sleep(250)
    WEnd
    ; Back past the heroes, then fight there
    Local $l_h_Back = TimerInit()
    While Agent_GetDistanceToXY($l_f_HX, $l_f_HY) > 150 And TimerDiff($l_h_Back) < 15000
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return Msn_EgmPullOff(False)
        Move($l_f_HX, $l_f_HY, 0)
        Sleep(250)
    WEnd
    Local $l_h_Hold = TimerInit(), $l_b_Fought = False
    While TimerDiff($l_h_Hold) < $MSN_EGM_PACK_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return Msn_EgmPullOff(False)
        If Msn_EgmFoes($MSN_EGM_AGGRO) > 0 Then
            If Not $l_b_Fought Then Party_CancelAll() ; they're here: the heroes fight (fanned out)
            Msn_EgmFight()
            $l_b_Fought = True
            If Msn_EgmFoes($MSN_EGM_PACK_SEEN) < $MSN_EGM_PACK Then ExitLoop
            $l_h_Hold = TimerInit()
            ContinueLoop
        EndIf
        If Agent_GetDistanceToXY($l_f_HX, $l_f_HY) > 200 Then Move($l_f_HX, $l_f_HY, 0)
        Sleep(300)
    WEnd
    If Not $l_b_Fought Then $g_h_MsnEgmHeld = TimerInit()
    Msn_Log($l_b_Fought ? "The pack's dealt with — on." : "The pack didn't follow — on.")
    Return Msn_EgmPullOff(True)
EndFunc

Func Msn_EgmPullOff($a_b_Ret)
    Party_CancelAll()
    Return $a_b_Ret
EndFunc

; The nearest foe within range of us (not the Indestructible Golem), else 0
Func Msn_EgmNearestFoe($a_f_Range)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Best = 0, $l_f_Best = $a_f_Range
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber") = $MSN_EGM_INDESTRUCTIBLE Then ContinueLoop
        Local $l_f_D = Agent_GetDistance($l_a_Agents[$l_i_Idx])
        If $l_f_D >= $l_f_Best Then ContinueLoop
        $l_f_Best = $l_f_D
        $l_i_Best = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID")
    Next
    Return $l_i_Best
EndFunc

; True once Magus Stones has loaded and the character position is no longer the 0, 0 read from the load.
Func Msn_EgmPositionReady()
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 15000
        If Msn_ShouldStop() Then Return False
        If Map_GetMapID() = $MSN_EGM_MAGUS And Not Map_GetInstanceInfo("IsLoading") And Agent_GetAgentPtr(-2) <> 0 Then
            Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
            If Abs($l_f_X) >= 50 Or Abs($l_f_Y) >= 50 Then
                Msn_Log("Magus Stones at " & Round($l_f_X) & ", " & Round($l_f_Y) & ".")
                Return True
            EndIf
        EndIf
        Sleep(250)
    WEnd
    Msn_Log("Magus Stones position still reads " & Round(Agent_GetAgentInfo(-2, "X")) & ", " & Round(Agent_GetAgentInfo(-2, "Y")) & ".")
    Return False
EndFunc

; Experiment Krewe Member's Asuran Bodyguard (0x84), both modes. Optional.
Func Msn_EgmBlessing()
    For $l_i_Try = 1 To 2
        If Agent_GetAgentEffectInfo(-2, $MSN_EGM_BLESSING) <> 0 Then
            Msn_Log("Asuran Bodyguard is on.")
            Return
        EndIf
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return
        If Msn_TalkToNpc($MSN_EGM_KREWE, $MSN_EGM_KREWE_X, $MSN_EGM_KREWE_Y, "Experiment Krewe Member") Then
            Sleep(1000)
            Ui_Dialog(0x84)
            Sleep(1500)
        EndIf
    Next
    If Agent_GetAgentEffectInfo(-2, $MSN_EGM_BLESSING) <> 0 Then
        Msn_Log("Asuran Bodyguard is on.")
    Else
        Msn_Log("Didn't get the Asuran Bodyguard blessing — going on without it.")
    EndIf
EndFunc

; ---- Lab Space ----

; Lab Space complete (the Vine Seed picked up), not handed in yet
Func Msn_EgmLabReady()
    Return Quest_GetQuestInfo($MSN_EGM_LAB, "HasQuest") And BitAND(Quest_GetQuestInfo($MSN_EGM_LAB, "LogState"), 2) <> 0
EndFunc

; Lab Space handed in to Blimm at his spot in Rata Sum (0x832C07): checked by Lab Space leaving the log (the
; Golemancer isn't added here: Blimm at the bridge gives it), $MSN_EGM_LAB_TRIES tries. True once it's gone.
Func Msn_EgmLabHandIn()
    $g_s_MsnMAt = "Blimm in Rata Sum"
    For $l_i_Try = 1 To $MSN_EGM_LAB_TRIES
        If Msn_ShouldStop() Then Return False
        Msn_Log("Lab Space is complete — handing it in to Blimm in Rata Sum (try " & $l_i_Try & " of " & $MSN_EGM_LAB_TRIES & ").")
        If Msn_TalkToNpc($MSN_EGM_BLIMM, $MSN_EGM_LAB_RATA_X, $MSN_EGM_LAB_RATA_Y, "Blimm") Then
            Sleep(1000)
            Ui_Dialog($MSN_EGM_LAB_DONE)
            Local $l_h_Wait = TimerInit()
            While TimerDiff($l_h_Wait) < 5000 And Quest_GetQuestInfo($MSN_EGM_LAB, "HasQuest")
                Sleep(250)
            WEnd
            If Not Quest_GetQuestInfo($MSN_EGM_LAB, "HasQuest") Then
                Msn_Log("Lab Space handed in.")
                Return True
            EndIf
        EndIf
    Next
    Msn_Log("Lab Space wasn't handed in to Blimm in Rata Sum — on to Magus Stones to hand it in there.")
    Return False
EndFunc

; Waypoint hook walking back to find Blimm: on (True) till he's in sight
Func Msn_EgmBlimmUnseen()
    Return Msn_LivingModel($MSN_EGM_BLIMM) = 0
EndFunc

; Lab Space's state in the log (changes when a step's done)
Func Msn_EgmLabState()
    Return Quest_GetQuestInfo($MSN_EGM_LAB, "LogState") & "|" & Quest_GetQuestInfo($MSN_EGM_LAB, "MarkerX") & "|" & _
            Quest_GetQuestInfo($MSN_EGM_LAB, "MarkerY")
EndFunc

; Blimm near (X, Y) talked to (0x832C04): checked by Lab Space updating, $MSN_EGM_LAB_TRIES tries. No update: the step
; was done before (logged), on anyway.
Func Msn_EgmLabTalk($a_f_X, $a_f_Y, $a_s_Who)
    $g_s_MsnMAt = $a_s_Who
    For $l_i_Try = 1 To $MSN_EGM_LAB_TRIES
        If Msn_ShouldStop() Or Not Quest_GetQuestInfo($MSN_EGM_LAB, "HasQuest") Then Return
        Local $l_s_Before = Msn_EgmLabState()
        Msn_Log("Lab Space: talking to " & $a_s_Who & " (try " & $l_i_Try & " of " & $MSN_EGM_LAB_TRIES & ").")
        If Msn_TalkToNpc($MSN_EGM_BLIMM, $a_f_X, $a_f_Y, "Blimm") Then
            Sleep(1000)
            Ui_Dialog($MSN_EGM_LAB_TALK)
            Local $l_h_Wait = TimerInit()
            While TimerDiff($l_h_Wait) < 5000 And Msn_EgmLabState() = $l_s_Before
                Sleep(250)
            WEnd
            If Msn_EgmLabState() <> $l_s_Before Then
                Msn_Log("Lab Space updated.")
                Return
            EndIf
        EndIf
    Next
    Msn_Log("Lab Space didn't update from " & $a_s_Who & " — taken as done before; on.")
EndFunc

; At the bridge: the Timberland Guardian killed, its Vine Seed picked up (item 24628), then Blimm wherever he is
; (0x832C07: Lab Space rewarded, the Golemancer added) and in the same talk 0x86, 0x84 for the bridge cinematic.
; True once the cinematic has played.
Func Msn_EgmLabFinish()
    ; The Guardian
    $g_s_MsnMAt = "the Timberland Guardian"
    Local $l_h_Kill = TimerInit()
    While TimerDiff($l_h_Kill) < $MSN_EGM_GUARDIAN_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        Local $l_p_Guardian = Msn_LivingModel($MSN_EGM_GUARDIAN)
        If $l_p_Guardian = 0 Then ExitLoop
        If Msn_EgmFoes($GC_I_RANGE_EARSHOT) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $GC_I_RANGE_EARSHOT)
        Else
            Move(Agent_GetAgentInfo($l_p_Guardian, "X"), Agent_GetAgentInfo($l_p_Guardian, "Y"), 0)
            Sleep(300)
        EndIf
    WEnd
    If Msn_LivingModel($MSN_EGM_GUARDIAN) <> 0 Then
        Msn_Log("The Timberland Guardian isn't dead after " & Round($MSN_EGM_GUARDIAN_MS / 60000) & " min.")
        Return False
    EndIf
    Msn_Log("The Timberland Guardian's dead.")
    ; Its Vine Seed: checked by it leaving the ground and Lab Space updating
    $g_s_MsnMAt = "the Vine Seed"
    For $l_i_Try = 1 To $MSN_EGM_LAB_TRIES
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        Local $l_s_Before = Msn_EgmLabState(), $l_i_Seed = 0, $l_h_Look = TimerInit()
        While $l_i_Seed = 0 And TimerDiff($l_h_Look) < 15000
            $l_i_Seed = Msn_EgmGroundItem($MSN_EGM_VINE, 0, 2500)
            If $l_i_Seed = 0 Then Sleep(500)
        WEnd
        If $l_i_Seed = 0 Then
            If $l_i_Try = 1 Then Msn_Log("No Vine Seed on the ground — taken as picked up already.")
            ExitLoop
        EndIf
        Msn_Log("Picking up the Vine Seed (try " & $l_i_Try & " of " & $MSN_EGM_LAB_TRIES & ").")
        Msn_EgmPickUp($l_i_Seed)
        Local $l_h_Wait = TimerInit()
        While TimerDiff($l_h_Wait) < 4000 And Agent_GetAgentPtr($l_i_Seed) <> 0
            Sleep(250)
        WEnd
        If Agent_GetAgentPtr($l_i_Seed) = 0 Then
            Msn_Log("Got the Vine Seed" & (Msn_EgmLabState() <> $l_s_Before ? " — Lab Space updated." : "."))
            ExitLoop
        EndIf
    Next
    ; Blimm, wherever he's got to: he can get stuck on the way (recorded: far back, the hand-in there, its cinematic moves
    ; the party to the bridge), or never set off (not talked to at the start). Out of sight: back along the way here till
    ; he is. The quest marker points at him once the seed's picked up.
    $g_s_MsnMAt = "Blimm"
    If Msn_LivingModel($MSN_EGM_BLIMM) = 0 Then
        Msn_Log("Blimm isn't in sight — back along the way to find him.")
        Msn_MissionWalk($g_a_MsnEgmToBlimm, Msn_NearestPoint($g_a_MsnEgmToBlimm, 0, UBound($g_a_MsnEgmToBlimm) - 1), 0, _
                "Back to find Blimm", $MSN_EGM_AGGRO, "Msn_EgmBlimmUnseen")
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_LivingModel($MSN_EGM_BLIMM) <> 0 Then Msn_Log("Found Blimm.")
    EndIf
    For $l_i_Try = 1 To $MSN_EGM_LAB_TRIES
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        Local $l_p_Blimm = Msn_LivingModel($MSN_EGM_BLIMM)
        Local $l_f_BX = $MSN_EGM_BLIMM_X, $l_f_BY = $MSN_EGM_BLIMM_Y
        ; The marker, when it's a spot on the map (no marker reads as 0 or infinity)
        Local $l_f_MX = Quest_GetQuestInfo($MSN_EGM_LAB, "MarkerX"), $l_f_MY = Quest_GetQuestInfo($MSN_EGM_LAB, "MarkerY")
        If Abs($l_f_MX) < 40000 And Abs($l_f_MY) < 40000 And ($l_f_MX <> 0 Or $l_f_MY <> 0) Then
            $l_f_BX = $l_f_MX
            $l_f_BY = $l_f_MY
        EndIf
        If $l_p_Blimm <> 0 Then
            $l_f_BX = Agent_GetAgentInfo($l_p_Blimm, "X")
            $l_f_BY = Agent_GetAgentInfo($l_p_Blimm, "Y")
        EndIf
        Msn_Log("Lab Space: to Blimm at " & Round($l_f_BX) & ", " & Round($l_f_BY) & " (try " & $l_i_Try & " of " & $MSN_EGM_LAB_TRIES & ").")
        If Agent_GetDistanceToXY($l_f_BX, $l_f_BY) > 1000 Then
            Local $l_a_To[1][2] = [[$l_f_BX, $l_f_BY]]
            If Not Msn_MissionWalk($l_a_To, 0, 0, "Blimm", $MSN_EGM_AGGRO) Then Return False
            $l_p_Blimm = Msn_LivingModel($MSN_EGM_BLIMM)
            If $l_p_Blimm <> 0 Then
                $l_f_BX = Agent_GetAgentInfo($l_p_Blimm, "X")
                $l_f_BY = Agent_GetAgentInfo($l_p_Blimm, "Y")
            EndIf
        EndIf
        If Not Msn_TalkToNpc($MSN_EGM_BLIMM, $l_f_BX, $l_f_BY, "Blimm") Then ContinueLoop
        Sleep(1000)
        If Quest_GetQuestInfo($MSN_EGM_LAB, "HasQuest") Then
            Ui_Dialog($MSN_EGM_LAB_DONE)
            Local $l_h_Reward = TimerInit()
            While TimerDiff($l_h_Reward) < 5000 And Not Quest_GetQuestInfo($MSN_EGM_QUEST, "HasQuest")
                Sleep(250)
            WEnd
            If Not Quest_GetQuestInfo($MSN_EGM_QUEST, "HasQuest") Then
                Msn_Log("Lab Space wasn't handed in.")
                ContinueLoop
            EndIf
            Msn_Log("Lab Space done — The Elusive Golemancer's in the log.")
            Sleep(1000)
        EndIf
        Ui_Dialog(0x86) ; "We're ready to enter Oola's Lab."
        Sleep(1000)
        Ui_Dialog(0x84) ; "Yes, we need her for the G.O.L.E.M. project."
        Local $l_h_Cine = TimerInit()
        While TimerDiff($l_h_Cine) < 10000
            If Game_GetGameInfo("IsCinematic") Then
                Msn_MissionSkipCinematic()
                $g_b_MsnEgmLab = False
                Return True
            EndIf
            Sleep(250)
        WEnd
        Msn_Log("No cinematic from Blimm.")
    Next
    If Quest_GetQuestInfo($MSN_EGM_QUEST, "HasQuest") Then
        ; Handed in, the cinematic just didn't come: the usual bridge talk takes over
        $g_b_MsnEgmLab = False
        Msn_Log("Lab Space is done — on with the usual talk to Blimm at the bridge.")
        Return Msn_EgmBlimm()
    EndIf
    Msn_Log("Couldn't hand Lab Space in to Blimm.")
    Return False
EndFunc

; Blimm (0x86, 0x84): his cinematic opens the bridge. True once it's played.
Func Msn_EgmBlimm()
    $g_s_MsnMAt = "Blimm"
    If Not Msn_TalkToNpc($MSN_EGM_BLIMM, $MSN_EGM_BLIMM_X, $MSN_EGM_BLIMM_Y, "Blimm") Then Return False
    Sleep(1000)
    Msn_Log("[Dialog] 0x86")
    Ui_Dialog(0x86) ; "We're ready to enter Oola's Lab."
    Sleep(1000)
    Msn_Log("[Dialog] 0x84")
    Ui_Dialog(0x84) ; "Yes, we need her for the G.O.L.E.M. project."
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 10000
        If Game_GetGameInfo("IsCinematic") Then
            Msn_MissionSkipCinematic()
            Return True
        EndIf
        Sleep(250)
    WEnd
    Msn_Log("No cinematic from Blimm.")
    Return False
EndFunc

; ---- Level 1 ----

Func Msn_EgmLevel1()
    If Not Msn_EgmMarkerAt($MSN_EGM_LEVER_X, $MSN_EGM_LEVER_Y) And Not Msn_EgmMarkerAt($MSN_EGM_L1_EXIT_X, $MSN_EGM_L1_EXIT_Y) Then
        If Not Msn_EgmWalk($g_a_MsnEgmL1ToWorker, "To the Worker Golems") Then Return False
        If Not Msn_EgmLeverWorker() Then Return False
    EndIf
    If Not Msn_EgmMarkerAt($MSN_EGM_L1_EXIT_X, $MSN_EGM_L1_EXIT_Y) Then
        If Not Msn_EgmWalk($g_a_MsnEgmL1ToLever, "To the Golem Disabling Lever") Then Return False
        If Not Msn_EgmPullLever() Then Return False
    EndIf
    If Not Msn_EgmWalk($g_a_MsnEgmL1ToExit, "To level 1's exit") Then Return False
    If Msn_AtcWalkInto($g_a_MsnEgmL1Portal, $MSN_EGM_L2) Then Return True
    Msn_Log("Didn't get down to level 2.")
    Return False
EndFunc

; The far-left worker sent to the lever (0x81) and kept company till it's pulled (marker on the Disabling Lever).
; Standing still with no foes by it: deactivated, talked to again (at most every $MSN_EGM_L1_TALK_MS).
Func Msn_EgmLeverWorker()
    Local $l_i_Worker = Msn_FindNpc($MSN_EGM_WORKER, $MSN_EGM_L1_WORKER_X, $MSN_EGM_L1_WORKER_Y)
    If $l_i_Worker = 0 Then
        Msn_Log("Can't see the Worker Golem.")
        Return False
    EndIf
    $g_i_MsnEgmWorker = $l_i_Worker
    $g_s_MsnFightTick = "Msn_EgmWorkerLeash"
    Local $l_i_Talks = 0, $l_h_Talked = 0, $l_h_Lever = TimerInit()
    Local $l_f_LastX = 0, $l_f_LastY = 0, $l_h_Still = TimerInit()
    While TimerDiff($l_h_Lever) < 8 * 60000
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return Msn_EgmWorkerOff(False)
        If Msn_EgmMarkerAt($MSN_EGM_LEVER_X, $MSN_EGM_LEVER_Y) Then
            Msn_Log("The Worker Golem's pulled its lever.")
            Return Msn_EgmWorkerOff(True)
        EndIf
        Local $l_f_WX = Agent_GetAgentInfo($l_i_Worker, "X"), $l_f_WY = Agent_GetAgentInfo($l_i_Worker, "Y")
        If ComputeDistance($l_f_WX, $l_f_WY, $l_f_LastX, $l_f_LastY) > 50 Then
            $l_f_LastX = $l_f_WX
            $l_f_LastY = $l_f_WY
            $l_h_Still = TimerInit()
        EndIf
        ; Talked to once at the start; again only if it's stood idle a while, with us by it
        Local $l_b_Talk = ($l_i_Talks = 0)
        If Not $l_b_Talk And TimerDiff($l_h_Still) > $MSN_EGM_L1_IDLE_MS And TimerDiff($l_h_Talked) > $MSN_EGM_L1_TALK_MS _
                And Msn_FoesNear($l_f_WX, $l_f_WY, 1000) = 0 And Agent_GetDistance($l_i_Worker) < $MSN_EGM_L1_NEAR Then $l_b_Talk = True
        If $l_b_Talk Then
            If $l_i_Talks >= $MSN_EGM_L1_TALKS Then
                Msn_Log("The Worker Golem still isn't going after " & $l_i_Talks & " talks.")
                Return Msn_EgmWorkerOff(False)
            EndIf
            $l_i_Talks += 1
            Msn_Log($l_i_Talks = 1 ? "Worker Golem: ""Go pull that lever.""" : "The Worker Golem's stopped (deactivated) — telling it again (" & $l_i_Talks & " of " & $MSN_EGM_L1_TALKS & ").")
            If Msn_TalkToNpc($MSN_EGM_WORKER, $l_f_WX, $l_f_WY, "Worker Golem") Then
                Sleep(800)
                Ui_Dialog(0x81)
            EndIf
            $l_h_Talked = TimerInit()
            $l_h_Still = TimerInit()
            ContinueLoop
        EndIf
        If Msn_EgmFoes() > 0 Then
            $g_s_MsnMAt = "the Worker Golem"
            Msn_EgmFight()
            ContinueLoop
        EndIf
        If Agent_GetDistance($l_i_Worker) > 250 Then Move($l_f_WX, $l_f_WY, 0)
        Sleep(300)
    WEnd
    Msn_Log("The lever wasn't pulled in 8 min.")
    Return Msn_EgmWorkerOff(False)
EndFunc

Func Msn_EgmWorkerOff($a_b_Ret)
    $g_s_MsnFightTick = ""
    $g_i_MsnLeashR = 0
    $g_i_MsnEgmWorker = 0
    Return $a_b_Ret
EndFunc

; Fight tick on level 1: the fight's leashed to the worker, so it isn't left alone (it deactivates)
Func Msn_EgmWorkerLeash()
    If $g_i_MsnEgmWorker = 0 Then Return False
    $g_f_MsnLeashX = Agent_GetAgentInfo($g_i_MsnEgmWorker, "X")
    $g_f_MsnLeashY = Agent_GetAgentInfo($g_i_MsnEgmWorker, "Y")
    $g_i_MsnLeashR = $MSN_EGM_L1_NEAR
    Return False
EndFunc

; The Golem Disabling Lever, checked by the marker moving to the exit
Func Msn_EgmPullLever()
    $g_s_MsnMAt = "the Golem Disabling Lever"
    For $l_i_Try = 1 To 4
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        Msn_EgmFight()
        Local $l_i_Lever = Msn_MissionGadget($MSN_EGM_LEVER, $MSN_EGM_LEVER_X, $MSN_EGM_LEVER_Y)
        If $l_i_Lever = 0 Then
            Msn_WalkUpTo($MSN_EGM_LEVER_X, $MSN_EGM_LEVER_Y, $l_i_Try)
            ContinueLoop
        EndIf
        Agent_GoSignpost($l_i_Lever)
        Local $l_h_Wait = TimerInit()
        While TimerDiff($l_h_Wait) < 8000
            If Msn_EgmMarkerAt($MSN_EGM_L1_EXIT_X, $MSN_EGM_L1_EXIT_Y) Then
                Msn_Log("Pulled the Golem Disabling Lever.")
                Return True
            EndIf
            Sleep(250)
        WEnd
        Msn_Log("The lever didn't take (try " & $l_i_Try & " of 4) — up to it again.")
        Msn_WalkUpTo($MSN_EGM_LEVER_X, $MSN_EGM_LEVER_Y, $l_i_Try)
    Next
    Return False
EndFunc

; ---- Level 2 ----

Func Msn_EgmLevel2()
    Local $l_b_PastKey = Msn_EgmMarkerAt($MSN_EGM_MARK_FIRE_X, $MSN_EGM_MARK_FIRE_Y) Or Msn_EgmMarkerAt($MSN_EGM_MARK_PLATES_X, $MSN_EGM_MARK_PLATES_Y) _
            Or Msn_EgmMarkerAt($MSN_EGM_STORAGE_X, $MSN_EGM_STORAGE_Y) Or Msn_EgmMarkerAt($MSN_EGM_L2_EXIT_X, $MSN_EGM_L2_EXIT_Y)
    If Not $l_b_PastKey Then
        If Not Msn_EgmWalk($g_a_MsnEgmL2ToKey, "To the first keyholder") Then Return False
        If Not Msn_EgmKey() Then Return False
        If Not Msn_EgmWalk($g_a_MsnEgmL2ToWorker, "To the fire room") Then Return False
    EndIf
    If Not (Msn_EgmMarkerAt($MSN_EGM_MARK_PLATES_X, $MSN_EGM_MARK_PLATES_Y) Or Msn_EgmMarkerAt($MSN_EGM_STORAGE_X, $MSN_EGM_STORAGE_Y) _
            Or Msn_EgmMarkerAt($MSN_EGM_L2_EXIT_X, $MSN_EGM_L2_EXIT_Y)) Then
        If Not Msn_EgmFireRoom() Then Return False
    EndIf
    If Not (Msn_EgmMarkerAt($MSN_EGM_STORAGE_X, $MSN_EGM_STORAGE_Y) Or Msn_EgmMarkerAt($MSN_EGM_L2_EXIT_X, $MSN_EGM_L2_EXIT_Y)) Then
        If Not Msn_EgmPlates() Then Return False
    EndIf
    If Not Msn_EgmMarkerAt($MSN_EGM_L2_EXIT_X, $MSN_EGM_L2_EXIT_Y) Then
        Msn_EgmSkipGolem()
        If Not Msn_MissionWalk($g_a_MsnEgmL2ToGolem, Msn_NearestPoint($g_a_MsnEgmL2ToGolem, 0, UBound($g_a_MsnEgmL2ToGolem) - 1), _
                UBound($g_a_MsnEgmL2ToGolem) - 1, "To the Indestructible Golem", $MSN_EGM_AGGRO, "Msn_EgmSkipGolem") Then Return False
        If Not Msn_EgmIndestructible() Then Return False
    EndIf
    If Msn_AtcWalkInto($g_a_MsnEgmL2ToExit, $MSN_EGM_L3) Then Return True
    Msn_Log("Didn't get down to level 3.")
    Return False
EndFunc

; Crystalline Key from the first keyholder to the second. Held, the golems can't be hurt: no fighting. Jammed in the
; doorway: back off so they follow, then through; jammed twice at a point: dropped (they shut down) and picked up again.
Func Msn_EgmKey()
    $g_s_MsnMAt = "the Crystalline Key"
    For $l_i_Try = 1 To 4
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_EgmBundle() <> $MSN_EGM_KEY And Not Msn_EgmTakeKey() Then ContinueLoop
        Msn_Log("Got the Crystalline Key — round to the second keyholder.")
        If Not Msn_EgmCarryKey() Then ContinueLoop
        If Msn_EgmPlaceKey() Then Return True
    Next
    Msn_Log("Couldn't get the Crystalline Key into the second keyholder.")
    Return False
EndFunc

; A key on the ground (dropped) picked up, else the first keyholder used. True once held.
Func Msn_EgmTakeKey()
    Local $l_i_Ground = Msn_EgmGroundItem($MSN_EGM_KEY, 0, 3000)
    If $l_i_Ground <> 0 Then
        Msn_EgmPickUp($l_i_Ground)
    Else
        Local $l_i_Holder = Msn_MissionGadget($MSN_EGM_HOLDER1, $MSN_EGM_HOLDER1_X, $MSN_EGM_HOLDER1_Y)
        If $l_i_Holder = 0 Then
            Msn_WalkUpTo($MSN_EGM_HOLDER1_X, $MSN_EGM_HOLDER1_Y)
            Return False
        EndIf
        Agent_GoSignpost($l_i_Holder)
    EndIf
    Local $l_h_Wait = TimerInit()
    While Msn_EgmBundle() <> $MSN_EGM_KEY And TimerDiff($l_h_Wait) < 8000
        Sleep(250)
    WEnd
    Return Msn_EgmBundle() = $MSN_EGM_KEY
EndFunc

Func Msn_EgmCarryKey()
    Local $l_i_Last = UBound($g_a_MsnEgmL2KeyRun) - 1
    Local $l_i_Idx = Msn_NearestPoint($g_a_MsnEgmL2KeyRun, 0, $l_i_Last), $l_i_Jams = 0
    While $l_i_Idx <= $l_i_Last
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_EgmBundle() <> $MSN_EGM_KEY Then
            Msn_Log("The key's out of our hands.")
            Return False
        EndIf
        Local $l_f_X = $g_a_MsnEgmL2KeyRun[$l_i_Idx][0], $l_f_Y = $g_a_MsnEgmL2KeyRun[$l_i_Idx][1]
        Local $l_h_Point = TimerInit(), $l_h_Still = TimerInit()
        Local $l_f_LastX = Agent_GetAgentInfo(-2, "X"), $l_f_LastY = Agent_GetAgentInfo(-2, "Y")
        Local $l_b_Jammed = False
        While Agent_GetDistanceToXY($l_f_X, $l_f_Y) > 120 And TimerDiff($l_h_Point) < 20000
            If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
            Move($l_f_X, $l_f_Y, 0)
            Sleep(250)
            If Agent_GetDistanceToXY($l_f_LastX, $l_f_LastY) > 40 Then
                $l_f_LastX = Agent_GetAgentInfo(-2, "X")
                $l_f_LastY = Agent_GetAgentInfo(-2, "Y")
                $l_h_Still = TimerInit()
            ElseIf TimerDiff($l_h_Still) > 2000 Then
                $l_b_Jammed = True
                ExitLoop
            EndIf
        WEnd
        If Not $l_b_Jammed Then
            $l_i_Idx += 1
            $l_i_Jams = 0
            ContinueLoop
        EndIf
        $l_i_Jams += 1
        If $l_i_Jams <= 2 Then
            ; Back the way we came so the golems follow out of the doorway, then through
            Local $l_i_Back = $l_i_Idx - 3
            If $l_i_Back < 0 Then $l_i_Back = 0
            Msn_Log("Jammed by golems short of key waypoint " & ($l_i_Idx + 1) & " — backing off so they follow, then through (" & $l_i_Jams & " of 2).")
            Msn_MissionStepTo($g_a_MsnEgmL2KeyRun[$l_i_Back][0], $g_a_MsnEgmL2KeyRun[$l_i_Back][1])
            Msn_MissionStepTo($g_a_MsnEgmL2KeyRun[$l_i_Back][0], $g_a_MsnEgmL2KeyRun[$l_i_Back][1])
            Sleep(1000)
            ContinueLoop
        EndIf
        Msn_Log("Still jammed — dropping the key so the golems shut down, then picking it up again.")
        Item_DropBundle()
        Sleep(4000)
        Return False
    WEnd
    Return True
EndFunc

; The second keyholder; True once the key's gone from our hands and not on the ground
Func Msn_EgmPlaceKey()
    For $l_i_Try = 1 To 3
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        Local $l_i_Holder = Msn_MissionGadget($MSN_EGM_HOLDER2, $MSN_EGM_HOLDER2_X, $MSN_EGM_HOLDER2_Y)
        If $l_i_Holder = 0 Then
            Msn_WalkUpTo($MSN_EGM_HOLDER2_X, $MSN_EGM_HOLDER2_Y, $l_i_Try)
            ContinueLoop
        EndIf
        Agent_GoSignpost($l_i_Holder)
        Local $l_h_Wait = TimerInit()
        While Msn_EgmBundle() = $MSN_EGM_KEY And TimerDiff($l_h_Wait) < 8000
            Sleep(250)
        WEnd
        Sleep(500)
        If Msn_EgmBundle() <> $MSN_EGM_KEY And Msn_EgmGroundItem($MSN_EGM_KEY, 0, 1000) = 0 Then
            Msn_Log("The Crystalline Key's in the second keyholder.")
            Return True
        EndIf
        If Msn_EgmBundle() <> $MSN_EGM_KEY Then Return False ; dropped, not placed: picked up again by Msn_EgmKey
    Next
    Return False
EndFunc

; Nearest item on the ground of either model (0: none) within range of us.
; The item table is read by model id. An agent ItemID lookup can miss a bundle that is already on the ground.
Func Msn_EgmGroundItem($a_i_Model, $a_i_Model2, $a_f_Range)
    Local $l_i_Best = 0, $l_f_Best = $a_f_Range
    Local $l_a_Items = Item_GetItemArray()
    If IsArray($l_a_Items) Then
        For $l_i_Idx = 1 To $l_a_Items[0]
            Local $l_i_Model = Item_GetItemInfoByPtr($l_a_Items[$l_i_Idx], "ModelID")
            If Not Msn_EgmModelMatch($l_i_Model, $a_i_Model, $a_i_Model2) Then ContinueLoop
            Local $l_i_Agent = Item_GetItemInfoByPtr($l_a_Items[$l_i_Idx], "AgentID")
            If $l_i_Agent = 0 Or Agent_GetAgentPtr($l_i_Agent) = 0 Then ContinueLoop
            If Not Agent_GetAgentInfo($l_i_Agent, "IsItemType") Then ContinueLoop
            Local $l_f_Dist = Agent_GetDistance($l_i_Agent)
            If $l_f_Dist >= $l_f_Best Then ContinueLoop
            $l_f_Best = $l_f_Dist
            $l_i_Best = $l_i_Agent
        Next
    EndIf
    If $l_i_Best <> 0 Then Return $l_i_Best
    ; Agent list, by agent id: the item table can lag a drop
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_ITEM)
    If Not IsArray($l_a_Agents) Then Return 0
    For $l_i_Idx = 1 To $l_a_Agents[0]
        Local $l_i_Agent = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID")
        Local $l_i_Model = Item_GetItemInfoByAgentID($l_i_Agent, "ModelID")
        If $l_i_Model = 0 Then
            Local $l_p_Item = Item_GetItemPtr(Agent_GetAgentInfo($l_i_Agent, "ItemID"))
            If $l_p_Item <> 0 Then $l_i_Model = Item_GetItemInfoByPtr($l_p_Item, "ModelID")
        EndIf
        If Not Msn_EgmModelMatch($l_i_Model, $a_i_Model, $a_i_Model2) Then ContinueLoop
        Local $l_f_Dist = Agent_GetDistance($l_i_Agent)
        If $l_f_Dist >= $l_f_Best Then ContinueLoop
        $l_f_Best = $l_f_Dist
        $l_i_Best = $l_i_Agent
    Next
    Return $l_i_Best
EndFunc

Func Msn_EgmModelMatch($a_i_Have, $a_i_Model, $a_i_Model2)
    If $a_i_Have = $a_i_Model Then Return True
    Return $a_i_Model2 <> 0 And $a_i_Have = $a_i_Model2
EndFunc

Func Msn_EgmPickUp($a_i_Agent)
    Local $l_h_Walk = TimerInit()
    While Agent_GetDistance($a_i_Agent) > 150 And TimerDiff($l_h_Walk) < 15000
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return
        Move(Agent_GetAgentInfo($a_i_Agent, "X"), Agent_GetAgentInfo($a_i_Agent, "Y"), 0)
        Sleep(250)
    WEnd
    Item_PickUpItem($a_i_Agent)
    Sleep(1000)
EndFunc

; Fire room: the Worker Golem's shield. Beside it (never ahead), no fighting, heroes on Guard; at its turnaround,
; away to the stairs. Done when the marker moves to the plates room.
Func Msn_EgmFireRoom()
    $g_s_MsnMAt = "the fire room"
    Local $l_i_Worker = Msn_FindNpc($MSN_EGM_WORKER, $MSN_EGM_FIRE_WORKER_X, $MSN_EGM_FIRE_WORKER_Y)
    If $l_i_Worker = 0 Then
        Msn_Log("Can't see the fire room's Worker Golem.")
        Return False
    EndIf
    Msn_EgmHeroesGuard()
    Msn_Log("Through the fire room by the Worker Golem — no fighting here.")
    Local $l_h_Room = TimerInit(), $l_i_Talks = 0, $l_h_Talked = 0
    Local $l_f_LastX = 0, $l_f_LastY = 0, $l_h_Still = TimerInit()
    Local $l_f_Nearest = 1e9, $l_b_Ran = False
    While TimerDiff($l_h_Room) < $MSN_EGM_FIRE_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_EgmMarkerAt($MSN_EGM_MARK_PLATES_X, $MSN_EGM_MARK_PLATES_Y) Then
            Msn_Log("Through the fire room.")
            Msn_EgmHeroesBack()
            Return True
        EndIf
        Local $l_f_WX = Agent_GetAgentInfo($l_i_Worker, "X"), $l_f_WY = Agent_GetAgentInfo($l_i_Worker, "Y")
        If ComputeDistance($l_f_WX, $l_f_WY, $l_f_LastX, $l_f_LastY) > 50 Then
            $l_f_LastX = $l_f_WX
            $l_f_LastY = $l_f_WY
            $l_h_Still = TimerInit()
        EndIf
        Local $l_f_ToEnd = ComputeDistance($l_f_WX, $l_f_WY, $MSN_EGM_FIRE_END_X, $MSN_EGM_FIRE_END_Y)
        If $l_f_ToEnd < $l_f_Nearest Then $l_f_Nearest = $l_f_ToEnd
        ; At its turnaround (it walks back from there), or already heading back: break away and run for the stairs
        If $l_b_Ran Then
            Sleep(250) ; at the stairs, waiting for the marker
            ContinueLoop
        EndIf
        If ComputeDistance($l_f_WX, $l_f_WY, $MSN_EGM_FIRE_TURN_X, $MSN_EGM_FIRE_TURN_Y) < $MSN_EGM_FIRE_TURN_R _
                Or ($l_f_Nearest < 3000 And $l_f_ToEnd > $l_f_Nearest + 150) Then
            Msn_Log("The Worker Golem's at its turnaround — breaking away for the stairs.")
            For $l_i_P = 0 To UBound($g_a_MsnEgmFireRun) - 1
                If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
                Msn_WalkUpTo($g_a_MsnEgmFireRun[$l_i_P][0], $g_a_MsnEgmFireRun[$l_i_P][1])
            Next
            $l_b_Ran = True
            ContinueLoop
        EndIf
        ; Not going at all: talked to (at most every 15 s, 4 times)
        If ($l_i_Talks = 0 Or (TimerDiff($l_h_Still) > 10000 And TimerDiff($l_h_Talked) > 15000 And $l_f_ToEnd >= 1500)) And $l_i_Talks < 4 Then
            $l_i_Talks += 1
            If $l_i_Talks > 1 Then Msn_Log("The fire room's Worker Golem isn't moving — talking to it again (" & $l_i_Talks & " of 4).")
            Msn_TalkToNpc($MSN_EGM_WORKER, $l_f_WX, $l_f_WY, "Worker Golem")
            $l_h_Talked = TimerInit()
            $l_h_Still = TimerInit()
            ContinueLoop
        EndIf
        ; Beside it: $MSN_EGM_FIRE_SIDE out to whichever side we're on, level with it (never over 40 ahead)
        Local $l_f_Len = $l_f_ToEnd > 1 ? $l_f_ToEnd : 1
        Local $l_f_UX = ($MSN_EGM_FIRE_END_X - $l_f_WX) / $l_f_Len, $l_f_UY = ($MSN_EGM_FIRE_END_Y - $l_f_WY) / $l_f_Len
        Local $l_f_MX = Agent_GetAgentInfo(-2, "X"), $l_f_MY = Agent_GetAgentInfo(-2, "Y")
        Local $l_f_Ahead = ($l_f_MX - $l_f_WX) * $l_f_UX + ($l_f_MY - $l_f_WY) * $l_f_UY ; + = ahead of it
        Local $l_f_Side = ($l_f_MX - $l_f_WX) * -$l_f_UY + ($l_f_MY - $l_f_WY) * $l_f_UX ; which side of its line we're on
        Local $l_i_Sign = $l_f_Side < 0 ? -1 : 1
        Local $l_f_TX = $l_f_WX - $l_f_UY * $MSN_EGM_FIRE_SIDE * $l_i_Sign, $l_f_TY = $l_f_WY + $l_f_UX * $MSN_EGM_FIRE_SIDE * $l_i_Sign
        If $l_f_Ahead > 40 Or Agent_GetDistanceToXY($l_f_TX, $l_f_TY) > 60 Then Move($l_f_TX, $l_f_TY, 0)
        Sleep(200)
    WEnd
    Msn_EgmHeroesBack()
    Msn_Log("Not through the fire room in " & Round($MSN_EGM_FIRE_MS / 60000) & " min.")
    Return False
EndFunc

Func Msn_EgmHeroesGuard()
    Local $l_i_Heroes = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
    If $l_i_Heroes > 7 Then $l_i_Heroes = 7
    For $l_i_Hero = 1 To $l_i_Heroes
        If Party_GetMyPartyHeroInfo($l_i_Hero, "AgentID") = 0 Then ContinueLoop
        If $g_a_MsnEgmBehav[$l_i_Hero] < 0 Then $g_a_MsnEgmBehav[$l_i_Hero] = Party_GetHeroFlagInfo($l_i_Hero, "Behavior")
        Team_SetBehaviour($l_i_Hero, 1)
    Next
    Msn_Log("Heroes on Guard for the fire room.")
EndFunc

Func Msn_EgmHeroesBack()
    Local $l_b_Any = False
    For $l_i_Hero = 1 To 7
        If $g_a_MsnEgmBehav[$l_i_Hero] < 0 Then ContinueLoop
        If Party_GetMyPartyHeroInfo($l_i_Hero, "AgentID") <> 0 Then Team_SetBehaviour($l_i_Hero, $g_a_MsnEgmBehav[$l_i_Hero])
        $g_a_MsnEgmBehav[$l_i_Hero] = -1
        $l_b_Any = True
    Next
    If $l_b_Any Then Msn_Log("Heroes back on their own behaviour.")
EndFunc

; Plates room: two Worker Golems made to follow, each led over a plate (walked through and past so it stops on it).
; Done when the marker moves to the Energy Storage.
Func Msn_EgmPlates()
    If Not Msn_EgmWalk($g_a_MsnEgmL2ToWorkerA, "To the first Worker Golem") Then Return False
    Local $l_i_A = Msn_EgmFollowMe($MSN_EGM_WORKER_A_X, $MSN_EGM_WORKER_A_Y, "first")
    If Not Msn_EgmWalk($g_a_MsnEgmL2ToWorkerB, "To the second Worker Golem") Then Return False
    Local $l_i_B = Msn_EgmFollowMe($MSN_EGM_WORKER_B_X, $MSN_EGM_WORKER_B_Y, "second")
    If $l_i_A = 0 And $l_i_B = 0 Then Return False
    If Not Msn_EgmWalk($g_a_MsnEgmL2ToPlates, "To the plates") Then Return False
    Local $l_a_Golems[2] = [$l_i_A, $l_i_B], $l_a_Talks[2] = [0, 0], $l_a_Talked[2] = [0, 0]
    Local $l_h_Room = TimerInit(), $l_h_NoFree = 0
    While TimerDiff($l_h_Room) < $MSN_EGM_PLATES_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_EgmMarkerAt($MSN_EGM_STORAGE_X, $MSN_EGM_STORAGE_Y) Then
            Msn_Log("Both Worker Golems are on their plates.")
            Return True
        EndIf
        If Msn_EgmFoes() > 0 Then
            $g_s_MsnMAt = "the plates"
            Msn_EgmFight()
            ContinueLoop
        EndIf
        ; The first plate with no golem on it, and the nearest golem not on a plate
        Local $l_i_Plate = -1
        For $l_i_P = 0 To 1
            If Msn_EgmOnPlate($l_a_Golems, $l_i_P) = 0 Then
                $l_i_Plate = $l_i_P
                ExitLoop
            EndIf
        Next
        If $l_i_Plate < 0 Then
            Sleep(500) ; both on: waiting for the marker
            ContinueLoop
        EndIf
        Local $l_f_PX = $g_a_MsnEgmPlates[$l_i_Plate][0], $l_f_PY = $g_a_MsnEgmPlates[$l_i_Plate][1]
        ; Used = the golem actually stopped on a plate; one standing by it (they follow in a line) is still free
        Local $l_i_Used0 = Msn_EgmOnPlate($l_a_Golems, 0), $l_i_Used1 = Msn_EgmOnPlate($l_a_Golems, 1)
        Local $l_i_G = -1, $l_f_GBest = 1e9
        For $l_i_K = 0 To UBound($l_a_Golems) - 1
            If $l_a_Golems[$l_i_K] = 0 Or $l_a_Golems[$l_i_K] = $l_i_Used0 Or $l_a_Golems[$l_i_K] = $l_i_Used1 Then ContinueLoop
            Local $l_f_D = Agent_GetDistance($l_a_Golems[$l_i_K])
            If $l_f_D < $l_f_GBest Then
                $l_f_GBest = $l_f_D
                $l_i_G = $l_i_K
            EndIf
        Next
        If $l_i_G < 0 Then
            ; None free: wait, and every 20 s get any other Worker Golem following. Never a resign from here.
            If $l_h_NoFree = 0 Then
                $l_h_NoFree = TimerInit()
                Msn_Log("No free Worker Golem for plate " & ($l_i_Plate + 1) & " — looking for another.")
            ElseIf TimerDiff($l_h_NoFree) > 20000 Then
                $l_h_NoFree = 0
                Local $l_i_Spare = Msn_EgmSpareWorker($l_i_Used0, $l_i_Used1)
                If $l_i_Spare <> 0 Then
                    Local $l_i_New = Msn_EgmFollowMe(Agent_GetAgentInfo($l_i_Spare, "X"), Agent_GetAgentInfo($l_i_Spare, "Y"), "spare")
                    If $l_i_New <> 0 Then
                        ReDim $l_a_Golems[UBound($l_a_Golems) + 1], $l_a_Talks[UBound($l_a_Talks) + 1], $l_a_Talked[UBound($l_a_Talked) + 1]
                        $l_a_Golems[UBound($l_a_Golems) - 1] = $l_i_New
                    EndIf
                EndIf
            EndIf
            Sleep(500)
            ContinueLoop
        EndIf
        $l_h_NoFree = 0
        Local $l_i_Golem = $l_a_Golems[$l_i_G]
        Local $l_f_GX = Agent_GetAgentInfo($l_i_Golem, "X"), $l_f_GY = Agent_GetAgentInfo($l_i_Golem, "Y")
        ; Lost it (stopped far behind): back to it and talked to again, at most every 15 s
        If ComputeDistance($l_f_GX, $l_f_GY, Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y")) > 900 Then
            If TimerDiff($l_a_Talked[$l_i_G]) > 15000 Or $l_a_Talked[$l_i_G] = 0 Then
                If $l_a_Talks[$l_i_G] >= 4 Then
                    Msn_Log("A Worker Golem won't follow after 4 talks.")
                    $l_a_Golems[$l_i_G] = 0
                    ContinueLoop
                EndIf
                $l_a_Talks[$l_i_G] += 1
                Msn_Log("A Worker Golem's stopped following — back to it (" & $l_a_Talks[$l_i_G] & " of 4).")
                Msn_TalkToNpc($MSN_EGM_WORKER, $l_f_GX, $l_f_GY, "Worker Golem")
                $l_a_Talked[$l_i_G] = TimerInit()
            Else
                Move($l_f_GX, $l_f_GY, 0)
                Sleep(300)
            EndIf
            ContinueLoop
        EndIf
        Msn_EgmLeadOver($l_i_Golem, $l_f_PX, $l_f_PY, $l_i_Plate)
    WEnd
    Msn_Log("The plates weren't done in " & Round($MSN_EGM_PLATES_MS / 60000) & " min.")
    Return False
EndFunc

; Talks to the worker at a spot; True-ish: its agent id once it moves after us, else 0 (tried 3 times)
Func Msn_EgmFollowMe($a_f_X, $a_f_Y, $a_s_Which)
    Local $l_i_Golem = Msn_FindNpc($MSN_EGM_WORKER, $a_f_X, $a_f_Y)
    If $l_i_Golem = 0 Then
        Msn_Log("Can't see the " & $a_s_Which & " Worker Golem.")
        Return 0
    EndIf
    For $l_i_Try = 1 To 3
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return 0
        Msn_EgmFight()
        Msn_TalkToNpc($MSN_EGM_WORKER, Agent_GetAgentInfo($l_i_Golem, "X"), Agent_GetAgentInfo($l_i_Golem, "Y"), "Worker Golem")
        Sleep(1500)
        ; Step away and see it come
        Local $l_f_GX = Agent_GetAgentInfo($l_i_Golem, "X"), $l_f_GY = Agent_GetAgentInfo($l_i_Golem, "Y")
        Local $l_f_MX = Agent_GetAgentInfo(-2, "X"), $l_f_MY = Agent_GetAgentInfo(-2, "Y")
        Local $l_f_DX = $l_f_MX - $l_f_GX, $l_f_DY = $l_f_MY - $l_f_GY, $l_f_Len = Sqrt($l_f_DX ^ 2 + $l_f_DY ^ 2)
        If $l_f_Len < 1 Then
            $l_f_DX = 1
            $l_f_Len = 1
        EndIf
        Msn_MissionStepTo($l_f_MX + $l_f_DX / $l_f_Len * 400, $l_f_MY + $l_f_DY / $l_f_Len * 400)
        Sleep(2500)
        If ComputeDistance($l_f_GX, $l_f_GY, Agent_GetAgentInfo($l_i_Golem, "X"), Agent_GetAgentInfo($l_i_Golem, "Y")) > 150 Then
            Msn_Log("The " & $a_s_Which & " Worker Golem is following us.")
            Return $l_i_Golem
        EndIf
        Msn_Log("The " & $a_s_Which & " Worker Golem isn't following (try " & $l_i_Try & " of 3).")
        Sleep(3000)
    Next
    Return 0
EndFunc

; The golem on plate $a_i_Plate: the nearest within $MSN_EGM_PLATE_ON and not moving, else 0
Func Msn_EgmOnPlate(Const ByRef $a_a_Golems, $a_i_Plate)
    Local $l_i_Best = 0, $l_f_Best = $MSN_EGM_PLATE_ON
    For $l_i_K = 0 To UBound($a_a_Golems) - 1
        If $a_a_Golems[$l_i_K] = 0 Or Agent_GetAgentInfo($a_a_Golems[$l_i_K], "IsMoving") Then ContinueLoop
        Local $l_f_D = ComputeDistance(Agent_GetAgentInfo($a_a_Golems[$l_i_K], "X"), Agent_GetAgentInfo($a_a_Golems[$l_i_K], "Y"), _
                $g_a_MsnEgmPlates[$a_i_Plate][0], $g_a_MsnEgmPlates[$a_i_Plate][1])
        If $l_f_D > $l_f_Best Then ContinueLoop
        $l_f_Best = $l_f_D
        $l_i_Best = $a_a_Golems[$l_i_K]
    Next
    Return $l_i_Best
EndFunc

; A living Worker Golem in the plates room that isn't on a plate (nearest to us), else 0
Func Msn_EgmSpareWorker($a_i_Used0, $a_i_Used1)
    Local $l_a_Agents = Agent_GetAgentArray(0xDB)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Best = 0, $l_f_Best = 4000
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber") <> $MSN_EGM_WORKER Or Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "IsDead") Then ContinueLoop
        Local $l_i_ID = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID")
        If $l_i_ID = $a_i_Used0 Or $l_i_ID = $a_i_Used1 Then ContinueLoop
        ; Not the pre-placed one on the third plate (it stays put)
        If ComputeDistance(Agent_GetAgentInfo($l_i_ID, "X"), Agent_GetAgentInfo($l_i_ID, "Y"), $MSN_EGM_PLACED_X, $MSN_EGM_PLACED_Y) < 200 Then ContinueLoop
        Local $l_f_D = Agent_GetDistance($l_i_ID)
        If $l_f_D >= $l_f_Best Then ContinueLoop
        $l_f_Best = $l_f_D
        $l_i_Best = $l_i_ID
    Next
    Return $l_i_Best
EndFunc

; Walk from the golem's side through the plate and $MSN_EGM_PLATE_PAST past it, then wait up to 6 s for it to stop
; on it. From any direction: the line is from where the golem is now.
Func Msn_EgmLeadOver($a_i_Golem, $a_f_PX, $a_f_PY, $a_i_Plate)
    Local $l_f_GX = Agent_GetAgentInfo($a_i_Golem, "X"), $l_f_GY = Agent_GetAgentInfo($a_i_Golem, "Y")
    Local $l_f_DX = $a_f_PX - $l_f_GX, $l_f_DY = $a_f_PY - $l_f_GY, $l_f_Len = Sqrt($l_f_DX ^ 2 + $l_f_DY ^ 2)
    If $l_f_Len < 60 Then ; on it already, or nearly: on past
        Sleep(1500)
        Return
    EndIf
    $l_f_DX /= $l_f_Len
    $l_f_DY /= $l_f_Len
    ; Not between it and the plate: first round to its plate side, so it's behind us
    Local $l_f_MX = Agent_GetAgentInfo(-2, "X"), $l_f_MY = Agent_GetAgentInfo(-2, "Y")
    If ($l_f_MX - $l_f_GX) * $l_f_DX + ($l_f_MY - $l_f_GY) * $l_f_DY < 0 Then Msn_MissionStepTo($l_f_GX + $l_f_DX * 150, $l_f_GY + $l_f_DY * 150)
    Msn_Log("Leading a Worker Golem over plate " & ($a_i_Plate + 1) & ".")
    Msn_MissionStepTo($a_f_PX, $a_f_PY)
    Msn_MissionStepTo($a_f_PX + $l_f_DX * $MSN_EGM_PLATE_PAST, $a_f_PY + $l_f_DY * $MSN_EGM_PLATE_PAST)
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 6000
        If ComputeDistance(Agent_GetAgentInfo($a_i_Golem, "X"), Agent_GetAgentInfo($a_i_Golem, "Y"), $a_f_PX, $a_f_PY) <= $MSN_EGM_PLATE_ON _
                And Not Agent_GetAgentInfo($a_i_Golem, "IsMoving") Then
            Msn_Log("A Worker Golem is on plate " & ($a_i_Plate + 1) & ".")
            Return
        EndIf
        If Msn_EgmFoes() > 0 Then Return
        Sleep(300)
    WEnd
EndFunc

; Never attacked: Flux Matrix charged at the Energy Storage, dropped by him, picked up again; till he's dead
Func Msn_EgmIndestructible()
    $g_s_MsnMAt = "the Indestructible Golem"
    Local $l_h_Boss = TimerInit(), $l_i_Drops = 0, $l_h_Said = 0
    While TimerDiff($l_h_Boss) < $MSN_EGM_GOLEM_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_EgmMarkerAt($MSN_EGM_L2_EXIT_X, $MSN_EGM_L2_EXIT_Y) Then
            Msn_Log("The Indestructible Golem is dead (" & $l_i_Drops & " drops).")
            If Msn_EgmBundle() <> 0 Then Item_DropBundle()
            Return True
        EndIf
        If Msn_EgmFoes() > 0 Then
            Msn_EgmFight()
            ContinueLoop
        EndIf
        Local $l_i_Held = Msn_EgmBundle()
        If $l_i_Held <> $MSN_EGM_MATRIX And $l_i_Held <> $MSN_EGM_MATRIX_CHARGED Then
            Local $l_i_Matrix = Msn_EgmGroundItem($MSN_EGM_MATRIX, $MSN_EGM_MATRIX_CHARGED, 5000)
            If $l_i_Matrix = 0 Then
                If $l_h_Said = 0 Or TimerDiff($l_h_Said) > 4000 Then
                    Msn_Log("Can't see the Flux Matrix — on toward the golem.")
                    $l_h_Said = TimerInit()
                EndIf
                Msn_WalkUpTo($MSN_EGM_MATRIX_X, $MSN_EGM_MATRIX_Y)
                Sleep(400)
                ContinueLoop
            EndIf
            $l_h_Said = 0
            Msn_EgmPickUp($l_i_Matrix)
            Local $l_h_Hold = TimerInit()
            While Msn_EgmBundle() <> $MSN_EGM_MATRIX And Msn_EgmBundle() <> $MSN_EGM_MATRIX_CHARGED And TimerDiff($l_h_Hold) < 4000
                If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
                Sleep(250)
            WEnd
            ContinueLoop
        EndIf
        If $l_i_Held = $MSN_EGM_MATRIX Then
            Msn_EgmCharge()
            ContinueLoop
        EndIf
        ; Charged: dropped right by him
        If $l_i_Drops >= $MSN_EGM_DROPS Then
            Msn_Log("The Indestructible Golem's still up after " & $l_i_Drops & " drops.")
            Return False
        EndIf
        Local $l_i_Golem = Msn_LivingModel($MSN_EGM_INDESTRUCTIBLE)
        If $l_i_Golem = 0 Then
            Sleep(1000)
            ContinueLoop
        EndIf
        Local $l_h_Go = TimerInit()
        While Agent_GetDistance($l_i_Golem) > $MSN_EGM_DROP_NEAR And TimerDiff($l_h_Go) < 15000
            If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
            Move(Agent_GetAgentInfo($l_i_Golem, "X"), Agent_GetAgentInfo($l_i_Golem, "Y"), 0)
            Sleep(200)
        WEnd
        Local $l_f_HP = Agent_GetAgentInfo($l_i_Golem, "HP")
        Item_DropBundle()
        $l_i_Drops += 1
        Sleep(1500)
        Msn_Log("Flux Matrix dropped by the Indestructible Golem (" & $l_i_Drops & "): his health " & Round($l_f_HP * 100) & "% to " & _
                Round(Agent_GetAgentInfo($l_i_Golem, "HP") * 100) & "%.")
    WEnd
    Msn_Log("The Indestructible Golem's not dead in " & Round($MSN_EGM_GOLEM_MS / 60000) & " min.")
    Return False
EndFunc

; The Unstable Magical Energy Storage; checked by the matrix changing to its charged model
Func Msn_EgmCharge()
    For $l_i_Try = 1 To 3
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return
        Local $l_i_Storage = Msn_MissionGadget($MSN_EGM_STORAGE, $MSN_EGM_STORAGE_X, $MSN_EGM_STORAGE_Y)
        If $l_i_Storage = 0 Then
            Msn_WalkUpTo($MSN_EGM_STORAGE_X, $MSN_EGM_STORAGE_Y, $l_i_Try)
            ContinueLoop
        EndIf
        Agent_GoSignpost($l_i_Storage)
        Local $l_h_Wait = TimerInit()
        While Msn_EgmBundle() = $MSN_EGM_MATRIX And TimerDiff($l_h_Wait) < 10000
            Sleep(250)
        WEnd
        If Msn_EgmBundle() = $MSN_EGM_MATRIX_CHARGED Then
            Msn_Log("Flux Matrix charged.")
            Return
        EndIf
        If Msn_EgmBundle() <> $MSN_EGM_MATRIX Then Return
        Msn_Log("The Energy Storage didn't charge it (try " & $l_i_Try & " of 3).")
    Next
EndFunc

; ---- Level 3 ----

Func Msn_EgmLevel3()
    If Not Msn_EgmWalk($g_a_MsnEgmL3ToOola, "To Oola", 300) Then Return Msn_EgmEnded()
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 60000 And Not Msn_EgmOver()
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Agent_GetDistanceToXY($MSN_EGM_OOLA_X, $MSN_EGM_OOLA_Y) > 200 Then Move($MSN_EGM_OOLA_X, $MSN_EGM_OOLA_Y, 0)
        Sleep(300)
    WEnd
    Return Msn_EgmFinish()
EndFunc

Func Msn_EgmOver()
    Return Not Quest_GetQuestInfo($MSN_EGM_QUEST, "HasQuest") Or Game_GetGameInfo("IsCinematic") Or Map_GetInstanceInfo("IsOutpost")
EndFunc

Func Msn_EgmFinish()
    If Not Msn_EgmOver() Then
        Msn_Log("Oola's cinematic didn't come.")
        Return False
    EndIf
    Msn_Log("The Elusive Golemancer is done.")
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 30000 And Not (Map_GetInstanceInfo("IsOutpost") And Not Map_GetInstanceInfo("IsLoading"))
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        Sleep(1000)
    WEnd
    If Not Map_GetInstanceInfo("IsOutpost") Then Msn_AtcMapOut()
    Return True
EndFunc

; A step failed: True only if the quest got done anyway. Only on level 3 or in an outpost, and only with the quest
; gone from the log for 5 s (it reads empty while a level loads).
Func Msn_EgmEnded()
    If Msn_ShouldStop() Or Msn_PartyWiped() Then Return False
    If Map_GetMapID() <> $MSN_EGM_L3 And Not Map_GetInstanceInfo("IsOutpost") Then Return False
    Local $l_h_Gone = TimerInit()
    While TimerDiff($l_h_Gone) < 5000
        If Quest_GetQuestInfo($MSN_EGM_QUEST, "HasQuest") Or Map_GetInstanceInfo("IsLoading") Then Return False
        Sleep(250)
    WEnd
    Return Msn_EgmFinish()
EndFunc
