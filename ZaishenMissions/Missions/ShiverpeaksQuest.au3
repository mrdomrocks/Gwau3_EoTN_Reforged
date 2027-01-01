#include-once

; Heart of the Shiverpeaks (quest 817), done before Destruction's Depths (Jalis gives that one on its hand-in).
; Recorded by hand (Normal Mode), from Against the Destroyers at the Jalis step:
; - Eye of the North -> Ice Cliff Chasms -> Battledepths (beacon 0x84) -> King Jalis: accept (0x833101).
; - Battledepths -> the dungeon. Level 1: beacon, Budger (0x833104), his keg on the cracked wall, Skelk, portal.
;   Level 2: beacon, keg on the wall, Skelk, portal. Level 3: beacon, kegs on two walls, Cyndr the Mountain Heart.
; - Cyndr's carapace: kegs from Budger dropped next to him till his health starts falling (it sat at 100% through the
;   first three, then fell to 0 in ~9 s); more kegs once it stops falling (the shell grows back).
;   He burrows and comes up again elsewhere with his shell back: kegs again. Only the hammer coming off proves he's dead.
; - The hammer off the Stone Pedestal (quest done: LogState 0x41 -> 0x43), the Mountain Heart Chest opened and looted,
;   then the 3 min countdown takes us back to Jalis in Battledepths: hand-in (0x833107) adds Destruction's Depths.
; A kegged wall isn't an agent: it counts as gone once we can walk through where it stood.

Global Const $MSN_HS_QUEST = 817, $MSN_HS_DD_QUEST = 816, $MSN_HS_DESTROYERS = 913
Global Const $MSN_HS_EOTN = 642, $MSN_HS_ICC = 499, $MSN_HS_BATTLEDEPTHS = 625
Global Const $MSN_HS_L1 = 607, $MSN_HS_L2 = 608, $MSN_HS_L3 = 609
Global Const $MSN_HS_BEACON = 5916 ; Beacon of Droknar (0x84)
Global Const $MSN_HS_JALIS = 6238, $MSN_HS_JALIS_X = -4874, $MSN_HS_JALIS_Y = 17584
Global Const $MSN_HS_JALIS_ACCEPT = 0x833101, $MSN_HS_JALIS_REWARD = 0x833107
Global Const $MSN_HS_BUDGER = 6230, $MSN_HS_BUDGER_TALK = 0x833104 ; level 1, first talk
Global Const $MSN_HS_KEG = 22344 ; Powder Keg (item model)
Global Const $MSN_HS_CYNDR = 6965, $MSN_HS_CYNDR_X = -7210, $MSN_HS_CYNDR_Y = -15589
Global Const $MSN_HS_PEDESTAL = 8580, $MSN_HS_PEDESTAL_X = -5739, $MSN_HS_PEDESTAL_Y = -17127
Global Const $MSN_HS_CHEST = 8931, $MSN_HS_CHEST_X = -6592, $MSN_HS_CHEST_Y = -16928
Global Const $MSN_HS_GOES = 2, $MSN_HS_WIPES = 3, $MSN_HS_TRIES = 4
Global Const $MSN_HS_KEG_NEAR = 120 ; a keg dropped this near Cyndr
Global Const $MSN_HS_KEG_FUSE_MS = 8000 ; dropped keg to blast, stood back
Global Const $MSN_HS_SHELL_MS = 6000 ; Cyndr's health not falling this long: his shell's up
Global Const $MSN_HS_KEGS_MAX = 6 ; kegs in a row with no damage before fighting a while and trying again
Global Const $MSN_HS_CYNDR_MS = 20 * 60000
Global Const $MSN_HS_SHOW_MS = 30000 ; Cyndr not shown yet this long: the pedestal's tried
Global Const $MSN_HS_BURROW_MS = 20000 ; Cyndr under this long: the pedestal's tried
Global Const $MSN_HS_JUMP = 600 ; Cyndr this far from where he stood: he's come up somewhere new
Global Const $MSN_HS_TELEPORT_MS = 5 * 60000 ; the chest's 3 min countdown back to Jalis
Global Const $MSN_HS_CHEST_SPAWN_MS = 20000 ; the chest spawns once the hammer is taken
Global Const $MSN_HS_CHEST_NEAR = 150 ; interact range at the chest

; Eye of the North out into Ice Cliff Chasms, ending at its portal (787, 1053)
Global Const $g_a_MsnHsToIcc[4][2] = [[-1247, 3358], [-1008, 2796], [-115, 1677], [718, 1060]]
; Ice Cliff Chasms to the Battledepths portal
Global Const $g_a_MsnHsIcc[29][2] = [[2301, -482], [1925, -757], [1553, -1029], [1180, -1302], [806, -1576], [437, -1846], _
        [65, -2118], [-308, -2391], [-688, -2669], [-1068, -2947], [-1541, -2971], [-1996, -2951], [-2452, -3008], [-2909, -3064], _
        [-3399, -3094], [-3860, -3085], [-4319, -3077], [-4784, -3068], [-5245, -3060], [-5717, -3051], [-6191, -3042], [-6676, -3049], _
        [-7141, -3208], [-7558, -3401], [-7972, -3608], [-8394, -3787], [-8855, -3825], [-9314, -3847], [-9810, -3873]]
; Battledepths: from the way in (beacon by its 2nd point) to King Jalis
Global Const $g_a_MsnHsToJalis[61][2] = [[20356, 15399], [20306, 15851], [19985, 16217], [19807, 16632], [19773, 17090], _
        [19619, 17535], [19344, 17903], [19056, 18283], [18743, 18661], [18305, 18870], [17847, 18935], [17390, 18997], [16926, 19036], _
        [16465, 19060], [16011, 19166], [15549, 19271], [15069, 19332], [14605, 19386], [14136, 19422], [13687, 19343], [13226, 19341], _
        [12753, 19340], [12275, 19364], [11814, 19398], [11356, 19435], [10897, 19475], [10436, 19497], [9976, 19517], [9517, 19559], _
        [9059, 19693], [8567, 19722], [8106, 19740], [7646, 19757], [7187, 19760], [6726, 19760], [6235, 19776], [5774, 19781], _
        [5316, 19687], [4866, 19576], [4413, 19557], [3936, 19581], [3481, 19586], [3025, 19509], [2572, 19433], [2115, 19357], _
        [1663, 19282], [1210, 19187], [779, 19054], [470, 18685], [169, 18336], [-142, 17990], [-470, 17665], [-918, 17571], _
        [-1380, 17592], [-1842, 17623], [-2300, 17571], [-2725, 17391], [-3147, 17211], [-3600, 16900], [-3986, 17270], [-4500, 17750]]
; Battledepths: Jalis to the dungeon's way in
Global Const $g_a_MsnHsToDungeon[42][2] = [[-3986, 17270], [-3600, 16900], [-3073, 16664], [-2770, 16300], [-2509, 15882], _
        [-2287, 15479], [-1965, 15122], [-1658, 14774], [-1363, 14423], [-1060, 14062], [-764, 13710], [-460, 13348], [-155, 12972], _
        [54, 12557], [405, 12271], [810, 12004], [1255, 11847], [1713, 11880], [2174, 11920], [2635, 11936], [3198, 11982], _
        [3654, 11944], [4129, 11996], [4585, 12064], [5045, 12078], [5516, 12090], [5968, 12092], [6456, 12098], [6904, 12006], _
        [7262, 11675], [7434, 11248], [7616, 10824], [7763, 10386], [7785, 9932], [7654, 9464], [7559, 9279], _
        [7100, 8650], [6850, 7950], [6300, 7400], [6086, 7057], [6025, 7355], [6000, 7850]]
; Level 1: in to Budger (beacon by (11681, 5374))
Global Const $g_a_MsnHsL1ToBudger[56][2] = [[17786, 15380], [17628, 14917], [17512, 14471], [17480, 13989], [17314, 13565], _
        [17217, 13086], [17222, 12631], [17248, 12138], [17211, 11666], [16885, 11337], [16521, 11056], [16323, 10637], [16023, 10281], _
        [15902, 9843], [15679, 9418], [15497, 8995], [15499, 8533], [15515, 8074], [15646, 7602], [15613, 7153], [15523, 6707], _
        [15190, 6375], [14867, 6053], [14412, 6005], [14045, 6305], [13686, 6611], [13335, 6909], [12989, 7211], [12613, 7502], _
        [12218, 7761], [11844, 8072], [11333, 7833], [10990, 7534], [10635, 7202], [10803, 6779], [11066, 6402], [11326, 6009], _
        [11557, 5597], [11789, 5205], [12001, 4769], [12205, 4349], [12201, 3869], [12078, 3432], [11953, 2986], [11529, 2764], _
        [11063, 2807], [10573, 2808], [10084, 2810], [9629, 2774], [9224, 2506], [8905, 2171], [8584, 1841], [8250, 1500], _
        [7887, 1187], [7580, 813], [7695, 727]]
Global Const $MSN_HS_L1_BEACON_X = 11681, $MSN_HS_L1_BEACON_Y = 5374
; Level 1: Budger straight to the cracked wall (the recording's way west and south and back left out)
Global Const $g_a_MsnHsL1ToWall[12][2] = [[8165, 701], [8609, 583], [8966, 279], [9311, -64], [9630, -393], [9962, -728], _
        [10155, -1137], [10368, -1548], [10578, -1956], [10991, -2142], [11344, -2453], [11697, -2766]]
; Level 1: past the wall to the portal (the last point 200 past where it took us)
Global Const $g_a_MsnHsL1ToPortal[18][2] = [[12775, -3627], [13075, -3975], [13381, -4318], [13688, -4664], [14016, -4981], _
        [14378, -5286], [14750, -5598], [15102, -5892], [15531, -6057], [15963, -6223], [16393, -6388], [16833, -6518], [17265, -6667], _
        [17714, -6795], [18172, -6865], [18639, -6887], [19074, -6895], [19274, -6895]]
; Level 2: in to the cracked wall (beacon by the start)
Global Const $g_a_MsnHsL2ToWall[24][2] = [[-17204, -11496], [-16907, -11151], [-16619, -10802], [-16173, -10626], [-15718, -10502], _
        [-15315, -10266], [-14913, -10051], [-14507, -9817], [-14208, -9467], [-13908, -9116], [-13609, -8770], [-13385, -8346], _
        [-13210, -7914], [-13199, -6941], [-13503, -6563], [-13839, -6258], [-14250, -6047], [-14685, -5907], [-15128, -5778], _
        [-15560, -5617], [-15982, -5439], [-16356, -5144], [-16716, -4850], [-16919, -4446]]
; Level 2: past the wall to the portal (the last point 300 north-west of where it took us)
Global Const $g_a_MsnHsL2ToPortal[16][2] = [[-17230, -2586], [-17273, -2128], [-17380, -1683], [-17503, -1239], [-17757, -847], _
        [-17783, -372], [-17800, 99], [-17814, 572], [-17806, 1044], [-17757, 1523], [-17782, 1983], [-17939, 2412], [-18083, 2865], _
        [-18179, 3315], [-18560, 3481], [-18772, 3693]]
; Level 3: in to the first wall (beacon by the start)
Global Const $g_a_MsnHsL3ToWallA[7][2] = [[4285, -18603], [3936, -18302], [3588, -18002], [3256, -17643], [2793, -17546], _
        [2332, -17575], [1877, -17523]]
; Level 3: past the first wall to the second
Global Const $g_a_MsnHsL3ToWallB[18][2] = [[798, -16753], [502, -16404], [241, -16026], [4, -15628], [-231, -15234], [-463, -14845], _
        [-702, -14452], [-989, -14062], [-1314, -13734], [-1676, -13448], [-2097, -13231], [-2527, -13041], [-2954, -12861], _
        [-3307, -12564], [-3685, -12277], [-3854, -11850], [-4128, -11447], [-4460, -11127]]
; Level 3: past the second wall to Cyndr's chamber
Global Const $g_a_MsnHsL3ToCyndr[9][2] = [[-5680, -11818], [-6029, -12113], [-6398, -12390], [-6750, -12686], [-6948, -13103], _
        [-7015, -13587], [-6918, -14052], [-6817, -14511], [-6719, -14973]]
; Cracked walls: [keg drop spot x, y, stood back x, y, past it x, y]
Global Const $g_a_MsnHsWalls[4][6] = [[12264, -3016, 11697, -2766, 12775, -3627], [-17094, -3725, -16919, -4446, -17230, -2586], _
        [1240, -17275, 1877, -17523, 798, -16753], [-5200, -11436, -4460, -11127, -5680, -11818]]

Global $g_a_MsnHsWallDone[4] = [False, False, False, False]
Global $g_b_MsnHsBeacon = False ; this map's beacon asked
Global $g_i_MsnHsCyndrId = 0, $g_f_MsnHsCyndrX = 0, $g_f_MsnHsCyndrY = 0, $g_f_MsnHsCyndrHP = 1
Global $g_h_MsnHsFalling = 0, $g_h_MsnHsRest = 0, $g_h_MsnHsTick = 0, $g_s_MsnHsObjectives = "", $g_i_MsnHsRestMs = 20000
Global $g_b_MsnHsChestOpened = False ; Mountain Heart Chest opened this go (its drops seen)

; ---- Quest state ----

Func Msn_HsHave()
    Return Quest_GetQuestInfo($MSN_HS_QUEST, "HasQuest")
EndFunc

; The hammer's taken: the quest's done bit set (it then points at Jalis)
Func Msn_HsDone()
    Return Msn_HsHave() And BitAND(Quest_GetQuestInfo($MSN_HS_QUEST, "LogState"), 2) <> 0
EndFunc

; Handed in: Destruction's Depths in the log (Jalis gives it with the reward)
Func Msn_HsHandedIn()
    Return Quest_GetQuestInfo($MSN_HS_DD_QUEST, "HasQuest")
EndFunc

; True once Heart of the Shiverpeaks is handed in (Destruction's Depths in the log)
Func Msn_HsHeart()
    If Msn_HsHandedIn() Then Return True
    If Not Msn_HsHave() Then
        If Story_DestroyersAt() <> 1 Then
            Msn_Log("Destruction's Depths needs Heart of the Shiverpeaks from King Jalis first, and Against the Destroyers isn't at him yet.")
            Return False
        EndIf
        Msn_Log("Heart of the Shiverpeaks first: from King Jalis in Battledepths, then the dungeon.")
    ElseIf Msn_HsDone() Then
        Msn_Log("Heart of the Shiverpeaks is done — to King Jalis to hand it in.")
    Else
        Msn_Log("Heart of the Shiverpeaks is in the log — to the dungeon.")
    EndIf
    For $l_i_Go = 1 To $MSN_HS_GOES
        If Msn_ShouldStop() Then Return False
        Local $l_i_Map = Map_GetMapID()
        If Not Map_GetInstanceInfo("IsExplorable") Or ($l_i_Map <> $MSN_HS_BATTLEDEPTHS And $l_i_Map <> $MSN_HS_L1 And $l_i_Map <> $MSN_HS_L2 And $l_i_Map <> $MSN_HS_L3) Then
            If Not Msn_HsToBattledepths($l_i_Go) Then ContinueLoop
        EndIf
        Msn_MissionStart()
        $g_b_MsnHsChestOpened = False
        For $l_i_Idx = 0 To 3
            $g_a_MsnHsWallDone[$l_i_Idx] = False
        Next
        Local $l_b_Done = False
        For $l_i_Wipe = 1 To $MSN_HS_WIPES + 1
            $l_b_Done = Msn_HsSteps()
            If $l_b_Done Or Msn_ShouldStop() Then ExitLoop
            If Not Msn_HsBackFromWipe($l_i_Wipe) Then ExitLoop
        Next
        $g_s_MsnFightTick = ""
        $g_i_MsnLeashR = 0
        $g_b_Vanquisher_TransitOnly = False
        If $l_b_Done Then Return True
        If Msn_ShouldStop() Then Return False
        If Msn_HsHandedIn() Then Return True
        If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_HS_EOTN)
    Next
    Msn_Log("Heart of the Shiverpeaks not done after " & $MSN_HS_GOES & " goes.")
    Return False
EndFunc

; Eye of the North, then out through Ice Cliff Chasms into Battledepths
Func Msn_HsToBattledepths($a_i_Go, $a_s_For = "")
    Local $l_i_Last = UBound($g_a_MsnHsIcc) - 1, $l_i_From = 0
    If Map_GetMapID() = $MSN_HS_ICC And Map_GetInstanceInfo("IsExplorable") Then
        $l_i_From = Msn_NearestPoint($g_a_MsnHsIcc, 0, $l_i_Last - 2)
        Msn_Log("Already in Ice Cliff Chasms — on to Battledepths.")
    Else
        If Not Msn_TravelInto($MSN_HS_EOTN, "Eye of the North") Then Return False
        If Not Msn_SetMissionMode() Then Return False
        Msn_Log(($a_s_For <> "" ? $a_s_For : "Heart of the Shiverpeaks (go " & $a_i_Go & " of " & $MSN_HS_GOES & ")") & ": out to Ice Cliff Chasms.")
        Sleep(3000)
        If Not Msn_AtcWalkInto($g_a_MsnHsToIcc, $MSN_HS_ICC) Then
            Msn_Log("Didn't get out into Ice Cliff Chasms.")
            Return False
        EndIf
        Sleep(2000)
    EndIf
    Msn_MissionStart()
    If Not Msn_MissionWalk($g_a_MsnHsIcc, $l_i_From, $l_i_Last - 2, "Ice Cliff Chasms") Then Return False
    Local $l_a_Exit[2][2] = [[$g_a_MsnHsIcc[$l_i_Last - 1][0], $g_a_MsnHsIcc[$l_i_Last - 1][1]], [$g_a_MsnHsIcc[$l_i_Last][0], $g_a_MsnHsIcc[$l_i_Last][1]]]
    Msn_Log("Into Battledepths.")
    If Not Msn_AtcWalkInto($l_a_Exit, $MSN_HS_BATTLEDEPTHS) Then
        Msn_Log("Didn't get into Battledepths.")
        Return False
    EndIf
    Sleep(2000)
    $g_b_MsnHsBeacon = False
    Return True
EndFunc

; From wherever we are (Battledepths or a dungeon level) to the quest handed in
Func Msn_HsSteps()
    Switch Map_GetMapID()
        Case $MSN_HS_BATTLEDEPTHS
            Return Msn_HsBattledepths()
        Case $MSN_HS_L1
            If Not Msn_HsLevel1() Then Return False
            ContinueCase
        Case $MSN_HS_L2
            If Map_GetMapID() = $MSN_HS_L2 And Not Msn_HsLevel2() Then Return False
            ContinueCase
        Case $MSN_HS_L3
            If Map_GetMapID() = $MSN_HS_L3 And Not Msn_HsLevel3() Then Return False
            If Map_GetMapID() <> $MSN_HS_BATTLEDEPTHS Then Return False
            Return Msn_HsBattledepths()
    EndSwitch
    Return False
EndFunc

; ---- Battledepths ----

; The quest from Jalis (if needed), then into the dungeon and through it; or, the hammer taken, Jalis's hand-in
Func Msn_HsBattledepths()
    If Msn_HsHandedIn() Then Return True
    ; The beacon by the way in (a blessing; not checked)
    If Not $g_b_MsnHsBeacon And Agent_GetDistanceToXY($g_a_MsnHsToJalis[1][0], $g_a_MsnHsToJalis[1][1]) < 2500 Then Msn_HsBeacon($g_a_MsnHsToJalis[1][0], $g_a_MsnHsToJalis[1][1])
    If Not Msn_HsHave() Or Msn_HsDone() Then
        $g_s_MsnMAt = "King Jalis"
        If Agent_GetDistanceToXY($MSN_HS_JALIS_X, $MSN_HS_JALIS_Y) > 1500 Then
            If Not Msn_DdpWalkToJalis() Then Return False
        EndIf
        Story_SettleCinematics(2000, 120000)
        If Msn_HsDone() Then Return Msn_HsHandIn()
        If Not Msn_HsAccept() Then Return False
    EndIf
    $g_s_MsnMAt = "the dungeon's way in"
    Local $l_i_Last = UBound($g_a_MsnHsToDungeon) - 1
    ; Far off the way to the dungeon (in from Ice Cliff Chasms with the quest already held): by Jalis's camp first, as recorded
    Local $l_i_Near = Msn_NearestPoint($g_a_MsnHsToDungeon, 0, $l_i_Last - 2)
    If Agent_GetDistanceToXY($g_a_MsnHsToDungeon[$l_i_Near][0], $g_a_MsnHsToDungeon[$l_i_Near][1]) > 1500 Then
        If Msn_DdpByCtcWay() Then
            If Not Msn_DdpWalkToJalis() Then Return False
        ElseIf Not Msn_MissionWalk($g_a_MsnHsToJalis, Msn_NearestPoint($g_a_MsnHsToJalis, 0, 58), 58, "To Jalis's camp") Then
            Return False
        EndIf
    EndIf
    If Not Msn_MissionWalk($g_a_MsnHsToDungeon, Msn_NearestPoint($g_a_MsnHsToDungeon, 0, $l_i_Last - 2), $l_i_Last - 2, "To the Heart of the Shiverpeaks") Then Return False
    Local $l_a_In[2][2] = [[$g_a_MsnHsToDungeon[$l_i_Last - 1][0], $g_a_MsnHsToDungeon[$l_i_Last - 1][1]], [$g_a_MsnHsToDungeon[$l_i_Last][0], $g_a_MsnHsToDungeon[$l_i_Last][1]]]
    Msn_Log("Into the Heart of the Shiverpeaks.")
    If Not Msn_HsPortal($l_a_In, $MSN_HS_L1) Then Return False
    Return Msn_HsSteps()
EndFunc

; Jalis: Heart of the Shiverpeaks accepted (0x833101), checked by it being in the log. His first-meeting cinematic skipped.
Func Msn_HsAccept()
    For $l_i_Try = 1 To $MSN_HS_TRIES
        If Msn_HsHave() Then ExitLoop
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Game_GetGameInfo("IsCinematic") Then Msn_MissionSkipCinematic()
        Msn_Log("King Jalis: taking Heart of the Shiverpeaks (try " & $l_i_Try & " of " & $MSN_HS_TRIES & ").")
        If Msn_TalkToNpc(Msn_DdpJalisNpc(), $MSN_HS_JALIS_X, $MSN_HS_JALIS_Y, "King Jalis") Then
            Sleep(1000)
            If Game_GetGameInfo("IsCinematic") Then ContinueLoop
            Ui_Dialog($MSN_HS_JALIS_ACCEPT)
            Local $l_h_Wait = TimerInit()
            While Not Msn_HsHave() And TimerDiff($l_h_Wait) < 5000
                Sleep(250)
            WEnd
        EndIf
    Next
    If Not Msn_HsHave() Then
        Msn_Log("King Jalis didn't give Heart of the Shiverpeaks after " & $MSN_HS_TRIES & " tries.")
        Return False
    EndIf
    Msn_Log("Got Heart of the Shiverpeaks — to the dungeon.")
    Return True
EndFunc

; Jalis: the reward (0x833107), checked by Destruction's Depths in the log. The cinematic by him skipped.
Func Msn_HsHandIn()
    For $l_i_Try = 1 To $MSN_HS_TRIES
        If Msn_HsHandedIn() Then ExitLoop
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Game_GetGameInfo("IsCinematic") Or Story_OnCinematicMap() Then Story_SettleCinematics(2000, 120000)
        Msn_Log("King Jalis: handing in Heart of the Shiverpeaks (try " & $l_i_Try & " of " & $MSN_HS_TRIES & ").")
        If Msn_TalkToNpc(Msn_DdpJalisNpc(), $MSN_HS_JALIS_X, $MSN_HS_JALIS_Y, "King Jalis") Then
            Sleep(1000)
            If Game_GetGameInfo("IsCinematic") Then ContinueLoop
            If Msn_HsHave() Then
                Ui_Dialog($MSN_HS_JALIS_REWARD)
            Else
                Ui_Dialog($DIALOG_DEPTHS_ACCEPT) ; handed in, but the next quest wasn't added
            EndIf
            Local $l_h_Wait = TimerInit()
            While Not Msn_HsHandedIn() And TimerDiff($l_h_Wait) < 5000
                Sleep(250)
            WEnd
            If Game_GetGameInfo("IsCinematic") Or Map_GetInstanceInfo("IsLoading") Or Story_OnCinematicMap() Then Story_SettleCinematics(2000, 120000)
        EndIf
    Next
    If Not Msn_HsHandedIn() Then
        Msn_Log("King Jalis didn't take Heart of the Shiverpeaks after " & $MSN_HS_TRIES & " tries.")
        Return False
    EndIf
    Msn_Log("Heart of the Shiverpeaks handed in — Destruction's Depths is in the log.")
    Return True
EndFunc

; ---- The dungeon ----

; Level 1: Budger met, his keg on the wall, the portal
Func Msn_HsLevel1()
    Story_QuestMapTo($MSN_HS_QUEST)
    Local $l_b_Meet = Quest_GetQuestInfo($MSN_HS_QUEST, "MapTo") = $MSN_HS_L1
    ; Back at a shrine after meeting Budger: the same way down again
    If $l_b_Meet Or Msn_HsNearer($g_a_MsnHsL1ToBudger, $g_a_MsnHsL1ToWall, $g_a_MsnHsL1ToPortal) Then
        If Not Msn_HsWalk($g_a_MsnHsL1ToBudger, "Level 1 to Budger", "Msn_HsL1BeaconTick") Then Return False
    EndIf
    If $l_b_Meet And Not Msn_HsMeetBudger() Then Return False
    If Not $g_a_MsnHsWallDone[0] Then
        If Not Msn_HsWalk($g_a_MsnHsL1ToWall, "Level 1 to the cracked wall") Then Return False
        If Not Msn_HsWall(0, "level 1's cracked wall") Then Return False
    ElseIf Msn_HsNearer($g_a_MsnHsL1ToWall, $g_a_MsnHsL1ToPortal, $g_a_MsnHsL1ToPortal) Then
        If Not Msn_HsWalk($g_a_MsnHsL1ToWall, "Level 1 back to the cracked wall") Then Return False
    EndIf
    Local $l_i_Last = UBound($g_a_MsnHsL1ToPortal) - 1
    If Not Msn_HsWalk($g_a_MsnHsL1ToPortal, "Level 1 to the portal", "", $l_i_Last - 2) Then Return False
    Local $l_a_In[2][2] = [[$g_a_MsnHsL1ToPortal[$l_i_Last - 1][0], $g_a_MsnHsL1ToPortal[$l_i_Last - 1][1]], [$g_a_MsnHsL1ToPortal[$l_i_Last][0], $g_a_MsnHsL1ToPortal[$l_i_Last][1]]]
    Msn_Log("Through the portal to level 2.")
    Return Msn_HsPortal($l_a_In, $MSN_HS_L2)
EndFunc

; The level 1 beacon as we pass it
Func Msn_HsL1BeaconTick()
    If Not $g_b_MsnHsBeacon And Agent_GetDistanceToXY($MSN_HS_L1_BEACON_X, $MSN_HS_L1_BEACON_Y) < 900 Then Msn_HsBeacon($MSN_HS_L1_BEACON_X, $MSN_HS_L1_BEACON_Y)
    Return True
EndFunc

; Level 2: the wall, the portal
Func Msn_HsLevel2()
    If Not $g_a_MsnHsWallDone[1] Then
        If Not $g_b_MsnHsBeacon And Agent_GetDistanceToXY($g_a_MsnHsL2ToWall[0][0], $g_a_MsnHsL2ToWall[0][1]) < 1500 Then Msn_HsBeacon(-16870, -11480)
        If Not Msn_HsWalk($g_a_MsnHsL2ToWall, "Level 2 to the cracked wall") Then Return False
        If Not Msn_HsWall(1, "level 2's cracked wall") Then Return False
    ElseIf Msn_HsNearer($g_a_MsnHsL2ToWall, $g_a_MsnHsL2ToPortal, $g_a_MsnHsL2ToPortal) Then
        If Not Msn_HsWalk($g_a_MsnHsL2ToWall, "Level 2 back to the cracked wall") Then Return False
    EndIf
    Local $l_i_Last = UBound($g_a_MsnHsL2ToPortal) - 1
    If Not Msn_HsWalk($g_a_MsnHsL2ToPortal, "Level 2 to the portal", "", $l_i_Last - 2) Then Return False
    Local $l_a_In[2][2] = [[$g_a_MsnHsL2ToPortal[$l_i_Last - 1][0], $g_a_MsnHsL2ToPortal[$l_i_Last - 1][1]], [$g_a_MsnHsL2ToPortal[$l_i_Last][0], $g_a_MsnHsL2ToPortal[$l_i_Last][1]]]
    Msn_Log("Through the portal to level 3.")
    Return Msn_HsPortal($l_a_In, $MSN_HS_L3)
EndFunc

; Level 3: two walls, Cyndr, the hammer, the chest, then the countdown back to Battledepths
Func Msn_HsLevel3()
    If Not Msn_HsDone() Then
        If Not $g_a_MsnHsWallDone[2] Then
            If Not $g_b_MsnHsBeacon And Agent_GetDistanceToXY($g_a_MsnHsL3ToWallA[0][0], $g_a_MsnHsL3ToWallA[0][1]) < 1500 Then Msn_HsBeacon(4463, -18795)
            If Not Msn_HsWalk($g_a_MsnHsL3ToWallA, "Level 3 to the first cracked wall") Then Return False
            If Not Msn_HsWall(2, "level 3's first cracked wall") Then Return False
        ElseIf Msn_HsNearer($g_a_MsnHsL3ToWallA, $g_a_MsnHsL3ToWallB, $g_a_MsnHsL3ToCyndr) Then
            If Not Msn_HsWalk($g_a_MsnHsL3ToWallA, "Level 3 back to the first cracked wall") Then Return False
        EndIf
        If Not $g_a_MsnHsWallDone[3] Then
            If Not Msn_HsWalk($g_a_MsnHsL3ToWallB, "Level 3 to the second cracked wall") Then Return False
            If Not Msn_HsWall(3, "level 3's second cracked wall") Then Return False
        ElseIf Msn_HsNearer($g_a_MsnHsL3ToWallB, $g_a_MsnHsL3ToCyndr, $g_a_MsnHsL3ToCyndr) Then
            If Not Msn_HsWalk($g_a_MsnHsL3ToWallB, "Level 3 back to the second cracked wall") Then Return False
        EndIf
        If Not Msn_HsWalk($g_a_MsnHsL3ToCyndr, "Level 3 to Cyndr's chamber") Then Return False
        If Not Msn_HsCyndr() Then Return False
    EndIf
    If Not Msn_HsChest() Then Msn_Log("The Mountain Heart Chest isn't open yet — the countdown starts once it is.")
    Return Msn_HsAwaitTeleport()
EndFunc

; Whether we're nearer $a_a_Path than either of the two paths after it
Func Msn_HsNearer(Const ByRef $a_a_Path, Const ByRef $a_a_Next, Const ByRef $a_a_Last)
    Local $l_f_Here = Msn_HsPathDist($a_a_Path)
    Return $l_f_Here < Msn_HsPathDist($a_a_Next) And $l_f_Here < Msn_HsPathDist($a_a_Last)
EndFunc

Func Msn_HsPathDist(Const ByRef $a_a_Path)
    Local $l_i_Near = Msn_NearestPoint($a_a_Path, 0, UBound($a_a_Path) - 1)
    Return Agent_GetDistanceToXY($a_a_Path[$l_i_Near][0], $a_a_Path[$l_i_Near][1])
EndFunc

; Walks a level's path from the point nearest us (after a wipe we're back at a shrine) to its point $a_i_To
Func Msn_HsWalk(Const ByRef $a_a_Path, $a_s_Name, $a_s_AtPoint = "", $a_i_To = -1)
    If $a_i_To < 0 Then $a_i_To = UBound($a_a_Path) - 1
    $g_s_MsnMAt = $a_s_Name
    Return Msn_MissionWalk($a_a_Path, Msn_NearestPoint($a_a_Path, 0, $a_i_To), $a_i_To, $a_s_Name, $MSN_M_FIGHT_RANGE, $a_s_AtPoint)
EndFunc

; A level's portal: walked into, checked by the next map; foes by it fought first (Skelk hold it shut till dead)
Func Msn_HsPortal(Const ByRef $a_a_In, $a_i_Map)
    For $l_i_Try = 1 To 3
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        Local $l_h_Fight = TimerInit()
        While Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 And TimerDiff($l_h_Fight) < 120000
            If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_M_FIGHT_RANGE)
        WEnd
        If Msn_AtcWalkInto($a_a_In, $a_i_Map) Then
            Sleep(2000)
            $g_b_MsnHsBeacon = False
            $g_b_Vanquisher_CombatAIReady = False
            Return True
        EndIf
        If Map_GetMapID() = $a_i_Map Then Return True
        Msn_Log("The portal didn't take us (try " & $l_i_Try & " of 3) — clearing round it and trying again.")
    Next
    Msn_Log("Couldn't get through the portal to map " & $a_i_Map & ".")
    Return False
EndFunc

; A Beacon of Droknar's blessing (0x84; its effect isn't read, so asked once and not checked)
Func Msn_HsBeacon($a_f_X, $a_f_Y)
    $g_b_MsnHsBeacon = True
    If Msn_TalkToNpc($MSN_HS_BEACON, $a_f_X, $a_f_Y, "Beacon of Droknar") Then
        Sleep(1000)
        Ui_Dialog(0x84)
        Sleep(1500)
        Msn_Log("Beacon of Droknar's blessing asked for — on.")
    Else
        Msn_Log("Couldn't reach the Beacon of Droknar — on without its blessing.")
    EndIf
EndFunc

; Level 1: Budger talked to (0x833104), checked by the quest moving on to level 3 (MapTo 607 -> 609)
Func Msn_HsMeetBudger()
    For $l_i_Try = 1 To $MSN_HS_TRIES
        If Quest_GetQuestInfo($MSN_HS_QUEST, "MapTo") <> $MSN_HS_L1 Then ExitLoop
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_M_FIGHT_RANGE)
        Msn_Log("Talking to Budger Blackpowder (try " & $l_i_Try & " of " & $MSN_HS_TRIES & ").")
        ; He has more than one place to wait: the quest's marker shows which
        If Msn_FindNpc($MSN_HS_BUDGER, 0, 0) = 0 And Quest_GetQuestInfo($MSN_HS_QUEST, "MapFrom") = $MSN_HS_L1 Then
            Local $l_a_Mark[1][2] = [[Number(Quest_GetQuestInfo($MSN_HS_QUEST, "MarkerX")), Number(Quest_GetQuestInfo($MSN_HS_QUEST, "MarkerY"))]]
            If ($l_a_Mark[0][0] <> 0 Or $l_a_Mark[0][1] <> 0) And Agent_GetDistanceToXY($l_a_Mark[0][0], $l_a_Mark[0][1]) > 300 Then
                If Not Msn_MissionWalk($l_a_Mark, 0, 0, "To Budger's marker") Then Return False
            EndIf
        EndIf
        If Msn_HsTalkBudger() Then
            Sleep(1000)
            Ui_Dialog($MSN_HS_BUDGER_TALK)
            Local $l_h_Wait = TimerInit()
            While Quest_GetQuestInfo($MSN_HS_QUEST, "MapTo") = $MSN_HS_L1 And TimerDiff($l_h_Wait) < 5000
                Sleep(250)
            WEnd
        EndIf
    Next
    If Quest_GetQuestInfo($MSN_HS_QUEST, "MapTo") = $MSN_HS_L1 Then
        Msn_Log("Budger didn't move the quest on after " & $MSN_HS_TRIES & " tries.")
        Return False
    EndIf
    Msn_Log("Budger's with us — he follows and hands out the powder kegs.")
    Return True
EndFunc

; Up to Budger wherever he's got to (he follows us)
Func Msn_HsTalkBudger()
    Local $l_i_Budger = Msn_FindNpc($MSN_HS_BUDGER, Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
    If $l_i_Budger = 0 Then
        Msn_Log("Can't see Budger Blackpowder.")
        Return False
    EndIf
    Return Msn_TalkToNpc($MSN_HS_BUDGER, Agent_GetAgentInfo($l_i_Budger, "X"), Agent_GetAgentInfo($l_i_Budger, "Y"), "Budger Blackpowder")
EndFunc

; Holding one of Budger's powder kegs (its item model; any other bundle doesn't count)
Func Msn_HsHoldingKeg()
    Return Item_GetInventoryInfo("BundlePtr") <> 0 And Item_GetInventoryInfo("BundleModelID") = $MSN_HS_KEG
EndFunc

; A powder keg from Budger, checked by holding it (3 tries)
Func Msn_HsGetKeg()
    For $l_i_Try = 1 To 3
        If Msn_HsHoldingKeg() Then Return True
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_HsTalkBudger() Then
            Local $l_h_Wait = TimerInit()
            While Not Msn_HsHoldingKeg() And TimerDiff($l_h_Wait) < 4000
                Sleep(200)
            WEnd
        EndIf
        If Msn_HsHoldingKeg() Then Return True
        Msn_Log("No powder keg from Budger (try " & $l_i_Try & " of 3).")
    Next
    Return Msn_HsHoldingKeg()
EndFunc

; The keg in hand put down, checked by no longer holding it (3 tries)
Func Msn_HsDropKeg()
    For $l_i_Try = 1 To 3
        If Not Msn_HsHoldingKeg() Then Return True
        Item_DropBundle()
        Local $l_h_Wait = TimerInit()
        While Msn_HsHoldingKeg() And TimerDiff($l_h_Wait) < 1500
            Sleep(100)
        WEnd
    Next
    Return Not Msn_HsHoldingKeg()
EndFunc

; Walks to a spot (20 s max), not stopping for foes; True once within $a_f_Near
Func Msn_HsGoTo($a_f_X, $a_f_Y, $a_f_Near = 100)
    Local $l_h_Walk = TimerInit()
    While Agent_GetDistanceToXY($a_f_X, $a_f_Y) > $a_f_Near And TimerDiff($l_h_Walk) < 20000
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        Move($a_f_X, $a_f_Y, 0)
        Sleep(250)
    WEnd
    Return Agent_GetDistanceToXY($a_f_X, $a_f_Y) <= $a_f_Near
EndFunc

; A cracked wall blown: keg from Budger, put down at the wall, stood back while it goes off, then through where the
; wall stood. Checked by getting past it; still blocked: another keg (up to $MSN_HS_TRIES).
Func Msn_HsWall($a_i_Wall, $a_s_Name)
    Local $l_f_DropX = $g_a_MsnHsWalls[$a_i_Wall][0], $l_f_DropY = $g_a_MsnHsWalls[$a_i_Wall][1]
    Local $l_f_BackX = $g_a_MsnHsWalls[$a_i_Wall][2], $l_f_BackY = $g_a_MsnHsWalls[$a_i_Wall][3]
    Local $l_f_PastX = $g_a_MsnHsWalls[$a_i_Wall][4], $l_f_PastY = $g_a_MsnHsWalls[$a_i_Wall][5]
    $g_s_MsnMAt = $a_s_Name
    For $l_i_Try = 1 To $MSN_HS_TRIES
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        Local $l_h_Fight = TimerInit()
        While Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 And TimerDiff($l_h_Fight) < 120000
            If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_M_FIGHT_RANGE)
        WEnd
        Msn_Log("A powder keg from Budger for " & $a_s_Name & " (try " & $l_i_Try & " of " & $MSN_HS_TRIES & ").")
        If Not Msn_HsGetKeg() Then ContinueLoop
        If Not Msn_HsGoTo($l_f_DropX, $l_f_DropY) Then Msn_Log("Couldn't get right up to the wall — putting the keg down here.")
        If Not Msn_HsDropKeg() Then
            Msn_Log("The keg won't leave our hands.")
            ContinueLoop
        EndIf
        Msn_Log("Keg down at the wall — standing back.")
        Msn_HsGoTo($l_f_BackX, $l_f_BackY, 150)
        Local $l_h_Fuse = TimerInit()
        While TimerDiff($l_h_Fuse) < $MSN_HS_KEG_FUSE_MS
            If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
            Sleep(250)
        WEnd
        If Msn_HsGoTo($l_f_PastX, $l_f_PastY, 250) Then
            Msn_Log("Through " & $a_s_Name & ".")
            $g_a_MsnHsWallDone[$a_i_Wall] = True
            Return True
        EndIf
        Msn_Log("Still can't get past " & $a_s_Name & " — another keg.")
    Next
    Msn_Log("Couldn't get past " & $a_s_Name & " after " & $MSN_HS_TRIES & " kegs.")
    Return False
EndFunc

; ---- Cyndr the Mountain Heart ----

; Kegs on Cyndr till his health falls, then fought; once it stops falling ($MSN_HS_SHELL_MS) his shell's back: kegs
; again. $MSN_HS_KEGS_MAX kegs with no damage: fought a while (20 s) before more. Cyndr burrows and comes up again
; elsewhere with his shell back, so his going out of sight isn't his death: we wait for him, then try the Stone
; Pedestal, whose hammer only comes off once he's dead. Done once the hammer's taken.
Func Msn_HsCyndr()
    Msn_Log("Cyndr the Mountain Heart — powder kegs on him till his shell breaks, then everything on him.")
    $g_s_MsnMAt = "Cyndr"
    $g_b_MsnNoLoot = True
    Local $l_a_Cyndr[1] = [$MSN_HS_CYNDR]
    $g_a_MsnPriorityModels = $l_a_Cyndr
    Local $l_b_Done = Msn_HsCyndrFight()
    $g_s_MsnFightTick = ""
    $g_b_MsnNoLoot = False
    Local $l_a_None[0]
    $g_a_MsnPriorityModels = $l_a_None
    $g_s_MsnGaveUpFoes = "|"
    If Msn_HsHoldingKeg() And Not Msn_ShouldStop() And Not GetIsDead(-2) Then Msn_HsDropKeg()
    Return $l_b_Done
EndFunc

Func Msn_HsCyndrFight()
    Local $l_h_All = TimerInit(), $l_i_Kegs = 0, $l_i_Spawns = 0, $l_i_Probes = 0
    Local $l_h_Gone = TimerInit(), $l_b_Gone = True, $l_b_Moved = False
    $g_i_MsnHsCyndrId = 0
    $g_f_MsnHsCyndrHP = 1
    $g_h_MsnHsFalling = 0
    $g_h_MsnHsRest = 0
    $g_s_MsnHsObjectives = ""
    While TimerDiff($l_h_All) < $MSN_HS_CYNDR_MS
        If Msn_HsDone() Then
            Msn_Log("Got the Hammer of the Great Dwarf — the quest goes to King Jalis.")
            If Game_GetGameInfo("IsCinematic") Then Msn_MissionSkipCinematic()
            Return True
        EndIf
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Game_GetGameInfo("IsCinematic") Then Msn_MissionSkipCinematic()
        Local $l_i_Cyndr = Msn_LivingModel($MSN_HS_CYNDR)
        If $l_i_Cyndr = 0 Then
            If Not $l_b_Gone Then
                $l_b_Gone = True
                $l_b_Moved = False
                $l_h_Gone = TimerInit()
                Msn_Log("Cyndr is out of sight (last health " & Round($g_f_MsnHsCyndrHP * 100) & "%" & _
                        (Msn_DeadModelNear($MSN_HS_CYNDR, $g_f_MsnHsCyndrX, $g_f_MsnHsCyndrY, 1500) ? ", a body where he stood" : "") & _
                        ") — waiting to see if he comes up again.")
                Msn_HsLogObjectives()
            EndIf
            Local $l_i_Wait = ($l_i_Spawns = 0 ? $MSN_HS_SHOW_MS : $MSN_HS_BURROW_MS)
            If TimerDiff($l_h_Gone) < $l_i_Wait Then
                If Not $l_b_Moved Then
                    $l_b_Moved = True
                    Msn_HsWaitForCyndr($MSN_HS_CYNDR_X, $MSN_HS_CYNDR_Y + 400)
                    $l_h_Gone = TimerInit()
                EndIf
                Sleep(250)
                ContinueLoop
            EndIf
            If $l_i_Probes >= $MSN_HS_TRIES Then
                Msn_Log("Cyndr hasn't come back and the hammer didn't come off the pedestal after " & $MSN_HS_TRIES & " tries.")
                Msn_HsLogObjectives()
                Return False
            EndIf
            $l_i_Probes += 1
            Msn_HsHammer($l_i_Probes)
            If Msn_HsDone() Then ContinueLoop
            If Msn_LivingModel($MSN_HS_CYNDR) = 0 Then
                Msn_Log("The hammer is still on the pedestal — back into the chamber for Cyndr.")
                Msn_HsWaitForCyndr($MSN_HS_CYNDR_X, $MSN_HS_CYNDR_Y + 400)
                $l_h_Gone = TimerInit()
                $l_b_Moved = True
            EndIf
            ContinueLoop
        EndIf

        Local $l_i_Id = Agent_GetAgentInfo($l_i_Cyndr, "ID")
        Local $l_f_X = Agent_GetAgentInfo($l_i_Cyndr, "X"), $l_f_Y = Agent_GetAgentInfo($l_i_Cyndr, "Y")
        Local $l_f_HP = Agent_GetAgentInfo($l_i_Cyndr, "HP")
        If $l_b_Gone Or $l_i_Id <> $g_i_MsnHsCyndrId Or ComputeDistance($l_f_X, $l_f_Y, $g_f_MsnHsCyndrX, $g_f_MsnHsCyndrY) > $MSN_HS_JUMP Then
            $l_i_Spawns += 1
            If $l_i_Spawns > 1 Then Msn_Log("Cyndr is up again at " & Round($l_f_X) & ", " & Round($l_f_Y) & " (health " & Round($l_f_HP * 100) & "%) — kegs on him again.")
            $l_b_Gone = False
            $l_i_Kegs = 0
            $l_i_Probes = 0
            $g_i_MsnHsCyndrId = $l_i_Id
            $g_f_MsnHsCyndrHP = $l_f_HP
            $g_h_MsnHsFalling = 0
            $g_h_MsnHsRest = 0
            $g_s_MsnGaveUpFoes = "|"
            $g_s_MsnMAt = "Cyndr"
            If $l_i_Spawns = 1 Then Msn_HsLogObjectives()
        EndIf
        $g_f_MsnHsCyndrX = $l_f_X
        $g_f_MsnHsCyndrY = $l_f_Y
        Msn_HsCyndrHealth($l_f_HP)
        Local $l_b_Shell = ($g_h_MsnHsFalling = 0 Or TimerDiff($g_h_MsnHsFalling) > $MSN_HS_SHELL_MS)
        If $l_b_Shell And $g_h_MsnHsFalling <> 0 Then
            Msn_Log("Cyndr's health has stopped falling (" & Round($l_f_HP * 100) & "%) — his shell's back, more kegs.")
            $g_h_MsnHsFalling = 0
        EndIf
        If Not $l_b_Shell Then $l_i_Kegs = 0
        If $l_b_Shell And $g_h_MsnHsRest <> 0 And TimerDiff($g_h_MsnHsRest) > $g_i_MsnHsRestMs Then $g_h_MsnHsRest = 0
        If $l_b_Shell And $g_h_MsnHsRest = 0 Then
            If $l_i_Kegs >= $MSN_HS_KEGS_MAX Then
                Msn_Log($MSN_HS_KEGS_MAX & " kegs on Cyndr and his health hasn't moved — fighting a while before more.")
                $g_h_MsnHsRest = TimerInit()
                $g_i_MsnHsRestMs = 20000
                $l_i_Kegs = 0
                $g_s_MsnGaveUpFoes = "|"
            Else
                Local $l_i_Keg = Msn_HsKegOnCyndr()
                If $l_i_Keg < 0 Then ContinueLoop
                If $l_i_Keg > 0 Then
                    $l_i_Kegs += 1
                    $l_i_Cyndr = Msn_LivingModel($MSN_HS_CYNDR)
                    If $l_i_Cyndr = 0 Then
                        Msn_Log("Keg " & $l_i_Kegs & " on Cyndr.")
                        ContinueLoop
                    EndIf
                    Msn_Log("Keg " & $l_i_Kegs & " on Cyndr (health " & Round(Agent_GetAgentInfo($l_i_Cyndr, "HP") * 100) & "%).")
                    If $l_i_Kegs >= 3 Then
                        ; Give the third keg's blast time to break the shell before fetching another
                        Local $l_h_Blast = TimerInit()
                        While TimerDiff($l_h_Blast) < 4000 And Not Msn_ShouldStop() And Not GetIsDead(-2)
                            $l_i_Cyndr = Msn_LivingModel($MSN_HS_CYNDR)
                            If $l_i_Cyndr = 0 Or Agent_GetAgentInfo($l_i_Cyndr, "HP") < $g_f_MsnHsCyndrHP - 0.002 Then ExitLoop
                            Sleep(250)
                        WEnd
                    EndIf
                    ContinueLoop
                EndIf
                $l_i_Cyndr = Msn_LivingModel($MSN_HS_CYNDR)
                If $l_i_Cyndr = 0 Then ContinueLoop
                ; No keg: fight a few seconds, then ask again
                $g_h_MsnHsRest = TimerInit()
                $g_i_MsnHsRestMs = 5000
            EndIf
        EndIf
        If Msn_HsHoldingKeg() Then Msn_HsDropKeg()
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then
            $g_h_MsnHsTick = 0
            $g_s_MsnFightTick = "Msn_HsCyndrTick"
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_M_FIGHT_RANGE)
            $g_s_MsnFightTick = ""
        Else
            $g_s_MsnGaveUpFoes = "|"
            Local $l_h_Near = TimerInit()
            While TimerDiff($l_h_Near) < 3000 And Not Msn_ShouldStop() And Not GetIsDead(-2)
                $l_i_Cyndr = Msn_LivingModel($MSN_HS_CYNDR)
                If $l_i_Cyndr = 0 Or Agent_GetDistance($l_i_Cyndr) <= 600 Then ExitLoop
                Move(Agent_GetAgentInfo($l_i_Cyndr, "X"), Agent_GetAgentInfo($l_i_Cyndr, "Y"), 0)
                Sleep(250)
            WEnd
            Sleep(250)
        EndIf
    WEnd
    Msn_Log("Couldn't finish Cyndr and take the hammer in " & Round($MSN_HS_CYNDR_MS / 60000) & " min.")
    Return False
EndFunc

; Notes Cyndr's health; a fall marks his shell down, a clear rise marks it back
Func Msn_HsCyndrHealth($a_f_HP)
    If $a_f_HP < $g_f_MsnHsCyndrHP - 0.002 Then
        If $g_h_MsnHsFalling = 0 Then Msn_Log("Cyndr's shell is down (health " & Round($a_f_HP * 100) & "%) — no more kegs, everything on him.")
        $g_h_MsnHsFalling = TimerInit()
        $g_f_MsnHsCyndrHP = $a_f_HP
        $g_h_MsnHsRest = 0
    ElseIf $a_f_HP > $g_f_MsnHsCyndrHP + 0.05 Then
        If $g_h_MsnHsFalling <> 0 Then Msn_Log("Cyndr's health is rising (" & Round($a_f_HP * 100) & "%) — his shell's back, more kegs.")
        $g_h_MsnHsFalling = 0
        $g_f_MsnHsCyndrHP = $a_f_HP
    EndIf
EndFunc

; Ends the fight once Cyndr burrows, comes up elsewhere, or needs kegs again
Func Msn_HsCyndrTick()
    If $g_h_MsnHsTick <> 0 And TimerDiff($g_h_MsnHsTick) < 500 Then Return False
    $g_h_MsnHsTick = TimerInit()
    Local $l_i_Cyndr = Msn_LivingModel($MSN_HS_CYNDR)
    If $l_i_Cyndr = 0 Or Agent_GetAgentInfo($l_i_Cyndr, "ID") <> $g_i_MsnHsCyndrId Then Return True
    Local $l_f_X = Agent_GetAgentInfo($l_i_Cyndr, "X"), $l_f_Y = Agent_GetAgentInfo($l_i_Cyndr, "Y")
    If ComputeDistance($l_f_X, $l_f_Y, $g_f_MsnHsCyndrX, $g_f_MsnHsCyndrY) > $MSN_HS_JUMP Then Return True
    $g_f_MsnHsCyndrX = $l_f_X
    $g_f_MsnHsCyndrY = $l_f_Y
    Msn_HsCyndrHealth(Agent_GetAgentInfo($l_i_Cyndr, "HP"))
    If $g_h_MsnHsRest <> 0 Then Return TimerDiff($g_h_MsnHsRest) > $g_i_MsnHsRestMs
    Return $g_h_MsnHsFalling = 0 Or TimerDiff($g_h_MsnHsFalling) > $MSN_HS_SHELL_MS
EndFunc

; Walks to a spot in the chamber, stopping as soon as Cyndr shows
Func Msn_HsWaitForCyndr($a_f_X, $a_f_Y)
    Local $l_h_Walk = TimerInit()
    While Agent_GetDistanceToXY($a_f_X, $a_f_Y) > 250 And TimerDiff($l_h_Walk) < 10000
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_LivingModel($MSN_HS_CYNDR) <> 0 Then Return
        Move($a_f_X, $a_f_Y, 0)
        Sleep(250)
    WEnd
EndFunc

; One keg from Budger put down right by Cyndr (at his live position), then back towards Budger.
; 1 once dropped, 0 if no keg came, -1 if Cyndr went under or his shell broke first (the keg stays in hand).
Func Msn_HsKegOnCyndr()
    If Not Msn_HsGetKeg() Then Return 0
    Local $l_h_Walk = TimerInit()
    While True
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return -1
        Local $l_i_Cyndr = Msn_LivingModel($MSN_HS_CYNDR)
        If $l_i_Cyndr = 0 Or Agent_GetAgentInfo($l_i_Cyndr, "ID") <> $g_i_MsnHsCyndrId Then Return -1
        If Agent_GetAgentInfo($l_i_Cyndr, "HP") < $g_f_MsnHsCyndrHP - 0.002 Then Return -1
        If Agent_GetDistance($l_i_Cyndr) <= $MSN_HS_KEG_NEAR Or TimerDiff($l_h_Walk) > 15000 Then ExitLoop
        Move(Agent_GetAgentInfo($l_i_Cyndr, "X"), Agent_GetAgentInfo($l_i_Cyndr, "Y"), 0)
        Sleep(200)
    WEnd
    If Not Msn_HsDropKeg() Then
        Msn_Log("The keg won't leave our hands.")
        Return 0
    EndIf
    ; Out of the blast, back to where Budger is
    Local $l_i_Budger = Msn_FindNpc($MSN_HS_BUDGER, Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
    If $l_i_Budger <> 0 Then Msn_HsGoTo(Agent_GetAgentInfo($l_i_Budger, "X"), Agent_GetAgentInfo($l_i_Budger, "Y"), 250)
    Return 1
EndFunc

; One try at the Hammer of the Great Dwarf on the Stone Pedestal, given up as soon as Cyndr shows again
Func Msn_HsHammer($a_i_Try)
    $g_s_MsnMAt = "the Stone Pedestal"
    If Msn_HsHoldingKeg() Then Msn_HsDropKeg()
    Local $l_i_Pedestal = Msn_MissionGadget($MSN_HS_PEDESTAL, $MSN_HS_PEDESTAL_X, $MSN_HS_PEDESTAL_Y)
    Local $l_f_X = $MSN_HS_PEDESTAL_X, $l_f_Y = $MSN_HS_PEDESTAL_Y
    If $l_i_Pedestal <> 0 Then
        $l_f_X = Agent_GetAgentInfo($l_i_Pedestal, "X")
        $l_f_Y = Agent_GetAgentInfo($l_i_Pedestal, "Y")
    EndIf
    Msn_Log("Taking the Hammer of the Great Dwarf from the Stone Pedestal (try " & $a_i_Try & " of " & $MSN_HS_TRIES & ").")
    Msn_HsWaitForCyndr($l_f_X, $l_f_Y)
    If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_LivingModel($MSN_HS_CYNDR) <> 0 Then Return
    $l_i_Pedestal = Msn_MissionGadget($MSN_HS_PEDESTAL, $MSN_HS_PEDESTAL_X, $MSN_HS_PEDESTAL_Y)
    If $l_i_Pedestal = 0 Then
        Msn_Log("Can't see the Stone Pedestal.")
        Return
    EndIf
    Agent_GoSignpost($l_i_Pedestal)
    Local $l_h_Wait = TimerInit()
    While Not Msn_HsDone() And TimerDiff($l_h_Wait) < 8000
        If Msn_ShouldStop() Or GetIsDead(-2) Or Msn_LivingModel($MSN_HS_CYNDR) <> 0 Then Return
        Sleep(250)
    WEnd
    If Not Msn_HsDone() Then Msn_Log("No hammer yet (" & Round(Agent_GetDistance($l_i_Pedestal)) & " from the pedestal).")
EndFunc

; The quest's objectives as stored, written out when they change
Func Msn_HsLogObjectives()
    Local $l_s_Codes = Story_ObjectiveCodes($MSN_HS_QUEST)
    If $l_s_Codes = "" Then
        Quest_RequestInfos($MSN_HS_QUEST)
        Return
    EndIf
    Local $l_s = StringReplace(StringStripWS(StringReplace(Story_ParseObjectives($l_s_Codes, $MSN_HS_QUEST), @LF, " "), 3), "string ", "")
    If $l_s = "" Or $l_s = $g_s_MsnHsObjectives Then Return
    $g_s_MsnHsObjectives = $l_s
    Msn_Log("Heart of the Shiverpeaks objectives: " & $l_s)
EndFunc

; The Mountain Heart Chest opened and its drops picked up. It spawns after the hammer is taken, and the 3 min countdown
; back to Jalis starts only once every player has opened it. Walked up to, then opened; checked by something dropping
; by it. True once those drops are seen.
Func Msn_HsChest()
    $g_s_MsnMAt = "the Mountain Heart Chest"
    If $g_b_MsnHsChestOpened Then Return True
    If Msn_HsHoldingKeg() Then Msn_HsDropKeg()
    If Not Msn_HsChestSpawned() Then Return False
    For $l_i_Try = 1 To $MSN_HS_TRIES
        If Msn_ShouldStop() Or Msn_MissionDown() Or Map_GetMapID() <> $MSN_HS_L3 Then Return False
        If Game_GetGameInfo("IsCinematic") Then Msn_MissionSkipCinematic()
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_M_FIGHT_RANGE)
        Local $l_i_Chest = Msn_MissionGadget($MSN_HS_CHEST, $MSN_HS_CHEST_X, $MSN_HS_CHEST_Y)
        If $l_i_Chest = 0 Then
            Msn_Log("Can't see the Mountain Heart Chest — up to it (try " & $l_i_Try & " of " & $MSN_HS_TRIES & ").")
            Msn_HsGoTo($MSN_HS_CHEST_X, $MSN_HS_CHEST_Y, 200)
            ContinueLoop
        EndIf
        Local $l_f_X = Agent_GetAgentInfo($l_i_Chest, "X"), $l_f_Y = Agent_GetAgentInfo($l_i_Chest, "Y")
        Local $l_i_Before = UBound(Msn_DvItemsNear($l_f_X, $l_f_Y, 600))
        Msn_Log("Opening the Mountain Heart Chest (try " & $l_i_Try & " of " & $MSN_HS_TRIES & ").")
        If Agent_GetDistanceToXY($l_f_X, $l_f_Y) > $MSN_HS_CHEST_NEAR Then Msn_HsGoTo($l_f_X, $l_f_Y, $MSN_HS_CHEST_NEAR)
        If Msn_ShouldStop() Or Msn_MissionDown() Or Map_GetMapID() <> $MSN_HS_L3 Then Return False
        $l_i_Chest = Msn_MissionGadget($MSN_HS_CHEST, $MSN_HS_CHEST_X, $MSN_HS_CHEST_Y)
        If $l_i_Chest = 0 Then ContinueLoop
        Agent_ChangeTarget($l_i_Chest)
        Sleep(150)
        Agent_GoSignpost($l_i_Chest)
        Local $l_h_Wait = TimerInit()
        While TimerDiff($l_h_Wait) < 10000 And UBound(Msn_DvItemsNear($l_f_X, $l_f_Y, 600)) <= $l_i_Before
            If Msn_ShouldStop() Or Msn_MissionDown() Or Map_GetMapID() <> $MSN_HS_L3 Then Return False
            If Game_GetGameInfo("IsCinematic") Then Msn_MissionSkipCinematic()
            ; The walk to the chest stops if something cancels it; ask again once we're standing short of it
            If Agent_GetDistanceToXY($l_f_X, $l_f_Y) > $MSN_HS_CHEST_NEAR And Not Agent_GetAgentInfo(-2, "IsMoving") Then
                Agent_GoSignpost($l_i_Chest)
            EndIf
            Sleep(250)
        WEnd
        If UBound(Msn_DvItemsNear($l_f_X, $l_f_Y, 600)) > $l_i_Before Then
            Msn_HsLootChest($l_f_X, $l_f_Y)
            $g_b_MsnHsChestOpened = True
            Msn_Log("Mountain Heart Chest opened, its drops picked up.")
            Return True
        EndIf
        Msn_Log("Nothing came out of the Mountain Heart Chest (" & Round(Agent_GetDistanceToXY($l_f_X, $l_f_Y)) & " from it).")
    Next
    Return $g_b_MsnHsChestOpened
EndFunc

; Waits for the Mountain Heart Chest to appear after the hammer, walking up to its spot if it isn't in sight yet
Func Msn_HsChestSpawned()
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $MSN_HS_CHEST_SPAWN_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Or Map_GetMapID() <> $MSN_HS_L3 Then Return False
        If Game_GetGameInfo("IsCinematic") Then Msn_MissionSkipCinematic()
        If Msn_MissionGadget($MSN_HS_CHEST, $MSN_HS_CHEST_X, $MSN_HS_CHEST_Y) <> 0 Then Return True
        If Agent_GetDistanceToXY($MSN_HS_CHEST_X, $MSN_HS_CHEST_Y) > 200 Then Move($MSN_HS_CHEST_X, $MSN_HS_CHEST_Y, 0)
        Sleep(250)
    WEnd
    Msn_Log("The Mountain Heart Chest hasn't appeared yet.")
    Return Msn_MissionGadget($MSN_HS_CHEST, $MSN_HS_CHEST_X, $MSN_HS_CHEST_Y) <> 0
EndFunc

; The chest's drops, picked up
Func Msn_HsLootChest($a_f_X, $a_f_Y)
    Sleep(1000)
    Local $l_a_Items = Msn_DvItemsNear($a_f_X, $a_f_Y, 600)
    For $l_i_Idx = 0 To UBound($l_a_Items) - 1
        Msn_DvPickUp($l_a_Items[$l_i_Idx])
    Next
EndFunc

; The chest's 3 min countdown: waits by it (fighting anything that comes) till it puts us in Battledepths. The countdown
; starts only once the chest is opened, so an unopened chest is tried again while we wait.
Func Msn_HsAwaitTeleport()
    If $g_b_MsnHsChestOpened Then
        Msn_Log("Waiting out the countdown back to King Jalis (3 min).")
    Else
        Msn_Log("The Mountain Heart Chest isn't open yet — opening it so the countdown back to King Jalis can start.")
    EndIf
    $g_s_MsnMAt = "the countdown"
    Local $l_h_Wait = TimerInit(), $l_h_Chest = TimerInit()
    While TimerDiff($l_h_Wait) < $MSN_HS_TELEPORT_MS
        If Msn_ShouldStop() Then Return False
        If Game_GetGameInfo("IsCinematic") Then Msn_MissionSkipCinematic()
        If Map_GetMapID() = $MSN_HS_BATTLEDEPTHS And Not Map_GetInstanceInfo("IsLoading") And Agent_GetAgentPtr(-2) <> 0 Then
            Msn_Log("Back in Battledepths (" & Round(TimerDiff($l_h_Wait) / 1000) & " s).")
            Sleep(2000)
            Return True
        EndIf
        If Map_GetMapID() = $MSN_HS_L3 And Not Map_GetInstanceInfo("IsLoading") Then
            If Msn_MissionDown() Then Return False
            If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_M_FIGHT_RANGE)
            If Not $g_b_MsnHsChestOpened And TimerDiff($l_h_Chest) > 10000 Then
                Msn_HsChest()
                $l_h_Chest = TimerInit()
                If $g_b_MsnHsChestOpened Then Msn_Log("Waiting out the countdown back to King Jalis (3 min).")
            EndIf
        EndIf
        Sleep(500)
    WEnd
    Msn_Log("Still not back in Battledepths after " & Round($MSN_HS_TELEPORT_MS / 60000) & " min.")
    Return False
EndFunc

; After a wipe in Battledepths or the dungeon: raised at the shrine, then on. False if not raised, too many wipes, or
; not a wipe.
Func Msn_HsBackFromWipe($a_i_Wipe)
    Local $l_i_Map = Map_GetMapID()
    If $l_i_Map <> $MSN_HS_BATTLEDEPTHS And $l_i_Map <> $MSN_HS_L1 And $l_i_Map <> $MSN_HS_L2 And $l_i_Map <> $MSN_HS_L3 Then Return False
    If Not Map_GetInstanceInfo("IsExplorable") Or Not (Msn_PartyWiped() Or GetIsDead(-2)) Then Return False
    If $a_i_Wipe > $MSN_HS_WIPES Then
        Msn_Log("The party's wiped " & $MSN_HS_WIPES & " times — giving this go up.")
        Return False
    EndIf
    Msn_Log("The party wiped (" & $a_i_Wipe & " of " & $MSN_HS_WIPES & ") — waiting to be raised at the resurrection shrine.")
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
    If Msn_HsHoldingKeg() Then Msn_HsDropKeg()
    $g_s_MsnFightTick = ""
    $g_i_MsnLeashR = 0
    $g_b_Vanquisher_CombatAIReady = False ; recache the bar
    Party_CancelAll()
    Sleep(3000) ; let the party gather
    Return True
EndFunc
