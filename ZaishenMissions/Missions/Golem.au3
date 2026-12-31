#include-once

; G.O.L.E.M. (Zaishen Mission), EotN quest 815 out of Rata Sum.
; - Quest from the Scrying Pool if missing (0x64D, 0x32F), or from A Little Help (below). Mamp (6766) 0x81, 0x84: cinematic (map 681), mission (664).
; - "Skipping the kilns" (wiki): round Sokka onto the hill by the spawning grounds, clear it, flag the heroes there,
;   go back alone within ~600 of Sokka to start the kilns (no talk), then hold the hill till the kilns are done (~5 min).
; - Only then the spawning grounds: killing the Bringers before their objective's added can make the quest unfinishable.
; Objectives are matched by the quest log's encoded string ids.
; - A Little Help (820) in the log instead, at its last part (it points at Alcazia Tangle: Gadd and Oola recruited):
;   done first, from a recorded run. Rata Sum to Magus Stones (Experiment Krewe blessing), the recorded way south to
;   Alcazia Tangle (spiders fought), Machine Krewe blessing (6807, 0x84), the recorded way to Renk's lab, the
;   Destroyers killed (Renk not waited on: he gets up by himself), Renk (6789) 0x833404: checked by the quest's done
;   bit. Map travel to Rata Sum; Mamp's "Accept" (0x833407) hands it in and adds G.O.L.E.M., then 0x81, 0x84 as usual.
;   Not at its last part: stopped (Gadd and Oola to recruit first). The Destroyer Core and chests are left.
; - A Little Help at its first part (it points at Riven Earth): Rata Sum to Riven Earth, Sky Krewe blessing (6806, 0x84),
;   the recorded way east to Renk by the falls (17611,-9341), Renk 0x833404: checked by the quest no longer pointing at
;   Riven Earth. Then on to Alcazia Tangle as above if Gadd and Oola are recruited, otherwise stopped.

Global Const $MSN_GL_QUEST = 815
Global Const $MSN_GL_OUTPOST = 640 ; Rata Sum
Global Const $MSN_GL_EOTN = $GC_I_MAP_ID_EYE_OF_THE_NORTH_OUTPOST ; 642
Global Const $MSN_GL_HOM = $GC_I_MAP_ID_HALL_OF_MONUMENTS ; 646
Global Const $MSN_GL_MAP = 664
Global Const $MSN_GL_POOL = 5959, $MSN_GL_POOL_X = -6662, $MSN_GL_POOL_Y = 6584
Global Const $MSN_GL_MAMP = 6766, $MSN_GL_MAMP_X = 16051, $MSN_GL_MAMP_Y = 15183
Global Const $MSN_GL_SOKKA = 6780, $MSN_GL_SOKKA_X = -16715, $MSN_GL_SOKKA_Y = 8931
Global Const $MSN_GL_HILL_X = -8158, $MSN_GL_HILL_Y = 12950 ; where we hold while the kilns heat
Global Const $MSN_GL_HILL_LEASH = 1500
Global Const $MSN_GL_OBJ_DEPLOY = "0x8101 0x7EB0" ; "Learn how to deploy golems into battle." (added once the kilns are done)
Global Const $MSN_GL_OBJ_BRINGERS = "0x8101 0x7B3F" ; "Defeat the Bringers of Destruction protecting the hive."
Global Const $MSN_GL_KILNS_MS = 12 * 60000 ; ~5 min recorded
Global Const $MSN_GL_HIVE_MS = 8 * 60000 ; ~20 s recorded
Global Const $MSN_GL_ATTEMPTS = 2
Global $g_b_MsnGlFlagged = False ; the heroes flagged on the hill while we're off to Sokka
; A Little Help (quest 820)
Global Const $MSN_GL_HELP = 820
Global Const $MSN_GL_HELP_ACCEPT = 0x833407 ; Mamp: "Accept" (A Little Help handed in, G.O.L.E.M. added)
Global Const $MSN_GL_MAGUS = 569, $MSN_GL_ALCAZIA = 572
Global Const $MSN_GL_RENK = 6789, $MSN_GL_RENK_X = -24137, $MSN_GL_RENK_Y = -10529, $MSN_GL_RENK_TALK = 0x833404
Global Const $MSN_GL_EXP_KREWE_X = 14778, $MSN_GL_EXP_KREWE_Y = 13178 ; Experiment Krewe Member in Magus Stones
Global Const $MSN_GL_MACHINE_KREWE = 6807, $MSN_GL_MACHINE_KREWE_X = -22900, $MSN_GL_MACHINE_KREWE_Y = 8045
Global Const $MSN_GL_HELP_GOES = 2, $MSN_GL_HELP_WIPES = 3, $MSN_GL_HELP_TRIES = 4
Global Const $MSN_GL_DESTROYERS_MS = 3 * 60000
Global Const $MSN_GL_RIVEN = 501 ; Riven Earth: A Little Help's first part, Renk by the falls
Global Const $MSN_GL_SKY_KREWE = 6806, $MSN_GL_SKY_KREWE_X = -24272, $MSN_GL_SKY_KREWE_Y = -5719
Global Const $MSN_GL_RENK_FALLS_X = 17611, $MSN_GL_RENK_FALLS_Y = -9341
; Rata Sum to Magus Stones. 16407, 13739 is the portal Lab Space already walked through.
Global Const $g_a_MsnGlToMagus[2][2] = [[16532, 14408], [16407, 13739]]
; Magus Stones, the start to the Alcazia Tangle exit (recorded), then into the portal
Global Const $g_a_MsnGlMagus[37][2] = [ _
        [15277, 12785], [15674, 12478], [16073, 12174], [16486, 11890], [16782, 11453], [16875, 10933], [16954, 10434], [17033, 9936], _
        [17112, 9437], [17192, 8937], [17310, 8432], [17469, 7930], [17615, 7405], [17780, 6892], [18155, 6532], [18357, 6038], _
        [18362, 5511], [18389, 4991], [18506, 4503], [18603, 3970], [18611, 3470], [18604, 2966], [18517, 2436], [18259, 1976], _
        [18004, 1512], [17833, 1000], [17727, 510], [17464, 77], [17348, -411], [17240, -902], [17222, -1425], [17171, -1925], _
        [17232, -2462], [17311, -2958], [17341, -3476], [17406, -3995], [17621, -4477]]
; The game's Alcazia Tangle portal is at 19899, -7307. The old end, 19495, -6977, stopped 522 short of it.
Global Const $g_a_MsnGlMagusExit[3][2] = [[18550, -5700], [19495, -6977], [19899, -7307]]
; Alcazia Tangle, the start to Renk's lab (recorded)
Global Const $g_a_MsnGlAlcazia[55][2] = [ _
        [-25708, 10572], [-25363, 10188], [-25001, 9832], [-24565, 9521], [-24175, 9201], [-23768, 8868], [-23378, 8549], [-23001, 8161], _
        [-22641, 7782], [-22632, 7278], [-22597, 6778], [-22620, 6271], [-22548, 5745], [-22426, 5259], [-22303, 4770], [-22181, 4283], _
        [-22058, 3794], [-21936, 3308], [-21755, 2803], [-21572, 2290], [-21486, 1792], [-21424, 1256], [-21407, 720], [-21391, 217], _
        [-21233, -258], [-21071, -733], [-21099, -1254], [-21138, -1757], [-21204, -2261], [-21345, -2744], [-21185, -3224], [-20817, -3607], _
        [-20416, -3910], [-20003, -4196], [-19550, -4408], [-19071, -4635], [-19045, -5140], [-19048, -5644], [-19052, -6146], [-19057, -6650], _
        [-19062, -7154], [-18970, -7676], [-18829, -8197], [-18932, -8708], [-19280, -9068], [-19632, -9428], [-20007, -9759], [-20456, -10025], _
        [-20969, -9990], [-21479, -9870], [-22005, -9737], [-22504, -9700], [-22995, -9812], [-23391, -10153], [-23865, -10328]]
; Rata Sum to Riven Earth (the exit MVR's Riven Earth vanquish uses)
Global Const $g_a_MsnGlToRiven[2][2] = [[19623, 16850], [20300, 16850]]
; Riven Earth, the start to Renk by the falls (recorded by hand; long unrecorded stretches split in half)
Global Const $g_a_MsnGlRiven[52][2] = [ _
        [-25000, -3996], [-24727, -4462], [-24274, -5712], [-23701, -5748], [-22993, -5972], [-22463, -6066], [-21709, -6193], [-21147, -6103], _
        [-20191, -6029], [-19410, -6070], [-18673, -6270], [-18112, -6393], [-17408, -6547], [-16696, -6703], [-15248, -7057], [-13800, -7411], _
        [-12855, -8317], [-12413, -8572], [-11806, -8572], [-10805, -8526], [-10257, -8586], [-9341, -8698], [-8367, -8885], [-7393, -9071], _
        [-6876, -9322], [-6108, -9790], [-5006, -10331], [-4203, -10142], [-3400, -9952], [-2947, -9571], [-2186, -9283], [-1621, -9178], _
        [-876, -8961], [-131, -8743], [1010, -8968], [1519, -9097], [2213, -9494], [3358, -9934], [4586, -10241], [5426, -10436], _
        [6313, -10641], [7471, -10555], [8607, -10452], [9743, -10348], [11034, -10242], [11972, -10002], [12736, -9989], [13538, -9999], _
        [14471, -9836], [15640, -9650], [16810, -9467], [17542, -9352]]
; Eye of the North outpost to the Hall of Monuments door
Global Const $g_a_MsnGlToHom[2][2] = [[-2972, 3818], [-4873, 5284]]

Global Const $g_a_MsnGlToHill[40][2] = [ _
        [-20061, 5577], [-20195, 6115], [-20431, 6651], [-20676, 7182], [-21055, 7624], [-21444, 8048], [-21775, 8507], [-21932, 9067], _
        [-21981, 9643], [-21886, 10211], [-21535, 10681], [-21101, 11078], [-20614, 11465], [-20069, 11625], [-19481, 11615], [-18907, 11563], _
        [-18350, 11434], [-17930, 11971], [-17864, 12555], [-17749, 13122], [-17526, 13665], [-17279, 14189], [-16817, 14500], [-16255, 14437], _
        [-15777, 14137], [-15342, 13769], [-14796, 14062], [-14323, 14408], [-13704, 14005], [-13133, 13904], [-12576, 13771], [-12046, 13524], _
        [-11687, 13078], [-11144, 12979], [-10532, 12980], [-10023, 12888], [-9462, 12873], [-8894, 12951], [-8299, 13019], [-8158, 13276]]
Global Const $g_a_MsnGlToSokka[27][2] = [ _
        [-8598, 13287], [-9061, 13623], [-9630, 13626], [-10230, 13631], [-10817, 13636], [-11408, 13650], [-11963, 13717], [-12509, 13781], _
        [-13050, 13887], [-13588, 14006], [-14127, 14121], [-14671, 14072], [-15190, 13894], [-15688, 14077], [-16129, 14388], [-16658, 14547], _
        [-17197, 14300], [-17434, 13814], [-17625, 13296], [-17770, 12764], [-17805, 12215], [-17788, 11666], [-17792, 11076], [-17446, 10647], _
        [-16986, 10360], [-16702, 9891], [-16568, 9637]]
Global Const $g_a_MsnGlBackToHill[27][2] = [ _
        [-16508, 9534], [-16921, 9981], [-17248, 10426], [-17574, 10869], [-17808, 11358], [-17903, 11903], [-17884, 12450], [-17691, 12962], _
        [-17416, 13437], [-17139, 13915], [-16756, 14380], [-16223, 14522], [-15727, 14179], [-15244, 13834], [-14721, 14000], [-14191, 14157], _
        [-13654, 14156], [-13097, 14030], [-12501, 13799], [-11986, 13602], [-11471, 13405], [-10955, 13208], [-10441, 13011], [-9858, 12843], _
        [-9309, 12794], [-8773, 12869], [-8236, 12955]]
Global Const $g_a_MsnGlToHive[8][2] = [ _
        [-8255, 12982], [-7735, 13246], [-7246, 13566], [-6881, 14028], [-6768, 14598], [-6641, 15158], [-6378, 15684], [-6312, 15792]]

; True once the mission is completed
Func Msn_RunGolem()
    ; After a reconnect: carry on from the saved step
    If Msn_CarryingOn($MSN_GL_MAP) Then
        If Msn_GlMission() Then
            Msn_GlMapOut()
            Return True
        EndIf
        If Msn_ShouldStop() Then Return False
        If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_GL_OUTPOST)
    EndIf
    If Not Msn_GlGetQuest() Then Return False
    If Not Msn_TravelInto($MSN_GL_OUTPOST, "Rata Sum") Then Return False
    If Not Msn_SetMissionMode() Then Return False

    For $l_i_Attempt = 1 To Msn_Attempts($MSN_GL_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_GL_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        If Not Quest_GetQuestInfo($MSN_GL_QUEST, "HasQuest") Then
            If Not Msn_GlGetQuest() Then Return False
            If Not Msn_TravelInto($MSN_GL_OUTPOST, "Rata Sum") Then Return False
            If Not Msn_SetMissionMode() Then Return False
        EndIf
        Msn_Log("G.O.L.E.M. (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_GL_ATTEMPTS) & "): to Mamp.")
        If Msn_GlEnter() Then
            If Msn_GlMission() Then
                Msn_GlMapOut()
                Return True
            EndIf
        EndIf
        If Msn_ShouldStop() Then Return False
        If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_GL_OUTPOST)
        If Map_GetMapID() <> $MSN_GL_OUTPOST And Not Msn_TravelInto($MSN_GL_OUTPOST, "Rata Sum") Then Return False
        If Not Msn_SetMissionMode() Then Return False
    Next
    Return False
EndFunc

; Mamp in Rata Sum, and through his cinematic into the mission. True once in it.
Func Msn_GlEnter()
    If Map_GetMapID() <> $MSN_GL_OUTPOST Then Return False
    Msn_Log("Waiting 3 s for the outpost to settle.")
    Sleep(3000)
    Msn_SaveStep(0) ; fresh go
    If Not Msn_GlTalkMamp() Then Return False
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 60000
        If Msn_ShouldStop() Then Return False
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        If Map_GetMapID() = $MSN_GL_MAP And Map_GetInstanceInfo("IsExplorable") And Not Map_GetInstanceInfo("IsLoading") _
                And Not Game_GetGameInfo("IsCinematic") And Agent_GetAgentPtr(-2) <> 0 Then
            Sleep(2000)
            Return True
        EndIf
        Sleep(500)
    WEnd
    Msn_Log("Mamp didn't take us into the mission (in map " & Map_GetMapID() & " after 60 s).")
    Return False
EndFunc

; Talks to Mamp (0x81, 0x84) till we leave Rata Sum; still there 15 s on, asked again (talks don't always go through)
Func Msn_GlTalkMamp()
    Local Const $l_i_Tries = 4
    For $l_i_Try = 1 To $l_i_Tries
        If $l_i_Try > 1 Then Msn_Log("Mamp didn't take us (still in Rata Sum) — up to him and asking again (try " & $l_i_Try & " of " & $l_i_Tries & ").")
        If Msn_ShouldStop() Then Return False
        If Msn_TalkToNpc($MSN_GL_MAMP, $MSN_GL_MAMP_X, $MSN_GL_MAMP_Y, "Mamp") Then
            If Not Quest_GetQuestInfo($MSN_GL_QUEST, "HasQuest") And Quest_GetQuestInfo($MSN_GL_HELP, "HasQuest") Then
                Ui_Dialog($MSN_GL_HELP_ACCEPT) ; "Accept": A Little Help handed in, G.O.L.E.M. added
                Local $l_h_Hand = TimerInit()
                While Not Quest_GetQuestInfo($MSN_GL_QUEST, "HasQuest") And TimerDiff($l_h_Hand) < 5000
                    Sleep(250)
                WEnd
                If Quest_GetQuestInfo($MSN_GL_QUEST, "HasQuest") Then
                    Msn_Log("A Little Help handed in to Mamp — G.O.L.E.M. is in the log.")
                Else
                    Msn_Log("Mamp didn't take A Little Help — asking again.")
                    ContinueLoop
                EndIf
                Sleep(1000)
            EndIf
            Ui_Dialog(0x81) ; "Genius Operated Living Enchanted Manifestation"
            Sleep(1000)
            Ui_Dialog(0x84) ; "Ready, willing, and able!"
            Local $l_h_Wait = TimerInit()
            While TimerDiff($l_h_Wait) < 15000
                If Msn_ShouldStop() Then Return False
                If Msn_GlLeftRataSum() Then Return True
                Sleep(250)
            WEnd
        EndIf
        If Msn_GlLeftRataSum() Then Return True
        Msn_WalkUpTo($MSN_GL_MAMP_X, $MSN_GL_MAMP_Y, $l_i_Try)
    Next
    Msn_Log("Mamp never took us into the mission after " & $l_i_Tries & " tries.")
    Return False
EndFunc

; On our way out of Rata Sum: loading, a cinematic, or in another map
Func Msn_GlLeftRataSum()
    Return Map_GetInstanceInfo("IsLoading") Or Game_GetGameInfo("IsCinematic") Or Map_GetMapID() <> $MSN_GL_OUTPOST
EndFunc

; True once the quest's reward is given
Func Msn_GlMission()
    Msn_MissionStart()
    $g_b_MsnGlFlagged = False
    Local $l_b_Done = Msn_GlSteps()
    If $g_b_MsnGlFlagged Then Msn_GcUnflagHeroes()
    $g_b_MsnGlFlagged = False
    $g_i_MsnLeashR = 0
    $g_b_MsnFormations = False
    $g_b_Vanquisher_TransitOnly = False
    If Not $l_b_Done Then
        If Msn_PartyWiped() Then Msn_Log("The party died — the mission failed.")
        Return False
    EndIf
    Msn_Log("G.O.L.E.M. done.")
    Return True
EndFunc

; Numbered steps (Msn_Step)
Func Msn_GlSteps()
    If Msn_Step(1, "round Sokka and up onto the hill") Then
        Msn_Log("Round to the left of Sokka and up onto the hill by the spawning grounds.")
        If Not Msn_MissionWalk($g_a_MsnGlToHill, 0, UBound($g_a_MsnGlToHill) - 1, "the hill") Then Return Msn_GlDone()
    EndIf
    If Msn_Step(2, "the heroes left on the hill, back to Sokka for the kilns") Then
        ; Heroes stay flagged on the hill while we start the kilns alone
        Msn_GlFlagHill()
        Msn_Log("Back to Sokka alone to start the kilns.")
        If Not Msn_MissionWalk($g_a_MsnGlToSokka, 0, UBound($g_a_MsnGlToSokka) - 1, "Sokka") Then Return Msn_GlDone()
        Msn_GlNearSokka()
    EndIf
    If Msn_Step(3, "back up onto the hill to the heroes") Then
        If $g_b_MsnJoinNearest Then Msn_GlFlagHill()
        Msn_Log("Back up onto the hill to the heroes.")
        If Not Msn_MissionWalk($g_a_MsnGlBackToHill, 0, UBound($g_a_MsnGlBackToHill) - 1, "the hill") Then Return Msn_GlDone()
    EndIf
    If Msn_Step(4, "holding the hill while the kilns heat") Then
        If $g_b_MsnJoinNearest Then Msn_GlFlagHill()
        ; Flags kept till the kilns are done, then released for the spawning grounds
        If Not Msn_GlHoldHill() Then Return Msn_GlDone()
    EndIf
    If Msn_Step(5, "the Bringers of Destruction in the spawning grounds") Then
        Msn_GcUnflagHeroes()
        $g_b_MsnGlFlagged = False
        Msn_Log("Into the spawning grounds for the Bringers of Destruction.")
        $g_b_MsnFormations = True
        Msn_MissionWalk($g_a_MsnGlToHive, 0, UBound($g_a_MsnGlToHive) - 1, "the hive")
    EndIf
    Return Msn_GlHive()
EndFunc

; Flags the heroes Wide on the hill facing the spawning grounds. Not Msn_FormSet: a walk clears formations, and
; these must stay up while we're off to Sokka.
Func Msn_GlFlagHill()
    Local $l_i_Heroes = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
    If $l_i_Heroes < 1 Then Return
    If $l_i_Heroes > 7 Then $l_i_Heroes = 7
    Local $l_i_Last = UBound($g_a_MsnGlToHive) - 1
    Local $l_f_Ref = ATan2($g_a_MsnGlToHive[$l_i_Last][1] - $MSN_GL_HILL_Y, $g_a_MsnGlToHive[$l_i_Last][0] - $MSN_GL_HILL_X)
    Local $l_a_Spots = Msn_FormSpots($g_a_MsnFormWide, $l_i_Heroes, $MSN_GL_HILL_X, $MSN_GL_HILL_Y, $l_f_Ref)
    Local $l_i_Pulled = 0, $l_b_NoCheck = False
    ; The Pathfinder file for map 664 is truncated, so every spot fails the fit check: if all fail, keep the Wide spots
    If _Vanquisher_PathfinderReady() Then
        Local $l_a_Try = $l_a_Spots
        If Msn_FormMisfits($l_a_Try, $MSN_GL_HILL_X, $MSN_GL_HILL_Y, False) < $l_i_Heroes Then
            $l_i_Pulled = Msn_FormMisfits($l_a_Spots, $MSN_GL_HILL_X, $MSN_GL_HILL_Y, True)
        Else
            $l_b_NoCheck = True
        EndIf
    EndIf
    For $l_i_Hero = 1 To $l_i_Heroes
        Party_CommandHero($l_i_Hero, $l_a_Spots[$l_i_Hero - 1][0], $l_a_Spots[$l_i_Hero - 1][1])
        Sleep(100)
    Next
    $g_b_MsnGlFlagged = True
    Msn_Log("Heroes flagged Wide on the hill" & ($l_i_Pulled > 0 ? " (" & $l_i_Pulled & " pulled in)" : "") & _
            ($l_b_NoCheck ? " (the Pathfinder can't judge this map, spots kept as they are)" : "") & ".")
EndFunc

; Within 600 of Sokka starts the kilns (no talk needed)
Func Msn_GlNearSokka()
    Local $l_i_Sokka = Msn_FindNpc($MSN_GL_SOKKA, $MSN_GL_SOKKA_X, $MSN_GL_SOKKA_Y)
    If $l_i_Sokka = 0 Then Return
    Local $l_h_Go = TimerInit()
    While Agent_GetDistance($l_i_Sokka) > 600 And TimerDiff($l_h_Go) < 20000
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return
        Move(Agent_GetAgentInfo($l_i_Sokka, "X"), Agent_GetAgentInfo($l_i_Sokka, "Y"), 0)
        Sleep(300)
    WEnd
EndFunc

; Holds the hill till the kilns are done (deploy objective added). No hero spread here: it would clear their flags.
Func Msn_GlHoldHill()
    $g_s_MsnMAt = "the hill"
    Msn_Log("Holding the hill with the heroes flagged while the kilns heat up.")
    $g_f_MsnLeashX = $MSN_GL_HILL_X
    $g_f_MsnLeashY = $MSN_GL_HILL_Y
    $g_i_MsnLeashR = $MSN_GL_HILL_LEASH
    $g_b_MsnFormations = False
    Local $l_h_Wait = TimerInit(), $l_b_Done = False
    While TimerDiff($l_h_Wait) < $MSN_GL_KILNS_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then ExitLoop
        If Map_GetMapID() <> $MSN_GL_MAP Or Not Map_GetInstanceInfo("IsExplorable") Then ExitLoop
        If StringInStr(Msn_GlObjectives(), $MSN_GL_OBJ_DEPLOY) Then
            $l_b_Done = True
            ExitLoop
        EndIf
        If Game_GetGameInfo("IsCinematic") Then
            Msn_MissionSkipCinematic()
        ElseIf GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        ElseIf Agent_GetDistanceToXY($MSN_GL_HILL_X, $MSN_GL_HILL_Y) > 300 Then
            Move($MSN_GL_HILL_X, $MSN_GL_HILL_Y, 0)
        EndIf
        Sleep(500)
    WEnd
    $g_i_MsnLeashR = 0
    $g_b_MsnFormations = False
    If Not $l_b_Done Then
        If Not (Msn_ShouldStop() Or Msn_MissionDown()) Then Msn_Log("The kilns weren't done in " & Round($MSN_GL_KILNS_MS / 60000) & " min.")
        Return False
    EndIf
    Msn_Log("The kilns are done, after " & Round(TimerDiff($l_h_Wait) / 1000) & " s on the hill.")
    Return True
EndFunc

; Fights in the spawning grounds till the quest's reward is given
Func Msn_GlHive()
    $g_s_MsnMAt = "the hive"
    Local $l_i_Last = UBound($g_a_MsnGlToHive) - 1
    Local $l_f_X = $g_a_MsnGlToHive[$l_i_Last][0], $l_f_Y = $g_a_MsnGlToHive[$l_i_Last][1]
    Local $l_h_Wait = TimerInit(), $l_b_Told = False
    While TimerDiff($l_h_Wait) < $MSN_GL_HIVE_MS
        If Msn_GlDone() Then
            $g_b_MsnFormations = False
            Return True
        EndIf
        If Msn_ShouldStop() Or Msn_MissionDown() Then ExitLoop
        If Not $l_b_Told And StringInStr(Msn_GlObjectives(), $MSN_GL_OBJ_BRINGERS) Then
            Msn_Log("The Bringers of Destruction are up.")
            $l_b_Told = True
        EndIf
        If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        ElseIf Agent_GetDistanceToXY($l_f_X, $l_f_Y) > 200 Then
            Move($l_f_X, $l_f_Y, 0)
        EndIf
        Sleep(500)
    WEnd
    $g_b_MsnFormations = False
    If Msn_GlDone() Then Return True
    If Not (Msn_ShouldStop() Or Msn_MissionDown()) Then Msn_Log("The Bringers of Destruction weren't dead in " & Round($MSN_GL_HIVE_MS / 60000) & " min.")
    Return False
EndFunc

; The quest's reward given (it's gone from the log), its closing cinematic, or back in Rata Sum
Func Msn_GlDone()
    If Map_GetMapID() = $MSN_GL_OUTPOST Then Return True
    Return Game_GetGameInfo("IsCinematic") Or Not Quest_GetQuestInfo($MSN_GL_QUEST, "HasQuest")
EndFunc

; Past the closing cinematic (back to Rata Sum); if still in the explorable, out to Embark Beach
Func Msn_GlMapOut()
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 30000
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        If Map_GetMapID() = $MSN_GL_OUTPOST And Not Map_GetInstanceInfo("IsLoading") Then Return
        Sleep(1000)
    WEnd
    If Map_GetInstanceInfo("IsOutpost") Then Return
    Msn_Log("The mission leaves us out in the explorable — travelling to Embark Beach.")
    If Not Msn_GoToEmbarkBeach() And Not Msn_GlAwaitMap($MSN_MAP_EMBARK_BEACH, 30000) Then
        Msn_Log("Couldn't travel out — resigning instead.")
        Msn_LeaveMission($MSN_MAP_EMBARK_BEACH)
    EndIf
EndFunc

; The quest's objectives as encoded words ("0x8101 0x7EB0 ..."), "" if not in the log. Ids, since text decodes async.
Func Msn_GlObjectives()
    Local $l_i_Size = World_GetWorldInfo("QuestLogSize")
    For $l_i_Idx = 0 To $l_i_Size - 1
        Local $l_ai_Offset[5] = [0, 0x18, 0x2C, 0x52C, 0x34 * $l_i_Idx]
        Local $l_ap_Quest = Memory_ReadPtr($g_p_BasePointer, $l_ai_Offset, "long")
        If $l_ap_Quest[1] <> $MSN_GL_QUEST Then ContinueLoop
        Local $l_p_Text = Memory_Read(Ptr($l_ap_Quest[0]) + 0x30, "ptr")
        If $l_p_Text = 0 Then Return ""
        Local $l_s_Words = ""
        For $l_i_Word = 0 To 255
            Local $l_i_Char = Memory_Read($l_p_Text + $l_i_Word * 2, "word")
            If $l_i_Char = 0 Then ExitLoop
            $l_s_Words &= ($l_s_Words = "" ? "" : " ") & "0x" & Hex($l_i_Char, 4)
        Next
        ; Without leading zeros ("0x8101 0x7EB0", "0x2 0x10A")
        Return StringRegExpReplace($l_s_Words, "0x0{1,3}", "0x")
    Next
    Return ""
EndFunc

; ---- A Little Help ----

; A Little Help (820) done up to handing in (Mamp hands it in, Msn_GlTalkMamp). True once it's ready to hand in; False
; if it isn't at its last part yet (Gadd and Oola to recruit), or it couldn't be done.
Func Msn_GlLittleHelp()
    If Msn_GlHelpDone() Then
        Msn_Log("A Little Help is done — Mamp hands it in and gives G.O.L.E.M.")
        Return True
    EndIf
    Local $l_i_To = Msn_GlHelpMapTo()
    If $l_i_To = 0 Then
        Msn_Log("A Little Help's details didn't load from the server — can't tell where it points.")
        Return False
    EndIf
    ; First part: Renk met by the falls in Riven Earth
    If $l_i_To = $MSN_GL_RIVEN Then
        If Not Msn_GlMeetRenk() Then Return False
        $l_i_To = Msn_GlHelpMapTo()
    EndIf
    If $l_i_To <> $MSN_GL_ALCAZIA Then
        Msn_Log("A Little Help isn't ready for Renk — recruit Gadd and Oola first (Finding the Bloodstone, The Elusive Golemancer).")
        Return False
    EndIf
    Msn_Log("A Little Help is in the quest log — Renk in Alcazia Tangle first (through Magus Stones), then G.O.L.E.M. from Mamp.")
    For $l_i_Go = 1 To $MSN_GL_HELP_GOES
        If Msn_ShouldStop() Then Return False
        If Map_GetMapID() <> $MSN_GL_MAGUS And Map_GetMapID() <> $MSN_GL_ALCAZIA Then
            If Not Msn_TravelInto($MSN_GL_OUTPOST, "Rata Sum") Then Return False
            If Not Msn_SetMissionMode() Then Return False
            Msn_Log("A Little Help (go " & $l_i_Go & " of " & $MSN_GL_HELP_GOES & "): out to Magus Stones.")
            Sleep(3000)
            If Not Msn_AtcWalkInto($g_a_MsnGlToMagus, $MSN_GL_MAGUS) Then
                Msn_Log("Didn't get out into Magus Stones.")
                ContinueLoop
            EndIf
        EndIf
        Msn_MissionStart()
        ; A wipe isn't the end: both maps are explorable, the party's raised at a shrine and goes on
        Local $l_b_Done = False
        For $l_i_Wipe = 1 To $MSN_GL_HELP_WIPES + 1
            $l_b_Done = Msn_GlHelpSteps()
            If $l_b_Done Or Msn_ShouldStop() Then ExitLoop
            If Not Msn_GlHelpBackFromWipe($l_i_Wipe) Then ExitLoop
        Next
        $g_s_MsnFightTick = ""
        $g_i_MsnLeashR = 0
        $g_b_Vanquisher_TransitOnly = False
        If $l_b_Done Then Return True
        If Msn_ShouldStop() Then Return False
        ; A failed walk in Magus Stones or Alcazia Tangle is tried again from here. Resigning sends the next go back to Rata Sum.
        If $l_i_Go < $MSN_GL_HELP_GOES And Map_GetInstanceInfo("IsExplorable") And Not Msn_PartyWiped() And Not GetIsDead(-2) And _
                (Map_GetMapID() = $MSN_GL_MAGUS Or Map_GetMapID() = $MSN_GL_ALCAZIA) Then
            Msn_Log("Still in map " & Map_GetMapID() & " — walking to Renk again from here.")
            ContinueLoop
        EndIf
        If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_GL_OUTPOST)
    Next
    Msn_Log("A Little Help not done after " & $MSN_GL_HELP_GOES & " goes.")
    Return False
EndFunc

; A Little Help's first part: out of Rata Sum into Riven Earth, the Sky Krewe blessing, the recorded way east to Renk by
; the falls, Renk 0x833404. True once the quest no longer points at Riven Earth.
Func Msn_GlMeetRenk()
    Msn_Log("A Little Help points at Riven Earth — meeting Renk by the falls first.")
    For $l_i_Go = 1 To $MSN_GL_HELP_GOES
        If Msn_ShouldStop() Then Return False
        If Map_GetMapID() <> $MSN_GL_RIVEN Then
            If Not Msn_TravelInto($MSN_GL_OUTPOST, "Rata Sum") Then Return False
            If Not Msn_SetMissionMode() Then Return False
            Msn_Log("Meeting Renk (go " & $l_i_Go & " of " & $MSN_GL_HELP_GOES & "): out to Riven Earth.")
            Sleep(3000)
            If Not Msn_AtcWalkInto($g_a_MsnGlToRiven, $MSN_GL_RIVEN) Then
                Msn_Log("Didn't get out into Riven Earth.")
                ContinueLoop
            EndIf
            Sleep(2000)
        EndIf
        Msn_MissionStart()
        ; A wipe isn't the end: the party's raised at a shrine and goes on
        Local $l_b_Done = False
        For $l_i_Wipe = 1 To $MSN_GL_HELP_WIPES + 1
            $l_b_Done = Msn_GlRenkFallsSteps()
            If $l_b_Done Or Msn_ShouldStop() Then ExitLoop
            If Not Msn_GlHelpBackFromWipe($l_i_Wipe) Then ExitLoop
        Next
        $g_s_MsnFightTick = ""
        $g_i_MsnLeashR = 0
        $g_b_Vanquisher_TransitOnly = False
        If $l_b_Done Then Return True
        If Msn_ShouldStop() Then Return False
        If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_GL_OUTPOST)
    Next
    Msn_Log("Renk not met in Riven Earth after " & $MSN_GL_HELP_GOES & " goes.")
    Return False
EndFunc

; Where A Little Help points (map id). Right after a map load the log holds the quest without its details (no
; HasInfo bit, MapTo left over): they're asked of the server and waited for. 0 if they don't come in 15 s.
Func Msn_GlHelpMapTo()
    Local $l_h_Wait = TimerInit(), $l_h_Ask = 0
    While Not Msn_GlHelpInfo()
        If Not Quest_GetQuestInfo($MSN_GL_HELP, "HasQuest") Or Msn_ShouldStop() Or TimerDiff($l_h_Wait) > 15000 Then Return 0
        If $l_h_Ask = 0 Or TimerDiff($l_h_Ask) > 4000 Then
            Quest_RequestInfos($MSN_GL_HELP)
            $l_h_Ask = TimerInit()
        EndIf
        Sleep(250)
    WEnd
    Return Quest_GetQuestInfo($MSN_GL_HELP, "MapTo")
EndFunc

; A Little Help's details are loaded (MapTo can be trusted)
Func Msn_GlHelpInfo()
    Return BitAND(Quest_GetQuestInfo($MSN_GL_HELP, "LogState"), 1) <> 0
EndFunc

; Renk met by the falls: A Little Help, with its details loaded, no longer points at Riven Earth
Func Msn_GlRenkMet()
    Return Quest_GetQuestInfo($MSN_GL_HELP, "HasQuest") And Msn_GlHelpInfo() And _
            Quest_GetQuestInfo($MSN_GL_HELP, "MapTo") <> $MSN_GL_RIVEN
EndFunc

; True once Alcazia Tangle has loaded, is explorable, and the character position is no longer the load's 0, 0.
; The lab walk returns at once when the map is not explorable yet, and a 0, 0 read joins the wrong waypoint.
Func Msn_GlAlcaziaReady()
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 15000
        If Msn_ShouldStop() Then Return False
        If Map_GetMapID() = $MSN_GL_ALCAZIA And Map_GetInstanceInfo("IsExplorable") And Not Map_GetInstanceInfo("IsLoading") And Agent_GetAgentPtr(-2) <> 0 Then
            Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
            If Abs($l_f_X) >= 50 Or Abs($l_f_Y) >= 50 Then
                Msn_Log("Alcazia Tangle at " & Round($l_f_X) & ", " & Round($l_f_Y) & ".")
                Return True
            EndIf
        EndIf
        Sleep(250)
    WEnd
    Msn_Log("Alcazia Tangle is not ready. Map " & Map_GetMapID() & " at " & Round(Agent_GetAgentInfo(-2, "X")) & ", " & Round(Agent_GetAgentInfo(-2, "Y")) & ".")
    Return False
EndFunc

; True once Riven Earth has loaded and the character position is no longer the 0, 0 read from the load.
Func Msn_GlRivenReady()
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 15000
        If Msn_ShouldStop() Then Return False
        If Map_GetMapID() = $MSN_GL_RIVEN And Not Map_GetInstanceInfo("IsLoading") And Agent_GetAgentPtr(-2) <> 0 Then
            Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
            If Abs($l_f_X) >= 50 Or Abs($l_f_Y) >= 50 Then
                Msn_Log("Riven Earth at " & Round($l_f_X) & ", " & Round($l_f_Y) & ".")
                Return True
            EndIf
        EndIf
        Sleep(250)
    WEnd
    Msn_Log("Riven Earth position still reads " & Round(Agent_GetAgentInfo(-2, "X")) & ", " & Round(Agent_GetAgentInfo(-2, "Y")) & ".")
    Return False
EndFunc

; In Riven Earth, from wherever we are on the way to Renk talked to. True once he's met.
Func Msn_GlRenkFallsSteps()
    If Map_GetMapID() <> $MSN_GL_RIVEN Then Return False
    ; The Sky Krewe's blessing, only from the start (not walked back to after a wipe)
    Local $l_b_Here = Msn_GlRivenReady()
    If $l_b_Here And Agent_GetDistanceToXY($MSN_GL_SKY_KREWE_X, $MSN_GL_SKY_KREWE_Y) < 3000 Then _
            Msn_GlKreweBlessing($MSN_GL_SKY_KREWE, $MSN_GL_SKY_KREWE_X, $MSN_GL_SKY_KREWE_Y, "Sky Krewe Member")
    $g_s_MsnMAt = "Renk by the falls"
    Local $l_i_From = 0
    If $l_b_Here Then $l_i_From = Msn_NearestPoint($g_a_MsnGlRiven, 0, UBound($g_a_MsnGlRiven) - 1)
    If Not Msn_MissionWalk($g_a_MsnGlRiven, $l_i_From, _
            UBound($g_a_MsnGlRiven) - 1, "To Renk by the falls") Then Return False
    $g_s_MsnMAt = "Renk"
    For $l_i_Try = 1 To $MSN_GL_HELP_TRIES
        If Msn_GlRenkMet() Then ExitLoop
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_M_FIGHT_RANGE)
        Msn_Log("Talking to Renk by the falls (try " & $l_i_Try & " of " & $MSN_GL_HELP_TRIES & ").")
        If Msn_TalkToNpc($MSN_GL_RENK, $MSN_GL_RENK_FALLS_X, $MSN_GL_RENK_FALLS_Y, "Renk") Then
            Sleep(1000)
            Ui_Dialog($MSN_GL_RENK_TALK) ; "A Little Help"
            Local $l_h_Wait = TimerInit()
            While Not Msn_GlRenkMet() And TimerDiff($l_h_Wait) < 5000
                Sleep(250)
            WEnd
        EndIf
    Next
    If Not Msn_GlRenkMet() Then
        Msn_Log("Renk didn't move A Little Help on after " & $MSN_GL_HELP_TRIES & " tries.")
        Return False
    EndIf
    If Msn_GlHelpMapTo() = $MSN_GL_ALCAZIA Then
        Msn_Log("Renk met by the falls — on to his lab in Alcazia Tangle.")
    Else
        Msn_Log("Renk met by the falls — recruit Gadd and Oola next (Finding the Bloodstone, The Elusive Golemancer).")
    EndIf
    Return True
EndFunc

; Renk talked to: the quest's done bit is set (it then points at Mamp in Rata Sum)
Func Msn_GlHelpDone()
    Return BitAND(Quest_GetQuestInfo($MSN_GL_HELP, "LogState"), 2) <> 0
EndFunc

; From wherever we are (Magus Stones or Alcazia Tangle) to Renk talked to. True once the quest's done bit is set.
Func Msn_GlHelpSteps()
    If Map_GetMapID() = $MSN_GL_MAGUS Then
        Local $l_b_Here = Msn_EgmPositionReady()
        If $l_b_Here And Agent_GetDistanceToXY($MSN_GL_EXP_KREWE_X, $MSN_GL_EXP_KREWE_Y) < 3000 Then Msn_EgmBlessing() ; Experiment Krewe
        $g_s_MsnMAt = "Magus Stones"
        Local $l_i_GlFrom = 0
        If $l_b_Here Then $l_i_GlFrom = Msn_NearestPoint($g_a_MsnGlMagus, 0, UBound($g_a_MsnGlMagus) - 1)
        If Not Msn_MissionWalk($g_a_MsnGlMagus, $l_i_GlFrom, _
                UBound($g_a_MsnGlMagus) - 1, "Magus Stones to Alcazia Tangle") Then Return False
        Msn_Log("Into Alcazia Tangle.")
        If Not Msn_AtcWalkInto($g_a_MsnGlMagusExit, $MSN_GL_ALCAZIA) Then
            Msn_Log("Didn't get into Alcazia Tangle.")
            Return False
        EndIf
        Sleep(2000)
        Msn_MissionStart()
    EndIf
    If Map_GetMapID() <> $MSN_GL_ALCAZIA Then Return False
    If Not Msn_GlAlcaziaReady() Then Return False
    ; The Machine Krewe's blessing, only from the start (not walked back to after a wipe)
    If Agent_GetDistanceToXY($MSN_GL_MACHINE_KREWE_X, $MSN_GL_MACHINE_KREWE_Y) < 4000 Then Msn_GlMachineKrewe()
    $g_s_MsnMAt = "Renk's lab"
    Local $l_i_LabFrom = Msn_NearestPoint($g_a_MsnGlAlcazia, 0, UBound($g_a_MsnGlAlcazia) - 1)
    Msn_Log("Alcazia Tangle walk to Renk starts at waypoint " & ($l_i_LabFrom + 1) & ".")
    If Not Msn_MissionWalk($g_a_MsnGlAlcazia, $l_i_LabFrom, _
            UBound($g_a_MsnGlAlcazia) - 1, "To Renk's lab") Then
        Msn_Log("The walk to Renk stopped in Alcazia Tangle at " & Round(Agent_GetAgentInfo(-2, "X")) & ", " & Round(Agent_GetAgentInfo(-2, "Y")) & ".")
        Return False
    EndIf
    ; The Destroyers round Renk
    $g_s_MsnMAt = "the Destroyers"
    Local $l_h_Kill = TimerInit()
    While Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 And TimerDiff($l_h_Kill) < $MSN_GL_DESTROYERS_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_M_FIGHT_RANGE)
    WEnd
    ; Renk: checked by the quest's done bit
    $g_s_MsnMAt = "Renk"
    For $l_i_Try = 1 To $MSN_GL_HELP_TRIES
        If Msn_GlHelpDone() Then ExitLoop
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_M_FIGHT_RANGE)
        Msn_Log("Talking to Renk (try " & $l_i_Try & " of " & $MSN_GL_HELP_TRIES & ").")
        If Msn_TalkToNpc($MSN_GL_RENK, $MSN_GL_RENK_X, $MSN_GL_RENK_Y, "Renk") Then
            Sleep(1000)
            Ui_Dialog($MSN_GL_RENK_TALK) ; "A Little Help"
            Local $l_h_Wait = TimerInit()
            While Not Msn_GlHelpDone() And TimerDiff($l_h_Wait) < 5000
                Sleep(250)
            WEnd
        EndIf
    Next
    If Not Msn_GlHelpDone() Then
        Msn_Log("Renk didn't move A Little Help on after " & $MSN_GL_HELP_TRIES & " tries.")
        Return False
    EndIf
    Msn_Log("Renk's done — A Little Help goes to Mamp in Rata Sum.")
    Return True
EndFunc

; The Machine Krewe Member's blessing
Func Msn_GlMachineKrewe()
    Msn_GlKreweBlessing($MSN_GL_MACHINE_KREWE, $MSN_GL_MACHINE_KREWE_X, $MSN_GL_MACHINE_KREWE_Y, "Machine Krewe Member")
EndFunc

; A Krewe Member's blessing (0x84), asked twice (its effect isn't known, so not checked)
Func Msn_GlKreweBlessing($a_i_Npc, $a_f_X, $a_f_Y, $a_s_Who)
    For $l_i_Try = 1 To 2
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return
        If Msn_TalkToNpc($a_i_Npc, $a_f_X, $a_f_Y, $a_s_Who) Then
            Sleep(1000)
            Ui_Dialog(0x84) ; "I'm always happy to hunt creatures for a good cause"
            Sleep(1500)
            Msn_Log(StringReplace($a_s_Who, " Member", "") & " blessing asked for — on.")
            Return
        EndIf
    Next
    Msn_Log("Couldn't talk to the " & $a_s_Who & " — on without the blessing.")
EndFunc

; After a wipe in Riven Earth, Magus Stones or Alcazia Tangle: raised at the shrine, then on. False if not raised, too
; many wipes, or not a wipe.
Func Msn_GlHelpBackFromWipe($a_i_Wipe)
    Local $l_i_Map = Map_GetMapID()
    If $l_i_Map <> $MSN_GL_MAGUS And $l_i_Map <> $MSN_GL_ALCAZIA And $l_i_Map <> $MSN_GL_RIVEN Then Return False
    If Not Map_GetInstanceInfo("IsExplorable") Or Not (Msn_PartyWiped() Or GetIsDead(-2)) Then Return False
    If $a_i_Wipe > $MSN_GL_HELP_WIPES Then
        Msn_Log("The party's wiped " & $MSN_GL_HELP_WIPES & " times — giving this go up.")
        Return False
    EndIf
    Msn_Log("The party wiped (" & $a_i_Wipe & " of " & $MSN_GL_HELP_WIPES & ") — waiting to be raised at the resurrection shrine.")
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
    Sleep(3000) ; let the party gather
    Return True
EndFunc

; Gets the quest from the Scrying Pool if it isn't in the log
Func Msn_GlGetQuest()
    If Quest_GetQuestInfo($MSN_GL_QUEST, "HasQuest") Then
        Msn_Log("G.O.L.E.M. is already in the quest log.")
        Return True
    EndIf
    If Quest_GetQuestInfo($MSN_GL_HELP, "HasQuest") Then Return Msn_GlLittleHelp()
    Msn_Log("G.O.L.E.M. isn't in the quest log — getting it from the Scrying Pool in the Hall of Monuments.")
    If Map_GetMapID() <> $MSN_GL_HOM Then
        If Not Msn_InMap($MSN_GL_EOTN) Or Not Map_GetInstanceInfo("IsOutpost") Then
            Msn_Log("Travelling to Eye of the North.")
            Travel_To($MSN_GL_EOTN)
            If Not Msn_GlAwaitMap($MSN_GL_EOTN, 30000) Then
                Msn_Log("Couldn't travel to Eye of the North.")
                Return False
            EndIf
            Sleep(2000) ; settled in
        EndIf
        Msn_Log("Walking into the Hall of Monuments.")
        If Not Msn_GlWalkInto($g_a_MsnGlToHom, $MSN_GL_HOM) Then
            Msn_Log("Didn't get into the Hall of Monuments.")
            Return False
        EndIf
        Sleep(2000)
    EndIf
    ; Retried till the quest's in the log
    Local Const $l_i_Tries = 4
    For $l_i_Try = 1 To $l_i_Tries
        If $l_i_Try > 1 Then Msn_Log("The Scrying Pool didn't give G.O.L.E.M. — up to it and asking again (try " & $l_i_Try & " of " & $l_i_Tries & ").")
        If Msn_TalkToNpc($MSN_GL_POOL, $MSN_GL_POOL_X, $MSN_GL_POOL_Y, "Scrying Pool") Then
            Ui_Dialog(0x64D) ; "Upon what do you seek guidance?"
            Sleep(1000)
            Ui_Dialog(0x32F) ; "Genius Operated Living Enchanted Manifestation"
            Local $l_h_Wait = TimerInit()
            While Not Quest_GetQuestInfo($MSN_GL_QUEST, "HasQuest") And TimerDiff($l_h_Wait) < 10000
                If Msn_ShouldStop() Then Return False
                Sleep(250)
            WEnd
        EndIf
        If Quest_GetQuestInfo($MSN_GL_QUEST, "HasQuest") Then ExitLoop
        If Msn_ShouldStop() Then Return False
        Msn_WalkUpTo($MSN_GL_POOL_X, $MSN_GL_POOL_Y, $l_i_Try)
    Next
    If Not Quest_GetQuestInfo($MSN_GL_QUEST, "HasQuest") Then
        Msn_Log("The Scrying Pool didn't give G.O.L.E.M. after " & $l_i_Tries & " tries.")
        Return False
    EndIf
    Msn_Log("Got G.O.L.E.M.")
    Return True
EndFunc

; Walks the points, the last one a portal, until the map loads
Func Msn_GlWalkInto(Const ByRef $a_a_Path, $a_i_Map)
    For $l_i_Idx = 0 To UBound($a_a_Path) - 1
        Local $l_h_Walk = TimerInit()
        Msn_PathStep($a_a_Path[$l_i_Idx][0], $a_a_Path[$l_i_Idx][1])
        While Agent_GetDistanceToXY($a_a_Path[$l_i_Idx][0], $a_a_Path[$l_i_Idx][1]) > 150 And TimerDiff($l_h_Walk) < 30000
            If Msn_ShouldStop() Then Return False
            If Map_GetMapID() = $a_i_Map Or Map_GetInstanceInfo("IsLoading") Then Return Msn_GlAwaitMap($a_i_Map, 30000)
            Sleep(250)
            Msn_PathStep($a_a_Path[$l_i_Idx][0], $a_a_Path[$l_i_Idx][1])
        WEnd
    Next
    Local $l_i_Last = UBound($a_a_Path) - 1
    Local $l_f_DX = $a_a_Path[$l_i_Last][0] - $a_a_Path[$l_i_Last - 1][0], $l_f_DY = $a_a_Path[$l_i_Last][1] - $a_a_Path[$l_i_Last - 1][1]
    Local $l_f_Len = Sqrt($l_f_DX ^ 2 + $l_f_DY ^ 2)
    If $l_f_Len > 0 Then Map_Move($a_a_Path[$l_i_Last][0] + $l_f_DX / $l_f_Len * 300, $a_a_Path[$l_i_Last][1] + $l_f_DY / $l_f_Len * 300)
    Return Msn_GlAwaitMap($a_i_Map, 15000)
EndFunc

; In the map, loaded, within the time
Func Msn_GlAwaitMap($a_i_Map, $a_i_WaitMs)
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $a_i_WaitMs
        If Msn_InMap($a_i_Map) And Not Map_GetInstanceInfo("IsLoading") And Agent_GetAgentPtr(-2) <> 0 Then Return True
        Sleep(250)
    WEnd
    Return False
EndFunc
