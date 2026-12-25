#include-once

; Walk to and unlock locked outposts: route search and gate table

; Directional [from, to] links that can't be walked: a closed portal or an NPC gate
Global $g_a_Vanquisher_UnlockClosedLinks[][2] = [ _
		[$GC_I_MAP_ID_BUKDEK_BYWAY, $GC_I_MAP_ID_XAQUANG_SKYWAY], _ ; blocked until Nahpui Quarter is completed
		[$GC_I_MAP_ID_WAJJUN_BAZAAR, $GC_I_MAP_ID_XAQUANG_SKYWAY], _ ; blocked until Nahpui Quarter is completed
		[$GC_I_MAP_ID_XAQUANG_SKYWAY, $GC_I_MAP_ID_BUKDEK_BYWAY], _ ; same portal, other side
		[$GC_I_MAP_ID_XAQUANG_SKYWAY, $GC_I_MAP_ID_WAJJUN_BAZAAR], _ ; same portal, other side
		[$GC_I_MAP_ID_KINYA_PROVINCE, $GC_I_MAP_ID_RAN_MUSU_GARDENS], _ ; gate locked until Minister Cho's Estate
		[$GC_I_MAP_ID_RAN_MUSU_GARDENS, $GC_I_MAP_ID_KINYA_PROVINCE], _ ; same gate, other side
		[$GC_I_MAP_ID_RAISU_PAVILLION, $GC_I_MAP_ID_RAISU_PALACE_EXPLORABLE], _ ; only after Taking Back the Palace
		[$GC_I_MAP_ID_SEITUNG_HARBOR, $GC_I_MAP_ID_KAINENG_DOCKS], _ ; First Mate Xiang
		[$GC_I_MAP_ID_KAINENG_DOCKS, $GC_I_MAP_ID_SEITUNG_HARBOR], _ ; First Mate Xiang
		[$GC_I_MAP_ID_ALTRUMM_RUINS_OUTPOST, $GC_I_MAP_ID_HOUSE_ZU_HELTZER], _ ; Guardsman Oldrich
		[$GC_I_MAP_ID_ZOS_SHIVROS_CHANNEL_OUTPOST, $GC_I_MAP_ID_CAVALON], _ ; Watchman Bencis
		[$GC_I_MAP_ID_UNWAKING_WATERS_EXPLORABLE, $GC_I_MAP_ID_UNWAKING_WATERS_KURZICK_MISSION_OUTPOST], _ ; Gatekeeper Dedrick
		[$GC_I_MAP_ID_UNWAKING_WATERS_EXPLORABLE, $GC_I_MAP_ID_UNWAKING_WATERS_LUXON_MISSION_OUTPOST]] ; Hylas

; Maps only entered through a mission, a quest or an NPC
Global $g_a_Vanquisher_UnlockNoWalkIn[] = [ _
		$GC_I_MAP_ID_SENJIS_CORNER, _
		$GC_I_MAP_ID_ZIN_KU_CORRIDOR, _
		$GC_I_MAP_ID_ALTRUMM_RUINS_OUTPOST, _
		$GC_I_MAP_ID_ZOS_SHIVROS_CHANNEL_OUTPOST, _
		$GC_I_MAP_ID_HARVEST_TEMPLE, _
		$GC_I_MAP_ID_IMPERIAL_SANCTUM_OUTPOST, _
		$GC_I_MAP_ID_VASBURG_ARMORY, _
		$GC_I_MAP_ID_THE_AMNOON_OASIS, _
		$GC_I_MAP_ID_EMBER_LIGHT_CAMP, _
		$GC_I_MAP_ID_NAHPUI_QUARTER_OUTPOST, _
		$GC_I_MAP_ID_TAHNNAKAI_TEMPLE_OUTPOST, _
		$GC_I_MAP_ID_ARBORSTONE_OUTPOST, _
		$GC_I_MAP_ID_BOREAS_SEABED_OUTPOST, _
		$GC_I_MAP_ID_SUNJIANG_DISTRICT_OUTPOST, _
		$GC_I_MAP_ID_THE_ETERNAL_GROVE_OUTPOST, _
		$GC_I_MAP_ID_GYALA_HATCHERY_OUTPOST, _
		$GC_I_MAP_ID_UNWAKING_WATERS_KURZICK_MISSION_OUTPOST, _
		$GC_I_MAP_ID_UNWAKING_WATERS_LUXON_MISSION_OUTPOST, _
		$GC_I_MAP_ID_RAISU_PALACE_OUTPOST, _
		$GC_I_MAP_ID_VIZUNAH_SQUARE_LOCAL_QUARTER, _
		$GC_I_MAP_ID_VIZUNAH_SQUARE_FOREIGN_QUARTER, _
		$GC_I_MAP_ID_ZEN_DAIJUN_OUTPOST, _
		$GC_I_MAP_ID_MINISTER_CHOS_ESTATE_OUTPOST]

; True when walking from map From into map To is impossible (closed portal or NPC gate)
Func _Vanquisher_UnlockLinkClosed($a_i_From, $a_i_To)
	For $l_i_Row = 0 To UBound($g_a_Vanquisher_UnlockClosedLinks) - 1
		If $g_a_Vanquisher_UnlockClosedLinks[$l_i_Row][0] = $a_i_From And $g_a_Vanquisher_UnlockClosedLinks[$l_i_Row][1] = $a_i_To Then Return True
	Next
	Return False
EndFunc

; Unlocked for this character, and (Multibox) for every follower the hook counts. A broken hook counts as True.
Func _Vanquisher_UnlockHave($a_i_Map)
	If Not Map_IsMapUnlocked($a_i_Map) Then Return False
	If $g_s_Vanquisher_UnlockHaveFunc = "" Then Return True
	Local $l_b_R = Call($g_s_Vanquisher_UnlockHaveFunc, $a_i_Map)
	If @error = 0xDEAD And @extended = 0xBEEF Then Return True
	Return $l_b_R
EndFunc

; True when the map is only entered through a mission, a quest or an NPC
Func _Vanquisher_UnlockNoWalkIn($a_i_Map)
	For $l_i_Row = 0 To UBound($g_a_Vanquisher_UnlockNoWalkIn) - 1
		If $g_a_Vanquisher_UnlockNoWalkIn[$l_i_Row] = $a_i_Map Then Return True
	Next
	Return False
EndFunc

; Walking route to $a_i_Target as rows of [MapID, PortalX, PortalY]: row 0 is the start map, the last row the target (portal 0,0).
; $a_i_From = 0 starts at the nearest unlocked outpost. $a_i_MinParty > 0 skips outposts that can't hold that party.
; Empty [0][3] when there's no route. BFS backwards from the target over Map_GetConnectedMaps.
Func _Vanquisher_UnlockFindRoute($a_i_Target, $a_i_MinParty, $a_i_From = 0)
	Local $l_a_Empty[0][3]
	If $a_i_Target <= 0 Or $a_i_Target >= 1000 Then Return $l_a_Empty
	If $a_i_MinParty > 0 And Map_IsOutpost($a_i_Target) And Map_GetAreaInfo($a_i_Target, "MaxPartySize") < $a_i_MinParty Then Return $l_a_Empty
	If $a_i_From = $a_i_Target Or ($a_i_From = 0 And Map_IsOutpost($a_i_Target) And _Vanquisher_UnlockHave($a_i_Target)) Then
		Local $l_a_Self[1][3] = [[$a_i_Target, 0, 0]]
		Return $l_a_Self
	EndIf

	; Indexed by map id. Parent = the next map toward the target; PortalX/Y = the exit from that map to its parent.
	Local $l_a_Visited[1000], $l_a_Parent[1000], $l_a_PortalX[1000], $l_a_PortalY[1000], $l_a_Queue[1000]
	For $l_i_Id = 0 To 999
		$l_a_Visited[$l_i_Id] = False
		$l_a_Parent[$l_i_Id] = -1
	Next
	$l_a_Visited[$a_i_Target] = True
	$l_a_Queue[0] = $a_i_Target
	Local $l_i_QueueStart = 0, $l_i_QueueEnd = 1, $l_i_Start = -1

	While $l_i_QueueStart < $l_i_QueueEnd
		Local $l_i_Cur = $l_a_Queue[$l_i_QueueStart]
		$l_i_QueueStart += 1
		; A no-walk-in map can't be entered from any neighbour unless it's already unlocked
		If _Vanquisher_UnlockNoWalkIn($l_i_Cur) And Not _Vanquisher_UnlockHave($l_i_Cur) Then ContinueLoop

		Local $l_a_Connected = Map_GetConnectedMaps($l_i_Cur)
		If Not IsArray($l_a_Connected) Then ContinueLoop
		For $l_i_N = 0 To UBound($l_a_Connected) - 1
			Local $l_i_Nb = $l_a_Connected[$l_i_N] ; the walk goes Nb -> Cur
			If $l_i_Nb < 0 Or $l_i_Nb >= 1000 Then ContinueLoop
			If $l_a_Visited[$l_i_Nb] Then ContinueLoop
			If _Vanquisher_UnlockLinkClosed($l_i_Nb, $l_i_Cur) Then ContinueLoop
			Local $l_b_NbOutpost = Map_IsOutpost($l_i_Nb)
			; The start map is exempt: the party is already standing there
			If $a_i_MinParty > 0 And $l_b_NbOutpost And Not ($a_i_From <> 0 And $l_i_Nb = $a_i_From) And Map_GetAreaInfo($l_i_Nb, "MaxPartySize") < $a_i_MinParty Then ContinueLoop
			Local $l_a_Portal = Map_GetExitPortalsCoords($l_i_Nb, $l_i_Cur)
			If Not IsArray($l_a_Portal) Then ContinueLoop

			$l_a_Visited[$l_i_Nb] = True
			$l_a_Parent[$l_i_Nb] = $l_i_Cur
			$l_a_PortalX[$l_i_Nb] = $l_a_Portal[0]
			$l_a_PortalY[$l_i_Nb] = $l_a_Portal[1]

			If $a_i_From <> 0 Then
				If $l_i_Nb = $a_i_From Then
					$l_i_Start = $l_i_Nb
					ExitLoop 2
				EndIf
			ElseIf $l_b_NbOutpost And _Vanquisher_UnlockHave($l_i_Nb) Then
				$l_i_Start = $l_i_Nb
				ExitLoop 2
			EndIf

			$l_a_Queue[$l_i_QueueEnd] = $l_i_Nb
			$l_i_QueueEnd += 1
		Next
	WEnd
	If $l_i_Start = -1 Then Return $l_a_Empty

	; Rows from the start map along the parents to the target
	Local $l_i_Count = 1, $l_i_Map = $l_i_Start
	While $l_i_Map <> $a_i_Target
		$l_i_Map = $l_a_Parent[$l_i_Map]
		$l_i_Count += 1
	WEnd
	Local $l_a_Route[$l_i_Count][3]
	$l_i_Map = $l_i_Start
	For $l_i_Row = 0 To $l_i_Count - 1
		$l_a_Route[$l_i_Row][0] = $l_i_Map
		If $l_i_Map = $a_i_Target Then
			$l_a_Route[$l_i_Row][1] = 0
			$l_a_Route[$l_i_Row][2] = 0
		Else
			$l_a_Route[$l_i_Row][1] = $l_a_PortalX[$l_i_Map]
			$l_a_Route[$l_i_Row][2] = $l_a_PortalY[$l_i_Map]
			$l_i_Map = $l_a_Parent[$l_i_Map]
		EndIf
	Next
	Return $l_a_Route
EndFunc

; Smallest party the route's outposts must hold: 0 for a mission (the party is set in Embark Beach later) or with the smaller-party option
Func _Vanquisher_UnlockMinParty($a_b_Mission)
	If $a_b_Mission Or $g_b_Vanquisher_UnlockSmaller Then Return 0
	Return GetPartySize()
EndFunc

; True when walking to this map failed before on this character
Func _Vanquisher_UnlockFailedBefore($a_i_Target)
	Return Number(IniRead($VANQUISHER_CHAR_INI_LOCAL, "UnlockFailed", Player_GetCharName() & "|" & $a_i_Target, 0)) = 1
EndFunc

; Map name for the log
Func _Vanquisher_UnlockMapName($a_i_Map)
	If $a_i_Map < 1 Or $a_i_Map > UBound($g_a2D_MapArray) Then Return "map " & $a_i_Map
	Return $g_a2D_MapArray[$a_i_Map - 1][1]
EndFunc

; Route from here: from the current explorable, else from the nearest unlocked outpost
Func _Vanquisher_UnlockRouteFromHere($a_i_Target, $a_i_MinParty)
	If Map_GetInstanceInfo("IsExplorable") Then Return _Vanquisher_UnlockFindRoute($a_i_Target, $a_i_MinParty, GetMapID())
	Return _Vanquisher_UnlockFindRoute($a_i_Target, $a_i_MinParty)
EndFunc

; Set by _Vanquisher_UnlockWalkTo: True when its False came from the route itself (a portal that won't take the party,
; the leg cap, no portal coords). Only those are remembered as failed; travel and wipe failures are tried again later.
Global $g_b_Vanquisher_UnlockRouteFailed = False
; Hard Mode needed on the walk to the outpost left pending (False for a direct bounty, which goes ahead without it)
Global $g_b_Vanquisher_UnlockPendingHM = True

; Gets the character onto map $a_i_Target (an outpost or an explorable) along the route, leg by leg.
; $a_b_ForJob: a vanquish/bounty walk, which sets the job's Hard Mode and team in the route's start outpost.
; $a_b_HMNeeded False: no Hard Mode only warns (as _Vanquisher_ApplyDifficulty).
Func _Vanquisher_UnlockWalkTo($a_i_Target, $a_i_MinParty, $a_b_ForJob = False, $a_b_HMNeeded = True)
	Global $boolrun, $DeadOnTheRun
	$g_b_Vanquisher_UnlockRouteFailed = False
	If GetMapID() = $a_i_Target Then Return True
	; Keeps the vanquish checks (left the route zone, vanquish complete) out of the walk
	Local $l_b_TransitBefore = $g_b_Vanquisher_TransitOnly
	$g_b_Vanquisher_TransitOnly = True
	; Left set from an earlier wipe, every AggroMoveTo returns at once
	$DeadOnTheRun = 0

	Local $l_s_Name = _Vanquisher_UnlockMapName($a_i_Target)
	Local $l_a_Route[0][3], $l_i_Count = 0
	Local $l_b_Ok = False, $l_b_Plan = True, $l_i_Replans = 0, $l_i_RespawnReplans = 0
	Local $l_i_LastIdx = -1, $l_i_BestIdx = -1, $l_i_LegTries = 0, $l_i_Wipes = 0, $l_i_Legs = 0
	; Party size the walk set out with: an outpost on the way smaller than this gets the team hook
	Local $l_b_Applied = Not $a_b_ForJob, $l_i_PartySize = GetPartySize()

	While True
		If _Vanquisher_ShouldStop() Then ExitLoop
		Local $l_i_Cur = GetMapID()
		If $l_i_Cur = $a_i_Target Then
			$l_b_Ok = True
			ExitLoop
		EndIf

		Local $l_b_JustPlanned = False
		If $l_b_Plan Then
			$l_b_Plan = False
			$l_b_JustPlanned = True
			$l_a_Route = _Vanquisher_UnlockRouteFromHere($a_i_Target, $a_i_MinParty)
			$l_i_Count = UBound($l_a_Route)
			If $l_i_Count = 0 Then
				CurrentAction("No way to walk to " & $l_s_Name & ".")
				ExitLoop
			EndIf
			CurrentAction("Unlocking " & $l_s_Name & ": " & ($l_i_Count - 1) & " maps from " & _Vanquisher_UnlockMapName($l_a_Route[0][0]) & ".")
			$l_i_LastIdx = -1
			$l_i_BestIdx = -1
			$l_i_LegTries = 0
			$l_i_Legs = 0
		EndIf

		Local $l_i_Idx = -1
		For $l_i_Row = 0 To $l_i_Count - 1
			If $l_a_Route[$l_i_Row][0] = $l_i_Cur Then
				$l_i_Idx = $l_i_Row
				ExitLoop
			EndIf
		Next
		If $l_i_Idx < 0 Then
			If $l_b_JustPlanned Then
				; Not on the route: travel to its start
				For $l_i_Try = 1 To 3
					If _Vanquisher_ShouldStop() Then ExitLoop
					TravelTo($l_a_Route[0][0])
					WaitForLoad()
					If GetMapID() = $l_a_Route[0][0] Then ExitLoop
				Next
				If GetMapID() <> $l_a_Route[0][0] Then
					If Not _Vanquisher_ShouldStop() Then CurrentAction("Couldn't travel to " & _Vanquisher_UnlockMapName($l_a_Route[0][0]) & ".")
					ExitLoop
				EndIf
				ContinueLoop
			EndIf
			If $l_i_Replans >= 1 Then
				CurrentAction("Off the route in " & _Vanquisher_UnlockMapName($l_i_Cur) & ".")
				ExitLoop
			EndIf
			$l_i_Replans += 1
			CurrentAction("Off the route in " & _Vanquisher_UnlockMapName($l_i_Cur) & " — re-planning.")
			$l_b_Plan = True
			ContinueLoop
		EndIf
		If $l_i_Idx >= $l_i_Count - 1 Then ExitLoop ; the last row is the target, handled above

		; The job's Hard Mode and team before leaving the route's start outpost. Not set isn't a route failure.
		If Not $l_b_Applied And $l_i_Idx = 0 And Map_GetInstanceInfo("IsOutpost") Then
			$l_b_Applied = True
			If Not _Vanquisher_ApplyDifficulty($a_b_HMNeeded) Then
				CurrentAction("Not walking to " & $l_s_Name & " without Hard Mode.")
				ExitLoop
			EndIf
			$l_i_PartySize = GetPartySize()
		EndIf

		; A new map: the team hook in outposts on the way. Only a map further on than any before gives fresh
		; leg tries; a step back (and the way forward again) keeps them, so bouncing between maps runs out of tries.
		If $l_i_Idx <> $l_i_LastIdx Then
			If $l_i_Idx > $l_i_BestIdx Then
				$l_i_BestIdx = $l_i_Idx
				$l_i_LegTries = 0
			EndIf
			$l_i_LastIdx = $l_i_Idx
			; An outpost smaller than the party kicks the extras from the bottom: the hook loads a proper team for it
			If $g_s_Vanquisher_UnlockTeamHook <> "" And Map_GetInstanceInfo("IsOutpost") _
					And Map_GetAreaInfo($l_i_Cur, "MaxPartySize") < $l_i_PartySize Then Call($g_s_Vanquisher_UnlockTeamHook)
			If _Vanquisher_ShouldStop() Then ExitLoop
		EndIf

		$l_i_LegTries += 1
		Local $l_s_Next = _Vanquisher_UnlockMapName($l_a_Route[$l_i_Idx + 1][0])
		If $l_i_LegTries > $VANQUISHER_UNLOCK_LEG_TRIES Then
			CurrentAction("Couldn't get to " & $l_s_Next & " after " & $VANQUISHER_UNLOCK_LEG_TRIES & " tries.")
			$g_b_Vanquisher_UnlockRouteFailed = True
			ExitLoop
		EndIf
		Local $l_f_PortalX = $l_a_Route[$l_i_Idx][1], $l_f_PortalY = $l_a_Route[$l_i_Idx][2]
		If $l_f_PortalX = 0 And $l_f_PortalY = 0 Then
			CurrentAction("No portal known to " & $l_s_Next & ".")
			$g_b_Vanquisher_UnlockRouteFailed = True
			ExitLoop
		EndIf
		CurrentAction("To " & $l_s_Next & " (" & ($l_i_Idx + 1) & "/" & ($l_i_Count - 1) & ")" & _
				($l_i_LegTries > 1 ? ", try " & $l_i_LegTries & "/" & $VANQUISHER_UNLOCK_LEG_TRIES : "") & ".")

		Local $l_a_Path = _Vanquisher_CaravanAutoPath($l_f_PortalX, $l_f_PortalY)
		If Not IsArray($l_a_Path) Then
			; No walked or Pathfinder path: head straight for the portal
			Local $l_a_Direct[1][2]
			$l_a_Direct[0][0] = $l_f_PortalX
			$l_a_Direct[0][1] = $l_f_PortalY
			$l_a_Path = $l_a_Direct
		EndIf
		_Vanquisher_RunAggroPortalPath($l_a_Path, 1450, "to " & $l_s_Next & " ")

		If GetMapID() <> $l_i_Cur Or Map_GetInstanceInfo("IsLoading") Then
			_Vanquisher_NextDoorWaitLoaded()
			; Every map change is a leg: more than twice the route's length means it's going round in circles
			$l_i_Legs += 1
			If $l_i_Legs > 2 * $l_i_Count Then
				CurrentAction("Too many maps on the way to " & $l_s_Name & ".")
				$g_b_Vanquisher_UnlockRouteFailed = True
				ExitLoop
			EndIf
			ContinueLoop
		EndIf
		If GetIsDead(-2) Or $DeadOnTheRun Then
			$l_i_LegTries -= 1 ; a wipe isn't a failed try at the portal
			$l_i_Wipes += 1
			If $l_i_Wipes > $VANQUISHER_UNLOCK_MAX_WIPES Then
				CurrentAction("Too many wipes on the way to " & $l_s_Name & " — skipping for now.")
				ExitLoop
			EndIf
			CurrentAction("Wipe " & $l_i_Wipes & "/" & $VANQUISHER_UNLOCK_MAX_WIPES & " on the way to " & $l_s_Name & ".")
			If _Vanquisher_WaitForRespawn() Then
				$DeadOnTheRun = 0
			Else
				; Stopped, or no respawn came and it resigned to an outpost
				If Not $boolrun Or Map_GetInstanceInfo("IsExplorable") Or $l_i_RespawnReplans >= 1 Then ExitLoop
				; Only that resign set it: the walk carries on from where the party landed
				$g_b_Vanquisher_AbortRoute = False
				$DeadOnTheRun = 0
				$l_i_RespawnReplans += 1
				$l_b_Plan = True
			EndIf
		EndIf
		; Still on this map: the next pass is another try at the same portal
	WEnd

	$g_b_Vanquisher_TransitOnly = $l_b_TransitBefore
	Return $l_b_Ok
EndFunc

; True once $a_i_Target is unlocked: walks there when it isn't. A route failure (not a Stop) is remembered for this character.
; $a_b_ForJob, $a_b_HMNeeded as _Vanquisher_UnlockWalkTo.
Func _Vanquisher_UnlockOutpost($a_i_Target, $a_i_MinParty, $a_b_ForJob = False, $a_b_HMNeeded = True)
	If _Vanquisher_UnlockHave($a_i_Target) Then Return True
	Local $l_s_Name = _Vanquisher_UnlockMapName($a_i_Target)
	If _Vanquisher_UnlockFailedBefore($a_i_Target) Then
		CurrentAction($l_s_Name & ": unlocking failed before on this character — skipping.")
		Return False
	EndIf
	If _Vanquisher_UnlockNoWalkIn($a_i_Target) Then
		CurrentAction($l_s_Name & " only opens through a mission or quest — skipping.")
		Return False
	EndIf
	Local $l_a_Route = _Vanquisher_UnlockRouteFromHere($a_i_Target, $a_i_MinParty)
	If UBound($l_a_Route) = 0 Then
		CurrentAction("No way to walk to " & $l_s_Name & ($a_i_MinParty > 0 ? " without a smaller party" : "") & " — skipping.")
		Return False
	EndIf
	If Not _Vanquisher_UnlockWalkTo($a_i_Target, $a_i_MinParty, $a_b_ForJob, $a_b_HMNeeded) Then
		; Multibox (hook set): a failure may be a follower's, never remembered against this character
		If $g_b_Vanquisher_UnlockRouteFailed And Not _Vanquisher_ShouldStop() And $g_s_Vanquisher_UnlockHaveFunc = "" Then IniWrite($VANQUISHER_CHAR_INI_LOCAL, "UnlockFailed", Player_GetCharName() & "|" & $a_i_Target, 1)
		Return False
	EndIf
	Return _Vanquisher_UnlockHave($a_i_Target)
EndFunc

; Farm map of the next queued zone, or 0 when there isn't one
Func _Vanquisher_UnlockNextFarmMap()
	If $g_i_VanquisherZoneQueueIndex + 1 >= UBound($g_a_VanquisherZoneQueue) Then Return 0
	Local $l_s_Next = _Vanquisher_ZoneTitle($g_a_VanquisherZoneQueue[$g_i_VanquisherZoneQueueIndex + 1])
	If IsDeclared($l_s_Next & "_Map") Then Return Number(Eval($l_s_Next & "_Map"))
	Return 0
EndFunc

; "before" when the outpost is on the way to this zone's farm map (unlock it first), "after" when the next zone lies nearer
; to it (do the job, then unlock). Hop count stands in for walking distance; a side with no route counts as infinitely far.
Func _Vanquisher_UnlockWhen($a_i_Outpost, $a_i_FarmMap, $a_i_NextFarm)
	If $a_i_NextFarm = 0 Then Return "after"
	Local $l_a_ToFarm = _Vanquisher_UnlockFindRoute($a_i_FarmMap, 0, $a_i_Outpost)
	Local $l_a_ToNext = _Vanquisher_UnlockFindRoute($a_i_NextFarm, 0, $a_i_Outpost)
	Local $l_i_HopsFarm = 1000000, $l_i_HopsNext = 1000000
	If UBound($l_a_ToFarm) > 0 Then $l_i_HopsFarm = UBound($l_a_ToFarm) - 1
	If UBound($l_a_ToNext) > 0 Then $l_i_HopsNext = UBound($l_a_ToNext) - 1
	If $l_i_HopsFarm >= 1000000 Then Return "after"
	If $l_i_HopsFarm <= $l_i_HopsNext Then Return "before"
	Return "after"
EndFunc

; Gets the character on the way to the job: in the unlocked outpost ("before") or in the farm map with the unlock left
; pending for the end of the zone ("after"). True when it's in either. $a_b_HMNeeded as _Vanquisher_UnlockWalkTo.
Func _Vanquisher_UnlockGetThere($a_i_Outpost, $a_i_FarmMap, $a_b_HMNeeded = True)
	If _Vanquisher_UnlockWhen($a_i_Outpost, $a_i_FarmMap, _Vanquisher_UnlockNextFarmMap()) = "before" Then
		If _Vanquisher_UnlockOutpost($a_i_Outpost, _Vanquisher_UnlockMinParty(False), True, $a_b_HMNeeded) Then Return True
		If _Vanquisher_ShouldStop() Then Return False
		; Not unlocked: the job itself may still be reachable
		CurrentAction("Couldn't unlock " & _Vanquisher_UnlockMapName($a_i_Outpost) & " — going on to the job.")
		Return _Vanquisher_UnlockWalkTo($a_i_FarmMap, _Vanquisher_UnlockMinParty(False), True, $a_b_HMNeeded)
	EndIf

	Local $l_s_Name = _Vanquisher_UnlockMapName($a_i_Outpost)
	Local $l_i_MinParty = _Vanquisher_UnlockMinParty(False)
	If _Vanquisher_UnlockNoWalkIn($a_i_Outpost) Or _Vanquisher_UnlockFailedBefore($a_i_Outpost) Then
		; Nothing to unlock later: just get to the job
	ElseIf $l_i_MinParty = 0 Or Map_GetAreaInfo($a_i_Outpost, "MaxPartySize") >= $l_i_MinParty Then
		CurrentAction($l_s_Name & " is locked — in through " & _Vanquisher_UnlockMapName($a_i_FarmMap) & " first, unlocking it after.")
		$g_i_Vanquisher_UnlockPending = $a_i_Outpost
		$g_b_Vanquisher_UnlockPendingHM = $a_b_HMNeeded
	Else
		CurrentAction($l_s_Name & " is too small for this party — not unlocking it.")
	EndIf
	Return _Vanquisher_UnlockWalkTo($a_i_FarmMap, $l_i_MinParty, True, $a_b_HMNeeded)
EndFunc

; End of a zone: walks to the outpost left pending, if any. True when it ended up unlocked.
Func _Vanquisher_UnlockPendingNow()
	Global $boolrun
	If $g_i_Vanquisher_UnlockPending = 0 Or Not $boolrun Or Not $g_b_Vanquisher_UnlockOutposts Then Return False
	Local $l_i_Outpost = $g_i_Vanquisher_UnlockPending
	$g_i_Vanquisher_UnlockPending = 0
	CurrentAction("Zone done — on to " & _Vanquisher_UnlockMapName($l_i_Outpost) & " to unlock it.")
	; FinishRun has set both flags; the walk needs them off, and they go back as they were
	Local $l_b_AbortBefore = $g_b_Vanquisher_AbortRoute, $l_b_FinishedBefore = $g_b_Vanquisher_RunFinished
	$g_b_Vanquisher_AbortRoute = False
	$g_b_Vanquisher_RunFinished = False
	Local $l_b_Ok = _Vanquisher_UnlockOutpost($l_i_Outpost, _Vanquisher_UnlockMinParty(False), True, $g_b_Vanquisher_UnlockPendingHM)
	$g_b_Vanquisher_AbortRoute = $l_b_AbortBefore
	$g_b_Vanquisher_RunFinished = $l_b_FinishedBefore
	Return $l_b_Ok
EndFunc
