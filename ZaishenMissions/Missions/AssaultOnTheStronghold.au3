#include-once

; Assault on the Stronghold (Zaishen Mission 1005), EotN quest 906 in Sacnoth Valley (map 669).
; - Quest from What Must Be Done's reward (Bonwor, 0x838D07) or the Scrying Pool (0x64D, 0x38A: a guessed choice).
; - Dalada Uplands: Roan Fierceheart 0x86, 0x84; cinematic (map 718).
; - Each objective appears once the previous is done, so steps are checked by the next one showing:
;   kill the guards by the devourers; Left Siege Devourer (6582, same id as the right) on the left gate (0x85);
;   hold under the gate's arch till the Armored Saurus breaks it; free the Ebon Vanguard; Burntsoul (6605) and the rest.
; - Centre (wiki): after the prisoners the Destroyers are loose; back off east, let them fight the Charr, then finish.
; - Done when the quest leaves the log; cinematic, then out of Grothmar Wardowns (649) to Embark Beach.

Global Const $MSN_AS_QUEST = 906
Global Const $MSN_AS_PRE_QUEST = 909 ; What Must Be Done
Global Const $MSN_AS_POOL_QUEST = 0x38A ; Scrying Pool choice: a guess (its quest id), not verified
Global Const $MSN_AS_OUTPOST = 648 ; Doomlore Shrine
Global Const $MSN_AS_DALADA = 647, $MSN_AS_CINEMA = 718, $MSN_AS_MAP = 669
Global Const $MSN_AS_ATTEMPTS = 2
Global Const $MSN_AS_TRIES = 5
Global Const $MSN_AS_BONWOR = 6641, $MSN_AS_BONWOR_X = -14185, $MSN_AS_BONWOR_Y = 17040
Global Const $MSN_AS_ROAN = 6639, $MSN_AS_ROAN_X = -13753, $MSN_AS_ROAN_Y = 11241
Global Const $MSN_AS_DEVOURER = 6582, $MSN_AS_DEVOURER_X = 5870, $MSN_AS_DEVOURER_Y = 9094
Global Const $MSN_AS_ARCH_X = 1900, $MSN_AS_ARCH_Y = 10600 ; under the gate's arch (recorded)
Global Const $MSN_AS_ARCH_RANGE = 1500, $MSN_AS_ARCH_LEASH = 1200
Global Const $MSN_AS_GATE_MS = 10 * 60000, $MSN_AS_DEVOURER_CHECK_MS = 150000
Global Const $MSN_AS_CAGE_X = -5437, $MSN_AS_CAGE_Y = 11051 ; the prisoners (quest marker once the gate's down)
Global Const $MSN_AS_BACK_X = -3500, $MSN_AS_BACK_Y = 10800, $MSN_AS_BACK_LEASH = 1200 ; backed off to, east of the centre
Global Const $MSN_AS_CENTRE_X = -7000, $MSN_AS_CENTRE_Y = 11200, $MSN_AS_CENTRE_R = 2500
Global Const $MSN_AS_WATCH_MS = 120000, $MSN_AS_NO_DESTROYERS_MS = 30000
Global Const $MSN_AS_BOSS = 6605, $MSN_AS_BOSS_X = -8303, $MSN_AS_BOSS_Y = 10948
Global Const $MSN_AS_FINISH_MS = 6 * 60000
; Objective lines whose appearance marks the previous step done
Global Const $MSN_AS_OBJ_CONTROL = "Target archer groups" ; the devourers taken
Global Const $MSN_AS_OBJ_GATE = "Free the Ebon Vanguard" ; the gate's down
Global Const $MSN_AS_OBJ_FREED = "Defeat Hierophant Burntsoul" ; the prisoners freed
Global Const $g_a_MsnAsDestroyers[9] = [6193, 6196, 6200, 6207, 6208, 6211, 6215, 6219, 6220]
Global $g_h_MsnAsAsked = 0 ; when the quest was last made active

; Doomlore Shrine to the Dalada Uplands portal
Global Const $g_a_MsnAsToDalada[3][2] = [[-17525, 14956], [-15532, 13785], [-15317, 13658]]
; Dalada Uplands to Roan Fierceheart (recorded)
Global Const $g_a_MsnAsToRoan[4][2] = [[-14123, 12403], [-13909, 12086], [-13732, 11772], [-13755, 11392]]
; Down the hill to the Left Siege Devourer (recorded)
Global Const $g_a_MsnAsToDevourer[16][2] = [ _
        [9474, 14395], [9258, 14029], [9041, 13670], [8781, 13333], [8493, 13029], [8197, 12731], [7822, 12575], [7635, 12216], _
        [7418, 11866], [7138, 11570], [6848, 11264], [6552, 10985], [6390, 10592], [6319, 10183], [5987, 9952], [5836, 9565]]
; The devourer west to the gate's arch
Global Const $g_a_MsnAsToArch[11][2] = [ _
        [5602, 9918], [5197, 10023], [4863, 10101], [4626, 10075], [4267, 10262], [3856, 10386], [3450, 10463], [3038, 10527], _
        [2643, 10647], [2222, 10612], [1900, 10600]]
; Through the gate and west to the prisoners
Global Const $g_a_MsnAsToCage[18][2] = [ _
        [1544, 10558], [1125, 10505], [722, 10563], [308, 10636], [-115, 10643], [-518, 10654], [-892, 10823], [-1265, 10992], _
        [-1581, 11238], [-1959, 11055], [-2351, 10953], [-2757, 10973], [-3156, 10895], [-3541, 10776], [-3940, 10724], _
        [-4320, 10933], [-4738, 11035], [-5104, 11242]]
; The centre, to Burntsoul
Global Const $g_a_MsnAsToCentre[6][2] = [[-5483, 11420], [-5836, 11648], [-6211, 11804], [-6581, 11634], [-6978, 11734], [-7088, 12120]]

; True once the quest is completed
Func Msn_RunAssaultOnTheStronghold()
    ; After a reconnect: carry on from the saved step
    If Msn_CarryingOn($MSN_AS_MAP) Then
        If Msn_AsInside() Then Return True
        If Msn_ShouldStop() Then Return False
        $g_s_MsnCarryOn = ""
        If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_AS_OUTPOST)
    EndIf
    If Not Msn_AsGetQuest() Then Return False
    If Map_GetMapID() <> $MSN_AS_OUTPOST And Not Msn_TravelInto($MSN_AS_OUTPOST, "Doomlore Shrine") Then Return False
    If Not Msn_SetMissionMode() Then Return False

    For $l_i_Attempt = 1 To Msn_Attempts($MSN_AS_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_AS_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        If Not Quest_GetQuestInfo($MSN_AS_QUEST, "HasQuest") Then
            If Not Msn_AsGetQuest() Then Return False
            If Map_GetMapID() <> $MSN_AS_OUTPOST And Not Msn_TravelInto($MSN_AS_OUTPOST, "Doomlore Shrine") Then Return False
        EndIf
        Msn_Log("Assault on the Stronghold (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_AS_ATTEMPTS) & "): out to Roan Fierceheart in Dalada Uplands.")
        Msn_Log("Waiting 3 s for the outpost to settle.")
        Sleep(3000)
        If Msn_AsEnter() Then
            If Msn_AsInside() Then Return True
        Else
            Msn_Log("Roan Fierceheart didn't take us to the stronghold.")
        EndIf
        If Msn_ShouldStop() Then Return False
        If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_AS_OUTPOST)
        If Map_GetMapID() <> $MSN_AS_OUTPOST And Not Msn_TravelInto($MSN_AS_OUTPOST, "Doomlore Shrine") Then Return False
        If Not Msn_SetMissionMode() Then Return False
    Next
    Return False
EndFunc

; Gets the quest: What Must Be Done's reward if that's in the log, else the Scrying Pool
Func Msn_AsGetQuest()
    If Quest_GetQuestInfo($MSN_AS_QUEST, "HasQuest") Then
        Msn_Log("Assault on the Stronghold is already in the quest log.")
        Return True
    EndIf
    If Not Quest_GetQuestInfo($MSN_AS_PRE_QUEST, "HasQuest") Then Return Msn_PoolQuest($MSN_AS_QUEST, $MSN_AS_POOL_QUEST, "Assault on the Stronghold")
    Msn_Log("What Must Be Done is in the quest log — its reward from Bonwor Fierceblade in Doomlore Shrine brings Assault on the Stronghold.")
    If Map_GetMapID() <> $MSN_AS_OUTPOST And Not Msn_TravelInto($MSN_AS_OUTPOST, "Doomlore Shrine") Then Return False
    For $l_i_Try = 1 To $MSN_AS_TRIES
        If Msn_ShouldStop() Then Return False
        If $l_i_Try > 1 Then
            Msn_Log("No Assault on the Stronghold yet — up to Bonwor Fierceblade again (try " & $l_i_Try & " of " & $MSN_AS_TRIES & ").")
            Msn_WalkUpTo($MSN_AS_BONWOR_X, $MSN_AS_BONWOR_Y, $l_i_Try)
        EndIf
        If Msn_TalkToNpc($MSN_AS_BONWOR, $MSN_AS_BONWOR_X, $MSN_AS_BONWOR_Y, "Bonwor Fierceblade") Then
            Sleep(1000)
            Ui_Dialog(0x838D07) ; What Must Be Done: "Accept"
        EndIf
        Local $l_h_Wait = TimerInit()
        While Not Quest_GetQuestInfo($MSN_AS_QUEST, "HasQuest") And TimerDiff($l_h_Wait) < 10000
            If Msn_ShouldStop() Then Return False
            Sleep(250)
        WEnd
        If Quest_GetQuestInfo($MSN_AS_QUEST, "HasQuest") Then
            Msn_Log("What Must Be Done handed in — got Assault on the Stronghold.")
            Return True
        EndIf
    Next
    Msn_Log("Bonwor Fierceblade didn't hand over Assault on the Stronghold — What Must Be Done isn't finished yet (it needs doing first).")
    Return False
EndFunc

; Out to Dalada Uplands; Roan takes us in (0x86, 0x84), retried till the stronghold's map loads
Func Msn_AsEnter()
    Msn_SaveStep(0) ; fresh go
    If Map_GetMapID() = $MSN_AS_OUTPOST Then
        Msn_Log("Walking out to Dalada Uplands.")
        If Not Msn_AtcWalkInto($g_a_MsnAsToDalada, $MSN_AS_DALADA) Then
            Msn_Log("Didn't get out to Dalada Uplands.")
            Return False
        EndIf
        Sleep(1500)
    EndIf
    If Map_GetMapID() <> $MSN_AS_DALADA Then Return False
    Msn_MissionWalk($g_a_MsnAsToRoan, 0, UBound($g_a_MsnAsToRoan) - 1, "Dalada Uplands, to Roan Fierceheart", $MSN_M_FIGHT_RANGE)
    For $l_i_Try = 1 To $MSN_AS_TRIES
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If $l_i_Try > 1 Then
            Msn_Log("Not at the stronghold — up to Roan Fierceheart and asking again (try " & $l_i_Try & " of " & $MSN_AS_TRIES & ").")
            Msn_WalkUpTo($MSN_AS_ROAN_X, $MSN_AS_ROAN_Y, $l_i_Try)
        EndIf
        If Msn_TalkToNpc($MSN_AS_ROAN, $MSN_AS_ROAN_X, $MSN_AS_ROAN_Y, "Roan Fierceheart") Then
            Sleep(1000)
            Ui_Dialog(0x86) ; "I am ready to attack the hierophant's stronghold"
            Sleep(1000)
            Ui_Dialog(0x84) ; "Burntsoul's reign ends today."
        EndIf
        If Msn_AsAwaitStronghold(30000) Then Return True
    Next
    Return False
EndFunc

; Skips the cinematic (map 718) and waits for the stronghold's map
Func Msn_AsAwaitStronghold($a_i_Ms)
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $a_i_Ms
        If Msn_ShouldStop() Then Return False
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        If Map_GetMapID() = $MSN_AS_MAP And Not Map_GetInstanceInfo("IsLoading") And Agent_GetAgentPtr(-2) <> 0 Then
            Sleep(1500)
            Return True
        EndIf
        ; Still on Roan's hill: the dialog didn't take
        If Map_GetMapID() = $MSN_AS_DALADA And Not Map_GetInstanceInfo("IsLoading") And TimerDiff($l_h_Wait) > 10000 Then Return False
        Sleep(500)
    WEnd
    Return False
EndFunc

; ---- At the stronghold ----

; True once Burntsoul and his forces are dead and the quest's done
Func Msn_AsInside()
    Msn_MissionStart()
    $g_b_MsnFormations = True ; spread out against the Seekers' arrows
    $g_h_MsnAsAsked = 0
    Local $l_b_Done = Msn_AsSteps()
    $g_i_MsnLeashR = 0
    Msn_FormHold(False)
    $g_b_MsnFormations = False
    $g_b_Vanquisher_TransitOnly = False
    If Not $l_b_Done And Msn_PartyWiped() Then Msn_Log("The party died — the quest failed.")
    Return $l_b_Done
EndFunc

; Numbered steps (Msn_Step); each checks the objectives first, so a step done before a reconnect is skipped
Func Msn_AsSteps()
    If Msn_Step(1, "the Charr guards at the siege devourers") Then
        If Not Msn_AsObjective($MSN_AS_OBJ_CONTROL) Then
            Msn_AsWalk($g_a_MsnAsToDevourer, "Down to the Left Siege Devourer")
            If Not Msn_AsControl() Then Return Msn_AsEnded()
        EndIf
    EndIf
    If Msn_Step(2, "the Left Siege Devourer onto the left gate") Then
        If Not Msn_AsObjective($MSN_AS_OBJ_GATE) Then
            If Not Msn_AsDevourer() Then Return Msn_AsEnded()
        EndIf
    EndIf
    If Msn_Step(3, "the gate: Seekers killed from the arch till the saurus breaks it") Then
        If Not Msn_AsGateDown() Then
            Msn_AsWalk($g_a_MsnAsToArch, "To the gate's arch")
            If Not Msn_AsGate() Then Return Msn_AsEnded()
        EndIf
    EndIf
    If Msn_Step(4, "in through the gate to the captured Ebon Vanguard") Then
        If Not Msn_AsObjective($MSN_AS_OBJ_FREED) Then
            Msn_AsWalk($g_a_MsnAsToCage, "Through the gate to the prisoners")
            If Not Msn_AsPrisoners() Then Return Msn_AsEnded()
        EndIf
    EndIf
    If Msn_Step(5, "backed off while the Destroyers fight the Charr") Then
        Msn_AsBackOff()
    EndIf
    If Msn_Step(6, "Hierophant Burntsoul and all hostile forces") Then
        Msn_AsWalk($g_a_MsnAsToCentre, "Into the centre, to Burntsoul")
        If Msn_LivingModel($MSN_AS_BOSS) <> 0 Then Msn_KillBoss($MSN_AS_BOSS, $MSN_AS_BOSS_X, $MSN_AS_BOSS_Y, "Hierophant Burntsoul", $MSN_AS_MAP, 5 * 60000)
    EndIf
    Return Msn_AsFinish()
EndFunc

; A stretch of the recorded path, from the point nearest us
Func Msn_AsWalk(Const ByRef $a_a_Path, $a_s_Name)
    Local $l_i_Last = UBound($a_a_Path) - 1
    Return Msn_MissionWalk($a_a_Path, Msn_NearestPoint($a_a_Path, 0, $l_i_Last), $l_i_Last, $a_s_Name, $MSN_M_FIGHT_RANGE)
EndFunc

; A walk to one spot, fighting on the way
Func Msn_AsGoTo($a_f_X, $a_f_Y, $a_s_Name)
    Local $l_a_Spot[1][2] = [[$a_f_X, $a_f_Y]]
    Return Msn_MissionWalk($l_a_Spot, 0, 0, $a_s_Name, $MSN_M_FIGHT_RANGE)
EndFunc

; Whether the objectives hold this line. Re-activates the quest now and then so the game sends them.
Func Msn_AsObjective($a_s_Line)
    If $g_h_MsnAsAsked = 0 Or TimerDiff($g_h_MsnAsAsked) > 5000 Then
        Ui_ActiveQuest($MSN_AS_QUEST)
        $g_h_MsnAsAsked = TimerInit()
        Sleep(300)
    EndIf
    Return StringInStr(Quest_GetQuestInfo($MSN_AS_QUEST, "Objectives"), $a_s_Line) > 0
EndFunc

; The gate's down: next objective shows, or the marker has moved to the prisoners
Func Msn_AsGateDown()
    If ComputeDistance(Quest_GetQuestInfo($MSN_AS_QUEST, "MarkerX"), Quest_GetQuestInfo($MSN_AS_QUEST, "MarkerY"), $MSN_AS_CAGE_X, $MSN_AS_CAGE_Y) < 300 Then Return True
    Return Msn_AsObjective($MSN_AS_OBJ_GATE)
EndFunc

; Kills the Charr guards by the left devourer till its objective's done (the warband takes the right one)
Func Msn_AsControl()
    $g_s_MsnMAt = "the Left Siege Devourer"
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 180000
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_AsOver() Then Return False
        If Msn_AsObjective($MSN_AS_OBJ_CONTROL) Then
            Msn_Log("The siege devourers are ours (" & Round(TimerDiff($l_h_Wait) / 1000) & " s).")
            Return True
        EndIf
        If Msn_FoesNear($MSN_AS_DEVOURER_X, $MSN_AS_DEVOURER_Y, $MSN_M_FIGHT_RANGE) > 0 Or Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
            ContinueLoop
        EndIf
        If Agent_GetDistanceToXY($MSN_AS_DEVOURER_X, $MSN_AS_DEVOURER_Y) > 400 Then Msn_AsGoTo($MSN_AS_DEVOURER_X, $MSN_AS_DEVOURER_Y + 150, "the Left Siege Devourer")
        Sleep(500)
    WEnd
    Msn_Log("The siege devourers weren't taken in 3 min.")
    Return False
EndFunc

; Sets the left devourer on the left gate (0x85), retried till it takes (it only talks once the Charr near it are dead)
Func Msn_AsDevourer()
    $g_s_MsnMAt = "the Left Siege Devourer"
    For $l_i_Try = 1 To $MSN_AS_TRIES
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_AsOver() Then Return False
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        If $l_i_Try > 1 Then
            Msn_Log("The Left Siege Devourer didn't answer — up to it again (try " & $l_i_Try & " of " & $MSN_AS_TRIES & ").")
            Msn_WalkUpTo($MSN_AS_DEVOURER_X, $MSN_AS_DEVOURER_Y + 150, $l_i_Try)
        EndIf
        If Msn_TalkToNpc($MSN_AS_DEVOURER, $MSN_AS_DEVOURER_X, $MSN_AS_DEVOURER_Y, "the Left Siege Devourer") Then
            Sleep(1000)
            Ui_Dialog(0x85) ; "left gate"
            Sleep(500)
            Msn_Log("The Left Siege Devourer is on the left gate's archers.")
            Return True
        EndIf
    Next
    Msn_Log("Couldn't set the Left Siege Devourer on the left gate.")
    Return False
EndFunc

; Holds under the arch fighting Seekers till the saurus breaks the gate. Every 2.5 min without it, re-sets the
; left devourer (it may have been destroyed and retaken).
Func Msn_AsGate()
    $g_s_MsnMAt = "the gate's arch"
    $g_f_MsnLeashX = $MSN_AS_ARCH_X
    $g_f_MsnLeashY = $MSN_AS_ARCH_Y
    $g_i_MsnLeashR = $MSN_AS_ARCH_LEASH
    Local $l_h_Wait = TimerInit(), $l_h_Check = TimerInit(), $l_b_Done = False
    While TimerDiff($l_h_Wait) < $MSN_AS_GATE_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_AsOver() Then ExitLoop
        If Msn_AsGateDown() Then
            Msn_Log("The gate's down (" & Round(TimerDiff($l_h_Wait) / 1000) & " s at the arch).")
            $l_b_Done = True
            ExitLoop
        EndIf
        If Msn_FoesNear($MSN_AS_ARCH_X, $MSN_AS_ARCH_Y, $MSN_AS_ARCH_RANGE) > 0 Or Msn_FoesToFight(600) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_AS_ARCH_RANGE)
            ContinueLoop
        EndIf
        If TimerDiff($l_h_Check) > $MSN_AS_DEVOURER_CHECK_MS Then
            Msn_Log("The gate's still up — back to the Left Siege Devourer to set it on the gate again.")
            $g_i_MsnLeashR = 0
            Msn_AsWalk($g_a_MsnAsToDevourer, "Back to the Left Siege Devourer")
            Msn_AsDevourer()
            Msn_AsWalk($g_a_MsnAsToArch, "Back to the gate's arch")
            $g_i_MsnLeashR = $MSN_AS_ARCH_LEASH
            $g_s_MsnMAt = "the gate's arch"
            $l_h_Check = TimerInit()
            ContinueLoop
        EndIf
        If Agent_GetDistanceToXY($MSN_AS_ARCH_X, $MSN_AS_ARCH_Y) > 250 Then
            Move($MSN_AS_ARCH_X, $MSN_AS_ARCH_Y, 0)
            Sleep(500)
            ContinueLoop
        EndIf
        Sleep(500)
    WEnd
    $g_i_MsnLeashR = 0
    If Not $l_b_Done And Not (Msn_ShouldStop() Or Msn_MissionDown()) Then Msn_Log("The gate didn't come down in " & Round($MSN_AS_GATE_MS / 60000) & " min.")
    Return $l_b_Done
EndFunc

; Frees the Ebon Vanguard by reaching them (next objective shows); retried at the marker's spot
Func Msn_AsPrisoners()
    $g_s_MsnMAt = "the captured Ebon Vanguard"
    For $l_i_Try = 1 To $MSN_AS_TRIES
        Local $l_h_Wait = TimerInit()
        While TimerDiff($l_h_Wait) < ($l_i_Try = 1 ? 5000 : 15000)
            If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_AsOver() Then Return False
            If Msn_AsObjective($MSN_AS_OBJ_FREED) Then
                Msn_Log("The Ebon Vanguard are freed.")
                Return True
            EndIf
            If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then
                Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
                ContinueLoop
            EndIf
            Sleep(500)
        WEnd
        Msn_Log("The prisoners aren't freed yet — up to them (try " & $l_i_Try & " of " & $MSN_AS_TRIES & ").")
        If Agent_GetDistanceToXY($MSN_AS_CAGE_X, $MSN_AS_CAGE_Y) > 600 Then
            Msn_AsGoTo($MSN_AS_CAGE_X, $MSN_AS_CAGE_Y, "the captured Ebon Vanguard")
        Else
            Msn_WalkUpTo($MSN_AS_CAGE_X, $MSN_AS_CAGE_Y, $l_i_Try)
        EndIf
    Next
    If Msn_AsObjective($MSN_AS_OBJ_FREED) Then Return True
    Msn_Log("The captured Ebon Vanguard were never freed.")
    Return False
EndFunc

; Backs off east while the Destroyers fight the Charr, fighting only what comes at us. Ends when one side's gone,
; no Destroyers for 30 s, or after 2 min.
Func Msn_AsBackOff()
    $g_s_MsnMAt = "the back-off spot"
    Msn_Log("Backing off east while the Destroyers and the Charr fight it out.")
    Msn_AsGoTo($MSN_AS_BACK_X, $MSN_AS_BACK_Y, "the back-off spot")
    $g_f_MsnLeashX = $MSN_AS_BACK_X
    $g_f_MsnLeashY = $MSN_AS_BACK_Y
    $g_i_MsnLeashR = $MSN_AS_BACK_LEASH
    Local $l_h_Wait = TimerInit(), $l_b_Seen = False
    While TimerDiff($l_h_Wait) < $MSN_AS_WATCH_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_AsOver() Then ExitLoop
        If Msn_FoesNear($MSN_AS_BACK_X, $MSN_AS_BACK_Y, $MSN_AS_BACK_LEASH) > 0 Or Msn_FoesToFight(600) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_AS_BACK_LEASH)
            ContinueLoop
        EndIf
        If Agent_GetDistanceToXY($MSN_AS_BACK_X, $MSN_AS_BACK_Y) > 250 Then
            Move($MSN_AS_BACK_X, $MSN_AS_BACK_Y, 0)
            Sleep(500)
            ContinueLoop
        EndIf
        Local $l_i_Destroyers = Msn_AsDestroyers()
        If $l_i_Destroyers > 0 Then $l_b_Seen = True
        If $l_b_Seen And $l_i_Destroyers = 0 Then
            Msn_Log("The Destroyers are dead — going in.")
            ExitLoop
        EndIf
        If $l_b_Seen And Msn_AsCharrAtCentre() = 0 Then
            Msn_Log("The Charr at the centre are dead — going in for the Destroyers left.")
            ExitLoop
        EndIf
        If Not $l_b_Seen And TimerDiff($l_h_Wait) > $MSN_AS_NO_DESTROYERS_MS Then
            Msn_Log("No Destroyers in sight after " & Round($MSN_AS_NO_DESTROYERS_MS / 1000) & " s — going in.")
            ExitLoop
        EndIf
        Sleep(500)
    WEnd
    $g_i_MsnLeashR = 0
EndFunc

; Living Destroyers anywhere in sight
Func Msn_AsDestroyers()
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Count = 0
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "IsDead") Then ContinueLoop
        If Msn_AsIsDestroyer(Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber")) Then $l_i_Count += 1
    Next
    Return $l_i_Count
EndFunc

Func Msn_AsIsDestroyer($a_i_Model)
    For $l_i_Idx = 0 To UBound($g_a_MsnAsDestroyers) - 1
        If $g_a_MsnAsDestroyers[$l_i_Idx] = $a_i_Model Then Return True
    Next
    Return False
EndFunc

; Living foes at the centre that aren't Destroyers (the Charr)
Func Msn_AsCharrAtCentre()
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Count = 0
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        If Msn_AsIsDestroyer(Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber")) Then ContinueLoop
        If ComputeDistance($MSN_AS_CENTRE_X, $MSN_AS_CENTRE_Y, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y")) <= $MSN_AS_CENTRE_R Then $l_i_Count += 1
    Next
    Return $l_i_Count
EndFunc

; The nearest living foe within range, or 0
Func Msn_AsNearestFoe($a_f_Range)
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

; Hunts down Burntsoul and the rest till the quest leaves the log, then out of Grothmar Wardowns to Embark Beach
Func Msn_AsFinish()
    $g_s_MsnMAt = "the stronghold's centre"
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $MSN_AS_FINISH_MS And Quest_GetQuestInfo($MSN_AS_QUEST, "HasQuest") And Map_GetMapID() = $MSN_AS_MAP
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Game_GetGameInfo("IsCinematic") Then ExitLoop
        If Msn_LivingModel($MSN_AS_BOSS) <> 0 Then
            Msn_KillBoss($MSN_AS_BOSS, $MSN_AS_BOSS_X, $MSN_AS_BOSS_Y, "Hierophant Burntsoul", $MSN_AS_MAP, 5 * 60000)
            ContinueLoop
        EndIf
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
            ContinueLoop
        EndIf
        Local $l_i_Foe = Msn_AsNearestFoe(6000)
        If $l_i_Foe <> 0 Then
            Msn_AsGoTo(Agent_GetAgentInfo($l_i_Foe, "X"), Agent_GetAgentInfo($l_i_Foe, "Y"), "the foes left")
            ContinueLoop
        EndIf
        Sleep(500)
    WEnd
    ; The reward's given a moment after the last kill
    Local $l_h_End = TimerInit()
    While TimerDiff($l_h_End) < 15000 And Quest_GetQuestInfo($MSN_AS_QUEST, "HasQuest") And Map_GetMapID() = $MSN_AS_MAP And Not Game_GetGameInfo("IsCinematic")
        If Msn_ShouldStop() Then Return False
        Sleep(500)
    WEnd
    If Quest_GetQuestInfo($MSN_AS_QUEST, "HasQuest") And Map_GetMapID() = $MSN_AS_MAP And Not Game_GetGameInfo("IsCinematic") Then
        Msn_Log("Burntsoul's forces aren't all dead, or the quest didn't end.")
        Return False
    EndIf
    Msn_Log("Assault on the Stronghold is done.")
    ; The game moves us to Grothmar Wardowns after the cinematic
    $l_h_End = TimerInit()
    While TimerDiff($l_h_End) < 30000 And (Map_GetMapID() = $MSN_AS_MAP Or Map_GetInstanceInfo("IsLoading") Or Game_GetGameInfo("IsCinematic"))
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        Sleep(1000)
    WEnd
    Sleep(1500)
    If Not Map_GetInstanceInfo("IsOutpost") Then Msn_AtcMapOut($MSN_AS_OUTPOST)
    Return True
EndFunc

; The quest's over (done, or the game moved us off the stronghold's map)
Func Msn_AsOver()
    Return Not Quest_GetQuestInfo($MSN_AS_QUEST, "HasQuest") Or Map_GetMapID() <> $MSN_AS_MAP Or Game_GetGameInfo("IsCinematic")
EndFunc

; A step failed: True only if the quest got done anyway
Func Msn_AsEnded()
    If Msn_ShouldStop() Or Msn_PartyWiped() Then Return False
    If Not Quest_GetQuestInfo($MSN_AS_QUEST, "HasQuest") Or Game_GetGameInfo("IsCinematic") Then Return Msn_AsFinish()
    Return False
EndFunc
