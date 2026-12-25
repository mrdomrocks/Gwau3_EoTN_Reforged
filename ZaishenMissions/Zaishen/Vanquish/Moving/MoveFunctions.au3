Global Const $CHECK_INTERVAL = 1500
Global Const $REWARD_WAIT_TIME = 1800000 ; 30 minuti
Global $ActionCounter = 0
Global $BlockCount = 20
Global $RangeLimit = 1450

; All maps use these route helpers — vanquish complete / abort is handled here globally.
Func _Vanquisher_ExitRouteIfDone($a_s_Phase = "")
    If _Vanquisher_ShouldStop() Then Return True
    If _Vanquisher_IsVanquishComplete() Then
        _Vanquisher_OnVanquishComplete($a_s_Phase)
        Return True
    EndIf
    Return False
EndFunc

; Move through path with combat; last point is a portal (AggroMoveTo then Move + WaitForLoad).
Func _Vanquisher_RunAggroPortalPath($a_a_Points, $a_i_AggroRange = 1450, $a_s_Label = "", $a_i_StartIdx = 0)
    Local $l_i_Count = UBound($a_a_Points)
    If $l_i_Count < 1 Then Return
    Local $l_i_Last = $l_i_Count - 1
    Local $l_i_MapStart = GetMapID()
    Local $l_f_FromX = Agent_GetAgentInfo(-2, "X"), $l_f_FromY = Agent_GetAgentInfo(-2, "Y") ; where the walk set off
    For $l_i_Idx = $a_i_StartIdx To $l_i_Last - 1
        If _Vanquisher_ShouldStop() Then Return
        If GetMapID() <> $l_i_MapStart Then Return ; already through the portal (e.g. walked while paused)
        AggroMoveTo($a_a_Points[$l_i_Idx][0], $a_a_Points[$l_i_Idx][1], $a_s_Label & ($l_i_Idx + 1), $a_i_AggroRange)
    Next
    If _Vanquisher_ShouldStop() Or GetMapID() <> $l_i_MapStart Then Return
    AggroMoveTo($a_a_Points[$l_i_Last][0], $a_a_Points[$l_i_Last][1], $a_s_Label & " portal", $a_i_AggroRange)
    If GetMapID() <> $l_i_MapStart Then Return
    Local $l_i_MapBefore = GetMapID()
    ; The portal point can sit short of the portal: if no load starts, push on in the path's heading, further each
    ; time. A one-point path's heading is from the start position to that point.
    Local $l_f_DX = 0, $l_f_DY = 0
    If $l_i_Last > 0 Then
        $l_f_DX = $a_a_Points[$l_i_Last][0] - $a_a_Points[$l_i_Last - 1][0]
        $l_f_DY = $a_a_Points[$l_i_Last][1] - $a_a_Points[$l_i_Last - 1][1]
    Else
        $l_f_DX = $a_a_Points[0][0] - $l_f_FromX
        $l_f_DY = $a_a_Points[0][1] - $l_f_FromY
    EndIf
    Local $l_f_Len = Sqrt($l_f_DX * $l_f_DX + $l_f_DY * $l_f_DY)
    If $l_f_Len > 50 Then
        $l_f_DX /= $l_f_Len
        $l_f_DY /= $l_f_Len
    Else
        $l_f_DX = 0
        $l_f_DY = 0
    EndIf
    For $l_i_Push = 0 To $VANQUISHER_PORTAL_PUSH_TRIES
        If $l_i_Push > 0 Then CurrentAction("No loading screen yet — walking " & ($l_i_Push * $VANQUISHER_PORTAL_PUSH_STEP) & " further into the portal.")
        Move($a_a_Points[$l_i_Last][0] + $l_f_DX * $l_i_Push * $VANQUISHER_PORTAL_PUSH_STEP, _
            $a_a_Points[$l_i_Last][1] + $l_f_DY * $l_i_Push * $VANQUISHER_PORTAL_PUSH_STEP, ($l_f_DX = 0 And $l_f_DY = 0) ? 300 : 0)
        If _Vanquisher_WaitForZoneChange($l_i_MapBefore, 3000) Then Return
        If _Vanquisher_ShouldStop() Or GetIsDead(-2) Then Return
    Next
    _Vanquisher_WalkIntoNearestPortal($a_a_Points[$l_i_Last][0], $a_a_Points[$l_i_Last][1], $a_i_AggroRange, $l_i_MapBefore)
EndFunc

; Walk through the map's real portal nearest the point (the point can sit off to one side). True once the zone changes.
Func _Vanquisher_WalkIntoNearestPortal($a_f_X, $a_f_Y, $a_i_AggroRange, $a_i_MapBefore)
    Local $l_a_Centre = Map_GetNearestTravelPortal($a_f_X, $a_f_Y, 0)
    If Not IsArray($l_a_Centre) Then Return False
    Local $l_f_Off = ComputeDistance($a_f_X, $a_f_Y, $l_a_Centre[0], $l_a_Centre[1])
    If $l_f_Off > $VANQUISHER_PORTAL_SNAP_RANGE Then Return False
    CurrentAction("No loading screen — the map's portal is " & Round($l_f_Off) & " from the path's end, walking into it.")
    AggroMoveTo($l_a_Centre[0], $l_a_Centre[1], " portal (map)", $a_i_AggroRange)
    If GetMapID() <> $a_i_MapBefore Then Return True
    If _Vanquisher_ShouldStop() Or GetIsDead(-2) Then Return False
    ; Through it: the far side as seen from where we stand now
    Local $l_a_Through = Map_GetNearestTravelPortal(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $VANQUISHER_PORTAL_THROUGH)
    If IsArray($l_a_Through) Then Move($l_a_Through[0], $l_a_Through[1], 0)
    Return _Vanquisher_WaitForZoneChange($a_i_MapBefore, 4000)
EndFunc

; A route pass is starting: remember the zone and where its portals are (props don't move, so read them once)
Func _Vanquisher_RouteZoneStart()
    $g_i_Vanquisher_RouteMap = GetMapID()
    $g_i_Vanquisher_DetourRange = Number(IniRead($VANQUISHER_CHAR_INI_LOCAL, "Route", "DetourRange", $VANQUISHER_DETOUR_RANGE))
    ; New instance: drop the old last-seen spots
    If $g_i_Vanquisher_LastSeenMap <> $g_i_Vanquisher_RouteMap Or GetFoesKilled() = 0 Then
        ReDim $g_a_Vanquisher_LastSeen[0][3]
        $g_i_Vanquisher_LastSeenMap = $g_i_Vanquisher_RouteMap
    EndIf
    ReDim $g_a_Vanquisher_RoutePortals[0][2]
    Local $l_a_Props = Map_GetPropArray()
    If Not IsArray($l_a_Props) Then Return
    For $l_i_Idx = 1 To $l_a_Props[0]
        If Not Map_IsTravelPortal($l_a_Props[$l_i_Idx]) Then ContinueLoop
        Local $l_i_N = UBound($g_a_Vanquisher_RoutePortals)
        ReDim $g_a_Vanquisher_RoutePortals[$l_i_N + 1][2]
        $g_a_Vanquisher_RoutePortals[$l_i_N][0] = Memory_Read($l_a_Props[$l_i_Idx] + 0x20, "float")
        $g_a_Vanquisher_RoutePortals[$l_i_N][1] = Memory_Read($l_a_Props[$l_i_Idx] + 0x24, "float")
    Next
EndFunc

; Walked out of the zone mid-vanquish: the vanquish is lost, so stop the route (the next run starts over).
Func _Vanquisher_LeftRouteZone()
    If $g_i_Vanquisher_RouteMap = 0 Or $g_b_Vanquisher_TransitOnly Then Return False
    Local $l_i_Map = GetMapID()
    If $l_i_Map = $g_i_Vanquisher_RouteMap Or $l_i_Map = 0 Then Return False
    If Map_GetInstanceInfo("IsLoading") Then Return False
    CurrentAction("Walked out of the zone mid-vanquish (now on map " & $l_i_Map & ") — that vanquish is lost, starting it again.")
    $g_i_Vanquisher_RouteMap = 0
    $g_b_Vanquisher_AbortRoute = True
    Return True
EndFunc

; Index of a route-zone portal within $VANQUISHER_PORTAL_AVOID of the point, or -1
Func _Vanquisher_NearRoutePortal($a_f_X, $a_f_Y)
    If $g_i_Vanquisher_RouteMap = 0 Or $g_b_Vanquisher_TransitOnly Then Return -1
    For $l_i_Idx = 0 To UBound($g_a_Vanquisher_RoutePortals) - 1
        If ComputeDistance($a_f_X, $a_f_Y, $g_a_Vanquisher_RoutePortals[$l_i_Idx][0], $g_a_Vanquisher_RoutePortals[$l_i_Idx][1]) < $VANQUISHER_PORTAL_AVOID Then Return $l_i_Idx
    Next
    Return -1
EndFunc

; Fighting by a portal can carry us through it: called during fights, steps back when too close.
Func _Vanquisher_KeepOffPortals()
    If TimerDiff($g_h_Vanquisher_PortalCheck) < 250 Then Return False
    $g_h_Vanquisher_PortalCheck = TimerInit()
    If GetMapID() <> $g_i_Vanquisher_RouteMap Then Return False
    Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
    Local $l_i_Portal = _Vanquisher_NearRoutePortal($l_f_X, $l_f_Y)
    If $l_i_Portal < 0 Then Return False
    Local $l_f_PX = $g_a_Vanquisher_RoutePortals[$l_i_Portal][0], $l_f_PY = $g_a_Vanquisher_RoutePortals[$l_i_Portal][1]
    Local $l_f_Dist = ComputeDistance($l_f_X, $l_f_Y, $l_f_PX, $l_f_PY)
    If $l_f_Dist < 1 Then Return False
    Static $s_h_Logged = 0
    If $s_h_Logged = 0 Or TimerDiff($s_h_Logged) > 15000 Then
        CurrentAction("Fighting " & Round($l_f_Dist) & " from a zone portal — stepping back so we don't walk out of the zone.")
        $s_h_Logged = TimerInit()
    EndIf
    Local $l_f_K = $VANQUISHER_PORTAL_BACKOFF / $l_f_Dist
    MoveTo($l_f_PX + ($l_f_X - $l_f_PX) * $l_f_K, $l_f_PY + ($l_f_Y - $l_f_PY) * $l_f_K, 0)
    Return True
EndFunc

; True once the map changes or a load starts (and has finished) within $a_i_MaxMs
; Outpost exit walk that stopped short (no load): walk into the nearest real portal. A load that's only starting
; counts as gone through: walking on into it carries the order over and out the far side's portal.
Func _Vanquisher_OutpostIntoNearestPortal($a_i_Outpost)
    If _Vanquisher_WaitForZoneChange($a_i_Outpost, 3000) Then Return True
    Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
    Local $l_a_Centre = Map_GetNearestTravelPortal($l_f_X, $l_f_Y, 0)
    If Not IsArray($l_a_Centre) Then Return False
    Local $l_f_Off = ComputeDistance($l_f_X, $l_f_Y, $l_a_Centre[0], $l_a_Centre[1])
    If $l_f_Off > $VANQUISHER_PORTAL_SNAP_RANGE Then Return False
    CurrentAction("Still in the outpost — its portal is " & Round($l_f_Off) & " from where the exit walk ended, walking into it.")
    MoveTo($l_a_Centre[0], $l_a_Centre[1], 0)
    If _Vanquisher_WaitForZoneChange($a_i_Outpost, 1000) Then Return True
    If _Vanquisher_ShouldStop() Then Return False
    Local $l_a_Through = Map_GetNearestTravelPortal(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $VANQUISHER_PORTAL_THROUGH)
    If IsArray($l_a_Through) Then Move($l_a_Through[0], $l_a_Through[1], 0)
    Return _Vanquisher_WaitForZoneChange($a_i_Outpost, 4000)
EndFunc

Func _Vanquisher_WaitForZoneChange($a_i_MapBefore, $a_i_MaxMs)
    Local $l_h_Timer = TimerInit()
    While TimerDiff($l_h_Timer) < $a_i_MaxMs
        If GetMapID() <> $a_i_MapBefore Or Map_GetInstanceInfo("IsLoading") Then
            WaitForLoad()
            ; WaitForLoad gives up after a few seconds: a slow load's waited out here, so nothing's ordered mid-load
            Local $l_h_Load = TimerInit()
            While (Map_GetInstanceInfo("IsLoading") Or Agent_GetAgentPtr(-2) = 0) And TimerDiff($l_h_Load) < 30000
                Sleep(250)
            WEnd
            If GetMapID() <> $a_i_MapBefore Then _Vanquisher_StopCarriedMove()
            Return True
        EndIf
        Sleep(200)
    WEnd
    Return False
EndFunc

; Just through a portal: the walk order carries over the load and the spawn sits by the portal back, so stand still.
Func _Vanquisher_StopCarriedMove()
    If Map_GetInstanceInfo("IsOutpost") Then Return
    Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
    Map_Move($l_f_X, $l_f_Y, 0)
    Sleep(300)
    Map_Move(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), 0)
EndFunc

; Caravans enter by another portal than the route's: Pathfinder leads (fighting) to the route start if it's far.
; False when far and Pathfinder has no way there (e.g. its map of The Scar is split in two)
Func _Vanquisher_WalkToRouteStart($a_f_X, $a_f_Y, $a_i_AggroRange)
    Local $l_f_Dist = ComputeDistance(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $a_f_X, $a_f_Y)
    If $l_f_Dist <= $VANQUISHER_ROUTE_START_RANGE Then Return True
    Local $l_a_Path = _Vanquisher_CaravanAutoPath($a_f_X, $a_f_Y)
    If Not IsArray($l_a_Path) Then Return Not _Vanquisher_PathfinderReady()
    CurrentAction("Route starts " & Round($l_f_Dist) & " away — following a path there (" & UBound($l_a_Path) & " points).")
    For $l_i_Idx = 0 To UBound($l_a_Path) - 1
        If $DeadOnTheRun Or _Vanquisher_ShouldStop() Then Return True
        AggroMoveTo($l_a_Path[$l_i_Idx][0], $l_a_Path[$l_i_Idx][1], "to route start " & ($l_i_Idx + 1), $a_i_AggroRange)
        If $g_b_Vanquisher_HazeTripped Then Return True
    Next
    Return True
EndFunc

; After a wipe at waypoint $a_i_DiedAt: the second there in a row, with morale still under $VANQUISHER_DP_MIN_MORALE
; (death penalty items used up or off), doesn't go straight back to the group that did it. The route carries on from
; the next waypoint instead (Pathfinder leads there): kills further on win morale back, and the other pass or the
; leftover sweep comes back for that group. Returns the waypoint to carry on from, or -1 to go back as usual.
Func _Vanquisher_RewipeSkip(ByRef $a_a_Waypoints, $a_i_DiedAt, ByRef $a_i_WipeAt, ByRef $a_i_WipeCount, $a_b_Forward)
    If $a_i_DiedAt = $a_i_WipeAt Then
        $a_i_WipeCount += 1
    Else
        $a_i_WipeAt = $a_i_DiedAt
        $a_i_WipeCount = 1
    EndIf
    If $a_i_WipeCount < 2 Then Return -1
    Local $l_i_Morale = Party_GetMoraleInfo(-2, "Morale")
    If $l_i_Morale >= $VANQUISHER_DP_MIN_MORALE Then Return -1
    Local $l_i_Next = $a_b_Forward ? $a_i_DiedAt + 1 : $a_i_DiedAt - 1
    If $l_i_Next < 0 Or $l_i_Next > UBound($a_a_Waypoints) - 1 Then Return -1
    CurrentAction("Wiped " & $a_i_WipeCount & " times in a row at waypoint " & ($a_i_DiedAt + 1) & ", morale " & $l_i_Morale & _
            "% — not going straight back: on from waypoint " & ($l_i_Next + 1) & " to win morale back, that group comes later.")
    _Vanquisher_WalkToRouteStart($a_a_Waypoints[$l_i_Next][0], $a_a_Waypoints[$l_i_Next][1], $a_a_Waypoints[$l_i_Next][3])
    Return $l_i_Next
EndFunc

; After a wipe at waypoint $a_i_DiedAt: counts it against the spot (waypoints within $VANQUISHER_WIPE_SPOT_RANGE,
; both passes, the whole zone). The $VANQUISHER_MAX_WIPES_AT_SPOT-th there gives the vanquish up
; ($g_s_Vanquisher_LockedGate, as a locked gate): death penalty removers keep morale up, so it could wipe there forever.
Func _Vanquisher_WipeCapReached(ByRef $a_a_Waypoints, $a_i_DiedAt)
    Local $l_f_X = $a_a_Waypoints[$a_i_DiedAt][0], $l_f_Y = $a_a_Waypoints[$a_i_DiedAt][1]
    Local $l_i_Spot = -1
    For $l_i_Idx = 0 To UBound($g_a_Vanquisher_WipeSpots) - 1
        If ComputeDistance($l_f_X, $l_f_Y, $g_a_Vanquisher_WipeSpots[$l_i_Idx][0], $g_a_Vanquisher_WipeSpots[$l_i_Idx][1]) > $VANQUISHER_WIPE_SPOT_RANGE Then ContinueLoop
        $l_i_Spot = $l_i_Idx
        ExitLoop
    Next
    If $l_i_Spot < 0 Then
        $l_i_Spot = UBound($g_a_Vanquisher_WipeSpots)
        ReDim $g_a_Vanquisher_WipeSpots[$l_i_Spot + 1][3]
        $g_a_Vanquisher_WipeSpots[$l_i_Spot][0] = $l_f_X
        $g_a_Vanquisher_WipeSpots[$l_i_Spot][1] = $l_f_Y
        $g_a_Vanquisher_WipeSpots[$l_i_Spot][2] = 0
    EndIf
    $g_a_Vanquisher_WipeSpots[$l_i_Spot][2] += 1
    If $g_a_Vanquisher_WipeSpots[$l_i_Spot][2] < $VANQUISHER_MAX_WIPES_AT_SPOT Then Return False
    CurrentAction("Wiped " & $VANQUISHER_MAX_WIPES_AT_SPOT & " times at the same spot (waypoint " & ($a_i_DiedAt + 1) & _
            ") — giving up this vanquish. Bring consumables or a bigger party.")
    $g_s_Vanquisher_LockedGate = "wiped " & $VANQUISHER_MAX_WIPES_AT_SPOT & " times at the same spot"
    $g_b_Vanquisher_AbortRoute = True
    Return True
EndFunc

; After a wipe: resume from the waypoint nearest the party (Pathfinder leads there). Returns its index.
; $a_b_Forward: forward pass; past a Wurm Spoor the party is on foot, so resume from the spoor.
; $a_i_DiedAt: wipe waypoint; a shrine further along the route must not skip the waypoints in between.
Func _Vanquisher_RouteResumeIndex(ByRef $a_a_Waypoints, $a_b_Forward = False, $a_i_DiedAt = -1)
    Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
    Local $l_i_Best = 0, $l_f_Best = 1e12
    For $l_i_Idx = 0 To UBound($a_a_Waypoints) - 1
        Local $l_f_Dist = ComputeDistance($l_f_X, $l_f_Y, $a_a_Waypoints[$l_i_Idx][0], $a_a_Waypoints[$l_i_Idx][1])
        If $l_f_Dist < $l_f_Best Then
            $l_f_Best = $l_f_Dist
            $l_i_Best = $l_i_Idx
        EndIf
    Next
    If $a_i_DiedAt >= 0 And ($a_b_Forward ? $l_i_Best > $a_i_DiedAt : $l_i_Best < $a_i_DiedAt) Then
        CurrentAction("Respawned past where we wiped — walking back to waypoint " & ($a_i_DiedAt + 1) & " so the route in between isn't skipped.")
        $l_i_Best = $a_i_DiedAt
    ElseIf $a_i_DiedAt >= 0 And $l_i_Best <> $a_i_DiedAt And Not _Vanquisher_RouteHasWormSpoor($a_a_Waypoints) _
            And _Vanquisher_PathfinderReady() Then
        ; Respawned behind the wipe: waypoints between are cleared, so go straight back (fighting). Not on wurm routes.
        CurrentAction("Respawned back by waypoint " & ($l_i_Best + 1) & " — that stretch is cleared, so heading straight back to waypoint " & ($a_i_DiedAt + 1) & " where we wiped.")
        If _Vanquisher_WalkToRouteStart($a_a_Waypoints[$a_i_DiedAt][0], $a_a_Waypoints[$a_i_DiedAt][1], $a_a_Waypoints[$a_i_DiedAt][3]) Then Return $a_i_DiedAt
        CurrentAction("No path straight back — walking the route from waypoint " & ($l_i_Best + 1) & " instead.")
    EndIf
    If $a_b_Forward And Not _Vanquisher_IsInJunundu() Then
        For $l_i_Idx = $l_i_Best To 0 Step -1
            If Not _Vanquisher_IsWormSpoorWaypoint($a_a_Waypoints[$l_i_Idx][2]) Then ContinueLoop
            If $l_i_Idx < $l_i_Best Then CurrentAction("Lost the Junundu — going back to the Wurm Spoor at waypoint " & ($l_i_Idx + 1) & " first.")
            $l_i_Best = $l_i_Idx
            ExitLoop
        Next
    EndIf
    If Not $a_b_Forward And Not _Vanquisher_IsInJunundu() Then Return _Vanquisher_ReverseRemount($a_a_Waypoints, $l_i_Best)
    _Vanquisher_WalkToRouteStart($a_a_Waypoints[$l_i_Best][0], $a_a_Waypoints[$l_i_Best][1], $a_a_Waypoints[$l_i_Best][3])
    Return $l_i_Best
EndFunc

; Reverse pass after a wipe: waypoints past a Wurm Spoor are ridden, so remount at the spoor and ride back out
; (walking crosses sulfur). No wurm: carry on from the spoor.
Func _Vanquisher_ReverseRemount(ByRef $a_a_Waypoints, $a_i_Target)
    Local $l_i_Spoor = -1
    For $l_i_Idx = $a_i_Target To 0 Step -1
        If Not _Vanquisher_IsWormSpoorWaypoint($a_a_Waypoints[$l_i_Idx][2]) Then ContinueLoop
        $l_i_Spoor = $l_i_Idx
        ExitLoop
    Next
    If $l_i_Spoor < 0 Then
        _Vanquisher_WalkToRouteStart($a_a_Waypoints[$a_i_Target][0], $a_a_Waypoints[$a_i_Target][1], $a_a_Waypoints[$a_i_Target][3])
        Return $a_i_Target
    EndIf
    CurrentAction("Lost the Junundu — going back to the Wurm Spoor at waypoint " & ($l_i_Spoor + 1) & " before waypoint " & ($a_i_Target + 1) & ".")
    _Vanquisher_WalkToRouteStart($a_a_Waypoints[$l_i_Spoor][0], $a_a_Waypoints[$l_i_Spoor][1], $a_a_Waypoints[$l_i_Spoor][3])
    UseWormSpoor($a_a_Waypoints[$l_i_Spoor][0], $a_a_Waypoints[$l_i_Spoor][1])
    If Not _Vanquisher_IsInJunundu() Then
        CurrentAction("No Junundu — carrying on from the Wurm Spoor rather than walking that stretch on foot.")
        Return $l_i_Spoor
    EndIf
    ; The way the forward pass rode, not a Pathfinder path that may cut through ground a wurm can't take
    For $l_i_Idx = $l_i_Spoor + 1 To $a_i_Target - 1
        If _Vanquisher_ShouldStop() Or $DeadOnTheRun Or GetIsDead(-2) Then ExitLoop
        AggroMoveTo($a_a_Waypoints[$l_i_Idx][0], $a_a_Waypoints[$l_i_Idx][1], "back to " & ($a_i_Target + 1) & " ", $a_a_Waypoints[$l_i_Idx][3])
    Next
    Return $a_i_Target
EndFunc

Func _Vanquisher_IsWormSpoorWaypoint($a_s_Label)
    Return StringInStr(StringLower($a_s_Label), "usewormspoor") > 0
EndFunc

Func _Vanquisher_RouteHasWormSpoor(ByRef $a_a_Waypoints)
    For $l_i_Idx = 0 To UBound($a_a_Waypoints) - 1
        If _Vanquisher_IsWormSpoorWaypoint($a_a_Waypoints[$l_i_Idx][2]) Then Return True
    Next
    Return False
EndFunc

; The Sulfurous Wastes: a ledge pillar only Junundu Smash knocks down (needed to finish). Wait where the ledge foes
; hit us until Smash has adrenaline, then Smash under it. Label "JununduPillar:<wait x>:<wait y>" at the Smash spot.
Func _Vanquisher_IsPillarWaypoint($a_s_Label)
    Return StringLeft($a_s_Label, 13) = "JununduPillar"
EndFunc

Func _Vanquisher_JununduPillarSmash($a_s_Label, $a_f_X, $a_f_Y)
    If $g_b_Vanquisher_PillarDone Then Return True
    Local $l_a_Parts = StringSplit($a_s_Label, ":", 2)
    Local $l_f_WaitX = UBound($l_a_Parts) >= 3 ? Number($l_a_Parts[1]) : $a_f_X
    Local $l_f_WaitY = UBound($l_a_Parts) >= 3 ? Number($l_a_Parts[2]) : $a_f_Y
    For $l_i_Try = 1 To $VANQUISHER_PILLAR_TRIES
        If _Vanquisher_ShouldStop() Or $DeadOnTheRun Or GetIsDead(-2) Then Return False
        If Not _Vanquisher_IsInJunundu() Then
            CurrentAction("At the pillar without a Junundu — only Junundu Smash knocks it over, so the vanquish can't finish.")
            Return False
        EndIf
        CurrentAction("Pillar: waiting in the wurm at " & Round($l_f_WaitX) & "," & Round($l_f_WaitY) & " for Junundu Smash's adrenaline (try " & $l_i_Try & ").")
        MoveTo($l_f_WaitX, $l_f_WaitY, 0)
        Local $l_h_Wait = TimerInit()
        While Not _Vanquisher_JununduCanCastSkill($JUNUNDU_SKILL_SMASH) And TimerDiff($l_h_Wait) < $VANQUISHER_PILLAR_WAIT_MS
            If _Vanquisher_ShouldStop() Or $DeadOnTheRun Or GetIsDead(-2) Or Not _Vanquisher_IsInJunundu() Then ExitLoop
            ; Anything that comes down to us gets fought (Smash stays held); the ones up on the ledge just hit us
            If GetNearestEnemyToAgent(-2, $JUNUNDU_RANGE_MELEE, $GC_I_AGENT_TYPE_LIVING, 1, "_Vanquisher_ReachableFilter") <> 0 Then FightJunundu($JUNUNDU_RANGE_MELEE, "pillar")
            _Vanquisher_JununduTryWail()
            Sleep(500)
        WEnd
        If Not _Vanquisher_JununduCanCastSkill($JUNUNDU_SKILL_SMASH) Then
            CurrentAction("Pillar: no adrenaline for Junundu Smash after " & Round(TimerDiff($l_h_Wait) / 1000) & "s.")
            ContinueLoop
        EndIf
        MoveTo($a_f_X, $a_f_Y, 0)
        UseSkillEx(_Vanquisher_GetSkillSlotByID($JUNUNDU_SKILL_SMASH), -2)
        Sleep(2500)
        ; Its adrenaline spent: the Smash went off under the pillar
        If Not _Vanquisher_JununduCanCastSkill($JUNUNDU_SKILL_SMASH) Then
            $g_b_Vanquisher_PillarDone = True
            $g_b_Vanquisher_SaveSmash = False
            CurrentAction("Pillar: Junundu Smash used under it.")
            Return True
        EndIf
    Next
    CurrentAction("Pillar: couldn't use Junundu Smash under it after " & $VANQUISHER_PILLAR_TRIES & " tries — the vanquish can't finish without it.")
    Return False
EndFunc

Func UseWormSpoor($a_f_X = 0, $a_f_Y = 0)
    If _Vanquisher_ShouldStop() Then Return
    ; Already riding (the walk back past the spoor, or a second spoor on the way)
    If _Vanquisher_IsInJunundu() Then Return
    CurrentAction("Using Wurm Spoor")

    Local $l_f_X = $a_f_X
    Local $l_f_Y = $a_f_Y
    If $l_f_X = 0 And $l_f_Y = 0 Then
        $l_f_X = Agent_GetAgentInfo(-2, "X")
        $l_f_Y = Agent_GetAgentInfo(-2, "Y")
    EndIf

    MoveTo($l_f_X, $l_f_Y, 50, False)
    RndSleep(500)

    Local $l_p_Spoor = GetNearestWormSpoorToCoords($l_f_X, $l_f_Y, 1500)
    If $l_p_Spoor <> 0 Then
        Local $l_i_SpoorID = _Vanquisher_AgentID($l_p_Spoor)
        If $l_i_SpoorID <> 0 Then
            Agent_ChangeTarget($l_i_SpoorID)
            RndSleep(750)
            GoSignpost($l_i_SpoorID)
        EndIf
    Else
        TargetNearestItem()
        RndSleep(750)
        GoSignpost(-1)
    EndIf

    ; The wurm surfaces after a few seconds; its skill bar replaces ours once we're on it
    Local $l_h_Wait = TimerInit()
    While Not _Vanquisher_IsInJunundu() And TimerDiff($l_h_Wait) < 10000
        If _Vanquisher_ShouldStop() Then Return
        Sleep(250)
    WEnd
    If _Vanquisher_IsInJunundu() Then
        CurrentAction("Riding a Junundu.")
    Else
        CurrentAction("Wurm Spoor didn't give us a Junundu — carrying on on foot.")
    EndIf
EndFunc

; Sulfur tripwire, polled by every walk/fight/loot wait: only the Sulfurous Haze effect is visible, not the sulfur.
; True once it has backed us out (sets $g_b_Vanquisher_HazeTripped).
Func _Vanquisher_HazeCheck()
    If GetMapID() <> $g_i_Vanquisher_HazeTrailMap Then
        Local $l_a_Empty[0][2]
        $g_a_Vanquisher_HazeTrail = $l_a_Empty
        $g_i_Vanquisher_HazeTrailMap = GetMapID()
    EndIf
    Local $l_b_Hazed = Agent_GetAgentEffectInfo(-2, $GC_I_SKILL_ID_SULFUROUS_HAZE) <> 0
    ; A wurm stands in sulfur, so where it went is no way out on foot
    If _Vanquisher_IsInJunundu() Then
        Local $l_a_Clear[0][2]
        $g_a_Vanquisher_HazeTrail = $l_a_Clear
        Return False
    EndIf
    If Not $l_b_Hazed Then
        _Vanquisher_HazeTrailAdd()
        Return False
    EndIf
    If GetIsDead(-2) Then Return False
    _Vanquisher_HazeBackOut()
    $g_b_Vanquisher_HazeTripped = True
    Return True
EndFunc

Func _Vanquisher_HazeTrailAdd()
    Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
    Local $l_i_Count = UBound($g_a_Vanquisher_HazeTrail)
    If $l_i_Count > 0 And ComputeDistance($l_f_X, $l_f_Y, $g_a_Vanquisher_HazeTrail[$l_i_Count - 1][0], $g_a_Vanquisher_HazeTrail[$l_i_Count - 1][1]) < $VANQUISHER_HAZE_TRAIL_STEP Then Return
    If $l_i_Count >= $VANQUISHER_HAZE_TRAIL Then
        _ArrayDelete($g_a_Vanquisher_HazeTrail, 0)
        $l_i_Count -= 1
    EndIf
    ReDim $g_a_Vanquisher_HazeTrail[$l_i_Count + 1][2]
    $g_a_Vanquisher_HazeTrail[$l_i_Count][0] = $l_f_X
    $g_a_Vanquisher_HazeTrail[$l_i_Count][1] = $l_f_Y
EndFunc

; Back along the hazeless spots we came by, newest first, until the haze is gone
Func _Vanquisher_HazeBackOut()
    Local $l_i_Count = UBound($g_a_Vanquisher_HazeTrail)
    If $l_i_Count = 0 Then
        CurrentAction("In sulfur on foot (Sulfurous Haze) with no safe spot behind us to back out to.")
        Return
    EndIf
    CurrentAction("In sulfur on foot (Sulfurous Haze) — backing out the way we came.")
    Local $l_h_Timer = TimerInit()
    For $l_i_Idx = $l_i_Count - 1 To 0 Step -1
        Local $l_f_X = $g_a_Vanquisher_HazeTrail[$l_i_Idx][0], $l_f_Y = $g_a_Vanquisher_HazeTrail[$l_i_Idx][1]
        Move($l_f_X, $l_f_Y, 0)
        While Agent_GetDistanceToXY($l_f_X, $l_f_Y) > 60 And TimerDiff($l_h_Timer) < $VANQUISHER_HAZE_BACKOUT_MS
            If GetIsDead(-2) Then Return
            Sleep(100)
        WEnd
        If Agent_GetAgentEffectInfo(-2, $GC_I_SKILL_ID_SULFUROUS_HAZE) = 0 Or TimerDiff($l_h_Timer) >= $VANQUISHER_HAZE_BACKOUT_MS Then ExitLoop
    Next
    ; Off it but the effect not gone yet: wait it out here rather than trip over it again on the next walk
    While Agent_GetAgentEffectInfo(-2, $GC_I_SKILL_ID_SULFUROUS_HAZE) <> 0 And TimerDiff($l_h_Timer) < $VANQUISHER_HAZE_BACKOUT_MS
        If GetIsDead(-2) Then Return
        Sleep(100)
    WEnd
EndFunc

; Haze on the way to $a_i_Target: that stretch must be ridden. Mount at the route's previous spoor, else the nearest
; route spoor, else one on the compass, and ride the route's waypoints there. The waypoint is skipped after
; $VANQUISHER_HAZE_REMOUNT_TRIES tries ($a_i_HazeAt, $a_i_HazeTries). Returns the waypoint to carry on from.
Func _Vanquisher_HazeRemount(ByRef $a_a_Waypoints, $a_i_Target, $a_b_Forward, ByRef $a_i_HazeAt, ByRef $a_i_HazeTries)
    $g_b_Vanquisher_HazeTripped = False
    If $a_i_HazeAt <> $a_i_Target Then
        $a_i_HazeAt = $a_i_Target
        $a_i_HazeTries = 0
    EndIf
    $a_i_HazeTries += 1
    If $a_i_HazeTries > $VANQUISHER_HAZE_REMOUNT_TRIES Then
        CurrentAction("Sulfur on the way to waypoint " & ($a_i_Target + 1) & " " & $VANQUISHER_HAZE_REMOUNT_TRIES & " times and no wurm got us through — skipping it.")
        Return $a_b_Forward ? $a_i_Target + 1 : $a_i_Target - 1
    EndIf

    Local $l_i_Spoor = -1
    For $l_i_Idx = $a_i_Target To 0 Step -1
        If Not _Vanquisher_IsWormSpoorWaypoint($a_a_Waypoints[$l_i_Idx][2]) Then ContinueLoop
        $l_i_Spoor = $l_i_Idx
        ExitLoop
    Next
    If $l_i_Spoor < 0 Then
        Local $l_f_Best = 1e12
        For $l_i_Idx = 0 To UBound($a_a_Waypoints) - 1
            If Not _Vanquisher_IsWormSpoorWaypoint($a_a_Waypoints[$l_i_Idx][2]) Then ContinueLoop
            Local $l_f_Dist = Agent_GetDistanceToXY($a_a_Waypoints[$l_i_Idx][0], $a_a_Waypoints[$l_i_Idx][1])
            If $l_f_Dist >= $l_f_Best Then ContinueLoop
            $l_f_Best = $l_f_Dist
            $l_i_Spoor = $l_i_Idx
        Next
    EndIf

    Local $l_f_SX, $l_f_SY, $l_i_Range = $a_a_Waypoints[$a_i_Target][3]
    If $l_i_Spoor >= 0 Then
        $l_f_SX = $a_a_Waypoints[$l_i_Spoor][0]
        $l_f_SY = $a_a_Waypoints[$l_i_Spoor][1]
        $l_i_Range = $a_a_Waypoints[$l_i_Spoor][3]
        CurrentAction("Sulfur on the way to waypoint " & ($a_i_Target + 1) & " — going to the Wurm Spoor at waypoint " & ($l_i_Spoor + 1) & " to ride it.")
    Else
        Local $l_p_Spoor = GetNearestWormSpoorToCoords(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $VANQUISHER_HAZE_SPOOR_RANGE)
        If $l_p_Spoor = 0 Then
            CurrentAction("Sulfur on the way to waypoint " & ($a_i_Target + 1) & " and no Wurm Spoor on the route or the compass — skipping it.")
            Return $a_b_Forward ? $a_i_Target + 1 : $a_i_Target - 1
        EndIf
        $l_f_SX = Agent_GetAgentInfo($l_p_Spoor, "X")
        $l_f_SY = Agent_GetAgentInfo($l_p_Spoor, "Y")
        CurrentAction("Sulfur on the way to waypoint " & ($a_i_Target + 1) & " — going to the Wurm Spoor at " & Round($l_f_SX) & "," & Round($l_f_SY) & " to ride it.")
    EndIf

    _Vanquisher_WalkToRouteStart($l_f_SX, $l_f_SY, $l_i_Range)
    ; Sulfur on the way to the spoor too: try again from where we backed out to
    If $g_b_Vanquisher_HazeTripped Then
        $g_b_Vanquisher_HazeTripped = False
        Return $a_i_Target
    EndIf
    If _Vanquisher_ShouldStop() Or $DeadOnTheRun Then Return $a_i_Target
    UseWormSpoor($l_f_SX, $l_f_SY)
    If Not _Vanquisher_IsInJunundu() Or $l_i_Spoor < 0 Then Return $a_i_Target
    ; Ride the route's own waypoints (Pathfinder may cut through ground a wurm can't take); backwards if the spoor is after
    Local $l_i_Step = $l_i_Spoor < $a_i_Target ? 1 : -1
    For $l_i_Idx = $l_i_Spoor + $l_i_Step To $a_i_Target - $l_i_Step Step $l_i_Step
        If _Vanquisher_ShouldStop() Or $DeadOnTheRun Or GetIsDead(-2) Then ExitLoop
        AggroMoveTo($a_a_Waypoints[$l_i_Idx][0], $a_a_Waypoints[$l_i_Idx][1], "riding to " & ($a_i_Target + 1) & " ", $a_a_Waypoints[$l_i_Idx][3])
    Next
    Return $a_i_Target
EndFunc

; A route that ends where it starts is a loop: start at the nearest waypoint and wrap round. Not for Wurm Spoor routes.
Func _Vanquisher_RotateLoopToNearest(ByRef $a_a_Waypoints)
    Local $l_i_Count = UBound($a_a_Waypoints)
    If $l_i_Count < 3 Then Return False
    If ComputeDistance($a_a_Waypoints[0][0], $a_a_Waypoints[0][1], $a_a_Waypoints[$l_i_Count - 1][0], $a_a_Waypoints[$l_i_Count - 1][1]) > $VANQUISHER_LOOP_CLOSE Then Return False
    If Agent_GetDistanceToXY($a_a_Waypoints[0][0], $a_a_Waypoints[0][1]) <= $VANQUISHER_LOOP_ROTATE_MIN Then Return False
    For $l_i_Idx = 0 To $l_i_Count - 1
        If _Vanquisher_IsWormSpoorWaypoint($a_a_Waypoints[$l_i_Idx][2]) Then Return False
    Next
    Local $l_i_Start = _Vanquisher_RouteResumeIndex($a_a_Waypoints)
    If $l_i_Start = 0 Then Return False
    Local $l_i_Cols = UBound($a_a_Waypoints, 2)
    Local $l_a_Rotated[$l_i_Count][$l_i_Cols]
    For $l_i_Idx = 0 To $l_i_Count - 1
        For $l_i_Col = 0 To $l_i_Cols - 1
            $l_a_Rotated[$l_i_Idx][$l_i_Col] = $a_a_Waypoints[Mod($l_i_Start + $l_i_Idx, $l_i_Count)][$l_i_Col]
        Next
    Next
    $a_a_Waypoints = $l_a_Rotated
    CurrentAction("This route is a loop and we came in by waypoint " & ($l_i_Start + 1) & " — starting there and going round to it.")
    Return True
EndFunc

; Standard forward + reverse route (use for any map with both passes).
Func MoveandAggroVQFullRoute($aWaypoints)
    _Vanquisher_RotateLoopToNearest($aWaypoints)
    ; The second pass only runs if foes are left, so a caravan picks the direction that ends by its exit portal
    If _Vanquisher_CaravanReverseFirst($aWaypoints) Then
        CurrentAction("Caravan: running this route last waypoint first so it ends near the next portal.")
        MoveandAggroVQReverse($aWaypoints, True)
        If _Vanquisher_ShouldStop() Then Return
        _Vanquisher_SweepLastSeen()
        If _Vanquisher_ShouldStop() Then Return
        MoveandAggroVQ($aWaypoints)
        _Vanquisher_SweepLastSeen()
        Return
    EndIf
    ; Came in by the route's end: start there. Not for caravans (direction chosen above to end by the exit portal).
    Local $l_i_Last = UBound($aWaypoints) - 1
    Local $l_f_ToFirst = Agent_GetDistanceToXY($aWaypoints[0][0], $aWaypoints[0][1])
    If $l_i_Last > 0 And $l_f_ToFirst > $VANQUISHER_LOOP_ROTATE_MIN And Not IsArray(_Vanquisher_CaravanExitPoint()) And _
            Agent_GetDistanceToXY($aWaypoints[$l_i_Last][0], $aWaypoints[$l_i_Last][1]) * 2 < $l_f_ToFirst Then
        CurrentAction("We came in by the route's end — running it last waypoint first.")
        MoveandAggroVQReverse($aWaypoints, True)
        If _Vanquisher_ShouldStop() Then Return
        _Vanquisher_SweepLastSeen()
        If _Vanquisher_ShouldStop() Then Return
        MoveandAggroVQ($aWaypoints)
        _Vanquisher_SweepLastSeen()
        Return
    EndIf
    MoveandAggroVQ($aWaypoints)
    If _Vanquisher_ShouldStop() Then Return
    _Vanquisher_SweepLastSeen()
    If _Vanquisher_ShouldStop() Then Return
    MoveandAggroVQReverse($aWaypoints)
    _Vanquisher_SweepLastSeen()
EndFunc

Func MoveandAggroVQ($aWaypoints)
	If _Vanquisher_ExitRouteIfDone(" (forward skip)") Then Return
	$g_b_Vanquisher_HasRunRoute = True
	_Vanquisher_WaitForExplorable()
	_Vanquisher_RouteZoneStart()
	_Vanquisher_ApplyConsumables(True)
    _Vanquisher_RotateLoopToNearest($aWaypoints) ; forward-only maps; a full route has already done it
    Local $timer = TimerInit()
    $BlockCount = 20
    $ActionCounter = 1
    CurrentAction("Vanquish route forward — " & UBound($aWaypoints) & " waypoints.")
    ; Restarted mid-zone (kills already counted): start from the nearest waypoint; the reverse pass covers the rest.
    ; A few kills on the way in don't count.
    Local $l_i_Start = 0
    Local $l_i_Killed = GetFoesKilled()
    If $l_i_Killed > 0 And $l_i_Killed >= $VANQUISHER_RESUME_MIN_SHARE * ($l_i_Killed + GetFoesToKill()) Then
        $l_i_Start = _Vanquisher_RouteResumeIndex($aWaypoints, True)
        If $l_i_Start > 0 Then CurrentAction("Zone already part cleared — carrying on from the nearest waypoint (" & ($l_i_Start + 1) & ").")
    ElseIf Not _Vanquisher_WalkToRouteStart($aWaypoints[0][0], $aWaypoints[0][1], $aWaypoints[0][3]) Then
        ; No path to waypoint 1: start from the nearest; the reverse pass walks the ones before it.
        $l_i_Start = _Vanquisher_RouteResumeIndex($aWaypoints, True)
        CurrentAction("No way to the route's start from here — starting from the nearest waypoint (" & ($l_i_Start + 1) & ").")
    EndIf
    Local $l_i_HazeAt = -1, $l_i_HazeTries = 0 ; waypoint the sulfur tripwire last went off on, and how often
    Local $l_i_WipeAt = -1, $l_i_WipeCount = 0 ; waypoint of the last wipe, and wipes there in a row (_Vanquisher_RewipeSkip)
    For $Index = $l_i_Start To UBound($aWaypoints) - 1
        If _Vanquisher_ShouldStop() Then Return
        $RangeLimit = $aWaypoints[$Index][3]
        If _Vanquisher_CheckVanquishDuringRoute($timer, " (forward)") Then Return
        AggroMoveTo($aWaypoints[$Index][0], $aWaypoints[$Index][1], $aWaypoints[$Index][2] & $ActionCounter, $aWaypoints[$Index][3])
        If $g_b_Vanquisher_HazeTripped And Not $DeadOnTheRun Then
            $Index = _Vanquisher_HazeRemount($aWaypoints, $Index, True, $l_i_HazeAt, $l_i_HazeTries) - 1 ; Next steps onto it
            ContinueLoop
        EndIf
        If _Vanquisher_IsWormSpoorWaypoint($aWaypoints[$Index][2]) Then UseWormSpoor($aWaypoints[$Index][0], $aWaypoints[$Index][1])
        If _Vanquisher_IsPillarWaypoint($aWaypoints[$Index][2]) Then _Vanquisher_JununduPillarSmash($aWaypoints[$Index][2], $aWaypoints[$Index][0], $aWaypoints[$Index][1])
        $ActionCounter += 1
        If _Vanquisher_IsVanquishComplete() Then
            If _Vanquisher_OnVanquishComplete(" (forward)") Then Return
        EndIf
        If $DeadOnTheRun Then
            ; Only heroes down (player alive): no shrine respawn moved us, so just keep going; AggroMoveTo rezzes them
            Local $l_b_Wiped = GetIsDead(-2)
            If Not _Vanquisher_WaitForRespawn() Then Return
            $DeadOnTheRun = 0
            If $l_b_Wiped Then
                If _Vanquisher_WipeCapReached($aWaypoints, $Index) Then Return
                Local $l_i_Skip = _Vanquisher_RewipeSkip($aWaypoints, $Index, $l_i_WipeAt, $l_i_WipeCount, True)
                If $l_i_Skip >= 0 Then
                    $Index = $l_i_Skip - 1 ; Next steps onto it
                Else
                    Local $l_i_Resume = _Vanquisher_RouteResumeIndex($aWaypoints, True, $Index)
                    CurrentAction("We died fighting at: " & $aWaypoints[$Index][2] & $ActionCounter & ", carrying on from waypoint " & ($l_i_Resume + 1) & ".")
                    $Index = $l_i_Resume - 1 ; Next steps onto it
                EndIf
            EndIf
        EndIf
    Next
    If _Vanquisher_IsVanquishComplete() Then
        _Vanquisher_OnVanquishComplete(" (forward end)")
        Return
    EndIf
    $g_i_Vanquisher_RouteMap = 0
EndFunc

; Wurm routes: UseWormSpoor waypoints mount up; the forward pass's death handling covers them.
Func MoveandAggroVQWurm($aWaypoints)
    MoveandAggroVQ($aWaypoints)
EndFunc

; $a_b_First: this is the route's opening pass (caravan reverse-first), so do the zone-start setup too
Func MoveandAggroVQReverse($aWaypoints, $a_b_First = False)
    If _Vanquisher_ExitRouteIfDone(" (reverse skip)") Then Return
    $g_b_Vanquisher_HasRunRoute = True
    If $a_b_First Then
        _Vanquisher_WaitForExplorable()
        _Vanquisher_ApplyConsumables(True)
        $BlockCount = 20
    EndIf
    _Vanquisher_RouteZoneStart()
    Local $timer = TimerInit()
    $ActionCounter = 1
    CurrentAction("Vanquish route reverse — " & UBound($aWaypoints) & " waypoints.")
    Local $l_i_Last = UBound($aWaypoints) - 1
    Local $l_i_From = $l_i_Last
    If Not _Vanquisher_WalkToRouteStart($aWaypoints[$l_i_Last][0], $aWaypoints[$l_i_Last][1], $aWaypoints[$l_i_Last][3]) Then
        $l_i_From = _Vanquisher_RouteResumeIndex($aWaypoints)
        CurrentAction("No way to the route's end from here — starting from the nearest waypoint (" & ($l_i_From + 1) & ").")
    EndIf
    Local $l_i_HazeAt = -1, $l_i_HazeTries = 0 ; waypoint the sulfur tripwire last went off on, and how often
    Local $l_i_WipeAt = -1, $l_i_WipeCount = 0 ; waypoint of the last wipe, and wipes there in a row (_Vanquisher_RewipeSkip)
    For $Index = $l_i_From To 0 Step -1
        If _Vanquisher_ShouldStop() Then Return
        If _Vanquisher_CheckVanquishDuringRoute($timer, " (reverse)") Then Return
        AggroMoveTo($aWaypoints[$Index][0], $aWaypoints[$Index][1], $aWaypoints[$Index][2] & $ActionCounter, $aWaypoints[$Index][3])
        If $g_b_Vanquisher_HazeTripped And Not $DeadOnTheRun Then
            $Index = _Vanquisher_HazeRemount($aWaypoints, $Index, False, $l_i_HazeAt, $l_i_HazeTries) + 1 ; Next (Step -1) steps onto it
            ContinueLoop
        EndIf
        If _Vanquisher_IsWormSpoorWaypoint($aWaypoints[$Index][2]) Then UseWormSpoor($aWaypoints[$Index][0], $aWaypoints[$Index][1])
        If _Vanquisher_IsPillarWaypoint($aWaypoints[$Index][2]) Then _Vanquisher_JununduPillarSmash($aWaypoints[$Index][2], $aWaypoints[$Index][0], $aWaypoints[$Index][1])
        $ActionCounter += 1
        If _Vanquisher_IsVanquishComplete() Then
            If _Vanquisher_OnVanquishComplete(" (reverse)") Then Return
        EndIf
        If $DeadOnTheRun Then
            Local $l_b_Wiped = GetIsDead(-2)
            If Not _Vanquisher_WaitForRespawn() Then Return
            $DeadOnTheRun = 0
            If $l_b_Wiped Then
                If _Vanquisher_WipeCapReached($aWaypoints, $Index) Then Return
                Local $l_i_Skip = _Vanquisher_RewipeSkip($aWaypoints, $Index, $l_i_WipeAt, $l_i_WipeCount, False)
                If $l_i_Skip >= 0 Then
                    $Index = $l_i_Skip + 1 ; Next (Step -1) steps onto it
                Else
                    Local $l_i_Resume = _Vanquisher_RouteResumeIndex($aWaypoints, False, $Index)
                    CurrentAction("We died fighting at: " & $aWaypoints[$Index][2] & $ActionCounter & ", carrying on from waypoint " & ($l_i_Resume + 1) & ".")
                    $Index = $l_i_Resume + 1 ; Next (Step -1) steps onto it
                EndIf
            EndIf
        EndIf
    Next
    If _Vanquisher_IsVanquishComplete() Then
        _Vanquisher_OnVanquishComplete(" (reverse end)")
        Return
    EndIf
    $g_i_Vanquisher_RouteMap = 0
    CurrentAction("Route done — " & GetFoesKilled() & " killed, " & GetFoesToKill() & " remaining.")
EndFunc

Func _Vanquisher_OnVanquishComplete($a_s_Phase = "")
    UpdateVanquish()
    If Not GetAreaVanquished() Then Return False
    CurrentAction("Vanquish complete" & $a_s_Phase & " — " & GetFoesKilled() & " killed, 0 remaining.")
    _Vanquisher_FinishRun()
    Return True
EndFunc

Func _Vanquisher_CheckVanquishDuringRoute(ByRef $a_h_Timer, $a_s_Phase)
    If TimerDiff($a_h_Timer) < $CHECK_INTERVAL Then Return False
    $a_h_Timer = TimerInit()
    UpdateVanquish()
    If Not _Vanquisher_IsVanquishComplete() Then Return False
    Return _Vanquisher_OnVanquishComplete($a_s_Phase)
EndFunc

Func _Vanquisher_SkillIsResurrection($a_i_SkillID)
    For $l_i_Idx = 0 To UBound($RezSkillIDs) - 1
        If $a_i_SkillID = $RezSkillIDs[$l_i_Idx] Then Return True
    Next
    Return False
EndFunc

; Only the character's own rezzes count for casting (Flesh of my Flesh / Resurrection Signet).
Func _Vanquisher_SkillIsPlayerRez($a_i_SkillID)
    For $l_i_Idx = 0 To UBound($VanquisherPlayerRezSkillIDs) - 1
        If $a_i_SkillID = $VanquisherPlayerRezSkillIDs[$l_i_Idx] Then Return True
    Next
    Return False
EndFunc

; Player is alive: walk to the nearest dead ally and rez with Flesh of my Flesh / Res Signet.
Func _Vanquisher_PlayerRezDeadAlly()
    If GetIsDead(-2) Then Return False
    Local $l_i_DeadID = _Vanquisher_GetNearestDeadPartyMember()
    If $l_i_DeadID <= 0 Then Return False

    For $l_i_Slot = 1 To 8
        Local $l_i_SkillID = Skill_GetSkillbarInfo($l_i_Slot, "SkillID", 0)
        If $l_i_SkillID = 0 Then ContinueLoop
        If Not _Vanquisher_SkillIsPlayerRez($l_i_SkillID) Then ContinueLoop
        If Not Skill_GetSkillbarInfo($l_i_Slot, "IsRecharged", 0) Then ContinueLoop

        Local $l_f_X = Agent_GetAgentInfo($l_i_DeadID, "X")
        Local $l_f_Y = Agent_GetAgentInfo($l_i_DeadID, "Y")
        If ComputeDistance(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $l_f_X, $l_f_Y) > 1000 Then
            Move($l_f_X, $l_f_Y, 50)
            RndSleep(250)
        EndIf
        UseSkillEx($l_i_Slot, $l_i_DeadID)
        Return True
    Next
    Return False
EndFunc

; After a wipe: wait for the shrine respawn (counter intact); resigns only if it never comes.
Func _Vanquisher_WaitForRespawn()
    If Not GetIsDead(-2) Then Return True
    CurrentAction("Party wiped — waiting to respawn at a resurrection shrine.")
    _Vanquisher_RouteOnWipe()
    Local $l_h_Timer = TimerInit()
    While GetIsDead(-2)
        If _Vanquisher_ShouldStop() Or Not Map_GetInstanceInfo("IsExplorable") Then Return False
        ; Hard Mode wipe at -60% death penalty: no shrine respawn, only the Return to Outpost pop-up (resign does nothing)
        If Party_GetPartyContextInfo("IsDefeated") Then
            CurrentAction("Party defeated (-60% death penalty) — returning to outpost.")
            _Vanquisher_ReturnToOutpost()
            Return False
        EndIf
        If TimerDiff($l_h_Timer) > $VANQUISHER_RESPAWN_TIMEOUT_MS Then
            CurrentAction("No respawn after " & Round($VANQUISHER_RESPAWN_TIMEOUT_MS / 1000) & "s — resigning.")
            _Vanquisher_ResignToOutpost()
            Return False
        EndIf
        Sleep(500)
    WEnd
    RndSleep(2000)
    _Vanquisher_UseDPRemovers()
    Return True
EndFunc

Func _Vanquisher_CountDeadPartyMembers()
    ; Nobody is dead in an outpost (party agent IDs there can be stale from the last zone)
    If Not Map_GetInstanceInfo("IsExplorable") Then Return 0
    Local $l_i_Count = 0
    If GetIsDead(-2) Then $l_i_Count += 1

    Local $l_i_HeroCount = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
    For $l_i_Idx = 1 To $l_i_HeroCount
        Local $l_i_AgentID = Party_GetMyPartyHeroInfo($l_i_Idx, "AgentID")
        If $l_i_AgentID = 0 Then ContinueLoop
        If Agent_GetAgentInfo($l_i_AgentID, "IsDead") Then $l_i_Count += 1
    Next

    Local $l_i_HenchCount = Party_GetMyPartyInfo("ArrayHenchmanPartyMemberSize")
    For $l_i_Idx = 1 To $l_i_HenchCount
        Local $l_i_AgentID = Party_GetMyPartyHenchmanInfo($l_i_Idx, "AgentID")
        If $l_i_AgentID = 0 Then ContinueLoop
        If Agent_GetAgentInfo($l_i_AgentID, "IsDead") Then $l_i_Count += 1
    Next

    Return $l_i_Count
EndFunc

Func _Vanquisher_CountAvailableResurrections()
    Local $l_i_Count = 0

    If Not GetIsDead(-2) Then
        For $l_i_Slot = 1 To 8
            Local $l_i_SkillID = Skill_GetSkillbarInfo($l_i_Slot, "SkillID", 0)
            If $l_i_SkillID = 0 Then ContinueLoop
            If Not _Vanquisher_SkillIsPlayerRez($l_i_SkillID) Then ContinueLoop
            If Skill_GetSkillbarInfo($l_i_Slot, "IsRecharged", 0) Then $l_i_Count += 1
        Next
    EndIf

    Local $l_i_HeroCount = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
    For $l_i_Hero = 1 To $l_i_HeroCount
        Local $l_i_AgentID = Party_GetMyPartyHeroInfo($l_i_Hero, "AgentID")
        If $l_i_AgentID = 0 Then ContinueLoop
        If Agent_GetAgentInfo($l_i_AgentID, "IsDead") Then ContinueLoop

        For $l_i_Slot = 1 To 8
            Local $l_i_SkillID = Skill_GetSkillbarInfo($l_i_Slot, "SkillID", $l_i_Hero)
            If $l_i_SkillID = 0 Then ContinueLoop
            If Not _Vanquisher_SkillIsResurrection($l_i_SkillID) Then ContinueLoop
            If Skill_GetSkillbarInfo($l_i_Slot, "IsRecharged", $l_i_Hero) Then $l_i_Count += 1
        Next
    Next

    Return $l_i_Count
EndFunc

Func _Vanquisher_ShouldAttemptResurrection()
    If GetPartyDead() Then Return False
    If _Vanquisher_CountDeadPartyMembers() = 0 Then Return False
    Return _Vanquisher_CountAvailableResurrections() > 0
EndFunc

Func _Vanquisher_GetNearestDeadPartyMember()
    Local $l_i_NearestID = 0
    Local $l_f_NearestDist = 999999

    If GetIsDead(-2) Then Return -2

    Local $l_i_HeroCount = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
    For $l_i_Idx = 1 To $l_i_HeroCount
        Local $l_i_AgentID = Party_GetMyPartyHeroInfo($l_i_Idx, "AgentID")
        If $l_i_AgentID = 0 Then ContinueLoop
        If Not Agent_GetAgentInfo($l_i_AgentID, "IsDead") Then ContinueLoop
        Local $l_f_Dist = GetDistance($l_i_AgentID, -2)
        If $l_f_Dist < $l_f_NearestDist Then
            $l_f_NearestDist = $l_f_Dist
            $l_i_NearestID = $l_i_AgentID
        EndIf
    Next

    Local $l_i_HenchCount = Party_GetMyPartyInfo("ArrayHenchmanPartyMemberSize")
    For $l_i_Idx = 1 To $l_i_HenchCount
        Local $l_i_AgentID = Party_GetMyPartyHenchmanInfo($l_i_Idx, "AgentID")
        If $l_i_AgentID = 0 Then ContinueLoop
        If Not Agent_GetAgentInfo($l_i_AgentID, "IsDead") Then ContinueLoop
        Local $l_f_Dist = GetDistance($l_i_AgentID, -2)
        If $l_f_Dist < $l_f_NearestDist Then
            $l_f_NearestDist = $l_f_Dist
            $l_i_NearestID = $l_i_AgentID
        EndIf
    Next

    Return $l_i_NearestID
EndFunc

Func _Vanquisher_JununduTryWail()
    If Not _Vanquisher_IsInJunundu() Then Return False
    If _Vanquisher_CountDeadPartyMembers() = 0 Then Return False
    If Not _Vanquisher_JununduCanCastSkill($JUNUNDU_SKILL_WAIL) Then Return False

    Local $l_i_DeadID = _Vanquisher_GetNearestDeadPartyMember()
    If $l_i_DeadID <= 0 Then Return False

    Local $l_f_Dist = GetDistance($l_i_DeadID, -2)
    If $l_f_Dist > $JUNUNDU_RANGE_WAIL Then
        Move(Agent_GetAgentInfo($l_i_DeadID, "X"), Agent_GetAgentInfo($l_i_DeadID, "Y"), 50)
        Return False
    EndIf

    Return _Vanquisher_JununduTryCast($JUNUNDU_SKILL_WAIL, -2)
EndFunc

Func _Vanquisher_JununduTryTunnel()
    If Not _Vanquisher_IsInJunundu() Then Return False
    Return _Vanquisher_JununduTryCast($JUNUNDU_SKILL_TUNNEL, -2)
EndFunc

Func _Vanquisher_HandlePartyResurrection($a_i_MaxWaitMs = $VANQUISHER_REZ_COMBAT_WAIT_MS)
    Local $l_i_DeadID = _Vanquisher_GetNearestDeadPartyMember()
    If $l_i_DeadID = 0 Then Return

    Local $l_h_Timer = TimerInit()
    Do
        If _Vanquisher_ShouldStop() Or GetPartyDead() Then Return
        ; Heroes died in sulfur: rezzing them walks us in too. Back out; the route loop handles it.
        If $g_b_Vanquisher_HazeTripped Or _Vanquisher_HazeCheck() Then Return

        If Not GetIsDead(-2) And $l_i_DeadID <> -2 Then
            Local $l_f_X = Agent_GetAgentInfo($l_i_DeadID, "X")
            Local $l_f_Y = Agent_GetAgentInfo($l_i_DeadID, "Y")
            If ComputeDistance(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $l_f_X, $l_f_Y) > 1000 Then
                Move($l_f_X, $l_f_Y, 50)
            EndIf

            For $l_i_Slot = 1 To 8
                Local $l_i_SkillID = Skill_GetSkillbarInfo($l_i_Slot, "SkillID", 0)
                If $l_i_SkillID = 0 Then ContinueLoop
                If Not _Vanquisher_SkillIsPlayerRez($l_i_SkillID) Then ContinueLoop
                If Not Skill_GetSkillbarInfo($l_i_Slot, "IsRecharged", 0) Then ContinueLoop
                UseSkillEx($l_i_Slot, $l_i_DeadID)
                ExitLoop
            Next
        EndIf

        RndSleep(250)

        If $l_i_DeadID = -2 Then
            If Not GetIsDead(-2) Then Return
        ElseIf Not Agent_GetAgentInfo($l_i_DeadID, "IsDead") Then
            $l_i_DeadID = _Vanquisher_GetNearestDeadPartyMember()
            If $l_i_DeadID = 0 Then Return
        EndIf
    Until _Vanquisher_CountAvailableResurrections() = 0 Or _Vanquisher_CountDeadPartyMembers() = 0 Or TimerDiff($l_h_Timer) > $a_i_MaxWaitMs
EndFunc

Func _Vanquisher_IDInList(ByRef $a_a_IDs, $a_i_ID)
    For $l_i_Idx = 0 To UBound($a_a_IDs) - 1
        If $a_a_IDs[$l_i_Idx] = $a_i_ID Then Return True
    Next
    Return False
EndFunc

; Foes to fight in range: all but those fought without a kill (unreachable). Hunt give-ups still count here.
Func _Vanquisher_ReachableFilter($aAgentPtr)
    If Not EnemyFilter($aAgentPtr) Then Return False
    Return Not _Vanquisher_IDInList($g_a_Vanquisher_UnreachableIDs, Agent_GetAgentInfo($aAgentPtr, "ID"))
EndFunc

; Compass targets worth walking to: reachable foes the hunt hasn't already failed to walk to
Func _Vanquisher_HuntFilter($aAgentPtr)
    If Not _Vanquisher_ReachableFilter($aAgentPtr) Then Return False
    If _Vanquisher_IsRespawner($aAgentPtr) Then Return False
    Return Not _Vanquisher_IDInList($g_a_Vanquisher_HuntSkipIDs, Agent_GetAgentInfo($aAgentPtr, "ID"))
EndFunc

; A model whose kills have stopped counting toward the vanquish (see $g_a_Vanquisher_RespawnModels)
Func _Vanquisher_IsRespawner($aAgentPtr)
    If UBound($g_a_Vanquisher_RespawnModels) = 0 Then Return False
    Return _Vanquisher_IDInList($g_a_Vanquisher_RespawnModels, Agent_GetAgentInfo($aAgentPtr, "PlayerNumber"))
EndFunc

; After a hunt: target dead but counter unchanged = a strike on its model; enough in a row and the hunt drops it.
Func _Vanquisher_NoteHuntKill($a_i_TargetID, $a_i_Model, $a_i_KilledBefore)
    If $g_b_Vanquisher_CounterUnreliable Or $a_i_Model = 0 Or GetFoesToKill() < 0 Then Return
    ; Walked off the compass, or still alive: no kill to judge
    If Agent_GetAgentPtr($a_i_TargetID) = 0 Then Return
    If Not Agent_GetAgentInfo($a_i_TargetID, "IsDead") And Agent_GetAgentInfo($a_i_TargetID, "HP") > 0 Then Return
    Local $l_h_Wait = TimerInit()
    While GetFoesKilled() <= $a_i_KilledBefore And TimerDiff($l_h_Wait) < 1500
        Sleep(250)
    WEnd
    Local $l_i_Row = -1
    For $l_i_Idx = 0 To UBound($g_a_Vanquisher_RespawnStrikes) - 1
        If $g_a_Vanquisher_RespawnStrikes[$l_i_Idx][0] = $a_i_Model Then
            $l_i_Row = $l_i_Idx
            ExitLoop
        EndIf
    Next
    If GetFoesKilled() > $a_i_KilledBefore Then
        If $l_i_Row >= 0 Then $g_a_Vanquisher_RespawnStrikes[$l_i_Row][1] = 0
        Return
    EndIf
    If $l_i_Row < 0 Then
        $l_i_Row = UBound($g_a_Vanquisher_RespawnStrikes)
        ReDim $g_a_Vanquisher_RespawnStrikes[$l_i_Row + 1][2]
        $g_a_Vanquisher_RespawnStrikes[$l_i_Row][0] = $a_i_Model
        $g_a_Vanquisher_RespawnStrikes[$l_i_Row][1] = 0
    EndIf
    $g_a_Vanquisher_RespawnStrikes[$l_i_Row][1] += 1
    If $g_a_Vanquisher_RespawnStrikes[$l_i_Row][1] < $VANQUISHER_RESPAWNER_STRIKES Then Return
    If _Vanquisher_IDInList($g_a_Vanquisher_RespawnModels, $a_i_Model) Then Return
    Local $l_i_Size = UBound($g_a_Vanquisher_RespawnModels)
    ReDim $g_a_Vanquisher_RespawnModels[$l_i_Size + 1]
    $g_a_Vanquisher_RespawnModels[$l_i_Size] = $a_i_Model
    CurrentAction("Foes of model " & $a_i_Model & " no longer count toward the vanquish (" & $VANQUISHER_RESPAWNER_STRIKES & _
            " kills in a row didn't) — they respawn; not hunting them any more.")
EndFunc

; Foes worth a detour: hunt targets the detour hasn't already judged too far round to walk to
Func _Vanquisher_DetourFilter($aAgentPtr)
    If Not _Vanquisher_HuntFilter($aAgentPtr) Then Return False
    Return Not _Vanquisher_IDInList($g_a_Vanquisher_DetourSkipIDs, Agent_GetAgentInfo($aAgentPtr, "ID"))
EndFunc

Func _Vanquisher_SkipHuntTarget($a_i_AgentID)
    Local $l_i_Size = UBound($g_a_Vanquisher_HuntSkipIDs)
    ReDim $g_a_Vanquisher_HuntSkipIDs[$l_i_Size + 1]
    $g_a_Vanquisher_HuntSkipIDs[$l_i_Size] = $a_i_AgentID
EndFunc

; Detour skips are kept apart from the hunt's: the detour's stricter check mustn't hide a last foe from the hunt
Func _Vanquisher_SkipDetourTarget($a_i_AgentID)
    Local $l_i_Size = UBound($g_a_Vanquisher_DetourSkipIDs)
    ReDim $g_a_Vanquisher_DetourSkipIDs[$l_i_Size + 1]
    $g_a_Vanquisher_DetourSkipIDs[$l_i_Size] = $a_i_AgentID
EndFunc

Func _Vanquisher_SkipChaseTarget($a_i_AgentID, $a_s_Kind)
    If $a_s_Kind = "detour" Then Return _Vanquisher_SkipDetourTarget($a_i_AgentID)
    _Vanquisher_SkipHuntTarget($a_i_AgentID)
EndFunc

Func _Vanquisher_SkipUnreachableFoe($a_i_AgentID)
    Local $l_i_Size = UBound($g_a_Vanquisher_UnreachableIDs)
    ReDim $g_a_Vanquisher_UnreachableIDs[$l_i_Size + 1]
    $g_a_Vanquisher_UnreachableIDs[$l_i_Size] = $a_i_AgentID
EndFunc

; Walks a path (the Pathfinder's, else the walked-path network's) toward a waypoint the party got blocked on. Stops early when a foe comes into
; aggro range so AggroMoveTo can fight it. Returns False when neither has one.
Func _Vanquisher_PathfindTo($a_f_X, $a_f_Y, $a_i_AggroRange, $a_s_Why = "Blocked — following a path around")
    ; Blocked: the Pathfinder's exact ground first (the network's nearest node can be the far side of what's blocking us)
    Local $l_a_Path = _Vanquisher_WalkPath($a_f_X, $a_f_Y, False, True)
    If @error Or Not IsArray($l_a_Path) Or UBound($l_a_Path) = 0 Then Return False
    CurrentAction($a_s_Why & " (" & UBound($l_a_Path) & " points).")
    Local $l_i_Map = GetMapID()
    For $l_i_Idx = 0 To UBound($l_a_Path) - 1
        If $DeadOnTheRun Or _Vanquisher_ShouldStop() Or GetPartyDead() Or GetMapID() <> $l_i_Map Or $g_b_Vanquisher_HazeTripped Then ExitLoop
        If GetNearestEnemyToAgent(-2, $a_i_AggroRange, $GC_I_AGENT_TYPE_LIVING, 1, "_Vanquisher_ReachableFilter") <> 0 Then ExitLoop
        MoveTo($l_a_Path[$l_i_Idx][0], $l_a_Path[$l_i_Idx][1])
    Next
    Return True
EndFunc

; Bounties ($g_b_Vanquisher_SkipUnwalkable): skip foes in range that Pathfinder can't reach, at once (stray ranged
; kills would keep resetting the fruitless count). Bosses are left to the fruitless check: one may be the bounty.
Func _Vanquisher_SkipUnwalkableFoes($a_i_Range)
    If Not _Vanquisher_PathfinderReady() Then Return
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return
    Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
    Local $l_i_Skipped = 0
    For $l_i_Idx = 1 To $l_a_Agents[0]
        Local $l_p_Agent = $l_a_Agents[$l_i_Idx]
        If Not _Vanquisher_ReachableFilter($l_p_Agent) Or Agent_GetAgentInfo($l_p_Agent, "HasBossGlow") Then ContinueLoop
        Local $l_f_Dist = ComputeDistance($l_f_X, $l_f_Y, Agent_GetAgentInfo($l_p_Agent, "X"), Agent_GetAgentInfo($l_p_Agent, "Y"))
        If $l_f_Dist > $a_i_Range Or _Vanquisher_FoeWalkable($l_p_Agent, $l_f_Dist) Then ContinueLoop
        _Vanquisher_SkipUnreachableFoe(Agent_GetAgentInfo($l_p_Agent, "ID"))
        $l_i_Skipped += 1
    Next
    If $l_i_Skipped > 0 Then CurrentAction("Can't walk to " & $l_i_Skipped & " foe(s) in range (up on a ledge?) — skipping them and carrying on.")
EndFunc

; Fights keep ending without a kill (foe unreachable, e.g. on a bridge): try a Pathfinder way to it, else skip
; every foe in range.
Func _Vanquisher_ReachOrSkipFoes($a_i_AggroRange, $a_s_Label)
    Local $l_i_FoeID = _Vanquisher_AgentID(GetNearestEnemyToAgent(-2, $a_i_AggroRange, $GC_I_AGENT_TYPE_LIVING, 1, "_Vanquisher_ReachableFilter"))
    If $l_i_FoeID = 0 Then Return
    Local $l_i_KilledBefore = GetFoesKilled()

    If _Vanquisher_PathfinderReady() Then
        Local $l_a_Path = _Vanquisher_FindWalkPath(Agent_GetAgentInfo($l_i_FoeID, "X"), Agent_GetAgentInfo($l_i_FoeID, "Y"), Agent_GetAgentInfo($l_i_FoeID, "Plane"))
        If Not @error And IsArray($l_a_Path) And UBound($l_a_Path) > 0 Then
            CurrentAction("Can't reach the foes from here — following a Pathfinder path to them (" & UBound($l_a_Path) & " points).")
            For $l_i_Idx = 0 To UBound($l_a_Path) - 1
                If $DeadOnTheRun Or _Vanquisher_ShouldStop() Or GetPartyDead() Or $g_b_Vanquisher_HazeTripped Then Return
                If Agent_GetAgentInfo($l_i_FoeID, "IsDead") Or GetDistance($l_i_FoeID, -2) < 600 Then ExitLoop
                MoveTo($l_a_Path[$l_i_Idx][0], $l_a_Path[$l_i_Idx][1])
            Next
            Fight($a_i_AggroRange, $a_s_Label & " (reach)")
            If GetFoesKilled() > $l_i_KilledBefore Then Return
        EndIf
    EndIf

    Local $l_i_Skipped = 0
    While $l_i_Skipped < 10
        $l_i_FoeID = _Vanquisher_AgentID(GetNearestEnemyToAgent(-2, $a_i_AggroRange, $GC_I_AGENT_TYPE_LIVING, 1, "_Vanquisher_ReachableFilter"))
        If $l_i_FoeID = 0 Then ExitLoop
        _Vanquisher_SkipUnreachableFoe($l_i_FoeID)
        $l_i_Skipped += 1
    WEnd
    CurrentAction("Can't reach " & $l_i_Skipped & " foe(s) here — skipping them and carrying on with the route.")
EndFunc

; Accept dialog of a blessing/bounty NPC, by PlayerNumber; "" for anyone else.
Func _Vanquisher_BlessingDialogs($a_i_Npc)
    Switch $a_i_Npc
        Case 4827, 4829, 5434, 5435 ; Nightfall Sunspear Scouts (Istan, Kourna) and Wandering Priests: bounty blessings
            Return "0x85"
        Case 5683 ; Vabbian Scout (Vabbi)
            Return "0x85"
        Case 5734 ; Whispers Informant (Vabbi). The same npc is the Seeker of Whispers [Lightbringer Ranks] in the Chantry
            ; of Secrets (map 393), whose 0x86 is something else
            If GetMapID() <> 393 Then Return "0x85"
        Case 5598, 5599, 5666 ; The Desolation's Ghostly Scouts and Ghostly Priest (The Sulfurous Wastes)
            Return "0x85"
        Case 6425, 6431 ; EotN Norn: the blessing, then kill-count reputation
            Return "0x84"
        Case 6806, 6826 ; EotN Asura: Weapon, Sky and Big Machine Krewe Members (Sparkfly Swamp went by one)
            Return "0x84"
        Case 2036, 2037 ; EotN Ebon Vanguard: Ascalonian Refugees, Charr Homelands only
            ; (the same NPC in Prophecies Ascalon has no blessing)
            If GetMapID() = $DaladaUplands_Map Or GetMapID() = $GrothmarWardowns_Map Or GetMapID() = $SacnothValley_Map Then Return "0x84"
        ; Factions priests: own side blesses at once, the other side wants 50 gold first. Side = faction we hold more of.
        Case 3477 ; Kurzick Priest
            If GetLuxonFaction() > GetKurzickFaction() Then Return "0x81|0x2|0x84|0x86"
            Return "0x85|0x86"
        Case 3692 ; Luxon Priest
            If GetKurzickFaction() > GetLuxonFaction() Then Return "0x81|0x2|0x84|0x86"
            Return "0x85|0x86"
    EndSwitch
    Return ""
EndFunc

Func _Vanquisher_MarkBlessingTalked($a_i_AgentID)
    If _Vanquisher_IDInList($g_a_Vanquisher_BlessingTalked, $a_i_AgentID) Then Return
    Local $l_i_Size = UBound($g_a_Vanquisher_BlessingTalked)
    ReDim $g_a_Vanquisher_BlessingTalked[$l_i_Size + 1]
    $g_a_Vanquisher_BlessingTalked[$l_i_Size] = $a_i_AgentID
EndFunc

; True once the agent's allegiance is $a_i_Allegiance (3 foe, 6 npc), False if it isn't within $a_i_TimeoutMs
Func _Vanquisher_WaitForAllegiance($a_i_AgentID, $a_i_Allegiance, $a_i_TimeoutMs)
    Local $l_h_Timer = TimerInit()
    While TimerDiff($l_h_Timer) < $a_i_TimeoutMs
        If Agent_GetAgentPtr($a_i_AgentID) = 0 Then Return False
        If Agent_GetAgentInfo($a_i_AgentID, "Allegiance") = $a_i_Allegiance Then Return True
        Sleep(200)
    WEnd
    Return False
EndFunc

; Between fights (transit zones too): visit an untalked blessing NPC in range. True if it went to one.
Func _Vanquisher_TakeNearbyBlessing($a_i_AggroRange = 1450)
    If _Vanquisher_IsInJunundu() Or GetPartyDead() Then Return False
    If $g_h_Vanquisher_BlessingScan <> 0 And TimerDiff($g_h_Vanquisher_BlessingScan) < 2000 Then Return False
    $g_h_Vanquisher_BlessingScan = TimerInit()
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return False
    Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
    For $l_i_Idx = 1 To $l_a_Agents[0]
        Local $l_p_Agent = $l_a_Agents[$l_i_Idx]
        If Agent_GetAgentInfo($l_p_Agent, "Allegiance") <> 6 Or Agent_GetAgentInfo($l_p_Agent, "HP") <= 0 Then ContinueLoop
        Local $l_i_Npc = Agent_GetAgentInfo($l_p_Agent, "PlayerNumber")
        Local $l_s_Dialogs = _Vanquisher_BlessingDialogs($l_i_Npc)
        Local $l_b_Norn = $l_i_Npc = 6425 Or $l_i_Npc = 6431 ; the duel and the reputation talk below are theirs alone
        If $l_s_Dialogs = "" Then ContinueLoop
        Local $l_i_ID = Agent_GetAgentInfo($l_p_Agent, "ID")
        If _Vanquisher_IDInList($g_a_Vanquisher_BlessingTalked, $l_i_ID) Then ContinueLoop
        Local $l_f_NX = Agent_GetAgentInfo($l_p_Agent, "X"), $l_f_NY = Agent_GetAgentInfo($l_p_Agent, "Y")
        If ComputeDistance($l_f_X, $l_f_Y, $l_f_NX, $l_f_NY) > $VANQUISHER_BLESSING_RANGE Then ContinueLoop

        ; Marked before walking over, so one we can't reach isn't tried again and again
        _Vanquisher_MarkBlessingTalked($l_i_ID)
        CurrentAction("Blessing NPC nearby — taking the blessing.")
        If Not GoNearestNPCToCoords($l_f_NX, $l_f_NY) Then Return True
        Local $l_a_Dialogs = StringSplit($l_s_Dialogs, "|", 2)
        For $l_i_D = 0 To UBound($l_a_Dialogs) - 1
            Dialog(Number($l_a_Dialogs[$l_i_D]))
            Sleep(600)
        Next
        ; Some Norn duel first: 0x84 = "Bring it!", beaten to ~10% they turn friendly and 0x84 again is the blessing
        If $l_b_Norn And _Vanquisher_WaitForAllegiance($l_i_ID, 3, 4000) Then
            CurrentAction("The Norn wants a fight first — beating it, then taking the blessing.")
            Local $l_h_Duel = TimerInit()
            While Agent_GetAgentInfo($l_i_ID, "Allegiance") = 3 And TimerDiff($l_h_Duel) < 60000
                If $DeadOnTheRun Or GetPartyDead() Or _Vanquisher_ShouldStop() Then Return True
                Fight($a_i_AggroRange, "Norn challenge")
                Sleep(250)
            WEnd
            If Not _Vanquisher_WaitForAllegiance($l_i_ID, 6, 5000) Then Return True
            If Not GoNearestNPCToCoords($l_f_NX, $l_f_NY) Then Return True
            Dialog(0x84)
            Sleep(600)
        EndIf
        ; Norn hand out their kill-count reputation on the next word, after the greeting
        If $l_b_Norn Then
            GoNPC($l_i_ID)
            Sleep(800)
        EndIf
        If $g_s_Vanquisher_BlessHook <> "" Then Call($g_s_Vanquisher_BlessHook, $l_f_NX, $l_f_NY)
        Return True
    Next
    Return False
EndFunc

; Near the end: walk at the nearest compass foe until something's in aggro range, then fight. True if a fight happened.
Func _Vanquisher_HuntCompassEnemy($a_i_AggroRange, $a_s_Label = "")
    If $g_b_Vanquisher_TransitOnly Or _Vanquisher_IsInJunundu() Then Return False
    If Not _Vanquisher_IsInVanquishArea() Or GetPartyDead() Then Return False
    If Not _Vanquisher_InEndgame() Then Return False

    Local $l_p_Target = GetNearestEnemyToAgent(-2, $VANQUISHER_HUNT_RANGE, $GC_I_AGENT_TYPE_LIVING, 1, "_Vanquisher_HuntFilter")
    If $l_p_Target = 0 Then Return False
    Local $l_i_TargetID = _Vanquisher_AgentID($l_p_Target)
    If $l_i_TargetID = 0 Then Return False

    CurrentAction("Enemy on compass (" & Round(GetDistance($l_i_TargetID, -2)) & " away) — hunting it.")
    Local $l_i_Model = Agent_GetAgentInfo($l_i_TargetID, "PlayerNumber"), $l_i_KilledBefore = GetFoesKilled()
    If Not _Vanquisher_ChaseFoe($l_i_TargetID, $a_i_AggroRange, $a_s_Label, "hunt", "Hunting") Then Return False
    _Vanquisher_NoteHuntKill($l_i_TargetID, $l_i_Model, $l_i_KilledBefore)
    Return True
EndFunc

; Few enough foes left to go hunting (unreadable counter <0 = no)
Func _Vanquisher_InEndgame()
    Local $l_i_Remaining = GetFoesToKill()
    If $l_i_Remaining <= 0 Or $l_i_Remaining > $VANQUISHER_HUNT_MAX_REMAINING Then Return False
    Return $l_i_Remaining <= $VANQUISHER_HUNT_MAX_SHARE * ($l_i_Remaining + GetFoesKilled())
EndFunc

; Average health of the character, heroes and henchmen, and nobody dead: fit to go and start a fight
Func _Vanquisher_PartyHealthy()
    If _Vanquisher_CountDeadPartyMembers() > 0 Then Return False
    Local $l_f_Total = Agent_GetAgentInfo(-2, "HP"), $l_i_Count = 1
    For $l_i_Idx = 1 To Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
        Local $l_i_AgentID = Party_GetMyPartyHeroInfo($l_i_Idx, "AgentID")
        If $l_i_AgentID = 0 Then ContinueLoop
        $l_f_Total += Agent_GetAgentInfo($l_i_AgentID, "HP")
        $l_i_Count += 1
    Next
    For $l_i_Idx = 1 To Party_GetMyPartyInfo("ArrayHenchmanPartyMemberSize")
        Local $l_i_AgentID = Party_GetMyPartyHenchmanInfo($l_i_Idx, "AgentID")
        If $l_i_AgentID = 0 Then ContinueLoop
        $l_f_Total += Agent_GetAgentInfo($l_i_AgentID, "HP")
        $l_i_Count += 1
    Next
    Return $l_f_Total / $l_i_Count >= $VANQUISHER_DETOUR_MIN_HP
EndFunc

; Between waypoints: fight a reachable foe within detour range with no second group beside it (passing patrols).
; True if a fight happened.
Func _Vanquisher_DetourToNearbyFoe($a_i_AggroRange, $a_s_Label = "")
    If $g_i_Vanquisher_DetourRange <= $a_i_AggroRange Then Return False
    If $g_b_Vanquisher_TransitOnly Or _Vanquisher_IsInJunundu() Then Return False
    If $g_h_Vanquisher_DetourScan <> 0 And TimerDiff($g_h_Vanquisher_DetourScan) < $VANQUISHER_DETOUR_SCAN_MS Then Return False
    $g_h_Vanquisher_DetourScan = TimerInit()
    If Not _Vanquisher_IsInVanquishArea() Or GetPartyDead() Then Return False

    Local $l_p_Target = GetNearestEnemyToAgent(-2, $g_i_Vanquisher_DetourRange, $GC_I_AGENT_TYPE_LIVING, 1, "_Vanquisher_DetourFilter")
    If $l_p_Target = 0 Then Return False
    Local $l_i_TargetID = _Vanquisher_AgentID($l_p_Target)
    If $l_i_TargetID = 0 Then Return False
    If Not _Vanquisher_PartyHealthy() Then Return False

    ; Another foe near it but not in its group: walking in would pull both
    Local $l_f_TX = Agent_GetAgentInfo($l_i_TargetID, "X"), $l_f_TY = Agent_GetAgentInfo($l_i_TargetID, "Y")
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return False
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        Local $l_f_Gap = ComputeDistance($l_f_TX, $l_f_TY, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y"))
        If $l_f_Gap > $VANQUISHER_DETOUR_GROUP_RANGE And $l_f_Gap <= $VANQUISHER_DETOUR_CLEAR_RANGE Then Return False
    Next

    Local $l_f_Dist = GetDistance($l_i_TargetID, -2)
    If Not _Vanquisher_FoeWalkable($l_p_Target, $l_f_Dist, True) Then
        _Vanquisher_SkipDetourTarget($l_i_TargetID)
        Return False
    EndIf
    CurrentAction("Enemy " & Round($l_f_Dist) & " off the route — detouring to kill it.")
    Return _Vanquisher_ChaseFoe($l_i_TargetID, $a_i_AggroRange, $a_s_Label, "detour", "Detour")
EndFunc

; Walks after a foe until something is in aggro range, then fights. $a_s_Kind tags the fight ("hunt"),
; $a_s_Lead starts the messages. True if a fight happened; a foe it can't get to is skipped from then on.
Func _Vanquisher_ChaseFoe($a_i_TargetID, $a_i_AggroRange, $a_s_Label, $a_s_Kind, $a_s_Lead)
    Local $l_i_TargetID = $a_i_TargetID
    $g_b_Vanquisher_HazeTripped = False ; set below only by this chase
    Local $l_h_Timer = TimerInit()
    Local $l_h_Progress = TimerInit()
    Local $l_f_BestDist = 999999
    Local $l_f_TargetX = Agent_GetAgentInfo($l_i_TargetID, "X"), $l_f_TargetY = Agent_GetAgentInfo($l_i_TargetID, "Y")
    ; Pathfinder's way first (a straight line hits walls/water); stops once a foe is in aggro range
    Local $l_i_Pathfinds = 0
    If _Vanquisher_PathfindTo($l_f_TargetX, $l_f_TargetY, $a_i_AggroRange, $a_s_Lead & " — following a path to it") Then
        $l_i_Pathfinds = 1
        $l_h_Timer = TimerInit()
        $l_h_Progress = TimerInit()
    EndIf
    While 1
        If $DeadOnTheRun Or _Vanquisher_ShouldStop() Or GetPartyDead() Then Return False
        ; A foe out in the sulfur isn't one to walk to
        If $g_b_Vanquisher_HazeTripped Or _Vanquisher_HazeCheck() Then
            _Vanquisher_SkipChaseTarget($l_i_TargetID, $a_s_Kind)
            Return False
        EndIf
        If GetNearestEnemyToAgent(-2, $a_i_AggroRange, $GC_I_AGENT_TYPE_LIVING, 1, "_Vanquisher_ReachableFilter") <> 0 Then
            Fight($a_i_AggroRange, $a_s_Label & " (" & $a_s_Kind & ")")
            Return True
        EndIf
        ; Off the compass reads as 0 HP, not a kill: keep walking to where it was last seen (else the hunt oscillates)
        If Agent_GetAgentPtr($l_i_TargetID) <> 0 Then
            If Agent_GetAgentInfo($l_i_TargetID, "IsDead") Or Agent_GetAgentInfo($l_i_TargetID, "HP") <= 0 Then Return False
            $l_f_TargetX = Agent_GetAgentInfo($l_i_TargetID, "X")
            $l_f_TargetY = Agent_GetAgentInfo($l_i_TargetID, "Y")
        EndIf

        Local $l_f_Dist = ComputeDistance(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $l_f_TargetX, $l_f_TargetY)
        If Agent_GetAgentPtr($l_i_TargetID) = 0 And $l_f_Dist < 600 Then
            _Vanquisher_SkipChaseTarget($l_i_TargetID, $a_s_Kind)
            CurrentAction("Lost the enemy where it was last seen — resuming route.")
            Return False
        EndIf
        If $l_f_Dist < $l_f_BestDist - 100 Then
            $l_f_BestDist = $l_f_Dist
            $l_h_Progress = TimerInit()
        ElseIf TimerDiff($l_h_Progress) > $VANQUISHER_HUNT_STUCK_MS And $l_i_Pathfinds < 3 And TimerDiff($l_h_Timer) <= $VANQUISHER_HUNT_TIMEOUT_MS _
                And _Vanquisher_PathfindTo($l_f_TargetX, $l_f_TargetY, $a_i_AggroRange, $a_s_Lead & " — stuck, following a new path to it") Then
            ; The foe wandered off since the last path: path again to where it is now
            $l_i_Pathfinds += 1
            $l_h_Progress = TimerInit()
            ContinueLoop
        ElseIf TimerDiff($l_h_Progress) > $VANQUISHER_HUNT_STUCK_MS Or TimerDiff($l_h_Timer) > $VANQUISHER_HUNT_TIMEOUT_MS Then
            _Vanquisher_SkipChaseTarget($l_i_TargetID, $a_s_Kind)
            CurrentAction("Can't reach the enemy — resuming route.")
            Return False
        EndIf

        Move($l_f_TargetX, $l_f_TargetY, 50)
        RndSleep(250)
    WEnd
EndFunc

; Records each compass foe's last-seen spot; drops the dead.
Func _Vanquisher_TrackLastSeen()
    If $g_h_Vanquisher_LastSeenScan <> 0 And TimerDiff($g_h_Vanquisher_LastSeenScan) < $VANQUISHER_LASTSEEN_SCAN_MS Then Return
    $g_h_Vanquisher_LastSeenScan = TimerInit()
    If $g_i_Vanquisher_LastSeenMap <> GetMapID() Then Return
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return
    For $l_i_Idx = 1 To $l_a_Agents[0]
        Local $l_p_Agent = $l_a_Agents[$l_i_Idx]
        If Agent_GetAgentInfo($l_p_Agent, "Allegiance") <> 3 Then ContinueLoop
        Local $l_i_ID = Agent_GetAgentInfo($l_p_Agent, "ID")
        Local $l_i_Row = -1
        For $l_i_Seen = 0 To UBound($g_a_Vanquisher_LastSeen) - 1
            If $g_a_Vanquisher_LastSeen[$l_i_Seen][0] = $l_i_ID Then
                $l_i_Row = $l_i_Seen
                ExitLoop
            EndIf
        Next
        If Not EnemyFilter($l_p_Agent) Or _Vanquisher_IsRespawner($l_p_Agent) Then
            If $l_i_Row >= 0 Then _ArrayDelete($g_a_Vanquisher_LastSeen, $l_i_Row)
            ContinueLoop
        EndIf
        If $l_i_Row < 0 Then
            $l_i_Row = UBound($g_a_Vanquisher_LastSeen)
            ReDim $g_a_Vanquisher_LastSeen[$l_i_Row + 1][3]
            $g_a_Vanquisher_LastSeen[$l_i_Row][0] = $l_i_ID
        EndIf
        $g_a_Vanquisher_LastSeen[$l_i_Row][1] = Agent_GetAgentInfo($l_p_Agent, "X")
        $g_a_Vanquisher_LastSeen[$l_i_Row][2] = Agent_GetAgentInfo($l_p_Agent, "Y")
    Next
EndFunc

; Few foes left after a pass: visit their last-seen spots, nearest first, instead of lapping the route.
Func _Vanquisher_SweepLastSeen($a_i_AggroRange = 1450)
    If _Vanquisher_ShouldStop() Or GetMapID() <> $g_i_Vanquisher_LastSeenMap Then Return
    If Not _Vanquisher_InEndgame() Or UBound($g_a_Vanquisher_LastSeen) = 0 Then Return
    $g_i_Vanquisher_RouteMap = GetMapID() ; walking out of the zone mid-sweep still ends the run
    CurrentAction(GetFoesToKill() & " foe(s) left — going to where foes were last seen (" & UBound($g_a_Vanquisher_LastSeen) & " spots).")
    For $l_i_Visit = 1 To $VANQUISHER_LASTSEEN_MAX_VISITS
        If _Vanquisher_ShouldStop() Or _Vanquisher_IsVanquishComplete() Then ExitLoop
        _Vanquisher_TrackLastSeen()
        Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
        Local $l_i_Best = -1, $l_f_Best = 1e12
        For $l_i_Seen = 0 To UBound($g_a_Vanquisher_LastSeen) - 1
            If _Vanquisher_IDInList($g_a_Vanquisher_UnreachableIDs, $g_a_Vanquisher_LastSeen[$l_i_Seen][0]) Then ContinueLoop
            Local $l_f_Dist = ComputeDistance($l_f_X, $l_f_Y, $g_a_Vanquisher_LastSeen[$l_i_Seen][1], $g_a_Vanquisher_LastSeen[$l_i_Seen][2])
            If $l_f_Dist < $l_f_Best Then
                $l_f_Best = $l_f_Dist
                $l_i_Best = $l_i_Seen
            EndIf
        Next
        If $l_i_Best < 0 Then ExitLoop
        Local $l_f_SX = $g_a_Vanquisher_LastSeen[$l_i_Best][1], $l_f_SY = $g_a_Vanquisher_LastSeen[$l_i_Best][2]
        ; Visited once: if it isn't there it has wandered off, and the compass hunt picks it up if it's near
        _ArrayDelete($g_a_Vanquisher_LastSeen, $l_i_Best)
        Local $l_a_Path = _Vanquisher_WalkPath($l_f_SX, $l_f_SY, True)
        If IsArray($l_a_Path) And UBound($l_a_Path) > 0 Then
            For $l_i_Idx = 0 To UBound($l_a_Path) - 1
                If $DeadOnTheRun Or _Vanquisher_ShouldStop() Then ExitLoop
                AggroMoveTo($l_a_Path[$l_i_Idx][0], $l_a_Path[$l_i_Idx][1], "last seen " & $l_i_Visit, $a_i_AggroRange)
            Next
        Else
            AggroMoveTo($l_f_SX, $l_f_SY, "last seen " & $l_i_Visit, $a_i_AggroRange)
        EndIf
        If Not $DeadOnTheRun Then _Vanquisher_WaitAtLastSeen($a_i_AggroRange, "last seen " & $l_i_Visit)
        If $DeadOnTheRun Then
            If Not _Vanquisher_WaitForRespawn() Then ExitLoop
            $DeadOnTheRun = 0
        EndIf
    Next
    If _Vanquisher_IsVanquishComplete() Then
        _Vanquisher_OnVanquishComplete(" (last seen)")
        Return
    EndIf
    If Not _Vanquisher_ShouldStop() Then $g_i_Vanquisher_RouteMap = 0
EndFunc

; At an empty last-seen spot: wait a while for the patrol to loop back, hunting it once it shows on the compass.
Func _Vanquisher_WaitAtLastSeen($a_i_AggroRange, $a_s_Label)
    CurrentAction("Waiting " & Round($VANQUISHER_LASTSEEN_WAIT_MS / 1000) & "s here for a patrol to come back round.")
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $VANQUISHER_LASTSEEN_WAIT_MS
        If $DeadOnTheRun Or _Vanquisher_ShouldStop() Or GetPartyDead() Or _Vanquisher_IsVanquishComplete() Then Return
        _Vanquisher_TrackLastSeen()
        If GetNearestEnemyToAgent(-2, $a_i_AggroRange, $GC_I_AGENT_TYPE_LIVING, 1, "_Vanquisher_ReachableFilter") <> 0 Then
            Fight($a_i_AggroRange, $a_s_Label & " (wait)")
            Return
        EndIf
        If _Vanquisher_HuntCompassEnemy($a_i_AggroRange, $a_s_Label) Then Return
        Sleep(500)
    WEnd
EndFunc

Func AggroMoveTo($x, $y, $s = "", $z = 1450)
	$g_b_Vanquisher_HazeTripped = False
	If _Vanquisher_ShouldStop() Then Return
	Team_WurmCheck() ; in a wurm, every hero on Fight; out of it, back on their own (Missions/Teams.au3)
	If Not $g_b_Vanquisher_TransitOnly And _Vanquisher_IsVanquishComplete() Then
		_Vanquisher_OnVanquishComplete(" (waypoint)")
		Return
	EndIf

	; Somewhere only a teleporter gets to (Prophet's Path's north-west corner): take it, then walk the rest
	If Not $g_b_Vanquisher_InTeleporter Then
		Local $l_i_Teleporter = _Vanquisher_TeleporterTo($x, $y)
		If $l_i_Teleporter >= 0 And Not _Vanquisher_UseTeleporter($l_i_Teleporter, $z) Then Return
	EndIf

	CurrentAction("Moving to Waypoint:" & $s)
	$random = 50
	$iBlocked = 0
	$boolOpenChests = _IsOpenChestsEnabled()

	Move($x, $y, $random)

	$lMe = GetAgentByID(-2)
	$coordsX = DllStructGetData($lMe, "X")
	$coordsY = DllStructGetData($lMe, "Y")
	Local $l_i_Fruitless = 0 ; fights in a row that killed nothing
	Local $l_i_Pathfinds = 0 ; Pathfinder detours taken toward this waypoint
	Local $l_i_Map = GetMapID() ; the waypoint belongs to this map; if we zone, it no longer applies
	Local $l_f_BestDist = ComputeDistance($coordsX, $coordsY, $x, $y) ; closest we've got to the waypoint
	Local $l_h_Stall = TimerInit() ; since we last got closer (or fought)
	Local $l_i_Stalls = 0 ; stuck spells in a row

	Do
		If $DeadOnTheRun Or _Vanquisher_ShouldStop() Then ExitLoop
		If GetMapID() <> $l_i_Map Or Map_GetInstanceInfo("IsLoading") Then ExitLoop
		; Into sulfur on foot: backed out, and the route loop takes it from here (a wurm, or skipping the waypoint)
		If $g_b_Vanquisher_HazeTripped Or _Vanquisher_HazeCheck() Then ExitLoop
		If _Vanquisher_CountDeadPartyMembers() > 0 Then
			If _Vanquisher_IsInJunundu() Then
				_Vanquisher_JununduTryWail()
			ElseIf _Vanquisher_ShouldAttemptResurrection() Then
				_Vanquisher_HandlePartyResurrection($VANQUISHER_REZ_COMBAT_WAIT_MS)
				$l_h_Stall = TimerInit() ; standing still to rez isn't being stuck
			EndIf
			If GetPartyDead() Then $DeadOnTheRun = 1
			If $g_b_Vanquisher_HazeTripped Then ExitLoop
		EndIf
		If Not $g_b_Vanquisher_TransitOnly And _Vanquisher_IsVanquishComplete() Then
			_Vanquisher_OnVanquishComplete(" (move)")
			Return
		EndIf
		If _Vanquisher_ShouldPollConsumables() Then
			_Vanquisher_ApplyConsumables()
			Move($x, $y, $random)
		EndIf
		RndSleep(250)
		If Not $g_b_Vanquisher_TransitOnly Then _Vanquisher_TrackLastSeen()
		$oldCoordsX = $coordsX
		$oldCoordsY = $coordsY
		$nearestenemy = GetNearestEnemyToAgent(-2, $z, $GC_I_AGENT_TYPE_LIVING, 1, "_Vanquisher_ReachableFilter")
		If $nearestenemy = 0 And _Vanquisher_IsInJunundu() And ComputeDistance($coordsX, $coordsY, $x, $y) >= 600 Then
			_Vanquisher_JununduTryTunnel()
		EndIf
		Local $l_b_Fought = False
		If $nearestenemy <> 0 Then
			$lDistance = GetDistance($nearestenemy, -2)
			If $lDistance < $z And _Vanquisher_AgentID($nearestenemy) <> 0 Then
				Local $l_i_KilledBefore = GetFoesKilled()
				Fight($z, $s)
				$l_b_Fought = True
				If $g_b_Vanquisher_SkipUnwalkable Then _Vanquisher_SkipUnwalkableFoes($z)
				If GetFoesKilled() > $l_i_KilledBefore Then
					$l_i_Fruitless = 0
				Else
					$l_i_Fruitless += 1
					If $l_i_Fruitless >= $VANQUISHER_FRUITLESS_FIGHTS Then
						_Vanquisher_ReachOrSkipFoes($z, $s)
						$l_i_Fruitless = 0
					EndIf
				EndIf
			EndIf
		Else
			If $g_s_Vanquisher_HoldHook <> "" Then Call($g_s_Vanquisher_HoldHook)
			; Heroic Refrain between fights; HR has a cast time, so walk on afterwards
			_Vanquisher_InitCombatAI()
			If UAI_UpkeepBetweenFights() Then Move($x, $y, $random)
			Local $l_f_HuntX = DllStructGetData(GetAgentByID(-2), "X"), $l_f_HuntY = DllStructGetData(GetAgentByID(-2), "Y")
			If _Vanquisher_TakeNearbyBlessing($z) Then
				Move($x, $y, $random)
			ElseIf _Vanquisher_HuntCompassEnemy($z, $s) Then
				$l_b_Fought = True
			ElseIf _Vanquisher_DetourToNearbyFoe($z, $s) Then
				$l_b_Fought = True
			EndIf
			; A hunt that walked off isn't being stuck. Judged by distance, not time (a slow Adlib tick looks like a hunt).
			If ComputeDistance(DllStructGetData(GetAgentByID(-2), "X"), DllStructGetData(GetAgentByID(-2), "Y"), $l_f_HuntX, $l_f_HuntY) > 500 Then
				$l_f_BestDist = ComputeDistance(DllStructGetData(GetAgentByID(-2), "X"), DllStructGetData(GetAgentByID(-2), "Y"), $x, $y)
				$l_h_Stall = TimerInit()
			EndIf
		EndIf
		If $g_b_Vanquisher_HazeTripped Then ExitLoop ; the fight or hunt went into sulfur: don't head straight back in
		If $l_b_Fought Then
			If _Vanquisher_ShouldStop() Then Return
			_Vanquisher_ApplyConsumables()
			UpdateVanquish()
			If Not $g_b_Vanquisher_TransitOnly And _Vanquisher_IsVanquishComplete() Then
				_Vanquisher_OnVanquishComplete(" (after fight)")
				Return
			EndIf
			$iBlocked = 0
			$l_h_Stall = TimerInit()
			$l_i_Stalls = 0
			Move($x, $y, $random)
		EndIf
		If $boolOpenChests Then
			CheckForChest()
		EndIf


		If $DeadOnTheRun Then ExitLoop
		Local $l_f_WaypointDist = ComputeDistance(DllStructGetData(GetAgentByID(-2), "X"), DllStructGetData(GetAgentByID(-2), "Y"), $x, $y)
		If $l_f_WaypointDist < $l_f_BestDist - 150 Then
			$l_f_BestDist = $l_f_WaypointDist
			$l_h_Stall = TimerInit()
			$l_i_Stalls = 0
		ElseIf TimerDiff($l_h_Stall) > $VANQUISHER_STALL_MS Then
			$l_i_Stalls += 1
			If $l_i_Stalls >= $VANQUISHER_STALL_GIVE_UP Then
				CurrentAction("Can't get any closer to waypoint " & $s & " (something in the way) — skipping it.")
				ExitLoop
			EndIf
			; Pathfinder first; when it has no better way (an object it doesn't know about), sidestep and retry
			If Not ($l_i_Pathfinds < 2 And _Vanquisher_PathfindTo($x, $y, $z)) Then
				CurrentAction("Not getting closer to waypoint " & $s & " — sidestepping.")
				Move($coordsX, $coordsY, 600)
				RndSleep(800)
			Else
				$l_i_Pathfinds += 1
			EndIf
			$l_f_BestDist = ComputeDistance(DllStructGetData(GetAgentByID(-2), "X"), DllStructGetData(GetAgentByID(-2), "Y"), $x, $y)
			$l_h_Stall = TimerInit()
			Move($x, $y, $random)
		EndIf
		RndSleep(250)
		$lMe = GetAgentByID(-2)
		$coordsX = DllStructGetData($lMe, "X")
		$coordsY = DllStructGetData($lMe, "Y")
		If ComputeDistance($coordsX, $coordsY, $x, $y) >= 250 Then
			Move($x, $y, $random)
		EndIf
		If $oldCoordsX = $coordsX And $oldCoordsY = $coordsY Then
			$iBlocked += 1
			; Blocked a few times: the straight line runs into a cliff or under a bridge, so ask Pathfinder for the way around
			If $iBlocked >= $VANQUISHER_BLOCKED_PATHFIND And $l_i_Pathfinds < 2 And _Vanquisher_PathfindTo($x, $y, $z) Then
				$l_i_Pathfinds += 1
				$iBlocked = 0
			Else
				Move($coordsX, $coordsY, 500)
				RndSleep(350)
			EndIf
			Move($x, $y, $random)
		EndIf
		If $boolOpenChests Then 
			CheckForChest()
		EndIf
	Until ComputeDistance($coordsX, $coordsY, $x, $y) < 250 Or $iBlocked > $BlockCount Or $g_b_Vanquisher_HazeTripped
	; Given up on (blocked or stalled): beyond a gate a quest keeps locked, the vanquish can't be finished
	If Not $DeadOnTheRun And Not $g_b_Vanquisher_HazeTripped And Not _Vanquisher_ShouldStop() And GetMapID() = $l_i_Map _
			And ComputeDistance(DllStructGetData(GetAgentByID(-2), "X"), DllStructGetData(GetAgentByID(-2), "Y"), $x, $y) >= 250 Then _
			_Vanquisher_LockedGateCheck($x, $y)
EndFunc   ;==>AggroMoveTo

; Quest-locked gates: [map, x, y, range, why]. A waypoint given up on within range = gate shut, vanquish unfinishable.
Global Const $g_a_VanquisherLockedGates[1][5] = [[553, -16642, 10784, 1500, _
		"the gate outside Raven's Point stays locked until someone in the party has finished ""A Gate Too Far"" (about twenty Frozen Elementals are behind it)"]]
Global $g_s_Vanquisher_LockedGate = "" ; why this zone's vanquish was given up on ("" none); each bot acts on it and clears it

; The waypoint at x, y couldn't be reached: by a locked gate, the route's stopped and $g_s_Vanquisher_LockedGate set
Func _Vanquisher_LockedGateCheck($a_f_X, $a_f_Y)
	For $l_i_Idx = 0 To UBound($g_a_VanquisherLockedGates) - 1
		If GetMapID() <> $g_a_VanquisherLockedGates[$l_i_Idx][0] Then ContinueLoop
		If ComputeDistance($a_f_X, $a_f_Y, $g_a_VanquisherLockedGates[$l_i_Idx][1], $g_a_VanquisherLockedGates[$l_i_Idx][2]) > $g_a_VanquisherLockedGates[$l_i_Idx][3] Then ContinueLoop
		$g_s_Vanquisher_LockedGate = $g_a_VanquisherLockedGates[$l_i_Idx][4]
		CurrentAction("Can't get through: " & $g_s_Vanquisher_LockedGate & ". This vanquish can't be finished — giving it up.")
		$g_b_Vanquisher_AbortRoute = True
		Return True
	Next
	Return False
EndFunc

Func GetMaxPartySize($mapid)
    Return 8
EndFunc
