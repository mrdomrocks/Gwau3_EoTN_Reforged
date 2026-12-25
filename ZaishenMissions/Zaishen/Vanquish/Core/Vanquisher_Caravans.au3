#include-once
#include "Vanquisher_PathfinderMaps.au3"

; Caravan mode: walk zone to zone from a start outpost, vanquishing ticked zones and passing through the rest.
; Each caravan: start outpost, its exit path, then zones in walking order with each zone's exit path (name of a
; Global [n][2] X,Y array, last point = portal; "" = Pathfinder to Map_GetExitPortalsCoords). Recorded paths win
; and are joined at their nearest point.

Global Const $VANQUISHER_CARAVAN_AGGRO_RANGE = 1450
Global Const $VANQUISHER_CARAVAN_JOIN_RANGE = 1500 ; start at the path's first point when this close to it
Global Const $VANQUISHER_CARAVAN_LINK_TRIES = 3
; Beyond this from the join point, WalkNet/Pathfinder leads onto the path. Short: the nearest point can be behind a wall.
Global Const $VANQUISHER_CARAVAN_DIRECT_RANGE = 300
Global $g_i_Vanquisher_CaravanAt = -1 ; step the caravan last walked into (-1 = not known yet)

Func _Vanquisher_CaravanIDs()
    Local $l_a_IDs[] = ["ToA_Ascalon", "ToA_Maguuma", "CampRankor_BeaconsPerch"]
    Return $l_a_IDs
EndFunc

Func _Vanquisher_CaravanName($a_s_ID)
    Switch $a_s_ID
        Case "ToA_Ascalon"
            Return "ToA caravan → Ascalon"
        Case "ToA_Maguuma"
            Return "ToA caravan → Maguuma Jungle"
        Case "CampRankor_BeaconsPerch"
            Return "Camp Rankor caravan → Beacon's Perch"
    EndSwitch
    Return ""
EndFunc

Func _Vanquisher_CaravanStartOutpost($a_s_ID)
    Switch $a_s_ID
        Case "ToA_Ascalon", "ToA_Maguuma"
            Return Eval("TheBlackCurtain_Outpost") ; Temple of the Ages (LocationsIDS.au3 loads after this file)
        Case "CampRankor_BeaconsPerch"
            Return Eval("SnakeDance_Outpost") ; Camp Rankor
    EndSwitch
    Return 0
EndFunc

Func _Vanquisher_CaravanStartName($a_s_ID)
    Switch $a_s_ID
        Case "ToA_Ascalon", "ToA_Maguuma"
            Return "Temple of the Ages"
        Case "CampRankor_BeaconsPerch"
            Return "Camp Rankor"
    EndSwitch
    Return ""
EndFunc

Func _Vanquisher_CaravanEntryPath($a_s_ID)
    Switch $a_s_ID
        Case "ToA_Ascalon", "ToA_Maguuma"
            Return "aTheBlackCurtainOutpostPath"
        Case "CampRankor_BeaconsPerch"
            Return "aSnakeDanceOutpostPath"
    EndSwitch
    Return ""
EndFunc

; [n][3]: zone title, exit path name, True = walk back out of a dead end (no vanquish on this step)
Func _Vanquisher_CaravanSteps($a_s_ID)
    Switch $a_s_ID
        Case "ToA_Ascalon"
            ; Flame Temple Corridor and Dragon's Gullet: dead end off Diessa Lowlands
            Local $l_a_Ascalon[21][3] = [ _
                ["TheBlackCurtain", "aCursedLandsTransitPath", False], _
                ["CursedLands", "aNeboTerraceTransit2Path", False], _
                ["NeboTerrace", "aNeboTerraceToNorthKrytaProvincePath", False], _
                ["NorthKrytaProvince", "aNorthKrytaProvinceToScoundrelsRisePath", False], _
                ["ScoundrelsRise", "aGriffonsMouthTransitPath", False], _
                ["GriffonsMouth", "aGriffonsMouthToDeldrimorBowlPath", False], _
                ["DeldrimorBowl", "aDeldrimorBowlToAnvilRockPath", False], _
                ["AnvilRock", "aIronHorseMineTransitPath", False], _
                ["IronHorseMine", "aIronHorseMineToTravelersValePath", False], _
                ["TravelersVale", "aAscalonFoothillsTransitPath", False], _
                ["AscalonFoothills", "aDiessaLowlandsTransitPath", False], _
                ["DiessaLowlands", "aFlameTempleCorridorTransitPath", False], _
                ["FlameTempleCorridor", "aDragonsGulletTransit2Path", False], _
                ["DragonsGullet", "aTheBreachReturnFromDGPath", False], _
                ["FlameTempleCorridor", "aTheBreachReturnFromFTCPath", True], _
                ["DiessaLowlands", "aTheBreachTransitPath", True], _
                ["TheBreach", "aOldAscalonTransitPath", False], _
                ["OldAscalon", "aRegentValleyTransitPath", False], _
                ["RegentValley", "aPockmarkFlatsTransitPath", False], _
                ["PockmarkFlats", "aEasternFrontierTransitPath", False], _
                ["EasternFrontier", "", False]]
            Return $l_a_Ascalon
        Case "ToA_Maguuma"
            ; Reed Bog and The Falls: dead end off Ettin's Back
            Local $l_a_Maguuma[13][3] = [ _
                ["TheBlackCurtain", "aTalmarkWildernessTransitPath", False], _
                ["TalmarkWilderness", "aMajestysRestTransit2Path", False], _
                ["MajestysRest", "", False], _
                ["SageLands", "", False], _
                ["MamnoonLagoon", "", False], _
                ["Silverwood", "", False], _
                ["EttinsBack", "aReedBogTransitPath", False], _
                ["ReedBog", "aTheFallsTransit2Path", False], _
                ["TheFalls", "", False], _
                ["ReedBog", "", True], _
                ["EttinsBack", "", True], _
                ["DryTop", "", False], _
                ["TangleRoot", "", False]]
            Return $l_a_Maguuma
        Case "CampRankor_BeaconsPerch"
            ; Lornar's Pass ends at the Beacon's Perch portal, so the caravan finishes there
            Local $l_a_Rankor[3][3] = [ _
                ["SnakeDance", "aDreadnoughtsDriftTransitPath", False], _
                ["DreadnoughtsDrift", "aLornarsPassTransit2Path", False], _
                ["LornarsPass", "", False]]
            Return $l_a_Rankor
    EndSwitch
    Local $l_a_None[0][3]
    Return $l_a_None
EndFunc

Func _Vanquisher_CaravanStepIsReturn($a_s_ID, $a_i_Step)
    Local $l_a_Steps = _Vanquisher_CaravanSteps($a_s_ID)
    If $a_i_Step < 0 Or $a_i_Step >= UBound($l_a_Steps) Then Return False
    Return $l_a_Steps[$a_i_Step][2]
EndFunc

; The step the party is on (a map can hold two steps: out and back). Toward $a_i_Target, the map's last step before
; it (skips an unticked dead end); else the step last walked into, else the map's first.
Func _Vanquisher_CaravanCurrentStep($a_s_ID, $a_i_Map, $a_i_Target = -1)
    Local $l_i_First = _Vanquisher_CaravanStepOfMap($a_s_ID, $a_i_Map)
    If $l_i_First < 0 Or $a_i_Target < 0 Or $l_i_First >= $a_i_Target Then
        If $g_i_Vanquisher_CaravanAt >= 0 And _Vanquisher_CaravanStepMap($a_s_ID, $g_i_Vanquisher_CaravanAt) = $a_i_Map Then Return $g_i_Vanquisher_CaravanAt
        Return $l_i_First
    EndIf
    Local $l_i_Best = $l_i_First
    For $l_i_Step = $l_i_First + 1 To $a_i_Target - 1
        If _Vanquisher_CaravanStepMap($a_s_ID, $l_i_Step) = $a_i_Map Then $l_i_Best = $l_i_Step
    Next
    Return $l_i_Best
EndFunc

Func _Vanquisher_CaravanActive()
    Return $g_s_Vanquisher_Caravan <> ""
EndFunc

Func _Vanquisher_CaravanStepMap($a_s_ID, $a_i_Step)
    Local $l_a_Steps = _Vanquisher_CaravanSteps($a_s_ID)
    If $a_i_Step < 0 Or $a_i_Step >= UBound($l_a_Steps) Then Return 0
    Return Eval($l_a_Steps[$a_i_Step][0] & "_Map")
EndFunc

; Path name of the link INTO a step: the outpost exit for step 0, the previous zone's exit otherwise
Func _Vanquisher_CaravanLinkName($a_s_ID, $a_i_Step)
    If $a_i_Step = 0 Then Return _Vanquisher_CaravanEntryPath($a_s_ID)
    Local $l_a_Steps = _Vanquisher_CaravanSteps($a_s_ID)
    If $a_i_Step < 0 Or $a_i_Step >= UBound($l_a_Steps) Then Return ""
    Return $l_a_Steps[$a_i_Step - 1][1]
EndFunc

Func _Vanquisher_CaravanLinkRecorded($a_s_ID, $a_i_Step)
    Local $l_s_Name = _Vanquisher_CaravanLinkName($a_s_ID, $a_i_Step)
    If $l_s_Name = "" Then Return False
    Local $l_a_Path = Eval($l_s_Name)
    Return IsArray($l_a_Path) And UBound($l_a_Path) > 0
EndFunc

; Portal [X, Y] of the link INTO a step, from the API's portal table (0 when it has none)
Func _Vanquisher_CaravanPortal($a_s_ID, $a_i_Step)
    Local $l_i_From = ($a_i_Step = 0) ? _Vanquisher_CaravanStartOutpost($a_s_ID) : _Vanquisher_CaravanStepMap($a_s_ID, $a_i_Step - 1)
    Local $l_i_To = _Vanquisher_CaravanStepMap($a_s_ID, $a_i_Step)
    If $l_i_From = 0 Or $l_i_To = 0 Then Return 0
    Local $l_a_Portal = Map_GetExitPortalsCoords($l_i_From, $l_i_To)
    If Not IsArray($l_a_Portal) Then Return 0
    Return $l_a_Portal
EndFunc

; Previously walked crossing into a step (_Vanquisher_ZoneConnection), or 0. Explorable-to-explorable only.
Func _Vanquisher_CaravanZoneLink($a_s_ID, $a_i_Step)
    If $a_i_Step < 1 Then Return 0
    Local $l_i_From = _Vanquisher_CaravanStepMap($a_s_ID, $a_i_Step - 1)
    Local $l_i_To = _Vanquisher_CaravanStepMap($a_s_ID, $a_i_Step)
    If $l_i_From = 0 Or $l_i_To = 0 Then Return 0
    Local $l_a_Link = _Vanquisher_ZoneConnection($l_i_From, $l_i_To)
    If @error Or Not IsArray($l_a_Link) Then Return 0
    Return $l_a_Link
EndFunc

; "recorded" (map-file path), "zones" (WalkNet\zones.txt crossing), "auto" (to the portal table's coords) or "" (none)
Func _Vanquisher_CaravanLinkKind($a_s_ID, $a_i_Step)
    If _Vanquisher_CaravanLinkRecorded($a_s_ID, $a_i_Step) Then Return "recorded"
    If IsArray(_Vanquisher_CaravanZoneLink($a_s_ID, $a_i_Step)) Then Return "zones"
    If IsArray(_Vanquisher_CaravanPortal($a_s_ID, $a_i_Step)) Then Return "auto"
    Return ""
EndFunc

; Reachable = every link up to the step can be walked. Cached per caravan (list redraws call it a lot).
Func _Vanquisher_CaravanReachable($a_s_ID, $a_i_Step)
    Static $s_s_ID = "", $s_ab_Reach[0]
    ; The Route tab is built before LocationsIDS.au3 declares the map IDs; don't cache an answer worked out without them
    If Not IsDeclared("TheBlackCurtain_Map") Then Return True
    If $s_s_ID <> $a_s_ID Then
        Local $l_i_Count = UBound(_Vanquisher_CaravanSteps($a_s_ID))
        ReDim $s_ab_Reach[$l_i_Count]
        Local $l_b_Reach = True
        For $l_i_Step = 0 To $l_i_Count - 1
            If $l_b_Reach And _Vanquisher_CaravanLinkKind($a_s_ID, $l_i_Step) = "" Then $l_b_Reach = False
            $s_ab_Reach[$l_i_Step] = $l_b_Reach
        Next
        $s_s_ID = $a_s_ID
    EndIf
    If $a_i_Step < 0 Or $a_i_Step >= UBound($s_ab_Reach) Then Return False
    Return $s_ab_Reach[$a_i_Step]
EndFunc

Func _Vanquisher_CaravanAutoLinkCount($a_s_ID)
    Local $l_i_Count = 0
    For $l_i_Step = 0 To UBound(_Vanquisher_CaravanSteps($a_s_ID)) - 1
        If _Vanquisher_CaravanLinkKind($a_s_ID, $l_i_Step) = "auto" Then $l_i_Count += 1
    Next
    Return $l_i_Count
EndFunc

; Load the GwAu3 Pathfinder plugin once. Its first use sets up the map data (Vanquisher_PathfinderMaps.au3).
Func _Vanquisher_PathfinderReady()
    If $g_hPathfinderDLL <> 0 And $g_hPathfinderDLL <> -1 Then Return True
    ; Off (the default): never loaded, nothing downloaded
    If Not $g_b_Vanquisher_UsePathfinder Then Return False
    $DLL_PATH = @ScriptDir & "\..\API\Plugins\Pathfinder\GWPathfinder.dll"
    If Not FileExists($DLL_PATH) Then Return False
    ; No maps it can load: not loaded at all (it would say every map is there and then find no path)
    If Not _Vanquisher_PathfinderGetMaps(StringLeft($DLL_PATH, StringInStr($DLL_PATH, "\", 0, -1) - 1)) Then Return False
    CurrentAction("Loading the Pathfinder plugin...")
    Local $l_b_Ready = Pathfinder_Initialize() <> 0
    ; The plugin's debug logging is on by default (a line per path)
    $g_bPathfinder_Debug = False
    Return $l_b_Ready
EndFunc

; The Pathfinder's instance type: 0 outpost, 1 explorable, -1 neither (loading), as its own movement code reads it
Func _Vanquisher_PathfinderInstance()
    Local $l_i_Type = Map_GetInstanceInfo("Type")
    Return ($l_i_Type = 0 Or $l_i_Type = 1) ? $l_i_Type : -1
EndFunc

; A walkable Pathfinder path. Pathfinder routes through teleporter pads (one hop across a cliff), so each one found
; is blocked for this map and the path recomputed (_Vanquisher_TeleporterTo handles no-way-round).
; Returns Pathfinder_FindPath's array, or 0 (@error). $a_f_FromX/Y: from there instead. $a_b_Quiet: no messages.
Func _Vanquisher_FindWalkPath($a_f_X, $a_f_Y, $a_i_DestLayer = -1, $a_f_FromX = Default, $a_f_FromY = Default, $a_b_Quiet = False)
    Local $l_i_Map = GetMapID()
    If $g_i_Vanquisher_TeleportBlocksMap <> $l_i_Map Then
        ReDim $g_a_Vanquisher_TeleportBlocks[0][3]
        $g_i_Vanquisher_TeleportBlocksMap = $l_i_Map
    EndIf
    If IsKeyword($a_f_FromX) And Not _Vanquisher_WaitForPosition() Then Return SetError(1, 0, 0)
    Local $l_f_MyX = Agent_GetAgentInfo(-2, "X"), $l_f_MyY = Agent_GetAgentInfo(-2, "Y")
    Local $l_i_Layer = Agent_GetAgentInfo(-2, "Plane")
    If Not IsKeyword($a_f_FromX) Then
        $l_f_MyX = $a_f_FromX
        $l_f_MyY = $a_f_FromY
        $l_i_Layer = -1
    EndIf
    For $l_i_Try = 1 To 8
        ; A pad blocked earlier can be the one we've just landed on, or the only way into where we're going
        Local $l_a_Blocks[UBound($g_a_Vanquisher_TeleportBlocks)][3], $l_i_Blocks = 0
        For $l_i_Blk = 0 To UBound($g_a_Vanquisher_TeleportBlocks) - 1
            If ComputeDistance($g_a_Vanquisher_TeleportBlocks[$l_i_Blk][0], $g_a_Vanquisher_TeleportBlocks[$l_i_Blk][1], $l_f_MyX, $l_f_MyY) < 700 _
                    Or ComputeDistance($g_a_Vanquisher_TeleportBlocks[$l_i_Blk][0], $g_a_Vanquisher_TeleportBlocks[$l_i_Blk][1], $a_f_X, $a_f_Y) < 700 Then ContinueLoop
            For $l_i_Col = 0 To 2
                $l_a_Blocks[$l_i_Blocks][$l_i_Col] = $g_a_Vanquisher_TeleportBlocks[$l_i_Blk][$l_i_Col]
            Next
            $l_i_Blocks += 1
        Next
        If $l_i_Blocks > 0 Then ReDim $l_a_Blocks[$l_i_Blocks][3]
        ; Instance type picks outpost vs explorable data where both share a map id
        Local $l_a_Path = Pathfinder_FindPath($l_i_Map, _Vanquisher_PathfinderInstance(), $l_f_MyX, $l_f_MyY, $l_i_Layer, $a_f_X, $a_f_Y, $a_i_DestLayer, _
                $l_i_Blocks > 0 ? $l_a_Blocks : 0)
        If @error Or Not IsArray($l_a_Path) Or UBound($l_a_Path) = 0 Then Return SetError(1, 0, 0)
        Local $l_i_Hop = -1
        For $l_i_Idx = 1 To UBound($l_a_Path) - 1
            If ComputeDistance($l_a_Path[$l_i_Idx - 1][0], $l_a_Path[$l_i_Idx - 1][1], $l_a_Path[$l_i_Idx][0], $l_a_Path[$l_i_Idx][1]) > $VANQUISHER_TELEPORT_HOP Then
                $l_i_Hop = $l_i_Idx
                ExitLoop
            EndIf
        Next
        If $l_i_Hop < 0 Then Return $l_a_Path
        ; Block both pads, except one we stand on or are headed for (that would leave no path at all)
        Local $l_i_Added = 0
        For $l_i_End = $l_i_Hop - 1 To $l_i_Hop
            Local $l_f_PX = $l_a_Path[$l_i_End][0], $l_f_PY = $l_a_Path[$l_i_End][1]
            If ComputeDistance($l_f_PX, $l_f_PY, $l_f_MyX, $l_f_MyY) < 700 Or ComputeDistance($l_f_PX, $l_f_PY, $a_f_X, $a_f_Y) < 700 Then ContinueLoop
            Local $l_i_Size = UBound($g_a_Vanquisher_TeleportBlocks)
            ReDim $g_a_Vanquisher_TeleportBlocks[$l_i_Size + 1][3]
            $g_a_Vanquisher_TeleportBlocks[$l_i_Size][0] = $l_f_PX
            $g_a_Vanquisher_TeleportBlocks[$l_i_Size][1] = $l_f_PY
            $g_a_Vanquisher_TeleportBlocks[$l_i_Size][2] = 500
            $l_i_Added += 1
        Next
        If $l_i_Added = 0 Then ExitLoop
        If $l_i_Try = 1 And Not $a_b_Quiet Then CurrentAction("Pathfinder's way goes through a teleporter — looking for a way round on foot.")
    Next
    If Not $a_b_Quiet Then CurrentAction("No way there on foot without a teleporter.")
    Return SetError(2, 0, 0)
EndFunc

; The teleporter row in $g_a_Vanquisher_Teleporters to take for (x, y) when there's no walking there: one whose
; platform we can walk to and whose landing spot can walk on to it. -1 when there's a way on foot, or no teleporter.
Func _Vanquisher_TeleporterTo($a_f_X, $a_f_Y)
    Local $l_i_Map = GetMapID(), $l_b_Any = False
    For $l_i_Row = 0 To UBound($g_a_Vanquisher_Teleporters) - 1
        If $g_a_Vanquisher_Teleporters[$l_i_Row][0] = $l_i_Map Then $l_b_Any = True
    Next
    If Not $l_b_Any Or Not _Vanquisher_PathfinderReady() Then Return -1
    _Vanquisher_FindWalkPath($a_f_X, $a_f_Y, -1, Default, Default, True)
    If Not @error Then Return -1
    For $l_i_Row = 0 To UBound($g_a_Vanquisher_Teleporters) - 1
        If $g_a_Vanquisher_Teleporters[$l_i_Row][0] <> $l_i_Map Then ContinueLoop
        _Vanquisher_FindWalkPath($g_a_Vanquisher_Teleporters[$l_i_Row][1], $g_a_Vanquisher_Teleporters[$l_i_Row][2], -1, Default, Default, True)
        If @error Then ContinueLoop
        _Vanquisher_FindWalkPath($a_f_X, $a_f_Y, -1, $g_a_Vanquisher_Teleporters[$l_i_Row][3], $g_a_Vanquisher_Teleporters[$l_i_Row][4], True)
        If Not @error Then Return $l_i_Row
    Next
    Return -1
EndFunc

; Walks to a teleporter platform, lights its 4 switches in order and steps on. True once across.
Func _Vanquisher_UseTeleporter($a_i_Row, $a_i_AggroRange)
    Local $l_f_PX = $g_a_Vanquisher_Teleporters[$a_i_Row][1], $l_f_PY = $g_a_Vanquisher_Teleporters[$a_i_Row][2]
    CurrentAction("No way there on foot — taking the teleporter at " & $l_f_PX & ", " & $l_f_PY & ".")
    ; Switch order found so far, kept across attempts
    Local $l_a_Order[4], $l_i_Known = 0, $l_a_Wrong[4] = [False, False, False, False]
    For $l_i_Attempt = 1 To $VANQUISHER_TELEPORTER_TRIES
        $g_b_Vanquisher_InTeleporter = True
        AggroMoveTo($l_f_PX, $l_f_PY, "teleporter platform", $a_i_AggroRange)
        $g_b_Vanquisher_InTeleporter = False
        If $DeadOnTheRun Or GetPartyDead() Or _Vanquisher_ShouldStop() Then Return False
        Local $l_a_Switches = _Vanquisher_TeleporterSwitches($l_f_PX, $l_f_PY)
        If UBound($l_a_Switches) < 4 Then
            CurrentAction("Can't find the teleporter's 4 switches — skipping it.")
            Return False
        EndIf
        If Not _Vanquisher_StepOnTeleporter($l_a_Switches, $l_f_PX, $l_f_PY) Then
            If $DeadOnTheRun Or GetPartyDead() Or _Vanquisher_ShouldStop() Then Return False
            CurrentAction("Stood on the platform but the switches didn't flash — trying again.")
            ContinueLoop
        EndIf
        If Not _Vanquisher_LightTeleporter($l_a_Switches, $a_i_AggroRange, $l_a_Order, $l_i_Known, $l_a_Wrong) Then
            If $DeadOnTheRun Or GetPartyDead() Or _Vanquisher_ShouldStop() Then Return False
            ContinueLoop
        EndIf
        CurrentAction("All four switches lit — stepping onto the teleporter.")
        For $l_i_Step = 1 To 3
            Move($l_f_PX, $l_f_PY, 0)
            Local $l_h_Wait = TimerInit()
            While TimerDiff($l_h_Wait) < 5000
                If ComputeDistance(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $l_f_PX, $l_f_PY) > 2500 Then
                    Sleep(1000) ; the party lands a moment later
                    CurrentAction("Teleported — landed at " & Round(Agent_GetAgentInfo(-2, "X")) & ", " & Round(Agent_GetAgentInfo(-2, "Y")) & ".")
                    Return True
                EndIf
                Sleep(100)
            WEnd
        Next
    Next
    CurrentAction("Couldn't get the teleporter to work — skipping it.")
    Return False
EndFunc

; Steps on the platform to arm the switches (all four flash ~1 s). True once the flash has ended, so it isn't
; mistaken for a wrong guess. False if it never came.
Func _Vanquisher_StepOnTeleporter(ByRef $a_a_Switches, $a_f_PX, $a_f_PY)
    Local $l_b_Flash = False, $l_h_Arrived = 0, $l_h_Wait = TimerInit()
    Move($a_f_PX, $a_f_PY, 0)
    While TimerDiff($l_h_Wait) < 15000
        If $DeadOnTheRun Or GetPartyDead() Or _Vanquisher_ShouldStop() Then Return False
        Local $l_i_Lit = _Vanquisher_TeleporterLitCount($a_a_Switches)
        If $l_i_Lit = 4 Then $l_b_Flash = True
        If $l_b_Flash And $l_i_Lit = 0 Then Return True
        If $l_h_Arrived = 0 Then
            If ComputeDistance(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $a_f_PX, $a_f_PY) < 60 Then
                $l_h_Arrived = TimerInit()
            ElseIf Not Agent_GetAgentInfo(-2, "IsMoving") Then
                Move($a_f_PX, $a_f_PY, 0)
            EndIf
        ElseIf Not $l_b_Flash And TimerDiff($l_h_Arrived) > 4000 Then
            Return False
        EndIf
        Sleep(50)
    WEnd
    Return False
EndFunc

; The agent IDs of a platform's switches: the 4 gadgets nearest it
Func _Vanquisher_TeleporterSwitches($a_f_X, $a_f_Y)
    Local $l_a_Gadgets = Agent_GetAgentArray(0x200)
    Local $l_a_Found[0][2]
    For $l_i_Idx = 1 To $l_a_Gadgets[0]
        Local $l_f_Dist = ComputeDistance(Agent_GetAgentInfo($l_a_Gadgets[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Gadgets[$l_i_Idx], "Y"), $a_f_X, $a_f_Y)
        If $l_f_Dist > 1200 Then ContinueLoop
        Local $l_i_Size = UBound($l_a_Found)
        ReDim $l_a_Found[$l_i_Size + 1][2]
        $l_a_Found[$l_i_Size][0] = $l_f_Dist
        $l_a_Found[$l_i_Size][1] = Agent_GetAgentInfo($l_a_Gadgets[$l_i_Idx], "ID")
    Next
    If UBound($l_a_Found) > 1 Then _ArraySort($l_a_Found)
    Local $l_a_IDs[UBound($l_a_Found) < 4 ? UBound($l_a_Found) : 4]
    For $l_i_Idx = 0 To UBound($l_a_IDs) - 1
        $l_a_IDs[$l_i_Idx] = $l_a_Found[$l_i_Idx][1]
    Next
    Return $l_a_IDs
EndFunc

Func _Vanquisher_TeleporterSwitchLit($a_i_ID)
    Return BitAND(Agent_GetAgentInfo($a_i_ID, "NameProperties"), $VANQUISHER_TELEPORTER_LIT) <> 0
EndFunc

Func _Vanquisher_TeleporterLitCount(ByRef $a_a_Switches)
    Local $l_i_Lit = 0
    For $l_i_Idx = 0 To UBound($a_a_Switches) - 1
        If _Vanquisher_TeleporterSwitchLit($a_a_Switches[$l_i_Idx]) Then $l_i_Lit += 1
    Next
    Return $l_i_Lit
EndFunc

; Waits (up to 3 s) for a wrong press's flash of all four to end
Func _Vanquisher_TeleporterWaitDark(ByRef $a_a_Switches)
    Local $l_h_Wait = TimerInit()
    While _Vanquisher_TeleporterLitCount($a_a_Switches) > 0 And TimerDiff($l_h_Wait) < 3000
        Sleep(100)
    WEnd
EndFunc

; Presses switch $a_i_Idx with $a_i_Known already lit. 1 = right, 0 = wrong (flash, sequence resets), -1 = nothing.
Func _Vanquisher_PressTeleporterSwitch(ByRef $a_a_Switches, $a_i_Idx, $a_i_Known)
    Local $l_i_ID = $a_a_Switches[$a_i_Idx]
    Local $l_f_SX = Agent_GetAgentInfo($l_i_ID, "X"), $l_f_SY = Agent_GetAgentInfo($l_i_ID, "Y")
    GoSignpost($l_i_ID)
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 12000
        If $DeadOnTheRun Or GetPartyDead() Or _Vanquisher_ShouldStop() Then Return -1
        Sleep(100)
        ; Judge only at the switch: the armed platform cycles the lights, which can look like this press
        If ComputeDistance(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $l_f_SX, $l_f_SY) > 300 Then ContinueLoop
        Local $l_i_Lit = _Vanquisher_TeleporterLitCount($a_a_Switches)
        If $a_i_Known < 3 Then
            If $l_i_Lit = 4 Then Return 0
            If $l_i_Lit = $a_i_Known + 1 And _Vanquisher_TeleporterSwitchLit($l_i_ID) Then
                Sleep(400) ; a flash lights all four together, so this one alone staying lit is the real thing
                If _Vanquisher_TeleporterLitCount($a_a_Switches) = $a_i_Known + 1 Then Return 1
                Return 0
            EndIf
        ElseIf $l_i_Lit = 4 Then
            ; The last switch: all four lit either way, but a wrong press's flash goes dark within a second
            Sleep(1500)
            Return _Vanquisher_TeleporterLitCount($a_a_Switches) = 4 ? 1 : 0
        EndIf
        ; Dark without a flash: the platform switched off (guessing took too long), so the press counts for nothing
        If $l_i_Lit < $a_i_Known Then Return -1
    WEnd
    Return -1
EndFunc

; Finds the switch order (random per instance) one switch at a time: a right press stays lit, a wrong one flashes
; and resets, so known ones are re-pressed after each miss. True once all four are lit. If the platform times out,
; False with progress kept in $a_a_Order/$a_i_Known/$a_a_Wrong for the next attempt.
Func _Vanquisher_LightTeleporter(ByRef $a_a_Switches, $a_i_AggroRange, ByRef $a_a_Order, ByRef $a_i_Known, ByRef $a_a_Wrong)
    ; (the flash from stepping on has been and gone: _Vanquisher_StepOnTeleporter waits for it)
    CurrentAction("Working out the teleporter's switch order" & ($a_i_Known > 0 ? " (" & $a_i_Known & " of 4 known)." : "."))
    ; Any left lit from before went dark when we stepped on, so the ones we know get pressed again first
    For $l_i_Press = 1 To 30
        If $DeadOnTheRun Or GetPartyDead() Or _Vanquisher_ShouldStop() Then Return False
        If GetNearestEnemyToAgent(-2, $a_i_AggroRange, $GC_I_AGENT_TYPE_LIVING, 1, "_Vanquisher_ReachableFilter") <> 0 Then Fight($a_i_AggroRange, "teleporter")
        ; Dark (a miss, stepping on again, or a fight walked us off and it reset): light the ones we know again
        If _Vanquisher_TeleporterLitCount($a_a_Switches) < $a_i_Known Then
            _Vanquisher_TeleporterWaitDark($a_a_Switches)
            Local $l_i_Again = 0, $l_i_Result = 1
            While $l_i_Again < $a_i_Known
                $l_i_Result = _Vanquisher_PressTeleporterSwitch($a_a_Switches, $a_a_Order[$l_i_Again], $l_i_Again)
                If $l_i_Result <> 1 Then ExitLoop
                $l_i_Again += 1
            WEnd
            If $l_i_Result = -1 Then
                CurrentAction("The switches went off — back to the platform to turn them on.")
                Return False
            EndIf
            If $l_i_Again < $a_i_Known Then
                ; Not the order we thought: start finding it over
                $a_i_Known = 0
                For $l_i_Idx = 0 To 3
                    $a_a_Wrong[$l_i_Idx] = False
                Next
                _Vanquisher_TeleporterWaitDark($a_a_Switches)
                ContinueLoop
            EndIf
        EndIf
        Local $l_i_Next = -1
        For $l_i_Idx = 0 To 3
            If $a_a_Wrong[$l_i_Idx] Or _Vanquisher_TeleporterSwitchLit($a_a_Switches[$l_i_Idx]) Then ContinueLoop
            $l_i_Next = $l_i_Idx
            ExitLoop
        Next
        If $l_i_Next < 0 Then ; every switch tried at this turn and none stayed lit: start over
            $a_i_Known = 0
            For $l_i_Idx = 0 To 3
                $a_a_Wrong[$l_i_Idx] = False
            Next
            _Vanquisher_TeleporterWaitDark($a_a_Switches) ; a flash still showing would leave none to pick again
            ContinueLoop
        EndIf
        Switch _Vanquisher_PressTeleporterSwitch($a_a_Switches, $l_i_Next, $a_i_Known)
            Case 1
                $a_a_Order[$a_i_Known] = $l_i_Next
                $a_i_Known += 1
                If $a_i_Known = 4 Then Return True
                For $l_i_Idx = 0 To 3
                    $a_a_Wrong[$l_i_Idx] = False
                Next
            Case 0
                $a_a_Wrong[$l_i_Next] = True
                ; Let the flash end first: while it shows, all four read as lit and none look left to try
                _Vanquisher_TeleporterWaitDark($a_a_Switches)
            Case -1
                ; Switches are off (not armed or timed out): re-arm on the platform, progress kept
                CurrentAction("The switches are off — back to the platform to turn them on.")
                Return False
        EndSwitch
    Next
    Return False
EndFunc

; Waypoints from here to a portal (or any spot): the walked-path network's way, else the Pathfinder's; 0 when neither has one
Func _Vanquisher_CaravanAutoPath($a_f_PortalX, $a_f_PortalY)
    Local $l_a_Found = _Vanquisher_WalkPath($a_f_PortalX, $a_f_PortalY)
    If @error Or Not IsArray($l_a_Found) Or UBound($l_a_Found) = 0 Then Return 0
    Local $l_i_Count = UBound($l_a_Found)
    ; Make sure the walk ends on the portal itself so the final Move zones us
    Local $l_b_AddPortal = ComputeDistance($l_a_Found[$l_i_Count - 1][0], $l_a_Found[$l_i_Count - 1][1], $a_f_PortalX, $a_f_PortalY) > 150
    Local $l_a_Path[$l_i_Count + ($l_b_AddPortal ? 1 : 0)][2]
    For $l_i_Idx = 0 To $l_i_Count - 1
        $l_a_Path[$l_i_Idx][0] = $l_a_Found[$l_i_Idx][0]
        $l_a_Path[$l_i_Idx][1] = $l_a_Found[$l_i_Idx][1]
    Next
    If $l_b_AddPortal Then
        $l_a_Path[$l_i_Count][0] = $a_f_PortalX
        $l_a_Path[$l_i_Count][1] = $a_f_PortalY
    EndIf
    Return $l_a_Path
EndFunc

; Caravan exit of the current zone: end of the next link's recorded path, else the portal coords; 0 if none.
Func _Vanquisher_CaravanExitPoint()
    If Not _Vanquisher_CaravanActive() Then Return 0
    Local $l_s_ID = $g_s_Vanquisher_Caravan
    ; Head the way the next queued zone lies (it decides whether a dead end is walked or skipped)
    Local $l_i_Target = -1
    If $g_i_VanquisherZoneQueueIndex + 1 < UBound($g_a_VanquisherZoneQueue) Then
        Local $l_s_Next = _Vanquisher_ZoneTitle($g_a_VanquisherZoneQueue[$g_i_VanquisherZoneQueueIndex + 1])
        If IsDeclared($l_s_Next & "_Map") Then $l_i_Target = _Vanquisher_CaravanStepOfMap($l_s_ID, Eval($l_s_Next & "_Map"))
    EndIf
    Local $l_i_Step = _Vanquisher_CaravanCurrentStep($l_s_ID, GetMapID(), $l_i_Target)
    If $l_i_Step < 0 Or $l_i_Step + 1 >= UBound(_Vanquisher_CaravanSteps($l_s_ID)) Then Return 0
    If _Vanquisher_CaravanLinkRecorded($l_s_ID, $l_i_Step + 1) Then
        Local $l_a_Path = Eval(_Vanquisher_CaravanLinkName($l_s_ID, $l_i_Step + 1))
        Local $l_i_Last = UBound($l_a_Path) - 1
        Local $l_a_Point[2] = [$l_a_Path[$l_i_Last][0], $l_a_Path[$l_i_Last][1]]
        Return $l_a_Point
    EndIf
    Return _Vanquisher_CaravanPortal($l_s_ID, $l_i_Step + 1)
EndFunc

; Caravan only: True to run the route reversed, so the first pass ends near the exit portal.
Func _Vanquisher_CaravanReverseFirst(ByRef $a_a_Waypoints)
    Local $l_a_Exit = _Vanquisher_CaravanExitPoint()
    If Not IsArray($l_a_Exit) Then Return False
    Local $l_i_Last = UBound($a_a_Waypoints) - 1
    If $l_i_Last < 1 Then Return False
    Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
    Local $l_f_Forward = ComputeDistance($l_f_X, $l_f_Y, $a_a_Waypoints[0][0], $a_a_Waypoints[0][1]) + _
        ComputeDistance($a_a_Waypoints[$l_i_Last][0], $a_a_Waypoints[$l_i_Last][1], $l_a_Exit[0], $l_a_Exit[1])
    Local $l_f_Reverse = ComputeDistance($l_f_X, $l_f_Y, $a_a_Waypoints[$l_i_Last][0], $a_a_Waypoints[$l_i_Last][1]) + _
        ComputeDistance($a_a_Waypoints[0][0], $a_a_Waypoints[0][1], $l_a_Exit[0], $l_a_Exit[1])
    _Vanquisher_WriteDebugLog("INFO", "Caravan route direction: forward " & Round($l_f_Forward) & ", reverse " & Round($l_f_Reverse))
    Return $l_f_Reverse < $l_f_Forward
EndFunc

; $a_a_Lead followed by $a_a_Path from $a_i_From onward
Func _Vanquisher_CaravanSplicePath(ByRef $a_a_Lead, ByRef $a_a_Path, $a_i_From)
    Local $l_i_Lead = UBound($a_a_Lead)
    Local $l_i_Rest = UBound($a_a_Path) - $a_i_From
    If $l_i_Rest < 0 Then $l_i_Rest = 0
    Local $l_a_Out[$l_i_Lead + $l_i_Rest][2]
    For $l_i_Idx = 0 To $l_i_Lead - 1
        $l_a_Out[$l_i_Idx][0] = $a_a_Lead[$l_i_Idx][0]
        $l_a_Out[$l_i_Idx][1] = $a_a_Lead[$l_i_Idx][1]
    Next
    For $l_i_Idx = 0 To $l_i_Rest - 1
        $l_a_Out[$l_i_Lead + $l_i_Idx][0] = $a_a_Path[$a_i_From + $l_i_Idx][0]
        $l_a_Out[$l_i_Lead + $l_i_Idx][1] = $a_a_Path[$a_i_From + $l_i_Idx][1]
    Next
    Return $l_a_Out
EndFunc

; -1 in the start outpost, the step index on a caravan zone, -2 anywhere else
Func _Vanquisher_CaravanStepOfMap($a_s_ID, $a_i_Map)
    If $a_i_Map = _Vanquisher_CaravanStartOutpost($a_s_ID) Then Return -1
    Local $l_a_Steps = _Vanquisher_CaravanSteps($a_s_ID)
    For $l_i_Step = 0 To UBound($l_a_Steps) - 1
        If Eval($l_a_Steps[$l_i_Step][0] & "_Map") = $a_i_Map Then Return $l_i_Step
    Next
    Return -2
EndFunc

Func _Vanquisher_CaravanStepDisplay($a_s_ID, $a_i_Step)
    If $a_i_Step < 0 Then Return _Vanquisher_CaravanStartName($a_s_ID)
    Local $l_a_Steps = _Vanquisher_CaravanSteps($a_s_ID)
    If $a_i_Step >= UBound($l_a_Steps) Then Return ""
    Return _Vanquisher_ZoneDisplay(_Vanquisher_ZoneIndexByTitle($l_a_Steps[$a_i_Step][0]))
EndFunc

; Path point to start walking from: the first one when we're near it (just zoned in), else the nearest
Func _Vanquisher_CaravanJoinIndex(ByRef $a_a_Path)
    Local $l_f_X = Agent_GetAgentInfo(-2, "X")
    Local $l_f_Y = Agent_GetAgentInfo(-2, "Y")
    If ComputeDistance($l_f_X, $l_f_Y, $a_a_Path[0][0], $a_a_Path[0][1]) <= $VANQUISHER_CARAVAN_JOIN_RANGE Then Return 0
    Local $l_i_Best = 0
    Local $l_f_Best = 1e12
    For $l_i_Idx = 0 To UBound($a_a_Path) - 1
        Local $l_f_Dist = ComputeDistance($l_f_X, $l_f_Y, $a_a_Path[$l_i_Idx][0], $a_a_Path[$l_i_Idx][1])
        If $l_f_Dist < $l_f_Best Then
            $l_f_Best = $l_f_Dist
            $l_i_Best = $l_i_Idx
        EndIf
    Next
    Return $l_i_Best
EndFunc

; Points for one zone link. $a_v_Link: path name ("recorded"), portal [X, Y] ("auto") or a ZoneConnection ("zones").
; $a_b_Retry: the path already failed here, head straight for the portal. 0 when there's no way.
Func _Vanquisher_LinkPath($a_s_Kind, $a_v_Link, $a_b_Retry, ByRef $a_i_Join, ByRef $a_s_Note)
    $a_i_Join = 0
    $a_s_Note = ""
    If $a_s_Kind = "zones" Then Return _Vanquisher_ZoneLinkPath($a_v_Link, $a_b_Retry, $a_s_Note)
    If $a_s_Kind = "auto" Then
        Local $l_a_Auto = _Vanquisher_CaravanAutoPath($a_v_Link[0], $a_v_Link[1])
        If IsArray($l_a_Auto) Then $a_s_Note = " (auto path, " & UBound($l_a_Auto) & " points)"
        Return $l_a_Auto
    EndIf

    Local $l_a_Path = Eval($a_v_Link)
    Local $l_i_Last = UBound($l_a_Path) - 1
    If $a_b_Retry Then
        Local $l_a_Retry = _Vanquisher_CaravanAutoPath($l_a_Path[$l_i_Last][0], $l_a_Path[$l_i_Last][1])
        If IsArray($l_a_Retry) Then
            $a_s_Note = " (retrying with Pathfinder, " & UBound($l_a_Retry) & " points)"
            Return $l_a_Retry
        EndIf
    EndIf
    $a_i_Join = _Vanquisher_CaravanJoinIndex($l_a_Path)
    If $a_i_Join > 0 Then $a_s_Note = " (joining path at point " & ($a_i_Join + 1) & ")"
    ; Nearest by straight line can be behind a wall or cliff, so don't walk at it blind
    If ComputeDistance(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $l_a_Path[$a_i_Join][0], $l_a_Path[$a_i_Join][1]) > $VANQUISHER_CARAVAN_DIRECT_RANGE Then
        Local $l_a_Lead = _Vanquisher_CaravanAutoPath($l_a_Path[$a_i_Join][0], $l_a_Path[$a_i_Join][1])
        If IsArray($l_a_Lead) Then
            $a_s_Note = " (a found way onto the recorded path at point " & ($a_i_Join + 1) & ", " & UBound($l_a_Lead) & " points)"
            $l_a_Path = _Vanquisher_CaravanSplicePath($l_a_Lead, $l_a_Path, $a_i_Join + 1)
            $a_i_Join = 0
        EndIf
    EndIf
    Return $l_a_Path
EndFunc

; Normal route: a walkable link from $a_i_From into $a_s_Title (caravan path, map-file transit path, zones.txt
; crossing, then portal table). Sets $a_s_Kind as _Vanquisher_LinkPath takes it; "" when not next door or option off.
Func _Vanquisher_NextDoorLink($a_i_From, $a_s_Title, ByRef $a_s_Kind)
    $a_s_Kind = ""
    If Not $g_b_Vanquisher_WalkNextDoor Then Return 0
    If Not IsDeclared($a_s_Title & "_Map") Then Return 0
    Local $l_i_To = Eval($a_s_Title & "_Map")
    If $l_i_To = 0 Or $l_i_To = $a_i_From Then Return 0
    ; Only maps the game joins with a portal; a transit path in a map file can lead somewhere else entirely
    Local $l_a_Connected = Map_GetConnectedMaps($a_i_From)
    Local $l_b_Connected = False
    For $l_i_Idx = 0 To UBound($l_a_Connected) - 1
        If $l_a_Connected[$l_i_Idx] = $l_i_To Then $l_b_Connected = True
    Next

    If $l_b_Connected Then
        Local $l_a_IDs = _Vanquisher_CaravanIDs()
        For $l_i_ID = 0 To UBound($l_a_IDs) - 1
            Local $l_i_Steps = UBound(_Vanquisher_CaravanSteps($l_a_IDs[$l_i_ID]))
            For $l_i_Step = 1 To $l_i_Steps - 1
                If _Vanquisher_CaravanStepMap($l_a_IDs[$l_i_ID], $l_i_Step - 1) <> $a_i_From Then ContinueLoop
                If _Vanquisher_CaravanStepMap($l_a_IDs[$l_i_ID], $l_i_Step) <> $l_i_To Then ContinueLoop
                If Not _Vanquisher_CaravanLinkRecorded($l_a_IDs[$l_i_ID], $l_i_Step) Then ContinueLoop
                $a_s_Kind = "recorded"
                Return _Vanquisher_CaravanLinkName($l_a_IDs[$l_i_ID], $l_i_Step)
            Next
        Next

        Local $l_a_Suffixes[] = ["", "2", "3"]
        For $l_i_Idx = 0 To UBound($l_a_Suffixes) - 1
            Local $l_s_Transit = $a_s_Title & "_Transit" & $l_a_Suffixes[$l_i_Idx]
            Local $l_s_Path = "a" & $a_s_Title & "Transit" & $l_a_Suffixes[$l_i_Idx] & "Path"
            If Not IsDeclared($l_s_Transit) Or Not IsDeclared($l_s_Path) Then ContinueLoop
            If Eval($l_s_Transit) <> $a_i_From Then ContinueLoop
            Local $l_a_Path = Eval($l_s_Path)
            If Not IsArray($l_a_Path) Or UBound($l_a_Path) = 0 Then ContinueLoop
            $a_s_Kind = "recorded"
            Return $l_s_Path
        Next
    EndIf

    ; A crossing walked before, explorable to explorable, with a portal in the game's table
    Local $l_a_Zone = _Vanquisher_ZoneConnection($a_i_From, $l_i_To)
    If Not @error And IsArray($l_a_Zone) Then
        $a_s_Kind = "zones"
        Return $l_a_Zone
    EndIf

    If Not $l_b_Connected Then Return 0
    Local $l_a_Portal = Map_GetExitPortalsCoords($a_i_From, $l_i_To)
    If Not IsArray($l_a_Portal) Then Return 0
    $a_s_Kind = "auto"
    Return $l_a_Portal
EndFunc

; A recorded crossing: to its exit, then into the portal. $a_b_Retry: straight for the portal first. Falls back to the other.
Func _Vanquisher_ZoneLinkPath($a_a_Zone, $a_b_Retry, ByRef $a_s_Note)
    Local $l_b_PortalOnly = ComputeDistance($a_a_Zone[0], $a_a_Zone[1], $a_a_Zone[2], $a_a_Zone[3]) <= 150
    ; The recorded exit can sit short of the real portal: on retry, walk on from it into the game's portal
    If $a_b_Retry And $l_b_PortalOnly And UBound($a_a_Zone) >= 9 And _
            ComputeDistance($a_a_Zone[0], $a_a_Zone[1], $a_a_Zone[7], $a_a_Zone[8]) > 150 Then
        Local $l_a_On = _Vanquisher_CaravanAutoPath($a_a_Zone[2], $a_a_Zone[3])
        If IsArray($l_a_On) Then
            Local $l_i_On = UBound($l_a_On)
            ReDim $l_a_On[$l_i_On + 1][2]
            $l_a_On[$l_i_On][0] = $a_a_Zone[7]
            $l_a_On[$l_i_On][1] = $a_a_Zone[8]
            $a_s_Note = " (past the recorded exit into the game's portal, " & ($l_i_On + 1) & " points)"
            Return $l_a_On
        EndIf
    EndIf
    For $l_i_Pass = 0 To 1
        If $a_b_Retry = ($l_i_Pass = 0) Or $l_b_PortalOnly Then
            ; Straight for the portal
            Local $l_a_Direct = _Vanquisher_CaravanAutoPath($a_a_Zone[0], $a_a_Zone[1])
            If IsArray($l_a_Direct) Then
                $a_s_Note = " (to the portal, " & UBound($l_a_Direct) & " points)"
                Return $l_a_Direct
            EndIf
            If $l_b_PortalOnly Then ExitLoop
        Else
            ; To the recorded exit, then on into the portal
            Local $l_a_Exit = _Vanquisher_CaravanAutoPath($a_a_Zone[2], $a_a_Zone[3])
            If IsArray($l_a_Exit) Then
                Local $l_i_N = UBound($l_a_Exit)
                ReDim $l_a_Exit[$l_i_N + 1][2]
                $l_a_Exit[$l_i_N][0] = $a_a_Zone[0]
                $l_a_Exit[$l_i_N][1] = $a_a_Zone[1]
                $a_s_Note = " (by the recorded exit, " & ($l_i_N + 1) & " points)"
                Return $l_a_Exit
            EndIf
        EndIf
    Next
    Return 0
EndFunc

; The next queued zone's name, "" when the queue has none after this one
Func _Vanquisher_NextQueuedZoneDisplay()
    Local $l_i_Next = $g_i_VanquisherZoneQueueIndex + 1
    If $l_i_Next < 0 Or $l_i_Next >= UBound($g_a_VanquisherZoneQueue) Then Return ""
    Return _Vanquisher_ZoneDisplay($g_a_VanquisherZoneQueue[$l_i_Next])
EndFunc

; Normal route: True when the next queued zone can be walked to from here (explorable, party alive)
Func _Vanquisher_NextQueuedZoneIsNextDoor()
    If Not $g_b_Vanquisher_WalkNextDoor Then Return False
    If _Vanquisher_CaravanActive() Or Not Map_GetInstanceInfo("IsExplorable") Then Return False
    If GetIsDead(-2) Or Death() = 1 Or $DeadOnTheRun Then Return False
    Local $l_i_Next = $g_i_VanquisherZoneQueueIndex + 1
    If $l_i_Next >= UBound($g_a_VanquisherZoneQueue) Then Return False
    Local $l_s_Kind = ""
    _Vanquisher_NextDoorLink(GetMapID(), _Vanquisher_ZoneTitle($g_a_VanquisherZoneQueue[$l_i_Next]), $l_s_Kind)
    Return $l_s_Kind <> ""
EndFunc

; Normal route: walk into $Title when it's next door. True once there; False (after _Vanquisher_ReturnToOutpost on a
; failed walk) to travel to the outpost instead.
Func _Vanquisher_WalkToNextDoorZone()
    If _Vanquisher_CaravanActive() Or Not Map_GetInstanceInfo("IsExplorable") Then Return False
    Local $l_i_From = GetMapID()
    Local $l_s_Kind = ""
    Local $l_v_Link = _Vanquisher_NextDoorLink($l_i_From, $Title, $l_s_Kind)
    If $l_s_Kind = "" Then Return False
    Local $l_i_To = Eval($Title & "_Map")
    Local $l_s_Name = _Vanquisher_ZoneDisplay(_Vanquisher_ZoneIndexByTitle($Title))
    If $l_s_Name = "" Then $l_s_Name = $Title
    Local $l_s_Why = ""
    If GetIsDead(-2) Or Death() = 1 Or $DeadOnTheRun Then
        $l_s_Why = "the party is dead"
    Else
        CurrentAction("Next zone " & $l_s_Name & " is next door — walking in instead of travelling.")
        $g_h_Vanquisher_NextDoorTimer = TimerInit()
        For $l_i_Try = 0 To 1
            Local $l_i_Join = 0, $l_s_Note = ""
            Local $l_a_Path = _Vanquisher_LinkPath($l_s_Kind, $l_v_Link, $l_i_Try > 0, $l_i_Join, $l_s_Note)
            If Not IsArray($l_a_Path) Then
                $l_s_Why = "no way to the portal was found"
                ExitLoop
            EndIf
            CurrentAction("Walking on to " & $l_s_Name & $l_s_Note & ".")
            $g_b_Vanquisher_TransitOnly = True
            _Vanquisher_RunAggroPortalPath($l_a_Path, $VANQUISHER_CARAVAN_AGGRO_RANGE, "next door ", $l_i_Join)
            $g_b_Vanquisher_TransitOnly = False
            If GetMapID() <> $l_i_From Then
                _Vanquisher_NextDoorWaitLoaded()
                If GetMapID() = $l_i_To And Map_GetInstanceInfo("IsExplorable") Then
                    $g_h_Vanquisher_NextDoorTimer = 0
                    If $l_s_Kind = "zones" Then _Vanquisher_WriteDebugLog("INFO", "Walked into " & $l_s_Name & " at " & _
                            Round(Agent_GetAgentInfo(-2, "X")) & ", " & Round(Agent_GetAgentInfo(-2, "Y")) & " (recorded arrival " & _
                            Round($l_v_Link[4]) & ", " & Round($l_v_Link[5]) & ").")
                    CurrentAction("Walked into " & $l_s_Name & " — starting its vanquish here.")
                    Return True
                EndIf
                $l_s_Why = "the portal led to map " & GetMapID() & ", not " & $l_i_To
                ExitLoop
            EndIf
            If Not $boolrun Or $g_b_Vanquisher_AbortRoute Then
                $g_h_Vanquisher_NextDoorTimer = 0
                Return False ; stopped, or Skip/Retry pressed: the main loop handles it
            EndIf
            If $g_h_Vanquisher_NextDoorTimer <> 0 And TimerDiff($g_h_Vanquisher_NextDoorTimer) > $VANQUISHER_NEXTDOOR_MAX_MS Then
                $l_s_Why = "it took longer than " & Round($VANQUISHER_NEXTDOOR_MAX_MS / 60000) & " minutes"
                ExitLoop
            EndIf
            If GetIsDead(-2) Or $DeadOnTheRun Or GetPartyDead() Then
                $l_s_Why = "the party wiped on the way"
                ExitLoop
            EndIf
            $l_s_Why = "the portal wasn't reached (stuck)"
        Next
        $g_h_Vanquisher_NextDoorTimer = 0
    EndIf
    CurrentAction("Couldn't walk into " & $l_s_Name & " (" & $l_s_Why & ") — travelling to its outpost instead.")
    _Vanquisher_ReturnToOutpost()
    $DeadOnTheRun = 0
    Return False
EndFunc

; Just through a portal: wait out the loading screen (up to 30 s) and for a position in the new map
Func _Vanquisher_NextDoorWaitLoaded()
    Local $l_h_Load = TimerInit()
    While (Map_GetInstanceInfo("IsLoading") Or Agent_GetAgentPtr(-2) = 0) And TimerDiff($l_h_Load) < 30000
        Sleep(250)
    WEnd
    _Vanquisher_WaitForPosition()
EndFunc

; Walk the caravan to the target zone's map. Pauses the bot and returns False when it can't.
Func _Vanquisher_CaravanTravelTo($a_i_TargetMap)
    Local $l_s_ID = $g_s_Vanquisher_Caravan
    Local $l_i_Target = _Vanquisher_CaravanStepOfMap($l_s_ID, $a_i_TargetMap)
    If $l_i_Target < 0 Then
        _Vanquisher_RouteCaravanPaused("map " & $a_i_TargetMap & " isn't part of this caravan.")
        Return False
    EndIf

    Local $l_i_FailMap = 0, $l_i_Fails = 0, $l_b_Travelled = False
    _Vanquisher_CaravanPrepare($l_s_ID)
    While GetMapID() <> $a_i_TargetMap
        If _Vanquisher_ShouldStop() Then Return False
        If Map_GetInstanceInfo("IsLoading") Then
            Sleep(500)
            ContinueLoop
        EndIf
        If GetIsDead(-2) Or $DeadOnTheRun Then
            If Not _Vanquisher_WaitForRespawn() Then Return False
            ; Left set, every AggroMoveTo returns at once
            $DeadOnTheRun = 0
            ContinueLoop
        EndIf

        Local $l_i_Map = GetMapID()
        Local $l_i_Cur = _Vanquisher_CaravanCurrentStep($l_s_ID, $l_i_Map, $l_i_Target)
        ; Not in the caravan's start outpost or one of its zones: travel to the start outpost, once
        If $l_i_Cur = -2 And Not $l_b_Travelled And _Vanquisher_CaravanStartOutpost($l_s_ID) <> 0 Then
            $l_b_Travelled = True
            CurrentAction("Caravan: travelling to " & _Vanquisher_CaravanStartName($l_s_ID) & " to start.")
            TravelTo(_Vanquisher_CaravanStartOutpost($l_s_ID))
            _Vanquisher_WaitForPosition()
            ContinueLoop
        EndIf
        If $l_i_Cur = -2 Then
            _Vanquisher_RouteCaravanPaused("the party is on map " & $l_i_Map & ", which isn't on the caravan route. " & _
                "Go back to " & _Vanquisher_CaravanStartName($l_s_ID) & " (or a caravan zone) and press Start to continue.")
            Return False
        EndIf
        If $l_i_Cur > $l_i_Target Then
            _Vanquisher_RouteCaravanPaused("the party is already past " & _Vanquisher_CaravanStepDisplay($l_s_ID, $l_i_Target) & ".")
            Return False
        EndIf

        Local $l_s_From = _Vanquisher_CaravanStepDisplay($l_s_ID, $l_i_Cur)
        Local $l_s_To = _Vanquisher_CaravanStepDisplay($l_s_ID, $l_i_Cur + 1)
        Local $l_s_Kind = _Vanquisher_CaravanLinkKind($l_s_ID, $l_i_Cur + 1)
        If $l_s_Kind = "" Then
            _Vanquisher_RouteCaravanPaused("there's no path or known portal from " & $l_s_From & " to " & $l_s_To & ".")
            Return False
        EndIf

        If $l_i_Cur = -1 And Not _Vanquisher_ApplyDifficulty() Then Return False
        Local $l_v_Link
        If $l_s_Kind = "recorded" Then
            $l_v_Link = _Vanquisher_CaravanLinkName($l_s_ID, $l_i_Cur + 1)
        ElseIf $l_s_Kind = "zones" Then
            $l_v_Link = _Vanquisher_CaravanZoneLink($l_s_ID, $l_i_Cur + 1)
        Else
            $l_v_Link = _Vanquisher_CaravanPortal($l_s_ID, $l_i_Cur + 1)
        EndIf
        Local $l_i_Join = 0, $l_s_Note = ""
        Local $l_a_Path = _Vanquisher_LinkPath($l_s_Kind, $l_v_Link, $l_i_Map = $l_i_FailMap And $l_i_Fails > 0, $l_i_Join, $l_s_Note)
        If Not IsArray($l_a_Path) And $l_s_Kind <> "recorded" And IsArray($l_v_Link) And _
                ComputeDistance(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $l_v_Link[0], $l_v_Link[1]) <= $VANQUISHER_CARAVAN_JOIN_RANGE Then
            ; No worked-out way, but the portal's right here: straight at it (a failed try counts like any other)
            Local $l_a_Straight[1][2] = [[$l_v_Link[0], $l_v_Link[1]]]
            $l_a_Path = $l_a_Straight
            $l_s_Note = " (straight for the portal)"
        EndIf
        If Not IsArray($l_a_Path) Then
            Local $l_s_Portal = IsArray($l_v_Link) ? " (portal at " & Round($l_v_Link[0]) & ", " & Round($l_v_Link[1]) & ")" : ""
            _Vanquisher_RouteCaravanPaused("no way found from " & $l_s_From & " to " & $l_s_To & $l_s_Portal & ": the walked-path network " & _
                "doesn't reach where the party stands" & ($g_b_Vanquisher_UsePathfinder ? " and Pathfinder found no path either." : _
                " and the Pathfinder maps are off (Options tab).") & " Walk the party onto the usual way and press Start.")
            Return False
        EndIf
        CurrentAction("Caravan: " & $l_s_From & " -> " & $l_s_To & $l_s_Note)
        $g_b_Vanquisher_TransitOnly = True
        _Vanquisher_RunAggroPortalPath($l_a_Path, $VANQUISHER_CARAVAN_AGGRO_RANGE, "caravan ", $l_i_Join)
        $g_b_Vanquisher_TransitOnly = False

        If GetMapID() <> $l_i_Map Then
            If GetMapID() = _Vanquisher_CaravanStepMap($l_s_ID, $l_i_Cur + 1) Then $g_i_Vanquisher_CaravanAt = $l_i_Cur + 1
            If $l_i_Cur >= 0 Then _Vanquisher_RouteCaravanLeftStep($l_i_Cur)
            If $l_i_Cur + 1 < $l_i_Target Then _Vanquisher_RouteCaravanEnteredStep($l_i_Cur + 1)
            ContinueLoop
        EndIf
        If _Vanquisher_ShouldStop() Or GetIsDead(-2) Or $DeadOnTheRun Then ContinueLoop ; a wipe on the way isn't a failed link

        If $l_i_Map <> $l_i_FailMap Then
            $l_i_FailMap = $l_i_Map
            $l_i_Fails = 0
        EndIf
        $l_i_Fails += 1
        If $l_i_Fails >= $VANQUISHER_CARAVAN_LINK_TRIES Then
            _Vanquisher_RouteCaravanPaused("couldn't reach the portal from " & $l_s_From & " to " & $l_s_To & " after " & $l_i_Fails & " tries.")
            Return False
        EndIf
        CurrentAction("Caravan: didn't reach the portal to " & $l_s_To & " — trying again.")
    WEnd
    $g_i_Vanquisher_CaravanAt = $l_i_Target
    Return True
EndFunc

; Before setting off (not on the caravan, or start outpost with < 8): build the team in Embark Beach (outpost hook),
; then travel to the start outpost. Party changes belong in Embark Beach, not the start outpost.
Func _Vanquisher_CaravanPrepare($a_s_ID)
    Local $l_i_Start = _Vanquisher_CaravanStartOutpost($a_s_ID)
    If $l_i_Start = 0 Then Return
    Local $l_i_Cur = _Vanquisher_CaravanStepOfMap($a_s_ID, GetMapID())
    If $l_i_Cur >= 0 Then Return ; already out on the caravan
    If $l_i_Cur = -1 And GetPartySize() >= 8 Then Return
    If GetMapID() <> $GC_I_MAP_ID_EMBARK_BEACH Then
        CurrentAction("Caravan: to Embark Beach to put the party together.")
        TravelTo($GC_I_MAP_ID_EMBARK_BEACH)
        _Vanquisher_WaitForPosition()
    EndIf
    If GetMapID() = $GC_I_MAP_ID_EMBARK_BEACH And $g_s_Vanquisher_OutpostHook <> "" Then Call($g_s_Vanquisher_OutpostHook)
    CurrentAction("Caravan: travelling to " & _Vanquisher_CaravanStartName($a_s_ID) & " to start.")
    TravelTo($l_i_Start)
    _Vanquisher_WaitForPosition()
EndFunc

; Start pressed in caravan mode: the party must be in the start outpost or on the caravan before its first queued zone
Func _Vanquisher_CaravanCheckStart($a_i_FirstStep, $a_h_Parent)
    Local $l_s_ID = $g_s_Vanquisher_Caravan
    Local $l_i_Map = GetMapID()
    Local $l_i_Cur = _Vanquisher_CaravanStepOfMap($l_s_ID, $l_i_Map)
    Local $l_s_Title = "Master Vanquisher Reforged"
    ; Elsewhere: the run travels to the start outpost itself
    If $l_i_Cur = -2 And _Vanquisher_CaravanStartOutpost($l_s_ID) <> 0 Then Return True
    If $l_i_Cur = -2 Then
        MsgBox(48, $l_s_Title, "Caravan mode starts in " & _Vanquisher_CaravanStartName($l_s_ID) & "." & @CRLF & @CRLF & _
            "Travel there with your party (or stand in one of the caravan's zones) and press Start again.", 0, $a_h_Parent)
        Return False
    EndIf
    If $l_i_Cur > $a_i_FirstStep Then
        MsgBox(48, $l_s_Title, "The party is in " & _Vanquisher_CaravanStepDisplay($l_s_ID, $l_i_Cur) & ", which is past the first zone to vanquish (" & _
            _Vanquisher_CaravanStepDisplay($l_s_ID, $a_i_FirstStep) & ")." & @CRLF & @CRLF & "Untick the zones behind you, or go back to " & _
            _Vanquisher_CaravanStartName($l_s_ID) & ".", 0, $a_h_Parent)
        Return False
    EndIf
    If $l_i_Cur = -1 And _Vanquisher_CaravanStartOutpost($l_s_ID) <> 0 Then Return True ; a short party's filled at Embark Beach
    If $l_i_Cur = -1 Then
        Local $l_i_Party = GetPartySize()
        If $l_i_Party < 8 And MsgBox(BitOR(4, 48, 256), $l_s_Title, "Your party has " & $l_i_Party & " of 8 members. The caravan keeps whatever party you leave with." & _
            @CRLF & @CRLF & "Start anyway?", 0, $a_h_Parent) <> 6 Then Return False
    EndIf
    Return True
EndFunc
