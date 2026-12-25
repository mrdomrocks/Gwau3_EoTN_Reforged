#include-once

; Grand Court of Sebelkeh (Zaishen Mission 989). Tahlkora required; Head Priest Vahmani (0x81, 0x84) enters.
; - Hold the altar until the first Blasphemy; kill it and its Unbound Energies, back to the altar.
; - The rift it came out of is next: kill its guards from short of it, flag three heroes on it, stand on it till captured.
; - The last rift is held by the whole party. A rift lost again (count drops) marks all open.

Global Const $MSN_GC_MAP = 435 ; outpost and mission both
Global Const $MSN_GC_PRIEST = 5715, $MSN_GC_PRIEST_X = 1493, $MSN_GC_PRIEST_Y = 6659
Global Const $MSN_GC_BLASPHEMY = 5541
; Priority targets: Blasphemy, then its Unbound Energies (5540)
Global Const $g_a_MsnGcPriority[2] = [$MSN_GC_BLASPHEMY, 5540]
Global Const $MSN_GC_ALTAR_X = 1300, $MSN_GC_ALTAR_Y = 3000 ; altar hold spot
Global Const $MSN_GC_FLAG_HEROES = 3
Global Const $MSN_GC_RIFT_CLEAR = 1000 ; no foes this close: guards dead
Global Const $MSN_GC_RIFT_STAND = 900 ; guards fought from this far short of the rift (altar side)
Global Const $MSN_GC_HOLD_RANGE = 1200
Global Const $MSN_GC_CAPTURE_MS = 60000
Global Const $MSN_GC_ON_RIFT = 120 ; inside the capture area
Global Const $MSN_GC_ATTEMPTS = 2
Global Const $MSN_GC_TIMEOUT_MS = 20 * 60000
; [name, x, y]
Global Const $g_a_MsnGcRifts[3][3] = [["south", 1398, -458], ["east", 3720, 4957], ["west", -912, 4994]]
Global $g_ab_MsnGcCaptured[3]
Global $g_i_MsnGcHolding = -1 ; rift the flagged heroes are on
Global $g_i_MsnGcCount = 0 ; rifts captured
Global $g_b_MsnGcChasing = False ; already after the Blasphemy: its presence doesn't break off
Global $g_b_MsnGcRiftsUnknown = False ; after a reconnect only the count is known, not which

; True once the mission is completed
Func Msn_RunGrandCourt()
    If Msn_CarryingOn($MSN_GC_MAP) Then
        If Msn_GcMission() Then Return True
        If Msn_ShouldStop() Then Return False
        Msn_LeaveMission($MSN_GC_MAP)
    EndIf
    If Map_GetMapID() <> $MSN_GC_MAP Or Map_GetInstanceInfo("IsExplorable") Then
        Msn_Log("Travelling to Grand Court of Sebelkeh.")
        Travel_To($MSN_GC_MAP)
        If Map_GetMapID() <> $MSN_GC_MAP Then
            Msn_Log("Couldn't travel to Grand Court of Sebelkeh.")
            Return False
        EndIf
    EndIf
    If Not Msn_SetMissionMode() Then Return False
    If Not Msn_GcHasTahlkora() Then
        Msn_Log("Grand Court of Sebelkeh needs Tahlkora in the party — add her and start again.")
        Return False
    EndIf

    For $l_i_Attempt = 1 To Msn_Attempts($MSN_GC_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_GC_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        If Not Msn_GcEnter($l_i_Attempt) Then Return False
        If Msn_GcMission() Then Return True
        If Msn_ShouldStop() Then Return False
        Msn_LeaveMission($MSN_GC_MAP)
    Next
    Return False
EndFunc

Func Msn_GcHasTahlkora()
    For $l_i_Hero = 1 To Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
        If Party_GetMyPartyHeroInfo($l_i_Hero, "HeroID") = $GC_I_HERO_ID_TAHLKORA Then Return True
    Next
    Return False
EndFunc

; Talks to the priest (0x81, 0x84); retried up to 4 times while the mission hasn't loaded.
Func Msn_GcEnter($a_i_Attempt)
    Msn_Log("Entering Grand Court of Sebelkeh (go " & $a_i_Attempt & " of " & Msn_Attempts($MSN_GC_ATTEMPTS) & ").")
    Local Const $l_i_Tries = 4
    For $l_i_Try = 1 To $l_i_Tries
        If $l_i_Try > 1 Then Msn_Log("Not in the mission yet — back to Head Priest Vahmani and asking again (try " & $l_i_Try & " of " & $l_i_Tries & ").")
        If Msn_TalkToNpc($MSN_GC_PRIEST, $MSN_GC_PRIEST_X, $MSN_GC_PRIEST_Y, "Head Priest Vahmani") Then
            Msn_SaveStep(0)
            Ui_Dialog(0x81)
            Sleep(1000)
            Ui_Dialog(0x84)
        EndIf
        Local $l_h_Wait = TimerInit()
        While Not (Map_GetInstanceInfo("IsExplorable") And Not Map_GetInstanceInfo("IsLoading"))
            If Msn_ShouldStop() Or Msn_Disconnected() Then Return False
            ; Not loading after 20 s: the talk didn't take
            If TimerDiff($l_h_Wait) > 60000 Or (TimerDiff($l_h_Wait) > 20000 And Not Map_GetInstanceInfo("IsLoading")) Then ExitLoop
            Sleep(250)
        WEnd
        If Map_GetInstanceInfo("IsExplorable") And Not Map_GetInstanceInfo("IsLoading") Then
            Sleep(2000)
            Return True
        EndIf
    Next
    Msn_Log("Didn't get into the mission after " & $l_i_Tries & " tries.")
    Return False
EndFunc

; True once all three rifts are captured.
Func Msn_GcMission()
    Global $boolrun
    For $l_i_Rift = 0 To 2
        $g_ab_MsnGcCaptured[$l_i_Rift] = False
    Next
    $boolrun = True
    $g_b_Vanquisher_AbortRoute = False
    $g_i_Vanquisher_RouteMap = 0
    $g_b_Vanquisher_TransitOnly = True ; no vanquish bookkeeping
    $g_b_MsnGcChasing = False
    ; New instance: reset once-a-zone consumables
    $g_b_Vanquisher_ConsetAppliedThisZone = False
    $g_b_Vanquisher_BirdsEyeAppliedThisZone = False
    $g_i_Vanquisher_BirdsEyeMisses = 0
    For $l_i_Idx = 0 To UBound($g_a_Vanquisher_BUUsedThisZone) - 1
        $g_a_Vanquisher_BUUsedThisZone[$l_i_Idx] = False
    Next
    Msn_MissionConsumables(True)
    $g_i_MsnGcHolding = -1
    $g_i_MsnGcCount = 0
    $g_b_MsnGcRiftsUnknown = False
    Local $l_i_Next = -1 ; rift the Blasphemy last came out of
    Local $l_b_BlasphemyUp = False
    Local $l_h_Mission = TimerInit()
    Local $l_b_Done = False

    ; One step for the whole fight; rift progress is read back from the game on reconnect
    Msn_Step(1, "the three torment rifts")
    If $g_b_MsnJoinNearest Then
        $g_b_MsnJoinNearest = False
        Msn_GcCarryOn()
    EndIf

    Msn_Log("Holding the altar until the first Blasphemy shows up.")
    While TimerDiff($l_h_Mission) < $MSN_GC_TIMEOUT_MS
        If Msn_ShouldStop() Then ExitLoop
        If Msn_MissionDown() Then
            Msn_Log("The party died — the mission failed.")
            ExitLoop
        EndIf
        Msn_MissionConsumables()

        Msn_GcCheckCaptures()
        If $g_i_MsnGcCount >= 3 Then
            $l_b_Done = True
            ExitLoop
        EndIf

        ; The rift the Blasphemy came out of is next; while it's up it's the target
        Local $l_i_Blasphemy = Msn_GcBlasphemy()
        If $l_i_Blasphemy <> 0 And Not $l_b_BlasphemyUp Then
            $l_i_Next = Msn_GcNearestRift(Agent_GetAgentInfo($l_i_Blasphemy, "X"), Agent_GetAgentInfo($l_i_Blasphemy, "Y"), True)
            If $l_i_Next >= 0 Then Msn_Log("The Blasphemy came out of the " & $g_a_MsnGcRifts[$l_i_Next][0] & " rift.")
        EndIf
        $l_b_BlasphemyUp = $l_i_Blasphemy <> 0
        If $l_b_BlasphemyUp Then
            Msn_GcChase($l_i_Blasphemy)
            ContinueLoop
        EndIf

        ; Two captured: go straight to the last one (unless after a reconnect, when which is unknown)
        If $g_i_MsnGcCount = 2 And $g_i_MsnGcHolding < 0 And Not $g_b_MsnGcRiftsUnknown Then
            For $l_i_Rift = 0 To 2
                If Not $g_ab_MsnGcCaptured[$l_i_Rift] Then $l_i_Next = $l_i_Rift
            Next
        EndIf

        ; No next rift yet, or heroes still holding one: hold the altar
        If $g_i_MsnGcHolding >= 0 Or $l_i_Next < 0 Or $g_ab_MsnGcCaptured[$l_i_Next] Then
            Msn_GcHold($MSN_GC_ALTAR_X, $MSN_GC_ALTAR_Y, "altar")
            ContinueLoop
        EndIf

        Msn_Log("Taking the " & $g_a_MsnGcRifts[$l_i_Next][0] & " rift.")
        Local $l_f_RX = $g_a_MsnGcRifts[$l_i_Next][1], $l_f_RY = $g_a_MsnGcRifts[$l_i_Next][2]
        If Not Msn_GcClearRift($l_i_Next) Then ContinueLoop
        If $g_i_MsnGcCount = 2 Then
            Msn_Log("Last rift — the whole party holds it.")
            ; The Blasphemy can only spawn here now: fight it on the rift
            $g_b_MsnGcChasing = True
            Local $l_h_Hold = TimerInit()
            While Msn_GcCapturedCount() < 3 And Not Msn_MissionDown() And Not Msn_ShouldStop() And TimerDiff($l_h_Hold) < 120000
                Msn_MissionConsumables()
                Msn_GcHold($l_f_RX, $l_f_RY, "last rift", $MSN_GC_ON_RIFT)
            WEnd
            $g_b_MsnGcChasing = False
            ContinueLoop
        EndIf
        Msn_GcFlagHeroes($l_f_RX, $l_f_RY)
        $g_i_MsnGcHolding = $l_i_Next
        Msn_Log("Heroes flagged on the " & $g_a_MsnGcRifts[$l_i_Next][0] & " rift — we stand on it with them till it's captured.")
        Msn_GcCaptureRift($l_i_Next)
        Msn_GcMoveTo($MSN_GC_ALTAR_X, $MSN_GC_ALTAR_Y, "altar")
    WEnd
    $g_b_Vanquisher_TransitOnly = False
    $g_b_MsnGcChasing = False
    Msn_GcUnflagHeroes()
    If Not $l_b_Done Then Return False

    Msn_Log("All three rifts captured.")
    Local $l_h_End = TimerInit()
    While Map_GetMapID() = $MSN_GC_MAP And Map_GetInstanceInfo("IsExplorable") And TimerDiff($l_h_End) < 60000
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        Sleep(1000)
    WEnd
    Return True
EndFunc

; After a reconnect: the count is known but not which rifts, so all count as open and hero flags come down.
Func Msn_GcCarryOn()
    $g_i_MsnGcCount = Msn_GcCapturedCount()
    $g_b_MsnGcRiftsUnknown = $g_i_MsnGcCount > 0
    Msn_GcUnflagHeroes()
    Msn_Log("Carrying on with " & $g_i_MsnGcCount & " of 3 rifts captured (which ones can't be read) — holding the altar for the next Blasphemy.")
EndFunc

; Not AggroMoveTo: it can't break off for the Blasphemy. No Pathfinder: map 435 is also the outpost and its
; paths are wrong here; the court is open ground.
Func Msn_GcMoveTo($a_f_X, $a_f_Y, $a_s_Label)
    Msn_GcWalk($a_f_X, $a_f_Y, $a_s_Label)
EndFunc

; Walks without fighting (fighting on the way drags the party off the path). False if it broke off.
Func Msn_GcWalk($a_f_X, $a_f_Y, $a_s_Label)
    Local $l_h_Walk = TimerInit()
    CurrentAction("Moving to " & $a_s_Label)
    While TimerDiff($l_h_Walk) < 60000
        If Msn_GcBreakOff() Then Return False
        If $g_b_MsnGcChasing And Msn_GcBlasphemy() = 0 Then Return False ; it died on the way
        If Agent_GetDistanceToXY($a_f_X, $a_f_Y) < 250 Then Return True
        Move($a_f_X, $a_f_Y)
        Sleep(250)
    WEnd
    Return True
EndFunc

; One turn of holding a spot: return to it, fight foes near it, or wait. $a_i_Near: how near counts as on it
Func Msn_GcHold($a_f_X, $a_f_Y, $a_s_Label, $a_i_Near = 400)
    If Agent_GetDistanceToXY($a_f_X, $a_f_Y) > $a_i_Near Then
        If Agent_GetDistanceToXY($a_f_X, $a_f_Y) > 400 Then
            Msn_GcMoveTo($a_f_X, $a_f_Y, $a_s_Label)
        Else
            Move($a_f_X, $a_f_Y, 0)
            Sleep(250)
        EndIf
    ElseIf Msn_FoesNear($a_f_X, $a_f_Y, $MSN_GC_HOLD_RANGE) > 0 Then
        Msn_GcFight($a_f_X, $a_f_Y, $a_s_Label)
    Else
        Sleep(400)
    EndIf
EndFunc

; Fights the Blasphemy until dead, re-reading its position each step (it moves).
Func Msn_GcChase($a_i_Blasphemy)
    $g_b_MsnGcChasing = True
    CurrentAction("Moving to Blasphemy")
    Local $l_h_Chase = TimerInit()
    Local $l_f_LastX = Agent_GetAgentInfo($a_i_Blasphemy, "X"), $l_f_LastY = Agent_GetAgentInfo($a_i_Blasphemy, "Y")
    While TimerDiff($l_h_Chase) < 120000
        If Msn_GcBreakOff() Then ExitLoop
        $a_i_Blasphemy = Msn_GcBlasphemy()
        If $a_i_Blasphemy = 0 Then
            Msn_Log("The Blasphemy is dead.")
            Msn_GcKillEnergies($l_f_LastX, $l_f_LastY)
            ExitLoop
        EndIf
        Local $l_f_X = Agent_GetAgentInfo($a_i_Blasphemy, "X"), $l_f_Y = Agent_GetAgentInfo($a_i_Blasphemy, "Y")
        $l_f_LastX = $l_f_X
        $l_f_LastY = $l_f_Y
        If Agent_GetDistanceToXY($l_f_X, $l_f_Y) > 1000 Then
            Move($l_f_X, $l_f_Y)
            Sleep(250)
            ContinueLoop
        EndIf
        Agent_ChangeTarget($a_i_Blasphemy)
        CallTarget($a_i_Blasphemy)
        Agent_Attack($a_i_Blasphemy)
        Msn_GcFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), "Blasphemy")
    WEnd
    $g_b_MsnGcChasing = False
EndFunc

; Kills the rift's guards from short of it on the altar side. False if the Blasphemy showed up or we died.
Func Msn_GcClearRift($a_i_Rift)
    Local $l_f_X = $g_a_MsnGcRifts[$a_i_Rift][1], $l_f_Y = $g_a_MsnGcRifts[$a_i_Rift][2]
    Local $l_s_Label = $g_a_MsnGcRifts[$a_i_Rift][0] & " rift"
    Local $l_f_DX = $MSN_GC_ALTAR_X - $l_f_X, $l_f_DY = $MSN_GC_ALTAR_Y - $l_f_Y
    Local $l_f_Len = Sqrt($l_f_DX ^ 2 + $l_f_DY ^ 2)
    Local $l_f_SX = $l_f_X + $l_f_DX / $l_f_Len * $MSN_GC_RIFT_STAND, $l_f_SY = $l_f_Y + $l_f_DY / $l_f_Len * $MSN_GC_RIFT_STAND
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 180000
        If Msn_GcBreakOff() Then Return False
        If Msn_FoesNear($l_f_X, $l_f_Y, $MSN_GC_RIFT_CLEAR) = 0 Then Return True
        Msn_MissionConsumables()
        If Agent_GetDistanceToXY($l_f_SX, $l_f_SY) > 300 And Agent_GetDistanceToXY($l_f_X, $l_f_Y) > $MSN_GC_RIFT_STAND Then
            Msn_GcWalk($l_f_SX, $l_f_SY, $l_s_Label)
        ElseIf GetNumberOfFoesInRangeOfAgent(-2, $MSN_GC_HOLD_RANGE) = 0 Then
            ; Remaining guards out of reach: step toward the rift
            Move($l_f_X, $l_f_Y)
            Sleep(500)
        Else
            Msn_GcFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $l_s_Label)
            Sleep(250)
        EndIf
    WEnd
    Return False
EndFunc

; Stands on the rift with the flagged heroes till captured (each ally on it speeds capture). Up to
; $MSN_GC_CAPTURE_MS; the Blasphemy breaks it off (heroes stay).
Func Msn_GcCaptureRift($a_i_Rift)
    Local $l_f_X = $g_a_MsnGcRifts[$a_i_Rift][1], $l_f_Y = $g_a_MsnGcRifts[$a_i_Rift][2]
    Local $l_s_Label = $g_a_MsnGcRifts[$a_i_Rift][0] & " rift"
    CurrentAction("Capturing the " & $l_s_Label)
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $MSN_GC_CAPTURE_MS
        If Msn_GcBreakOff() Then Return False
        If $g_i_MsnGcHolding <> $a_i_Rift Then Return True ; captured
        If Msn_FoesNear($l_f_X, $l_f_Y, $MSN_GC_HOLD_RANGE) > 0 Then
            Msn_GcFight($l_f_X, $l_f_Y, $l_s_Label)
        ElseIf Agent_GetDistanceToXY($l_f_X, $l_f_Y) > $MSN_GC_ON_RIFT Then
            Move($l_f_X, $l_f_Y, 0)
            Sleep(250)
        Else
            Sleep(300)
        EndIf
    WEnd
    Msn_Log("The " & $l_s_Label & " hasn't counted in " & Round($MSN_GC_CAPTURE_MS / 1000) & " s — the heroes stay on it, back to the altar.")
    Return False
EndFunc

; Kills the Unbound Energies where the Blasphemy fell; they spawn a moment after it dies, so wait up to 5 s.
Func Msn_GcKillEnergies($a_f_X, $a_f_Y)
    Local $l_h_Wait = TimerInit()
    While Msn_GcNearestEnergy($a_f_X, $a_f_Y) = 0 And TimerDiff($l_h_Wait) < 5000
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return
        Sleep(250)
    WEnd
    If Msn_GcNearestEnergy($a_f_X, $a_f_Y) = 0 Then
        Msn_Log("No Unbound Energies seen where it fell.")
        Return
    EndIf
    Msn_Log("Killing the Unbound Energies.")
    Local $l_h_Fight = TimerInit()
    While TimerDiff($l_h_Fight) < 60000
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return
        Local $l_i_Energy = Msn_GcNearestEnergy($a_f_X, $a_f_Y)
        If $l_i_Energy = 0 Then
            Msn_Log("Unbound Energies dead after " & Round(TimerDiff($l_h_Fight) / 1000) & " s.")
            Return
        EndIf
        If Agent_GetDistance($l_i_Energy) > 1000 Then
            Move(Agent_GetAgentInfo($l_i_Energy, "X"), Agent_GetAgentInfo($l_i_Energy, "Y"))
        Else
            Agent_ChangeTarget($l_i_Energy)
            CallTarget($l_i_Energy)
            Msn_GcFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), "Unbound Energy")
        EndIf
        Sleep(250)
    WEnd
EndFunc

; The living Unbound Energy nearest the spot, within 2000 of it, or 0
Func Msn_GcNearestEnergy($a_f_X, $a_f_Y)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Best = 0, $l_f_Best = 2000
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber") <> $g_a_MsnGcPriority[1] Then ContinueLoop
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        Local $l_f_Dist = ComputeDistance($a_f_X, $a_f_Y, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y"))
        If $l_f_Dist <= $l_f_Best Then
            $l_f_Best = $l_f_Dist
            $l_i_Best = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID")
        EndIf
    Next
    Return $l_i_Best
EndFunc

; Clears each hero's flag (Party_CancelAll alone leaves them)
Func Msn_GcUnflagHeroes()
    For $l_i_Hero = 1 To Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
        Party_CancelHero($l_i_Hero)
        Sleep(100)
    Next
    Party_CancelAll()
EndFunc

; Engine fight anchored to the spot (leash range+200; the default 500 drifts too far), breaks off for the Blasphemy.
Func Msn_GcFight($a_f_X, $a_f_Y, $a_s_Label, $a_i_Range = $MSN_GC_HOLD_RANGE)
    If Msn_MissionDown() Then Return
    CurrentAction("Fighting Group #:" & $a_s_Label)
    _Vanquisher_InitCombatAI()
    If Not $g_b_Vanquisher_CombatAIReady Then
        Sleep(500)
        Return
    EndIf
    $g_h_Vanquisher_FightTimer = TimerInit()
    $g_h_Vanquisher_FightProgress = 0
    $g_i_Vanquisher_FightRange = $a_i_Range
    UAI_UpdateAgentCache($a_i_Range)
    UAI_Fight($a_f_X, $a_f_Y, $a_i_Range, $a_i_Range + 200, $g_i_FinisherMode, False, $g_a_MsnGcPriority, False, "Msn_GcFightExit")
    _Vanquisher_BackToFightAnchor($a_i_Range, $a_f_X, $a_f_Y)
EndFunc

Func Msn_GcFightExit()
    If _Vanquisher_FightExitCallback() Then Return True
    Return Msn_GcBreakOff()
EndFunc

; On a capture, unflags the heroes (also checked mid-walk/fight). A rift can be lost again (Summon Torment); on a drop
; all count as open, else the next capture isn't seen.
Func Msn_GcCheckCaptures()
    Local $l_i_Now = Msn_GcCapturedCount()
    If $l_i_Now < $g_i_MsnGcCount Then
        Msn_Log("A rift's been lost again (" & $l_i_Now & " of 3 captured now).")
        For $l_i_Rift = 0 To 2
            $g_ab_MsnGcCaptured[$l_i_Rift] = False
        Next
        $g_i_MsnGcCount = $l_i_Now
        Return
    EndIf
    If $l_i_Now <= $g_i_MsnGcCount Then Return
    Local $l_i_Done = $g_i_MsnGcHolding >= 0 ? $g_i_MsnGcHolding : Msn_GcNearestRift(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), False)
    If $l_i_Done >= 0 Then $g_ab_MsnGcCaptured[$l_i_Done] = True
    $g_i_MsnGcCount = $l_i_Now
    Msn_Log("The " & ($l_i_Done >= 0 ? $g_a_MsnGcRifts[$l_i_Done][0] & " " : "") & "rift is captured (" & $g_i_MsnGcCount & " of 3).")
    If $g_i_MsnGcHolding >= 0 Then Msn_GcUnflagHeroes()
    $g_i_MsnGcHolding = -1
EndFunc

; Stop what we're doing: stopped, dead, or the Blasphemy is up and we aren't already after it
Func Msn_GcBreakOff()
    If Msn_ShouldStop() Or Msn_MissionDown() Then Return True
    Msn_GcCheckCaptures()
    Return Not $g_b_MsnGcChasing And Msn_GcBlasphemy() <> 0
EndFunc

; The first three heroes on the rift, a little apart
Func Msn_GcFlagHeroes($a_f_X, $a_f_Y)
    Local $l_a_Offsets[3][2] = [[0, 0], [120, 80], [-120, 80]]
    Local $l_i_Heroes = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
    For $l_i_Hero = 1 To ($l_i_Heroes < $MSN_GC_FLAG_HEROES ? $l_i_Heroes : $MSN_GC_FLAG_HEROES)
        Party_CommandHero($l_i_Hero, $a_f_X + $l_a_Offsets[$l_i_Hero - 1][0], $a_f_Y + $l_a_Offsets[$l_i_Hero - 1][1])
        Sleep(150)
    Next
EndFunc

; "N of 3 rifts captured" from the objectives. Encoded text: 0x8101 0x238B 0x9C45 0xFDB7 0xC89, then 0x101 0x100+N.
Global Const $MSN_GC_RIFTS_TEXT = 0x238B
Func Msn_GcCapturedCount()
    Local $l_p_List = World_GetWorldInfo("MissionObjectiveArray")
    Local $l_i_Size = World_GetWorldInfo("MissionObjectiveArraySize")
    If $l_p_List = 0 Then Return 0
    For $l_i_Idx = 0 To $l_i_Size - 1
        Local $l_p_Text = Memory_Read($l_p_List + $l_i_Idx * 0xC + 0x4, "ptr")
        If $l_p_Text = 0 Then ContinueLoop
        If Memory_Read($l_p_Text + 2, "ushort") <> $MSN_GC_RIFTS_TEXT Then ContinueLoop
        For $l_i_Word = 5 To 10
            If Memory_Read($l_p_Text + $l_i_Word * 2, "ushort") <> 0x101 Then ContinueLoop
            Local $l_i_N = Memory_Read($l_p_Text + ($l_i_Word + 1) * 2, "ushort") - 0x100
            If $l_i_N >= 0 And $l_i_N <= 3 Then Return $l_i_N
        Next
    Next
    Return 0
EndFunc

; Agent id of the Blasphemy while it's alive, or 0
Func Msn_GcBlasphemy()
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber") <> $MSN_GC_BLASPHEMY Then ContinueLoop
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        Return Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID")
    Next
    Return 0
EndFunc

; Rift nearest the spot (only ones not yet captured, if $a_b_Open), or -1
Func Msn_GcNearestRift($a_f_X, $a_f_Y, $a_b_Open)
    Local $l_i_Best = -1, $l_f_Best = 1e12
    For $l_i_Rift = 0 To 2
        If $a_b_Open And $g_ab_MsnGcCaptured[$l_i_Rift] Then ContinueLoop
        Local $l_f_Dist = ComputeDistance($a_f_X, $a_f_Y, $g_a_MsnGcRifts[$l_i_Rift][1], $g_a_MsnGcRifts[$l_i_Rift][2])
        If $l_f_Dist < $l_f_Best Then
            $l_f_Best = $l_f_Dist
            $l_i_Best = $l_i_Rift
        EndIf
    Next
    Return $l_i_Best
EndFunc
