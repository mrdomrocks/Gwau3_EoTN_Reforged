
; True when a foe can be walked to without a long way round (canyon/cliff foes can be in aggro range but not reachable)
; $a_b_Strict: for optional detours, the walk must stay close to the straight line. Without Pathfinder a detour is
; only to a foe on our own level: one on a bridge above or the ground below can't be told apart on the flat network.
Func _Vanquisher_FoeWalkable($a_p_Agent, $a_f_Dist, $a_b_Strict = False)
    If Not _Vanquisher_PathfinderReady() Then Return (Not $a_b_Strict) Or Agent_GetAgentInfo($a_p_Agent, "Plane") = Agent_GetAgentInfo(-2, "Plane")
    Local $l_a_Path = _Vanquisher_FindWalkPath(Agent_GetAgentInfo($a_p_Agent, "X"), Agent_GetAgentInfo($a_p_Agent, "Y"), _
            Agent_GetAgentInfo($a_p_Agent, "Plane"), Default, Default, True)
    If @error Or Not IsArray($l_a_Path) Or UBound($l_a_Path) = 0 Then Return False
    Local $l_f_Len = ComputeDistance(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $l_a_Path[0][0], $l_a_Path[0][1])
    For $l_i_Idx = 1 To UBound($l_a_Path) - 1
        $l_f_Len += ComputeDistance($l_a_Path[$l_i_Idx - 1][0], $l_a_Path[$l_i_Idx - 1][1], $l_a_Path[$l_i_Idx][0], $l_a_Path[$l_i_Idx][1])
    Next
    If $a_b_Strict Then Return $l_f_Len <= $VANQUISHER_DETOUR_MAX_STRETCH * $a_f_Dist + 500
    Return $l_f_Len <= 2 * $a_f_Dist + 1500
EndFunc

; Total health (fractions) of the living foes within $a_i_Range of the character. $a_b_Walkable: only the ones we can walk to
Func _Vanquisher_FoeHPInRange($a_i_Range, $a_b_Walkable = False)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
    Local $l_f_Total = 0
    For $l_i_Idx = 1 To $l_a_Agents[0]
        Local $l_p_Agent = $l_a_Agents[$l_i_Idx]
        If Not EnemyFilter($l_p_Agent) Then ContinueLoop
        Local $l_f_Dist = ComputeDistance($l_f_X, $l_f_Y, Agent_GetAgentInfo($l_p_Agent, "X"), Agent_GetAgentInfo($l_p_Agent, "Y"))
        If $l_f_Dist > $a_i_Range Then ContinueLoop
        If $a_b_Walkable And Not _Vanquisher_FoeWalkable($l_p_Agent, $l_f_Dist) Then ContinueLoop
        $l_f_Total += Agent_GetAgentInfo($l_p_Agent, "HP")
    Next
    Return $l_f_Total
EndFunc

; Past the normal fight length: True while walkable foes in range keep losing health (unwalkable ones excluded, or
; heroes' ranged chip damage keeps the fight going forever)
Func _Vanquisher_FightStillProgressing()
    If TimerDiff($g_h_Vanquisher_FightTimer) > $VANQUISHER_FIGHT_HARD_MAX_MS Then Return False
    If $g_h_Vanquisher_FightProgress <> 0 And TimerDiff($g_h_Vanquisher_FightProgress) < $VANQUISHER_FIGHT_PROGRESS_MS Then Return True
    Local $l_f_HP = _Vanquisher_FoeHPInRange($g_i_Vanquisher_FightRange, True)
    Local $l_b_First = ($g_h_Vanquisher_FightProgress = 0)
    Local $l_b_Progress = $l_f_HP > 0 And ($l_b_First Or $l_f_HP < $g_f_Vanquisher_FightFoeHP - 0.01)
    If $l_b_First And $l_f_HP > 0 Then CurrentAction("Long fight — carrying on while the foes are still losing health.")
    $g_f_Vanquisher_FightFoeHP = $l_f_HP
    $g_h_Vanquisher_FightProgress = TimerInit()
    Return $l_b_Progress
EndFunc

Func _Vanquisher_FightExitCallback()
    If $g_h_Vanquisher_FightTimer <> 0 And TimerDiff($g_h_Vanquisher_FightTimer) > $VANQUISHER_FIGHT_MAX_MS And Not _Vanquisher_FightStillProgressing() Then Return True
    If $DeadOnTheRun Or $g_b_Vanquisher_AbortRoute Or $g_b_Vanquisher_Paused Then Return True
    If $g_b_Vanquisher_HazeTripped Or _Vanquisher_HazeCheck() Then Return True ; the fight went into sulfur
    If Not $g_b_Vanquisher_TransitOnly And _Vanquisher_IsVanquishComplete() Then Return True
    If _Vanquisher_LeftRouteZone() Then Return True
    _Vanquisher_KeepOffPortals()
    Return False
EndFunc

; Living foes within $a_i_Range of the character that look engaged with the party: attacking or casting, or closer than
; at the last call ($a_a_Last keeps each foe's [id, distance] between calls)
Func _Vanquisher_EngagedFoeNear($a_i_Range, ByRef $a_a_Last)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return False
    Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
    Local $l_b_Engaged = False
    Local $l_a_Now[0][2]
    For $l_i_Idx = 1 To $l_a_Agents[0]
        Local $l_p_Agent = $l_a_Agents[$l_i_Idx]
        If Not EnemyFilter($l_p_Agent) Then ContinueLoop
        Local $l_f_Dist = ComputeDistance($l_f_X, $l_f_Y, Agent_GetAgentInfo($l_p_Agent, "X"), Agent_GetAgentInfo($l_p_Agent, "Y"))
        If $l_f_Dist > $a_i_Range Then ContinueLoop
        Local $l_i_ID = Agent_GetAgentInfo($l_p_Agent, "ID")
        If Agent_GetAgentInfo($l_p_Agent, "IsAttacking") Or Agent_GetAgentInfo($l_p_Agent, "IsCasting") Then $l_b_Engaged = True
        For $l_i_Prev = 0 To UBound($a_a_Last) - 1
            If $a_a_Last[$l_i_Prev][0] = $l_i_ID And $l_f_Dist < $a_a_Last[$l_i_Prev][1] - 75 Then $l_b_Engaged = True
        Next
        Local $l_i_N = UBound($l_a_Now)
        ReDim $l_a_Now[$l_i_N + 1][2]
        $l_a_Now[$l_i_N][0] = $l_i_ID
        $l_a_Now[$l_i_N][1] = $l_f_Dist
    Next
    $a_a_Last = $l_a_Now
    Return $l_b_Engaged
EndFunc

; After a fight, hold while aggro'd foes outside range are still engaged (casters hanging back, runners), so walking on
; doesn't drag them into the next group. True if the fight ended for good (dead, stopped, vanquish done).
; Fights stay anchored to $a_f_AnchorX/Y so chained fights can't drift away from the heroes.
Func _Vanquisher_HoldForEngagedFoes($a_i_AggroRange, $a_f_AnchorX, $a_f_AnchorY)
    Local $l_a_Last[0][2]
    _Vanquisher_EngagedFoeNear($VANQUISHER_ENGAGED_RANGE, $l_a_Last) ; distances to compare against
    Local $l_h_Hold = TimerInit(), $l_h_Quiet = TimerInit()
    Local $l_b_Logged = False
    While TimerDiff($l_h_Quiet) < $VANQUISHER_HOLD_QUIET_MS And TimerDiff($l_h_Hold) < $VANQUISHER_HOLD_MAX_MS
        If $DeadOnTheRun Or GetPartyDead() Or _Vanquisher_ShouldStop() Then Return True
        If Not $g_b_Vanquisher_TransitOnly And _Vanquisher_IsVanquishComplete() Then Return False
        Sleep(400)
        UAI_UpdateAgentCache($a_i_AggroRange)
        If UAI_CountEnemyInPartyAggroRange($a_i_AggroRange) <> 0 Then
            UAI_Fight($a_f_AnchorX, $a_f_AnchorY, $a_i_AggroRange, $a_i_AggroRange + $VANQUISHER_FIGHT_LEASH, $g_i_FinisherMode, False, 0, False, "_Vanquisher_FightExitCallback")
            If $g_b_Vanquisher_HazeTripped Then Return True
            _Vanquisher_BackToFightAnchor($a_i_AggroRange, $a_f_AnchorX, $a_f_AnchorY)
            UpdateVanquish()
            If Not $g_b_Vanquisher_TransitOnly And _Vanquisher_IsVanquishComplete() Then
                _Vanquisher_OnVanquishComplete(" (fight)")
                Return True
            EndIf
            _Vanquisher_EngagedFoeNear($VANQUISHER_ENGAGED_RANGE, $l_a_Last)
            $l_h_Quiet = TimerInit()
        ElseIf _Vanquisher_EngagedFoeNear($VANQUISHER_ENGAGED_RANGE, $l_a_Last) Then
            If Not $l_b_Logged Then CurrentAction("Foes from this fight are still coming — holding here so we don't pull the next group.")
            $l_b_Logged = True
            $l_h_Quiet = TimerInit()
        EndIf
    WEnd
    Return $g_b_Vanquisher_AbortRoute Or $g_b_Vanquisher_Paused
EndFunc

; Fight ran off its leash (the game pathed the long way to a foe): walk back to the anchor. Not when the heroes came
; along (walking back then just loops with the next fight).
Func _Vanquisher_BackToFightAnchor($a_i_AggroRange, $a_f_AnchorX, $a_f_AnchorY)
    If $DeadOnTheRun Or GetPartyDead() Or _Vanquisher_ShouldStop() Then Return
    Local $l_f_Dist = Agent_GetDistanceToXY($a_f_AnchorX, $a_f_AnchorY)
    If $l_f_Dist <= $a_i_AggroRange + $VANQUISHER_FIGHT_LEASH Then Return
    If _Vanquisher_HeroesWithUs() Then Return
    CurrentAction("The fight pulled us " & Round($l_f_Dist) & " from where it started — back to the party.")
    MoveTo($a_f_AnchorX, $a_f_AnchorY)
EndFunc

; At least half the living heroes within $VANQUISHER_PARTY_NEAR of us (no heroes: False, the anchor's the party)
Global Const $VANQUISHER_PARTY_NEAR = 1200
Func _Vanquisher_HeroesWithUs()
    Local $l_i_Alive = 0, $l_i_Near = 0
    For $l_i_Hero = 1 To Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
        Local $l_i_Agent = Party_GetMyPartyHeroInfo($l_i_Hero, "AgentID")
        If $l_i_Agent = 0 Or Agent_GetAgentInfo($l_i_Agent, "IsDead") Then ContinueLoop
        $l_i_Alive += 1
        If Agent_GetDistance($l_i_Agent) <= $VANQUISHER_PARTY_NEAR Then $l_i_Near += 1
    Next
    Return $l_i_Alive > 0 And $l_i_Near * 2 >= $l_i_Alive
EndFunc

Func _Vanquisher_JununduTryFeast()
    If Not _Vanquisher_IsInJunundu() Then Return False
    Local $l_p_Corpse = GetNearestCorpseToAgent(-2, $JUNUNDU_RANGE_FEAST, $GC_I_AGENT_TYPE_LIVING, 1, "CorpseFilter")
    If $l_p_Corpse = 0 Then Return False
    Local $l_i_CorpseID = _Vanquisher_AgentID($l_p_Corpse)
    If $l_i_CorpseID = 0 Then Return False
    Return _Vanquisher_JununduTryCast($JUNUNDU_SKILL_FEAST, $l_i_CorpseID)
EndFunc

Func _Vanquisher_JununduTryRanged($a_i_EnemyID)
    If _Vanquisher_JununduTryCast($JUNUNDU_SKILL_SIEGE, $a_i_EnemyID) Then Return True
    Return _Vanquisher_JununduTryCast($JUNUNDU_SKILL_SIEGE2, $a_i_EnemyID)
EndFunc

Func _Vanquisher_JununduTryMelee($a_i_EnemyID)
    ; Smash saved for the Sulfurous Wastes pillar
    If Not $g_b_Vanquisher_SaveSmash And _Vanquisher_JununduTryCast($JUNUNDU_SKILL_SMASH, $a_i_EnemyID) Then Return True
    If _Vanquisher_JununduTryCast($JUNUNDU_SKILL_BITE, $a_i_EnemyID) Then Return True
    Return _Vanquisher_JununduTryCast($JUNUNDU_SKILL_STRIKE, $a_i_EnemyID)
EndFunc

Func FightJunundu($a_i_AggroRange = $JUNUNDU_RANGE_AGGRO, $a_s_Label = "")
    CurrentAction("Fighting Junundu #:" & $a_s_Label)
    If GetPartyDead() Then Return

    $g_h_Vanquisher_FightTimer = TimerInit()
    $g_h_Vanquisher_FightProgress = 0
    $g_i_Vanquisher_FightRange = $a_i_AggroRange

    Do
        If _Vanquisher_FightExitCallback() Then ExitLoop
        If GetIsDead(-2) Then ExitLoop

        _Vanquisher_JununduTryWail()
        _Vanquisher_JununduTryFeast()

        If GetNumberOfFoesInRangeOfAgent(-2, $a_i_AggroRange) = 0 Then ExitLoop

        Local $l_p_Enemy = GetNearestEnemyToAgent(-2, $a_i_AggroRange)
        If $l_p_Enemy = 0 Then ExitLoop

        Local $l_i_EnemyID = _Vanquisher_AgentID($l_p_Enemy)
        If $l_i_EnemyID = 0 Then ExitLoop

        Local $l_f_Dist = GetDistance($l_p_Enemy, -2)
        Agent_ChangeTarget($l_i_EnemyID)

        ; Siege opens on a group as it's approached and fires again each time it recharges, before closing in;
        ; only while it's recharging does the wurm walk in to melee
        If $l_f_Dist > $JUNUNDU_RANGE_MELEE And $l_f_Dist <= $JUNUNDU_RANGE_SIEGE_MAX And _Vanquisher_JununduTryRanged($l_i_EnemyID) Then
            ; cast
        ElseIf $l_f_Dist <= $JUNUNDU_RANGE_MELEE Then
            _Vanquisher_JununduTryMelee($l_i_EnemyID)
        Else
            Agent_Attack($l_i_EnemyID)
            Move(Agent_GetAgentInfo($l_i_EnemyID, "X"), Agent_GetAgentInfo($l_i_EnemyID, "Y"), 100)
        EndIf

        Agent_Attack($l_i_EnemyID)
        RndSleep(250)
    Until GetNumberOfFoesInRangeOfAgent(-2, $a_i_AggroRange) = 0 Or _Vanquisher_FightExitCallback() Or GetIsDead(-2)

    UpdateVanquish()
    If Not $g_b_Vanquisher_TransitOnly And _Vanquisher_IsVanquishComplete() Then
        _Vanquisher_OnVanquishComplete(" (junundu fight)")
        Return
    EndIf
    If $g_b_Vanquisher_AbortRoute Or $g_b_Vanquisher_Paused Then Return

    CurrentAction("Junundu combat ended after: " & StringFormat("%d", TimerDiff($g_h_Vanquisher_FightTimer) / 1000) & "s")
    PingSleep(3000)
    CurrentAction("Picking up items")
    PickUpLoot()
EndFunc   ;==>FightJunundu

Func Fight($a_i_AggroRange, $a_s_Label = "")
    Team_WurmCheck() ; in a wurm, every hero on Fight; out of it, back on their own (Missions/Teams.au3)
    Team_DrinkForBar() ; a drink first when the bar has a drunk skill (Missions/Teams.au3)
    If _Vanquisher_IsInJunundu() Then
        FightJunundu($a_i_AggroRange, $a_s_Label)
        Return
    EndIf

    CurrentAction("Fighting Group #:" & $a_s_Label)
    If GetPartyDead() Then Return

    _Vanquisher_InitCombatAI()
    If Not $g_b_Vanquisher_CombatAIReady Then
        Sleep(500)
        _Vanquisher_InitCombatAI()
    EndIf
    If Not $g_b_Vanquisher_CombatAIReady Then
        CurrentAction("Combat AI not ready — need Hard Mode explorable zone with cached skill bar.")
        Return
    EndIf

    $g_h_Vanquisher_FightTimer = TimerInit()
    $g_h_Vanquisher_FightProgress = 0
    $g_i_Vanquisher_FightRange = $a_i_AggroRange
    Local $l_f_AnchorX = Agent_GetAgentInfo(-2, "X")
    Local $l_f_AnchorY = Agent_GetAgentInfo(-2, "Y")

    UAI_UpdateAgentCache($a_i_AggroRange)
    UAI_Fight($l_f_AnchorX, $l_f_AnchorY, $a_i_AggroRange, $a_i_AggroRange + $VANQUISHER_FIGHT_LEASH, $g_i_FinisherMode, False, 0, False, "_Vanquisher_FightExitCallback")
    If $g_b_Vanquisher_HazeTripped Then Return ; backed out of sulfur: the route decides how to go on
    _Vanquisher_BackToFightAnchor($a_i_AggroRange, $l_f_AnchorX, $l_f_AnchorY)

    UpdateVanquish()
    If Not $g_b_Vanquisher_TransitOnly And _Vanquisher_IsVanquishComplete() Then
        _Vanquisher_OnVanquishComplete(" (fight)")
        Return
    EndIf
    ; Paused mid-fight: no looting
    If $g_b_Vanquisher_AbortRoute Or $g_b_Vanquisher_Paused Then Return
    If _Vanquisher_HoldForEngagedFoes($a_i_AggroRange, $l_f_AnchorX, $l_f_AnchorY) Then Return

    CurrentAction("Combat ended after: " & StringFormat("%d", TimerDiff($g_h_Vanquisher_FightTimer) / 1000) & "s")
    PingSleep(3000)
    CurrentAction("Picking up items")
    PickUpLoot()
EndFunc   ;==>Fight
