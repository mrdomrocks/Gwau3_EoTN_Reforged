#include-once

; Heart of the Shiverpeaks (quest 817), done before Destruction's Depths (Jalis gives that one on its hand-in).
; Recorded by hand (Normal Mode), from Against the Destroyers at the Jalis step:
; - Eye of the North -> Ice Cliff Chasms -> Battledepths (beacon 0x84) -> King Jalis: accept (0x833101).
; - Battledepths -> the dungeon. Level 1: beacon, Budger (0x833104), his keg on the cracked wall, Skelk, portal.
;   Level 2: beacon, keg on the wall, Skelk, portal. Level 3: beacon, kegs on two walls, Cyndr the Mountain Heart.
; - Cyndr's carapace: kegs from Budger dropped next to him till his health starts falling (it sat at 100% through the
;   first three, then fell to 0 in ~9 s); more kegs once it stops falling (the shell grows back).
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
Global Const $MSN_HS_CYNDR_MS = 12 * 60000
Global Const $MSN_HS_TELEPORT_MS = 5 * 60000 ; the chest's 3 min countdown back to Jalis

; Eye of the North out into Ice Cliff Chasms
Global Const $g_a_MsnHsToIcc[2][2] = [[-1247, 3358], [-1008, 2796]]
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
        [-1380, 17592], [-1842, 17623], [-2300, 17571], [-2725, 17391], [-3147, 17211], [-3570, 17031], [-3986, 17270], [-4385, 17525]]
; Battledepths: Jalis to the dungeon's way in
Global Const $g_a_MsnHsToDungeon[36][2] = [[-3986, 17270], [-3570, 17031], [-3073, 16664], [-2770, 16300], [-2509, 15882], _
        [-2287, 15479], [-1965, 15122], [-1658, 14774], [-1363, 14423], [-1060, 14062], [-764, 13710], [-460, 13348], [-155, 12972], _
        [54, 12557], [405, 12271], [810, 12004], [1255, 11847], [1713, 11880], [2174, 11920], [2635, 11936], [3198, 11982], _
        [3654, 11944], [4129, 11996], [4585, 12064], [5045, 12078], [5516, 12090], [5968, 12092], [6456, 12098], [6904, 12006], _
        [7262, 11675], [7434, 11248], [7616, 10824], [7763, 10386], [7785, 9932], [7654, 9464], [7559, 9279]]
; Level 1: in to Budger (beacon by (11681, 5374))
Global Const $g_a_MsnHsL1ToBudger[56][2] = [[17786, 15380], [17653, 14917], [17512, 14471], [17480, 13989], [17314, 13565], _
        [17217, 13086], [17222, 12631], [17248, 12138], [17211, 11666], [16885, 11337], [16521, 11056], [16323, 10637], [15998, 10306], _
        [15902, 9843], [15679, 9418], [15497, 8995], [15499, 8533], [15515, 8074], [15646, 7602], [15613, 7153], [15523, 6707], _
        [15190, 6375], [14867, 6053], [14412, 6005], [14045, 6305], [13686, 6611], [13335, 6909], [12989, 7211], [12613, 7502], _
        [12218, 7761], [11794, 7997], [11333, 7833], [10990, 7534], [10635, 7202], [10803, 6779], [11066, 6402], [11326, 6009], _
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
        If Not Quest_GetQuestInfo($MSN_HS_DESTROYERS, "HasQuest") Or Quest_GetQuestInfo($MSN_HS_DESTROYERS, "MapTo") <> $MSN_HS_BATTLEDEPTHS Then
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
        If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_HS_EOTN)
    Next
    Msn_Log("Heart of the Shiverpeaks not done after " & $MSN_HS_GOES & " goes.")
    Return False
EndFunc

; Eye of the North, then out through Ice Cliff Chasms into Battledepths
Func Msn_HsToBattledepths($a_i_Go)
    If Not Msn_TravelInto($MSN_HS_EOTN, "Eye of the North") Then Return False
    If Not Msn_SetMissionMode() Then Return False
    Msn_Log("Heart of the Shiverpeaks (go " & $a_i_Go & " of " & $MSN_HS_GOES & "): out to Ice Cliff Chasms.")
    Sleep(3000)
    If Not Msn_AtcWalkInto($g_a_MsnHsToIcc, $MSN_HS_ICC) Then
        Msn_Log("Didn't get out into Ice Cliff Chasms.")
        Return False
    EndIf
    Sleep(2000)
    Msn_MissionStart()
    Local $l_i_Last = UBound($g_a_MsnHsIcc) - 1
    If Not Msn_MissionWalk($g_a_MsnHsIcc, 0, $l_i_Last - 2, "Ice Cliff Chasms") Then Return False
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
            If Not Msn_MissionWalk($g_a_MsnHsToJalis, Msn_NearestPoint($g_a_MsnHsToJalis, 0, UBound($g_a_MsnHsToJalis) - 1), _
                    UBound($g_a_MsnHsToJalis) - 1, "To King Jalis") Then Return False
        EndIf
        If Msn_HsDone() Then Return Msn_HsHandIn()
        If Not Msn_HsAccept() Then Return False
    EndIf
    $g_s_MsnMAt = "the dungeon's way in"
    Local $l_i_Last = UBound($g_a_MsnHsToDungeon) - 1
    ; Far off the way to the dungeon (in from Ice Cliff Chasms with the quest already held): by Jalis's camp first, as recorded
    Local $l_i_Near = Msn_NearestPoint($g_a_MsnHsToDungeon, 0, $l_i_Last - 2)
    If Agent_GetDistanceToXY($g_a_MsnHsToDungeon[$l_i_Near][0], $g_a_MsnHsToDungeon[$l_i_Near][1]) > 1500 Then
        If Not Msn_MissionWalk($g_a_MsnHsToJalis, Msn_NearestPoint($g_a_MsnHsToJalis, 0, 58), 58, "To Jalis's camp") Then Return False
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
        If Msn_TalkToNpc($MSN_HS_JALIS, $MSN_HS_JALIS_X, $MSN_HS_JALIS_Y, "King Jalis") Then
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
        If Game_GetGameInfo("IsCinematic") Then Msn_MissionSkipCinematic()
        Msn_Log("King Jalis: handing in Heart of the Shiverpeaks (try " & $l_i_Try & " of " & $MSN_HS_TRIES & ").")
        If Msn_TalkToNpc($MSN_HS_JALIS, $MSN_HS_JALIS_X, $MSN_HS_JALIS_Y, "King Jalis") Then
            Sleep(1000)
            If Game_GetGameInfo("IsCinematic") Then ContinueLoop
            Ui_Dialog($MSN_HS_JALIS_REWARD)
            Local $l_h_Wait = TimerInit()
            While Not Msn_HsHandedIn() And TimerDiff($l_h_Wait) < 5000
                Sleep(250)
            WEnd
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
    If Not $g_a_MsnHsWallDone[0] Then
        If Quest_GetQuestInfo($MSN_HS_QUEST, "MapTo") = $MSN_HS_L1 Then
            If Not Msn_HsWalk($g_a_MsnHsL1ToBudger, "Level 1 to Budger", "Msn_HsL1BeaconTick") Then Return False
            If Not Msn_HsMeetBudger() Then Return False
        EndIf
        If Not Msn_HsWalk($g_a_MsnHsL1ToWall, "Level 1 to the cracked wall") Then Return False
        If Not Msn_HsWall(0, "level 1's cracked wall") Then Return False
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
        EndIf
        If Not $g_a_MsnHsWallDone[3] Then
            If Not Msn_HsWalk($g_a_MsnHsL3ToWallB, "Level 3 to the second cracked wall") Then Return False
            If Not Msn_HsWall(3, "level 3's second cracked wall") Then Return False
        EndIf
        If Not Msn_HsWalk($g_a_MsnHsL3ToCyndr, "Level 3 to Cyndr's chamber") Then Return False
        If Not Msn_HsCyndr() Then Return False
        If Not Msn_HsHammer() Then Return False
    EndIf
    Msn_HsChest()
    Return Msn_HsAwaitTeleport()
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
; again. $MSN_HS_KEGS_MAX kegs with no damage: fought a while (20 s) before more. Done when he's dead.
Func Msn_HsCyndr()
    Msn_Log("Cyndr the Mountain Heart — powder kegs on him till his shell breaks, then everything on him.")
    $g_s_MsnMAt = "Cyndr"
    Local $l_h_All = TimerInit(), $l_b_Seen = False, $l_i_Kegs = 0
    Local $l_f_LastHP = 1, $l_h_Falling = 0, $l_h_Rest = 0
    While TimerDiff($l_h_All) < $MSN_HS_CYNDR_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Game_GetGameInfo("IsCinematic") Then Msn_MissionSkipCinematic()
        Local $l_i_Cyndr = Msn_LivingModel($MSN_HS_CYNDR)
        If $l_i_Cyndr = 0 Then
            If $l_b_Seen Or Msn_DeadModelNear($MSN_HS_CYNDR, $MSN_HS_CYNDR_X, $MSN_HS_CYNDR_Y, 3000) Then
                Msn_Log("Cyndr is dead (" & Round(TimerDiff($l_h_All) / 1000) & " s).")
                Return True
            EndIf
            ; Not up yet: into the chamber, he shows himself
            Msn_HsGoTo($MSN_HS_CYNDR_X, $MSN_HS_CYNDR_Y + 400, 200)
            Sleep(500)
            ContinueLoop
        EndIf
        $l_b_Seen = True
        Local $l_f_HP = Agent_GetAgentInfo($l_i_Cyndr, "HP")
        If $l_f_HP < $l_f_LastHP - 0.002 Then
            If $l_h_Falling = 0 Then Msn_Log("Cyndr's shell is down (health " & Round($l_f_HP * 100) & "%) — no more kegs, everything on him.")
            $l_h_Falling = TimerInit()
            $l_i_Kegs = 0
        EndIf
        $l_f_LastHP = $l_f_HP
        Local $l_b_Shell = ($l_h_Falling = 0 Or TimerDiff($l_h_Falling) > $MSN_HS_SHELL_MS)
        If $l_b_Shell And $l_h_Falling <> 0 Then
            Msn_Log("Cyndr's health has stopped falling (" & Round($l_f_HP * 100) & "%) — his shell's back, more kegs.")
            $l_h_Falling = 0
        EndIf
        If $l_b_Shell And $l_h_Rest <> 0 And TimerDiff($l_h_Rest) > 20000 Then $l_h_Rest = 0
        If $l_b_Shell And $l_h_Rest = 0 Then
            If $l_i_Kegs >= $MSN_HS_KEGS_MAX Then
                Msn_Log($MSN_HS_KEGS_MAX & " kegs on Cyndr and his health hasn't moved — fighting a while before more.")
                $l_h_Rest = TimerInit()
                $l_i_Kegs = 0
            ElseIf Msn_HsKegOnCyndr($l_i_Cyndr) Then
                $l_i_Kegs += 1
                Msn_Log("Keg " & $l_i_Kegs & " on Cyndr (health " & Round(Agent_GetAgentInfo($l_i_Cyndr, "HP") * 100) & "%).")
                ContinueLoop
            EndIf
        EndIf
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_M_FIGHT_RANGE)
        Else
            Msn_HsGoTo(Agent_GetAgentInfo($l_i_Cyndr, "X"), Agent_GetAgentInfo($l_i_Cyndr, "Y"), 600)
            Sleep(250)
        EndIf
    WEnd
    Msn_Log("Couldn't kill Cyndr in " & Round($MSN_HS_CYNDR_MS / 60000) & " min.")
    Return False
EndFunc

; One keg from Budger put down right by Cyndr (at his live position), then back towards Budger. True once dropped.
Func Msn_HsKegOnCyndr($a_i_Cyndr)
    If Not Msn_HsGetKeg() Then Return False
    Local $l_h_Walk = TimerInit()
    While TimerDiff($l_h_Walk) < 15000 And Agent_GetDistance($a_i_Cyndr) > $MSN_HS_KEG_NEAR
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_LivingModel($MSN_HS_CYNDR) = 0 Then ExitLoop
        Move(Agent_GetAgentInfo($a_i_Cyndr, "X"), Agent_GetAgentInfo($a_i_Cyndr, "Y"), 0)
        Sleep(200)
    WEnd
    If Not Msn_HsDropKeg() Then
        Msn_Log("The keg won't leave our hands.")
        Return False
    EndIf
    ; Out of the blast, back to where Budger is
    Local $l_i_Budger = Msn_FindNpc($MSN_HS_BUDGER, Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
    If $l_i_Budger <> 0 Then Msn_HsGoTo(Agent_GetAgentInfo($l_i_Budger, "X"), Agent_GetAgentInfo($l_i_Budger, "Y"), 250)
    Return True
EndFunc

; The Hammer of the Great Dwarf off the Stone Pedestal, checked by the quest's done bit
Func Msn_HsHammer()
    $g_s_MsnMAt = "the Stone Pedestal"
    For $l_i_Try = 1 To $MSN_HS_TRIES
        If Msn_HsDone() Then ExitLoop
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_M_FIGHT_RANGE)
        Local $l_i_Pedestal = Msn_MissionGadget($MSN_HS_PEDESTAL, $MSN_HS_PEDESTAL_X, $MSN_HS_PEDESTAL_Y)
        Msn_Log("Taking the Hammer of the Great Dwarf from the Stone Pedestal (try " & $l_i_Try & " of " & $MSN_HS_TRIES & ").")
        If $l_i_Pedestal = 0 Then
            Msn_HsGoTo($MSN_HS_PEDESTAL_X, $MSN_HS_PEDESTAL_Y, 200)
            ContinueLoop
        EndIf
        Agent_GoSignpost($l_i_Pedestal)
        Local $l_h_Wait = TimerInit()
        While Not Msn_HsDone() And TimerDiff($l_h_Wait) < 10000
            Sleep(250)
        WEnd
    Next
    If Not Msn_HsDone() Then
        Msn_Log("The hammer didn't come off the pedestal after " & $MSN_HS_TRIES & " tries.")
        Return False
    EndIf
    Msn_Log("Got the Hammer of the Great Dwarf — the quest goes to King Jalis.")
    Return True
EndFunc

; The Mountain Heart Chest opened and its drops picked up; checked by something dropping by it (3 tries). Missing it
; doesn't stop the hand-in.
Func Msn_HsChest()
    $g_s_MsnMAt = "the Mountain Heart Chest"
    For $l_i_Try = 1 To 3
        If Msn_ShouldStop() Or Msn_MissionDown() Or Map_GetMapID() <> $MSN_HS_L3 Then Return
        Local $l_i_Chest = Msn_MissionGadget($MSN_HS_CHEST, $MSN_HS_CHEST_X, $MSN_HS_CHEST_Y)
        If $l_i_Chest = 0 Then
            Msn_Log("Can't see the Mountain Heart Chest — up to it (try " & $l_i_Try & " of 3).")
            Msn_HsGoTo($MSN_HS_CHEST_X, $MSN_HS_CHEST_Y, 200)
            ContinueLoop
        EndIf
        Local $l_i_Before = UBound(Msn_DvItemsNear($MSN_HS_CHEST_X, $MSN_HS_CHEST_Y, 600))
        Msn_Log("Opening the Mountain Heart Chest (try " & $l_i_Try & " of 3).")
        Agent_GoSignpost($l_i_Chest)
        Local $l_h_Wait = TimerInit()
        While TimerDiff($l_h_Wait) < 8000 And UBound(Msn_DvItemsNear($MSN_HS_CHEST_X, $MSN_HS_CHEST_Y, 600)) <= $l_i_Before
            Sleep(250)
        WEnd
        If UBound(Msn_DvItemsNear($MSN_HS_CHEST_X, $MSN_HS_CHEST_Y, 600)) > $l_i_Before Then
            Sleep(1000)
            Local $l_a_Items = Msn_DvItemsNear($MSN_HS_CHEST_X, $MSN_HS_CHEST_Y, 600)
            For $l_i_Idx = 0 To UBound($l_a_Items) - 1
                Msn_DvPickUp($l_a_Items[$l_i_Idx])
            Next
            Msn_Log("Mountain Heart Chest opened, its drops picked up.")
            Return
        EndIf
    Next
    Msn_Log("Nothing came out of the Mountain Heart Chest after 3 tries — on to the countdown.")
EndFunc

; The chest's 3 min countdown: waits by it (fighting anything that comes) till it puts us in Battledepths
Func Msn_HsAwaitTeleport()
    Msn_Log("Waiting out the countdown back to King Jalis (3 min).")
    $g_s_MsnMAt = "the countdown"
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $MSN_HS_TELEPORT_MS
        If Msn_ShouldStop() Then Return False
        If Map_GetMapID() = $MSN_HS_BATTLEDEPTHS And Not Map_GetInstanceInfo("IsLoading") And Agent_GetAgentPtr(-2) <> 0 Then
            Msn_Log("Back in Battledepths (" & Round(TimerDiff($l_h_Wait) / 1000) & " s).")
            Sleep(2000)
            Return True
        EndIf
        If Map_GetMapID() = $MSN_HS_L3 And Not Map_GetInstanceInfo("IsLoading") Then
            If Msn_MissionDown() Then Return False
            If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_M_FIGHT_RANGE)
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
