#include-once

; Quest-gated story steps. Recorded routes come from Story_Recipes.au3.

; $a_i_Quest is the quest the route takes and finishes. The route stops when its giver does not hand it over.
Func Story_RunRecipe($a_s_Key, $a_i_OpenMap = 0, $a_i_Quest = 0, $a_i_Next = 0)
	If $a_i_OpenMap <> 0 And Story_OutpostOpen($a_i_OpenMap) Then
		Out("[Step] Map " & $a_i_OpenMap & " is already unlocked. Skipping " & $a_s_Key & ".")
		Return True
	EndIf
	Local $l_as = Story_RecipeSteps($a_s_Key)
	If UBound($l_as) = 0 Then
		Out("[Step] No recorded steps for " & $a_s_Key)
		Return False
	EndIf
	Out("[Step] Running " & $a_s_Key & " (" & UBound($l_as) & " actions)")
	Local $l_i_Accept = Story_RecipeAccept($l_as, $a_i_Quest)
	Local $l_i_First = 0
	; Already holding the quest, and the route travels on right after the giver: start from there.
	If $l_i_Accept >= 0 And $l_i_Accept < UBound($l_as) - 1 And Story_HasQuest($a_i_Quest) Then
		If StringLeft($l_as[$l_i_Accept + 1], 7) = "travel|" Then $l_i_First = $l_i_Accept + 1
	EndIf
	; Against the Charr returns the party to the Grothmar camp. Pyre is spoken to before this route runs.
	If $a_s_Key = "the_dawn_of_rebellion" Then
		Local $l_i_Here = Story_DawnResume($l_as)
		If $l_i_Here > $l_i_First Then $l_i_First = $l_i_Here
	EndIf
	; After the saurus, Bonwor is a two-step talk: What Must Be Done, then Let's Rumble.
	If $a_s_Key = "what_must_be_done" Then
		Local $l_i_Bonwor = Story_MustBeDoneResume($l_as)
		If $l_i_Bonwor > $l_i_First Then $l_i_First = $l_i_Bonwor
	EndIf
	$g_b_StoryEscort = False
	$g_b_StoryPassed = False
	Local $i
	For $i = $l_i_First To UBound($l_as) - 1
		If $g_b_StoryPaused Then Return False
		If $a_i_OpenMap <> 0 And Story_OutpostOpen($a_i_OpenMap) Then
			Out("[Step] Map " & $a_i_OpenMap & " is already unlocked. Stopping the unlock walk.")
			Return True
		EndIf
		If Story_IsWiped() Then
			Story_RecoverWipe()
			Return False
		EndIf
		Story_SkipCinematic()
		If $a_i_Quest <> 0 And Story_HasQuest($a_i_Quest) Then $g_b_StoryQuestSeen = True
		Local $l_b_Done
		Local $l_i_Skip = 0
		If StringLeft($l_as[$i], 5) = "move|" Then
			Story_RouteAhead($l_as, $i)
			$l_b_Done = Story_MoveTo($g_a_StoryAhead[0][0], $g_a_StoryAhead[0][1], True, True)
			$l_i_Skip = $g_i_StoryAheadSkip
			$g_i_StoryAheadCount = 0
			$g_i_StoryAheadSkip = 0
		ElseIf $a_i_Next <> 0 And $i = UBound($l_as) - 1 And StringLeft($l_as[$i], 7) = "dialog|" Then
			Local $l_as_Last = StringSplit($l_as[$i], "|", 2)
			$l_b_Done = Story_DialogName($l_as_Last[1], $l_as_Last[2], $a_i_Next)
		Else
			$g_b_StoryPassed = False
			$l_b_Done = Story_DoAction($l_as[$i])
			If $l_b_Done And $l_as[$i] = "egil" Then
				$g_b_StoryEscort = True
				$g_h_StoryEscortWaited = 0
			EndIf
		EndIf
		If Not $l_b_Done Then
			If $g_b_StoryPaused Then Return False
			If $a_i_OpenMap <> 0 And Story_OutpostOpen($a_i_OpenMap) Then Return True
			Out("[Step] Action failed: " & $l_as[$i])
			Return False
		EndIf
		If $i = $l_i_Accept Then
			If Not Story_WaitHasQuest($a_i_Quest, 5000) Then
				Local $l_as_Giver = StringSplit($l_as[$i], "|", 2)
				$g_s_StoryBlocked = $l_as_Giver[1] & " did not give " & $g_s_CurrentHeader & "."
				Return False
			EndIf
			$g_b_StoryQuestSeen = True
		EndIf
		If $l_i_Skip > 0 Then
			$i += $l_i_Skip - 1
			ContinueLoop
		EndIf
		; A walk after a talk leaves that NPC behind: no later dialog needs it targeted.
		If $i < UBound($l_as) - 1 And StringLeft($l_as[$i + 1], 5) = "move|" Then
			Local $l_as_Was = StringSplit($l_as[$i], "|", 2)
			Switch $l_as_Was[0]
				Case "talk", "dialog", "egil", "gadget", "blessing", "wait"
					Story_ClearTalkTarget()
			EndSwitch
		EndIf
	Next
	$g_b_StoryEscort = False
	Return True
EndFunc

; Fills $g_a_StoryAhead with the move at $a_i_From and the moves straight after it.
Func Story_RouteAhead(ByRef $a_as_Steps, $a_i_From)
	$g_i_StoryAheadCount = 0
	$g_i_StoryAheadSkip = 0
	Local $i
	For $i = $a_i_From To UBound($a_as_Steps) - 1
		If $g_i_StoryAheadCount > $STORY_AHEAD_STEPS Then ExitLoop
		Local $l_as = StringSplit($a_as_Steps[$i], "|", 2)
		If UBound($l_as) < 3 Or $l_as[0] <> "move" Then ExitLoop
		$g_a_StoryAhead[$g_i_StoryAheadCount][0] = Number($l_as[1])
		$g_a_StoryAhead[$g_i_StoryAheadCount][1] = Number($l_as[2])
		$g_i_StoryAheadCount += 1
	Next
EndFunc

; Drops a targeted NPC, ally or gadget. A targeted foe is left alone.
Func Story_ClearTalkTarget()
	If Not Story_ClientReady() Then Return
	Local $l_i_Target = Agent_GetCurrentTarget()
	If $l_i_Target = 0 Or Agent_GetAgentPtr($l_i_Target) = 0 Then Return
	If Agent_GetAgentInfo($l_i_Target, "Allegiance") = $GC_I_ALLEGIANCE_ENEMY Then Return
	Agent_ClearTarget()
EndFunc

; Report to Bonwor skips the uplands route and starts at the training talk.
; Map 674 is Warband Training. 0 means start from the beginning.
Func Story_MustBeDoneResume(ByRef $a_as_Steps)
	If Not Story_HasQuest($QUEST_MUST_BE_DONE) Then Return 0
	If Story_QuestReady($QUEST_MUST_BE_DONE) Then Return 0
	Local $l_i_Map = Map_GetMapID()
	Local $i
	If $l_i_Map = 674 Then
		For $i = 0 To UBound($a_as_Steps) - 1
			If $a_as_Steps[$i] = "waitmap|674" And $i + 1 < UBound($a_as_Steps) Then Return $i + 1
		Next
		Return 0
	EndIf
	If $l_i_Map <> $MAP_DOOMLORE Then Return 0
	Local $l_f_X = Quest_GetQuestInfo($QUEST_MUST_BE_DONE, "MarkerX")
	Local $l_f_Y = Quest_GetQuestInfo($QUEST_MUST_BE_DONE, "MarkerY")
	If Abs($l_f_X - (-14185)) > 500 Or Abs($l_f_Y - 17040) > 500 Then Return 0
	For $i = 0 To UBound($a_as_Steps) - 1
		If StringInStr($a_as_Steps[$i], "dialog|Bonwor Fierceblade|0x15,0x84") Then Return $i
	Next
	Return 0
EndFunc

; First route action still ahead on the current Dawn map. 0 means start from the beginning.
Func Story_DawnResume(ByRef $a_as_Steps)
	Local $l_i_Map = Map_GetMapID()
	Local $i
	If $l_i_Map = $MAP_GROTHMAR Then
		Local $l_i_After = 0
		For $i = 0 To UBound($a_as_Steps) - 1
			If StringInStr($a_as_Steps[$i], "dialog|Pyre Fierceshot|") Then
				$l_i_After = $i + 1
				ExitLoop
			EndIf
		Next
		If $l_i_After = 0 Then Return 0
		; Already holding the quest: join the north road at the nearest point still ahead, instead of walking back to the camp.
		If Story_HasQuest($QUEST_DAWN) Or Story_QuestReady($QUEST_DAWN) Then
			Local $l_f_X = Agent_GetAgentInfo(-2, "X")
			Local $l_f_Y = Agent_GetAgentInfo(-2, "Y")
			Local $l_i_Best = $l_i_After
			Local $l_f_Best = 999999
			For $i = $l_i_After To UBound($a_as_Steps) - 1
				If StringLeft($a_as_Steps[$i], 5) = "exit|" Then ExitLoop
				Local $l_as_Part = StringSplit($a_as_Steps[$i], "|", 2)
				If UBound($l_as_Part) < 3 Or $l_as_Part[0] <> "move" Then ContinueLoop
				Local $l_f_Dist = Sqrt(($l_as_Part[1] - $l_f_X) ^ 2 + ($l_as_Part[2] - $l_f_Y) ^ 2)
				If $l_f_Dist < $l_f_Best Then
					$l_f_Best = $l_f_Dist
					$l_i_Best = $i
				EndIf
			Next
			If $l_f_Best <= 2800 Then Return $l_i_Best
		EndIf
		Return $l_i_After
	ElseIf $l_i_Map = $MAP_DALADA Then
		Local $l_i_Dalada = 0
		For $i = 0 To UBound($a_as_Steps) - 1
			If $a_as_Steps[$i] = "exit|25058|15327|647" Then
				$l_i_Dalada = $i + 1
				ExitLoop
			EndIf
		Next
		If $l_i_Dalada = 0 Then Return 0
		Local $l_f_DalX = Agent_GetAgentInfo(-2, "X")
		Local $l_f_DalY = Agent_GetAgentInfo(-2, "Y")
		Local $l_i_DalBest = $l_i_Dalada
		Local $l_f_DalBest = 999999
		For $i = $l_i_Dalada To UBound($a_as_Steps) - 1
			If $a_as_Steps[$i] = "waitmap|648" Then ExitLoop
			Local $l_as_Dal = StringSplit($a_as_Steps[$i], "|", 2)
			If UBound($l_as_Dal) < 3 Or $l_as_Dal[0] <> "move" Then ContinueLoop
			Local $l_f_DalDist = Sqrt(($l_as_Dal[1] - $l_f_DalX) ^ 2 + ($l_as_Dal[2] - $l_f_DalY) ^ 2)
			If $l_f_DalDist < $l_f_DalBest Then
				$l_f_DalBest = $l_f_DalDist
				$l_i_DalBest = $i
			EndIf
		Next
		Return $l_i_DalBest
	ElseIf $l_i_Map = $MAP_DOOMLORE Then
		For $i = 0 To UBound($a_as_Steps) - 1
			If $a_as_Steps[$i] = "waitmap|648" Then Return $i
		Next
	EndIf
	Return 0
EndFunc

; Pyre stands in the Grothmar camp after Against the Charr. Talk before any walk back to Longeye's Ledge.
Func Story_TalkToPyre()
	If Map_GetMapID() <> $MAP_GROTHMAR Then Return True
	If Story_HasQuest($QUEST_DAWN) Or Story_QuestReady($QUEST_DAWN) Then Return True
	Out("[Quest] Speaking to Pyre Fierceshot.")
	Local $l_i_Pyre = Story_FindByName("Pyre Fierceshot", 5000)
	If $l_i_Pyre = 0 Then
		If Not Story_WalkGrothmarToPyre() Then Return False
		$l_i_Pyre = Story_FindByName("Pyre Fierceshot", 5000)
	EndIf
	If $l_i_Pyre = 0 Then
		Out("[Quest] Pyre Fierceshot was not in the Grothmar camp.")
		Return False
	EndIf
	If Not Story_DialogName("Pyre Fierceshot", "0x838C01") Then Return False
	If Not Story_WaitHasQuest($QUEST_DAWN, 5000) Then
		Out("[Quest] Pyre Fierceshot did not give The Dawn of Rebellion.")
		Return False
	EndIf
	Return True
EndFunc

; True when a recorded point on the road north from Pyre is close enough to walk to directly.
Func Story_DawnOnNorthRoad()
	Local $l_as = Story_RecipeSteps("the_dawn_of_rebellion")
	Local $l_b_After = False
	Local $i
	For $i = 0 To UBound($l_as) - 1
		If StringInStr($l_as[$i], "dialog|Pyre Fierceshot|") Then
			$l_b_After = True
			ContinueLoop
		EndIf
		If Not $l_b_After Then ContinueLoop
		If StringLeft($l_as[$i], 5) = "exit|" Then ExitLoop
		Local $l_as_Part = StringSplit($l_as[$i], "|", 2)
		If UBound($l_as_Part) < 3 Or $l_as_Part[0] <> "move" Then ContinueLoop
		If Agent_GetDistanceToXY(Number($l_as_Part[1]), Number($l_as_Part[2])) <= 2800 Then Return True
	Next
	Return False
EndFunc

; The camp is east of the Wardowns road. A straight walk across the map stalls, so follow the recorded Dawn points.
Func Story_WalkGrothmarToPyre()
	Local $l_as = Story_RecipeSteps("the_dawn_of_rebellion")
	Local $l_f_X = Agent_GetAgentInfo(-2, "X")
	Local $l_f_Y = Agent_GetAgentInfo(-2, "Y")
	Local $l_i_Best = -1
	Local $l_f_Best = 999999
	Local $l_b_OnRoad = False
	Local $i
	For $i = 0 To UBound($l_as) - 1
		If $l_as[$i] = "exit|-21791|12596|649" Then
			$l_b_OnRoad = True
			ContinueLoop
		EndIf
		If $l_as[$i] = "dialog|Pyre Fierceshot|0x838C01" Then ExitLoop
		If Not $l_b_OnRoad Then ContinueLoop
		Local $l_as_Part = StringSplit($l_as[$i], "|", 2)
		If UBound($l_as_Part) < 3 Or $l_as_Part[0] <> "move" Then ContinueLoop
		Local $l_f_Dist = Sqrt(($l_as_Part[1] - $l_f_X) ^ 2 + ($l_as_Part[2] - $l_f_Y) ^ 2)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	If $l_i_Best < 0 Then Return False
	Out("[Move] Walking the Grothmar road to Pyre Fierceshot.")
	For $i = $l_i_Best To UBound($l_as) - 1
		If $g_b_StoryPaused Then Return False
		If $l_as[$i] = "dialog|Pyre Fierceshot|0x838C01" Then Return True
		Local $l_as_Step = StringSplit($l_as[$i], "|", 2)
		If UBound($l_as_Step) < 3 Or $l_as_Step[0] <> "move" Then ContinueLoop
		If Not Story_MoveTo($l_as_Step[1], $l_as_Step[2], True) Then Return False
	Next
	Return Agent_GetDistanceToXY(19009, 589) < 1200
EndFunc

; The action that accepts the quest, or -1.
Func Story_RecipeAccept(ByRef $a_as_Steps, $a_i_Quest)
	If $a_i_Quest = 0 Then Return -1
	Local $l_s_Id = "0x" & Hex(Story_QuestDialog($a_i_Quest, 0x01), 6)
	Local $i
	For $i = 0 To UBound($a_as_Steps) - 1
		If StringLeft($a_as_Steps[$i], 7) = "dialog|" And StringInStr($a_as_Steps[$i], $l_s_Id) Then Return $i
	Next
	Return -1
EndFunc

Func Story_WaitHasQuest($a_i_Quest, $a_i_Timeout)
	Local $l_h = TimerInit()
	While TimerDiff($l_h) < $a_i_Timeout
		If Story_HasQuest($a_i_Quest) Then Return True
		If $g_b_StoryPaused Then Return False
		Sleep(250)
	WEnd
	Return Story_HasQuest($a_i_Quest)
EndFunc

Func Story_DoAction($a_s_Step)
	Local $l_as = StringSplit($a_s_Step, "|", 2)
	If UBound($l_as) < 1 Then Return True
	Local $l_s_Cmd = $l_as[0]
	Switch $l_s_Cmd
		Case "travel"
			Local $l_i_Map = Number($l_as[1])
			If Story_MapMatches(Map_GetMapID(), $l_i_Map) Then Return True
			Return Story_Travel($l_i_Map)
		Case "move"
			Return Story_MoveTo(Number($l_as[1]), Number($l_as[2]), True)
		Case "exit"
			Return Story_Exit(Number($l_as[1]), Number($l_as[2]), Number($l_as[3]))
		Case "dialog"
			Return Story_DialogName($l_as[1], $l_as[2])
		Case "egil"
			Return Story_FetchEgil()
		Case "altar"
			Return Story_HoldAltar(Number($l_as[1]))
		Case "blessing"
			Return Story_TakeKreweBlessing($l_as[1], Number($l_as[2]), Number($l_as[3]))
		Case "talk"
			Return Story_TalkName($l_as[1])
		Case "wait"
			Return Story_WaitMs(Number($l_as[1]))
		Case "waitmap"
			Local $l_i_Want = Number($l_as[1])
			If $l_i_Want = 0 Then Return Story_WaitReady()
			If Story_WaitMap($l_i_Want, 45000) Then Return True
			; A cinematic map can finish on the next outpost instead of the recorded id.
			Return Story_WaitReady()
		Case "party"
			Return Story_PrepareParty()
		Case "flag"
			Story_FlagHeroes(Number($l_as[1]), Number($l_as[2]))
			Return True
		Case "unflag"
			Story_UnflagHeroes()
			Return True
		Case "gadget"
			Local $l_s_Ids = ""
			If UBound($l_as) >= 5 Then $l_s_Ids = $l_as[4]
			Return Story_UseGadget($l_as[1], Number($l_as[2]), Number($l_as[3]), $l_s_Ids)
		Case "pickup"
			Return Story_PickupModel(Number($l_as[1]))
		Case "drop"
			Item_DropBundle()
			Sleep(400)
			Return True
		Case "kill"
			Return Story_KillName($l_as[1])
		Case "note"
			Return True
	EndSwitch
	Out("[Step] Unknown action " & $a_s_Step)
	Return False
EndFunc

Func Story_ReachedNorth()
	If Story_IsEotn() Or Map_GetMapID() = $MAP_HOM Or Map_GetMapID() = $MAP_BOREAL Then Return True
	If Story_MapUnlocked($MAP_EOTN) Or Map_IsMapUnlocked($MAP_BOREAL) Or Map_IsMapUnlocked($MAP_HOM) Then Return True
	If Map_IsMapUnlocked($MAP_GUNNAR) Or Map_IsMapUnlocked($MAP_RATA) Or Map_IsMapUnlocked($MAP_CTC) Then Return True
	If Story_HasQuest($QUEST_AGAINST_DESTROYERS) Or Story_HasQuest($QUEST_TRACKING) Then Return True
	Return False
EndFunc

Func Story_OutpostOpen($a_i_Map)
	If $a_i_Map = 0 Then Return False
	If Story_MapMatches(Map_GetMapID(), $a_i_Map) Then Return True
	Return Story_MapUnlocked($a_i_Map)
EndFunc

; Names each story outpost and whether this character has it unlocked.
Func Story_LogOutpostChecks()
	If Not $g_b_BotCoreInitialized Then Return
	Local $i
	For $i = 0 To UBound($g_a_StoryOutposts) - 1
		Local $l_i_Map = $g_a_StoryOutposts[$i][0]
		Local $l_s_State = "locked"
		If Story_OutpostOpen($l_i_Map) Then $l_s_State = "unlocked"
		Out("[Outpost] " & $g_a_StoryOutposts[$i][3] & " (map " & $l_i_Map & ") is " & $l_s_State & ".")
	Next
	Local $l_s_Eotn = "locked"
	If Story_OutpostOpen($MAP_EOTN) Then $l_s_Eotn = "unlocked"
	Out("[Outpost] Eye of the North (map " & Story_ResolveMap($MAP_EOTN) & ") is " & $l_s_Eotn & ".")
EndFunc

; Opens an outpost by walking there, after opening the ones before it on the way.
Func Story_EnsureUnlocked($a_i_Map)
	Story_WaitReady(15000)
	If Story_LogOutpostCheck($a_i_Map) Then Return True
	; The bit can stay clear after the outpost is open. Travel once before walking the unlock route.
	If Story_Travel($a_i_Map, "", False) And Story_OutpostOpen($a_i_Map) Then Return True
	If $g_b_StoryPaused Then Return False
	Local $l_i_Row = -1
	Local $i
	For $i = 0 To UBound($g_a_StoryOutposts) - 1
		If $g_a_StoryOutposts[$i][0] = $a_i_Map Then $l_i_Row = $i
	Next
	If $l_i_Row < 0 Then Return False
	If $g_a_StoryOutposts[$l_i_Row][1] <> $MAP_EOTN And Not Story_EnsureUnlocked($g_a_StoryOutposts[$l_i_Row][1]) Then Return False
	Out("[Step] " & $g_s_CurrentHeader & " needs " & $g_a_StoryOutposts[$l_i_Row][3] & ". Walking there to unlock it.")
	Story_RunRecipe($g_a_StoryOutposts[$l_i_Row][2], $a_i_Map)
	If Not Story_OutpostOpen($a_i_Map) Then
		Out("[Step] " & $g_a_StoryOutposts[$l_i_Row][3] & " was not reached.")
		Return False
	EndIf
	; One quest can need several of these walks, so each outpost opened restarts its count of tries.
	$g_ai_StepFails[$g_i_Step] = 0
	Story_WaitReady(15000)
	Return True
EndFunc

; Tracking the Nornbear from Jora in Ice Cliff Chasms. Gunnar's Hold only lets in a character holding it.
Func Story_TakeTracking()
	If Story_HasQuest($QUEST_TRACKING) Then Return True
	If Map_GetMapID() <> $MAP_ICE_CLIFF Then Story_Travel($MAP_EOTN)
	If Story_IsEotn() Then
		Story_PrepareParty()
		Story_Exit(1522, 464, $MAP_ICE_CLIFF)
	EndIf
	If Map_GetMapID() = $MAP_ICE_CLIFF Then
		Story_MoveTo(2825, -481, True)
		Story_DialogName("Jora", "0x832801")
		If Not Story_WaitHasQuest($QUEST_TRACKING, 5000) Then $g_s_StoryBlocked = "Jora did not give Tracking the Nornbear."
	EndIf
	Return Story_HasQuest($QUEST_TRACKING)
EndFunc

; One of the outpost unlock steps.
Func Story_StepUnlock($a_i_Step)
	Local $l_i_Map = Story_UnlockMap($a_i_Step)
	If Story_OutpostOpen($l_i_Map) Then Return True
	If $l_i_Map = $MAP_GUNNAR And Not Story_QuestSettled($QUEST_TRACKING) Then
		If Not Story_TakeTracking() Then Return False
	EndIf
	Return Story_EnsureUnlocked($l_i_Map)
EndFunc

; Walks the recorded route to a story outpost, even when the unlock bit already says it is open.
; Used when map travel stays in the current outpost.
Func Story_WalkNamedOutpost($a_s_Recipe, $a_i_Map, $a_s_Name)
	If Story_ArrivedTravel($a_i_Map) Then Return Story_WaitReady()
	Out("[Move] Walking to " & $a_s_Name & ".")
	Story_PrepareParty()
	Story_RunRecipe($a_s_Recipe, 0)
	If $g_b_StoryPaused Then Return False
	If Story_ArrivedTravel($a_i_Map) Then Return Story_WaitReady()
	Out("[Move] " & $a_s_Name & " was not reached on foot.")
	Return False
EndFunc

Func Story_WalkToStoryOutpost($a_i_Map)
	If $g_b_StoryOutpostWalk Then Return False
	; Rata Sum from Tarnished Haven keeps the recorded Alcazia and Riven Earth walk.
	If $a_i_Map = $MAP_RATA And Story_ArrivedTravel($MAP_TARNISHED) Then
		$g_b_StoryOutpostWalk = True
		Local $l_b_Tarnished = Story_WalkNamedOutpost("tarnished_to_rata", $MAP_RATA, "Rata Sum")
		$g_b_StoryOutpostWalk = False
		Return $l_b_Tarnished
	EndIf
	Local $l_i_Row = -1
	Local $i
	For $i = 0 To UBound($g_a_StoryOutposts) - 1
		If $g_a_StoryOutposts[$i][0] = $a_i_Map Then $l_i_Row = $i
	Next
	If $l_i_Row < 0 Then Return False
	$g_b_StoryOutpostWalk = True
	Local $l_b_Ok = Story_WalkStoryOutpostRow($l_i_Row)
	$g_b_StoryOutpostWalk = False
	Return $l_b_Ok
EndFunc

Func Story_WalkStoryOutpostRow($a_i_Row)
	Local $l_i_Map = $g_a_StoryOutposts[$a_i_Row][0]
	Local $l_i_From = $g_a_StoryOutposts[$a_i_Row][1]
	If Story_ArrivedTravel($l_i_Map) Then Return True
	; An outpost on the way that is already open is travelled to. It is only walked when that travel fails.
	If Not Story_ArrivedTravel($l_i_From) And Story_MapUnlocked($l_i_From) Then
		Story_Travel($l_i_From, "", False)
		If $g_b_StoryPaused Then Return False
	EndIf
	If Not Story_ArrivedTravel($l_i_From) Then
		Local $l_i_Prev = -1
		Local $i
		For $i = 0 To UBound($g_a_StoryOutposts) - 1
			If $g_a_StoryOutposts[$i][0] = $l_i_From Then $l_i_Prev = $i
		Next
		If $l_i_Prev >= 0 Then
			If Not Story_WalkStoryOutpostRow($l_i_Prev) Then Return False
		ElseIf Not Story_Travel($l_i_From) Then
			Return False
		EndIf
	EndIf
	If Not Story_MapMatches(Map_GetMapID(), $l_i_From) Then Return False
	Out("[Move] Walking to " & $g_a_StoryOutposts[$a_i_Row][3] & ".")
	Story_PrepareParty()
	; Open-map 0: the route has to be walked even when the unlock bit already says the outpost is open.
	Story_RunRecipe($g_a_StoryOutposts[$a_i_Row][2], 0)
	If $g_b_StoryPaused Then Return False
	If Story_ArrivedTravel($l_i_Map) Then Return Story_WaitReady()
	Out("[Move] " & $g_a_StoryOutposts[$a_i_Row][3] & " was not reached on foot.")
	Return False
EndFunc

; Opens an outpost if it is locked, and goes there.
Func Story_EnsureOutpost($a_i_Map)
	If Not Story_EnsureUnlocked($a_i_Map) Then Return False
	If Story_ArrivedTravel($a_i_Map) Then Return True
	Return Story_Travel($a_i_Map)
EndFunc

Func Story_FinishQuest($a_i_Quest, $a_s_Name = "")
	If Not Story_HasQuest($a_i_Quest) Then Return True
	If Not Story_QuestReady($a_i_Quest) Then
		If Not Story_WaitQuestReady($a_i_Quest, 20000) Then Return False
	EndIf
	If Not Story_HasQuest($a_i_Quest) Then Return True
	If Story_RewardQuest($a_i_Quest, $a_s_Name) Then Return True
	Out("[Quest] #" & $a_i_Quest & " is still in the log")
	Return Not Story_HasQuest($a_i_Quest)
EndFunc

Func Story_StepAccess()
	If Story_ReachedNorth() Then Return True
	Local $l_i_Campaign = Map_GetCurrentAreaInfo("Campaign")
	Out("[Step] Campaign " & $l_i_Campaign & ". Opening the Eye of the North path.")
	If $l_i_Campaign = $GC_I_MAP_CAMPAIGN_FACTIONS Or Story_MapUnlocked($MAP_KAINENG) Or Map_GetMapID() = $MAP_KAINENG Or Map_GetMapID() = $MAP_TUNNELS_CANTHA Then
		Return Story_AccessFactions()
	EndIf
	If $l_i_Campaign = $GC_I_MAP_CAMPAIGN_NIGHTFALL Or Story_MapUnlocked($MAP_KAMADAN) Or Story_IsKamadan() Then
		Return Story_AccessNightfall()
	EndIf
	If $l_i_Campaign = $GC_I_MAP_CAMPAIGN_PROPHECIES Or Story_MapUnlocked($MAP_LIONS_ARCH) Or Story_IsLionsArch() Then
		Return Story_AccessProphecies()
	EndIf
	If Story_AccessFactions() Then Return True
	If Story_AccessProphecies() Then Return True
	Return Story_AccessNightfall()
EndFunc

Func Story_AccessFactions()
	If Map_GetMapID() = $MAP_BOREAL Then Return True
	If Map_GetMapID() <> $MAP_TUNNELS_CANTHA Then
		If Not Story_Travel($MAP_KAINENG) Then Return False
		Story_MoveTo(3444.90, -1728.31, False)
		If Not Story_HasQuest($QUEST_EARTH_MOVE) Then
			Story_DialogName("Minister of Maintenance Raiugyon", "0x833501")
			If Not Story_HasQuest($QUEST_EARTH_MOVE) Then
				Local $l_i = Story_FindQuestNpc(2500)
				If $l_i <> 0 Then
					Story_Interact($l_i)
					Ui_Dialog($DIALOG_EARTH_ACCEPT)
					Sleep(700)
				EndIf
			EndIf
		EndIf
		Story_PrepareParty()
		If Not Story_Exit(3243, -4911, $MAP_BUKDEK) Then Return False
		Story_DialogName("", "0x84")
		If Map_GetMapID() <> $MAP_TUNNELS_CANTHA Then Map_WaitMapLoading($MAP_TUNNELS_CANTHA, -1, 45000)
	EndIf
	If Map_GetMapID() <> $MAP_TUNNELS_CANTHA And Map_GetMapID() <> $MAP_BOREAL Then Return False
	If Map_GetMapID() = $MAP_TUNNELS_CANTHA Then
		Story_MoveTo(16738.77, 3046.05, True)
		Story_MoveTo(13028.36, 6146.36, True)
		Story_MoveTo(10968.19, 9623.72, True)
		Story_MoveTo(3918.55, 10383.79, True)
		Story_MoveTo(8435, 14378, True)
		Story_MoveTo(10134, 16742, True)
		Story_WaitMs(3000)
		Story_MoveTo(4523.25, 15448.03, True)
		Story_MoveTo(-43.80, 18365.45, True)
		Story_MoveTo(-10234.92, 16691.96, True)
		Story_MoveTo(-17917.68, 18480.57, True)
		Story_Exit(-18775, 19097, $MAP_BOREAL)
	EndIf
	Return Map_GetMapID() = $MAP_BOREAL Or Story_ReachedNorth()
EndFunc

Func Story_AccessProphecies()
	If Story_ReachedNorth() Then Return True
	If Not Story_Travel($MAP_LIONS_ARCH) Then Return False
	Return Story_RunRecipe("what_lies_beneath") And (Map_GetMapID() = $MAP_BOREAL Or Story_ReachedNorth())
EndFunc

Func Story_AccessNightfall()
	If Story_ReachedNorth() Then Return True
	If Map_GetMapID() <> $MAP_HOLE_OF_ISTAN And Map_GetMapID() <> $MAP_PLAINS_OF_JARIN And Map_GetMapID() <> $MAP_TUNNELS_CANTHA Then
		If Not Story_Travel($MAP_KAMADAN) Then Return False
		Story_PrepareParty()
		Story_MoveTo(-8739, 14200, False)
		Story_DialogName("Bendah", "0x833601")
		If Not Story_HasQuest($QUEST_HOLE_OF_ISTAN) Then Ui_Dialog($DIALOG_HOLE_ACCEPT)
		Sleep(500)
		If Not Story_Exit(-9326, 18151, $MAP_PLAINS_OF_JARIN) Then Return False
	EndIf
	If Map_GetMapID() = $MAP_PLAINS_OF_JARIN Then
		Story_MoveTo(18191, 167, True)
		Story_DialogName("Mox", "0x85")
		Story_MoveTo(15407, 209, True)
		Story_MoveTo(13761, -13108, True)
		Story_DialogName("", "0x84")
		Map_WaitMapLoading($MAP_HOLE_OF_ISTAN, -1, 45000)
	EndIf
	If Map_GetMapID() = $MAP_HOLE_OF_ISTAN Or Map_GetMapID() = $MAP_TUNNELS_CANTHA Then
		Story_MoveTo(-5475, 8166, True)
		Story_MoveTo(-454, 10163, True)
		Story_MoveTo(4450, 10950, True)
		Story_MoveTo(8435, 14378, True)
		Story_MoveTo(10134, 16742, True)
		Story_WaitMs(3000)
		Story_MoveTo(4523.25, 15448.03, True)
		Story_MoveTo(-43.80, 18365.45, True)
		Story_MoveTo(-10234.92, 16691.96, True)
		Story_MoveTo(-17917.68, 18480.57, True)
		Story_Exit(-18775, 19097, $MAP_BOREAL)
	EndIf
	Return Map_GetMapID() = $MAP_BOREAL Or Story_ReachedNorth()
EndFunc

Func Story_EnterNorthFromBoreal()
	If Story_IsEotn() Or Map_GetMapID() = $MAP_HOM Then Return True
	If Map_GetMapID() <> $MAP_ICE_CLIFF Then
		If Map_GetMapID() <> $MAP_BOREAL Then
			If Not Story_Travel($MAP_BOREAL) Then Return False
		EndIf
		Story_PrepareParty()
		If Not Story_Exit(4684, -27869, $MAP_ICE_CLIFF) Then Return False
	EndIf
	Story_MoveTo(3579.07, -22007.27, True)
	Story_WaitMs(8000)
	Story_DialogName("Jora", "0x839104")
	Story_MoveTo(3743.31, -15862.36, True)
	Story_MoveTo(3607.21, -6937.32, True)
	Story_MoveTo(2557.23, -275.97, True)
	Story_Exit(-641.25, 2069.27, $MAP_EOTN)
	Return Story_IsEotn() Or Map_GetMapID() = $MAP_HOM
EndFunc

Func Story_EnterHall()
	If Map_GetMapID() = $MAP_HOM Then Return True
	If Not Story_IsEotn() Then
		If Story_MapUnlocked($MAP_EOTN) Then
			If Not Story_Travel($MAP_EOTN) Then Return False
		Else
			If Not Story_EnterNorthFromBoreal() Then Return False
		EndIf
	EndIf
	Story_MoveTo(-4416.39, 4932.36, False)
	Local $i
	For $i = 1 To 8
		If Map_GetMapID() = $MAP_HOM Then Return Story_WaitReady()
		Story_SendMove(-5198, 5595, 0)
		If Map_WaitMapLoading($MAP_HOM, -1, 4000) Then Return True
	Next
	Return Map_GetMapID() = $MAP_HOM
EndFunc

; Jora, just outside Boreal Station. The pool has no First Vision for a character that has not spoken to her,
; which happens when someone else led the way to Eye of the North.
Func Story_MeetJora()
	If Map_GetMapID() <> $MAP_ICE_CLIFF Then
		If Story_MapUnlocked($MAP_BOREAL) Or Map_GetMapID() = $MAP_BOREAL Then
			If Not Story_Travel($MAP_BOREAL) Then Return False
			Story_PrepareParty()
			If Not Story_Exit(4684, -27869, $MAP_ICE_CLIFF) Then Return False
		Else
			If Not Story_Travel($MAP_EOTN) Then Return False
			Story_PrepareParty()
			If Not Story_Exit(1522, 464, $MAP_ICE_CLIFF) Then Return False
			Story_MoveTo(2557.23, -275.97, True)
			Story_MoveTo(3607.21, -6937.32, True)
			Story_MoveTo(3743.31, -15862.36, True)
		EndIf
	EndIf
	Story_MoveTo(3579.07, -22007.27, True)
	Story_WaitMs(8000)
	Return Story_DialogName("Jora", "0x839104")
EndFunc

Func Story_StepHub()
	Local $i
	For $i = 1 To 2
		If Story_AnyUmbrellaInLog() Or Story_HubState() = 1 Then ExitLoop
		If Not Story_EnterHall() Then Return False
		Story_MoveTo(-6572.70, 6588.83, False)
		Story_DialogName("Gwen", "0x800001")
		Story_UseScryingPool()
		Story_WaitHasQuest($QUEST_MISSING_VANGUARD, 5000)
		; With every arc handed in, this look is the Final Vision instead.
		If Story_AnyUmbrellaInLog() Or Story_HubState() = 1 Then ExitLoop
		If $i = 2 Then ExitLoop
		Out("[Quest] The scrying pool gave no quests. Speaking to Jora outside Boreal Station first.")
		If Not Story_MeetJora() Then Return False
	Next
	If Story_HubState() = 1 Then Return True
	If Not Story_AnyUmbrellaInLog() Then
		$g_s_StoryBlocked = "The scrying pool did not give The Missing Vanguard, Northern Allies and The Knowledgeable Asura."
		Return False
	EndIf
	If Not Story_EnterHall() Then Return False
	Story_MoveTo(-6572.70, 6588.83, False)
	Story_DialogName("Gwen", "0x89")
	If Story_HasQuest($QUEST_MISSING_VANGUARD) Then Story_DialogName("Gwen", "0x831904")
	If Item_FindItemByModelID($MODEL_KEIRAN_BOW) = 0 Then Story_DialogName("Gwen", "0x8A")
	If Story_HasQuest($QUEST_NORTHERN_ALLIES) Then Story_DialogName("Ogden Stonehealer", "0x838904")
	If Story_HasQuest($QUEST_KNOWLEDGEABLE_ASURA) Then Story_DialogName("Vekk", "0x839304")
	Local $l_i_Bow = Item_FindItemByModelID($MODEL_KEIRAN_BOW)
	If $l_i_Bow <> 0 Then Item_EquipItem($l_i_Bow)
	Story_Travel($MAP_EOTN)
	Return True
EndFunc

; Runs a quest's recorded route to its reward. $a_i_Next is the mission quest that reward leads to.
; $a_i_Map, $a_f_X, $a_f_Y: where the reward is given, when that is in an outpost.
Func Story_RunQuestRecipe($a_s_Key, $a_i_Quest, $a_s_RewardNpc, $a_i_Next = 0, $a_i_Map = 0, $a_f_X = 0, $a_f_Y = 0)
	If Story_QuestSettled($a_i_Quest) Then Return True
	$g_b_StoryQuestSeen = Story_HasQuest($a_i_Quest)
	If Story_QuestReady($a_i_Quest) And $a_i_Map <> 0 And Story_OutpostOpen($a_i_Map) Then
		If Story_Travel($a_i_Map) Then
			Story_MoveTo($a_f_X, $a_f_Y, False)
			If Story_FinishQuest($a_i_Quest, $a_s_RewardNpc) Then Return Story_TakeNext($a_i_Next, $a_s_RewardNpc)
		EndIf
	EndIf
	If Not Story_RunRecipe($a_s_Key, 0, $a_i_Quest, $a_i_Next) And Not Story_QuestReady($a_i_Quest) Then Return False
	If Story_HasQuest($a_i_Quest) And Not Story_FinishQuest($a_i_Quest, $a_s_RewardNpc) Then Return False
	; Gone from the log after being in it is the hand-in. Look twice: the log reads empty right after a map load.
	; The next quest in the log already shows the log is read.
	If Not Story_HasQuest($a_i_Next) Then Sleep(2000)
	If Story_HasQuest($a_i_Quest) Then Return False
	If Not $g_b_StoryQuestSeen Then
		$g_s_StoryBlocked = $g_s_CurrentHeader & " was never in the quest log."
		Return False
	EndIf
	Return Story_TakeNext($a_i_Next, $a_s_RewardNpc)
EndFunc

; The reward normally brings the next quest by itself. Ask the same NPC for it when it did not.
Func Story_TakeNext($a_i_Next, $a_s_Npc)
	If $a_i_Next = 0 Or Story_WaitHasQuest($a_i_Next, 4000) Then
		Story_ClearTalkTarget()
		Return True
	EndIf
	Story_DialogName($a_s_Npc, "0x" & Hex(Story_QuestDialog($a_i_Next, 0x01), 6))
	If Not Story_WaitHasQuest($a_i_Next, 4000) Then Out("[Quest] The next quest is not in the log yet.")
	Story_ClearTalkTarget()
	Return True
EndFunc

; True when Egil Fireteller is in the party's list of NPCs.
Func Story_EgilInParty()
	Return Story_EgilId() <> 0
EndFunc

; Egil Fireteller's agent id while he is in the party's list of NPCs, else 0.
Func Story_EgilId()
	Local $l_p_Others = Party_GetMyPartyInfo("ArrayOthersPartyMember")
	Local $l_i_Count = Party_GetMyPartyInfo("ArrayOthersPartyMemberSize")
	If $l_p_Others = 0 Or $l_i_Count <= 0 Then Return 0
	Local $i
	For $i = 0 To $l_i_Count - 1
		Local $l_i_Id = Memory_Read($l_p_Others + $i * 4, "long")
		If $l_i_Id > 0 And Agent_GetAgentPtr($l_i_Id) <> 0 And Number(Agent_GetAgentInfo($l_i_Id, "PlayerNumber")) = $MSN_BW_EGIL Then Return $l_i_Id
	Next
	Return 0
EndFunc

; Holds the Sacred Altar until Flames of the Bear Spirit is ready, then sees its cinematic through and frees the heroes.
Func Story_HoldAltar($a_i_Timeout)
	$g_b_StoryEscort = False
	Out("[Quest] Holding the Sacred Altar.")
	Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
	Local $l_h = TimerInit()
	Local $l_b_Saw = False
	While TimerDiff($l_h) < $a_i_Timeout
		If $g_b_StoryPaused Or Story_ClientGone() Then Return False
		If Story_IsWiped() Then Return False
		If Story_SkipCinematic() Or Map_GetInstanceInfo("IsLoading") Then
			$l_b_Saw = True
			Sleep(200)
			ContinueLoop
		EndIf
		If Story_QuestReady($QUEST_FLAMES) Then ExitLoop
		If Not Story_HasQuest($QUEST_FLAMES) Then
			; The log can read empty for a moment: looked at again
			Sleep(1000)
			If Story_PlayingCinematic() Or Map_GetInstanceInfo("IsLoading") Then ContinueLoop
			If Not Story_HasQuest($QUEST_FLAMES) Then ExitLoop
		EndIf
		If Story_ShouldFight() Then Story_CombatTick()
		If Story_PlayingCinematic() Or Map_GetInstanceInfo("IsLoading") Then ContinueLoop
		If Story_QuestReady($QUEST_FLAMES) Then ExitLoop
		If Map_GetMapID() = $MAP_JAGA And Agent_GetDistanceToXY($l_f_X, $l_f_Y) > 600 And Not Story_EnemyNear(1250) Then
			Story_SendMove($l_f_X, $l_f_Y, 0)
		EndIf
		Sleep(100)
	WEnd
	If Story_QuestReady($QUEST_FLAMES) Then
		Out("[Quest] The Sacred Altar is held after " & Round(TimerDiff($l_h) / 1000) & " s.")
	ElseIf Story_HasQuest($QUEST_FLAMES) Then
		Out("[Quest] Flames of the Bear Spirit is not ready after " & Round($a_i_Timeout / 1000) & " s.")
	EndIf
	Local $l_b_Ok = Story_WaitCinematic($l_b_Saw ? 1500 : 8000, 180000)
	If $g_b_StoryPaused Or Story_ClientGone() Then Return False
	Story_UnflagHeroes()
	Return $l_b_Ok
EndFunc

; Egil Fireteller comes along to the Sacred Altar. Without Flames of the Bear Spirit he gives it (0x832003, 0x832001).
; With it already in the log, he is asked to set off (0x832004). True once he is following.
Func Story_FetchEgil()
	Local $l_i_Try
	For $l_i_Try = 1 To 3
		If $g_b_StoryPaused Or Story_IsWiped() Then Return False
		If Story_EgilInParty() Then
			Out("[Quest] Egil Fireteller is with the party.")
			Return True
		EndIf
		Local $l_i_Egil = Story_FindByModel($MSN_BW_EGIL, 3000)
		If $l_i_Egil = 0 Then $l_i_Egil = Story_FindByName("Egil Fireteller", 3000)
		If $l_i_Egil = 0 Then
			Story_MoveTo($MSN_BW_EGIL_X, $MSN_BW_EGIL_Y, True)
			$l_i_Egil = Story_FindByModel($MSN_BW_EGIL, 3000)
		EndIf
		If $l_i_Egil = 0 Then
			$g_s_StoryBlocked = "Egil Fireteller was not found in Jaga Moraine."
			Return False
		EndIf
		Local $l_f_X = Agent_GetAgentInfo($l_i_Egil, "X"), $l_f_Y = Agent_GetAgentInfo($l_i_Egil, "Y")
		Story_MoveTo($l_f_X, $l_f_Y, True)
		If Not Story_Interact($l_i_Egil) Then ContinueLoop
		Sleep(1000)
		If Story_HasQuest($QUEST_FLAMES) Then
			Out("[Dialog] 0x832004")
			Ui_Dialog(Story_QuestDialog($QUEST_FLAMES, 0x04)) ; "We must light the spiritual flame and seek Bear's blessing."
		Else
			Out("[Dialog] 0x832003")
			Ui_Dialog(Story_QuestDialog($QUEST_FLAMES, 0x03))
			Sleep(1000)
			Out("[Dialog] 0x832001")
			Ui_Dialog(Story_QuestDialog($QUEST_FLAMES, 0x01)) ; "I will be glad to aid Jora."
			If Not Story_WaitHasQuest($QUEST_FLAMES, 5000) Then ContinueLoop
		EndIf
		Sleep(1500)
		If Story_EgilInParty() Then
			Out("[Quest] Egil Fireteller is with the party.")
			Return True
		EndIf
		; A few steps down the way to the altar, to see whether he follows.
		Story_MoveTo(4291, 4856, True)
		Local $l_h = TimerInit()
		While TimerDiff($l_h) < 6000
			If $g_b_StoryPaused Then Return False
			If Story_EgilInParty() Or (Agent_GetAgentPtr($l_i_Egil) <> 0 And Agent_GetDistanceToXY($l_f_X, $l_f_Y, $l_i_Egil) > 150) Then
				Out("[Quest] Egil Fireteller is following.")
				Return True
			EndIf
			Sleep(250)
		WEnd
		Out("[Quest] Egil Fireteller did not follow (try " & $l_i_Try & " of 3).")
	Next
	$g_s_StoryBlocked = Story_HasQuest($QUEST_FLAMES) ? "Egil Fireteller did not follow to the Sacred Altar." : "Egil Fireteller did not give Flames of the Bear Spirit."
	Return False
EndFunc

Func Story_RunMission($a_s_Key, $a_i_Quest, $a_i_Outpost)
	If Story_QuestSettled($a_i_Quest) Then Return True
	Local $l_s_Zaishen = Story_ZaishenName($a_s_Key)
	If $l_s_Zaishen = "" Then
		Out("[Step] No Zaishen mission script for " & $a_s_Key)
		Return False
	EndIf
	If Map_GetInstanceInfo("IsOutpost") Then
		If Story_MapUnlocked($a_i_Outpost) Then Story_Travel($a_i_Outpost, "Mission: " & $l_s_Zaishen)
	EndIf
	If Story_ZaishenMission($l_s_Zaishen, $a_i_Quest) Then Return True
	If Not $g_b_StoryPaused And Not Story_HasQuest($a_i_Quest) Then
		$g_s_StoryBlocked = $l_s_Zaishen & " is not in the quest log and the scrying pool does not offer it, so the quest before it is not finished."
	EndIf
	Return False
EndFunc

Func Story_ZaishenName($a_s_Key)
	Switch $a_s_Key
		Case "finding_the_bloodstone"
			Return "Finding the Bloodstone"
		Case "the_elusive_golemancer"
			Return "The Elusive Golemancer"
		Case "genius_operated_living_enchanted_manifestation"
			Return "G.O.L.E.M."
		Case "against_the_charr"
			Return "Against the Charr"
		Case "warband_of_brothers"
			Return "Warband of Brothers"
		Case "assault_on_the_stronghold"
			Return "Assault on the Stronghold"
		Case "curse_of_the_nornbear"
			Return "Curse of the Nornbear"
		Case "blood_washes_blood"
			Return "Blood Washes Blood"
		Case "a_gate_too_far"
			Return "A Gate Too Far"
	EndSwitch
	Return ""
EndFunc

; Engine settings the mission scripts expect before a walk that Msn_RunMission does not start.
Func Story_MissionReady($a_s_Name)
	$g_s_MsnRunning = $a_s_Name
	Msn_ApplyEngineOptions()
	_Vanquisher_ResetZoneRouteState()
	$boolrun = True
EndFunc

; King Jalis in Battledepths: Eye of the North, out through Ice Cliff Chasms, then west to his camp.
; He is only there once every Norn quest is finished.
Func Story_GoToJalis()
	Story_MissionReady("Northern Allies")
	If Map_GetMapID() = $MAP_ICE_CLIFF And Story_PartySize() <= 1 And Not Story_Travel($MAP_EOTN) Then Return False
	If Map_GetMapID() <> $MAP_BATTLEDEPTHS And Not Msn_HsToBattledepths(1, "Northern Allies") Then
		$g_b_Vanquisher_TransitOnly = False
		If Story_IsWiped() Then Story_RecoverWipe()
		Return False
	EndIf
	Msn_MissionStart()
	Local $l_i_Last = UBound($g_a_MsnHsToJalis) - 1
	Local $l_b_There = Msn_MissionWalk($g_a_MsnHsToJalis, Msn_NearestPoint($g_a_MsnHsToJalis, 0, $l_i_Last), $l_i_Last, "To King Jalis")
	$g_b_Vanquisher_TransitOnly = False
	If Not $l_b_There Then
		If Story_IsWiped() Then Story_RecoverWipe()
		Return False
	EndIf
	; His first meeting plays a cinematic.
	Story_WaitCinematic(4000, 120000)
	Return True
EndFunc

; Northern Allies' reward from King Jalis, found by his model. True once the quest has left the log.
Func Story_HandInToJalis()
	Local $l_i_Try
	For $l_i_Try = 1 To $MSN_HS_TRIES
		If Not Story_HasQuest($QUEST_NORTHERN_ALLIES) Then Return True
		If $g_b_StoryPaused Or Story_IsWiped() Then Return False
		Out("[Quest] Handing Northern Allies in to Jalis Ironhammer (try " & $l_i_Try & " of " & $MSN_HS_TRIES & ").")
		If $l_i_Try > 1 Then Msn_WalkUpTo($MSN_HS_JALIS_X, $MSN_HS_JALIS_Y, $l_i_Try)
		If Msn_FindNpc($MSN_HS_JALIS, $MSN_HS_JALIS_X, $MSN_HS_JALIS_Y) = 0 Then ExitLoop
		If Not Msn_TalkToNpc($MSN_HS_JALIS, $MSN_HS_JALIS_X, $MSN_HS_JALIS_Y, "Jalis Ironhammer") Then ExitLoop
		Sleep(1000)
		If Story_PlayingCinematic() Then
			Story_WaitCinematic(1000, 120000)
			ContinueLoop
		EndIf
		Out("[Dialog] 0x" & Hex($DIALOG_ALLIES_REWARD, 6))
		Ui_Dialog($DIALOG_ALLIES_REWARD)
		Local $l_h_Wait = TimerInit()
		While Story_HasQuest($QUEST_NORTHERN_ALLIES) And TimerDiff($l_h_Wait) < 5000
			If Story_PlayingCinematic() Then Story_WaitCinematic(1000, 120000)
			Sleep(250)
		WEnd
		If Not Story_HasQuest($QUEST_NORTHERN_ALLIES) Then
			Story_WaitCinematic(3000, 120000)
			Return True
		EndIf
	Next
	If $g_b_StoryPaused Then Return False
	Return Story_ArcHandIn($QUEST_NORTHERN_ALLIES, "Jalis Ironhammer")
EndFunc

; An umbrella quest is ready once its arc is over. If it is not, the objective still open names the step to go back to.
Func Story_ArcReadyForReward($a_i_Umbrella)
	If Story_QuestReady($a_i_Umbrella) Then Return True
	If Not Story_ArcChildInLog($a_i_Umbrella) And Story_WaitQuestReady($a_i_Umbrella, 10000) Then Return True
	Local $l_b_Back = Story_ArcChildInLog($a_i_Umbrella)
	Story_ForgetObjectives()
	Local $i
	For $i = 0 To UBound($g_a_StoryPlan) - 1
		If $g_a_StoryPlan[$i][$STORY_PLAN_UMBRELLA] <> $a_i_Umbrella Then ContinueLoop
		If Story_ObjectiveState($a_i_Umbrella, $g_a_StoryPlan[$i][$STORY_PLAN_OBJECTIVE]) <> 0 Then ContinueLoop
		$g_ab_StepDone[$g_a_StoryPlan[$i][$STORY_PLAN_STEP]] = False
		$l_b_Back = True
	Next
	If $l_b_Back Then
		Out("[Quest] " & $g_s_CurrentHeader & " is not ready to hand in. Going back to its open quest.")
		$g_b_NeedResume = True
		Return False
	EndIf
	; Nothing says what is missing, so ask for the reward anyway.
	Return True
EndFunc

Func Story_ArcHandIn($a_i_Umbrella, $a_s_Npc)
	If Story_FinishQuest($a_i_Umbrella, $a_s_Npc) Then Return True
	Story_DialogName($a_s_Npc, "0x" & Hex(Story_QuestDialog($a_i_Umbrella, 0x07), 6))
	Sleep(1500)
	If Not Story_HasQuest($a_i_Umbrella) Then Return True
	$g_s_StoryBlocked = $a_s_Npc & " did not take " & $g_s_CurrentHeader & ". One of its quests may still be open."
	Return False
EndFunc

Func Story_StepArcReward($a_i_Umbrella)
	If Not Story_HasQuest($a_i_Umbrella) Then
		Sleep(3000)
		If Not Story_HasQuest($a_i_Umbrella) Then Return True
	EndIf
	If Not Story_ArcReadyForReward($a_i_Umbrella) Then Return False
	Switch $a_i_Umbrella
		Case $QUEST_KNOWLEDGEABLE_ASURA
			If Not Story_EnsureOutpost($MAP_RATA) Then Return False
			Story_MoveTo(16093, 15293, False)
			Return Story_ArcHandIn($a_i_Umbrella, "Mamp")
		Case $QUEST_MISSING_VANGUARD
			; Captain Langmar stands in Grothmar Wardowns, just outside Longeye's Ledge.
			If Map_GetMapID() <> $MAP_GROTHMAR Then
				If Not Story_EnsureOutpost($MAP_LONGEYE) Then Return False
				Story_PrepareParty()
				Story_MoveTo(-22469, 13328, False)
				If Not Story_Exit(-21791, 12596, $MAP_GROTHMAR) Then Return False
			EndIf
			If Not Story_MoveTo(-20949, 12235, True) Then Return False
			Return Story_ArcHandIn($a_i_Umbrella, "Captain Langmar")
		Case $QUEST_NORTHERN_ALLIES
			If Not Story_GoToJalis() Then Return False
			Return Story_HandInToJalis()
	EndSwitch
	Return False
EndFunc

; The pool shows a vision for each finished arc and the Final Vision after the last. That one points the story at Jalis.
Func Story_StepFinalVision()
	If Story_FinaleReached() Or Story_HeroesOver() Then Return True
	If Story_AnyUmbrellaInLog() Or Story_ArcChildInLog() Then
		Out("[Quest] The Final Vision needs all three arcs handed in. Going back to the one still open.")
		$g_b_NeedResume = True
		Return False
	EndIf
	If Not Story_WaitHasQuest($QUEST_AGAINST_DESTROYERS, 5000) Then
		$g_s_StoryBlocked = "Against the Destroyers is not in the quest log, so The Final Vision cannot be seen."
		Return False
	EndIf
	Local $i
	For $i = 1 To 4
		If Story_OnCinematicMap() Then Story_SettleCinematics(3000, 240000)
		If Not Story_EnterHall() Then Return False
		Story_UseScryingPool()
		Local $l_h = TimerInit()
		While TimerDiff($l_h) < 8000
			If $g_b_StoryPaused Then Return False
			Story_ForgetObjectives()
			If Story_FinaleReached() Then
				Out("[Quest] The Final Vision is seen. Against the Destroyers points at King Jalis.")
				Return True
			EndIf
			Sleep(1000)
		WEnd
		Out("[Quest] Against the Destroyers still points at map " & Story_QuestMapTo($QUEST_AGAINST_DESTROYERS) & " (look " & $i & " of 4).")
	Next
	$g_s_StoryBlocked = "The scrying pool did not move Against the Destroyers on to King Jalis."
	Return False
EndFunc

Func Story_StepHeart()
	If Story_HeartState() = 1 Then Return True
	Story_MissionReady("Heart of the Shiverpeaks")
	Story_EnsurePathfinder()
	If Map_GetMapID() = $MAP_ICE_CLIFF And Story_PartySize() <= 1 And Not Story_Travel($MAP_EOTN, "Mission: Heart of the Shiverpeaks") Then Return False
	Local $l_b_Done = Msn_HsHeart()
	$g_b_Vanquisher_TransitOnly = False
	If Story_IsWiped() Then Story_RecoverWipe()
	If $g_b_StoryPaused Then Return False
	Story_SettleCinematics(2000, 120000)
	Story_ForgetObjectives()
	If $l_b_Done Or Story_WaitHasQuest($QUEST_DEPTHS, 3000) Then Return True
	; Handed in, and Destruction's Depths is asked for in the next step.
	Return Story_HeartState() = 1
EndFunc

Func Story_StepDepths()
	If Story_DepthsState() = 1 Then Return True
	Story_EnsurePathfinder()
	Story_PrepareParty("Mission: Destruction's Depths")
	$g_b_MsnHardMode = False
	Local $l_b_Done = Msn_RunMission("Destruction's Depths")
	$g_b_Vanquisher_TransitOnly = False
	If Story_IsWiped() Then Story_RecoverWipe()
	If $g_b_StoryPaused Then Return False
	Story_SettleCinematics(2000, 120000)
	Story_ForgetObjectives()
	If Story_HasQuest($QUEST_DEPTHS) Then Return False
	If Story_WaitHasQuest($QUEST_HEROES, 5000) Then Return True
	Return $l_b_Done And Map_GetMapID() = $MAP_CTC
EndFunc

; Ends in the Epilogue, where the party stays for the next step.
Func Story_StepHeroes()
	If Story_HeroesOver() Then Return True
	Story_MissionReady("A Time for Heroes")
	Story_EnsurePathfinder()
	Story_PrepareParty("Mission: A Time for Heroes")
	_Vanquisher_ShowTitle(Msn_MissionTitle("A Time for Heroes"))
	Local $l_b_Done = Msn_RunATimeForHeroes()
	$g_s_MsnCarryOn = ""
	$g_b_MsnJoinNearest = False
	$g_b_Vanquisher_TransitOnly = False
	If $g_b_StoryPaused Then Return False
	If Story_IsWiped() Then Story_RecoverWipe()
	Story_ForgetObjectives()
	If Map_GetMapID() = $MAP_HEROES_END Then Return True
	Return $l_b_Done And Story_HeroesOver()
EndFunc

; The NPC nearest (X, Y) within $a_f_Range, leaving out the ids in $a_s_Skip ("|id|id|").
Func Story_NpcNear($a_f_X, $a_f_Y, $a_f_Range, $a_s_Skip = "|")
	Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
	If Not IsArray($l_a_Agents) Then Return 0
	Local $l_i_Best = 0, $l_f_Best = $a_f_Range, $i
	For $i = 1 To $l_a_Agents[0]
		Local $l_i_Agent = $l_a_Agents[$i]
		If Agent_GetAgentInfo($l_i_Agent, "Allegiance") <> $GC_I_ALLEGIANCE_NPC Then ContinueLoop
		If StringInStr($a_s_Skip, "|" & $l_i_Agent & "|") Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistanceToXY($a_f_X, $a_f_Y, $l_i_Agent)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $l_i_Agent
		EndIf
	Next
	Return $l_i_Best
EndFunc

; Droknar, above the stairs where the party arrives in the Epilogue. Against the Destroyers' marker is on him.
; The NPCs nearest that marker are asked in turn until one takes the quest. Then his key.
Func Story_DroknarReward()
	Story_MissionReady("A Time for Heroes")
	If Not Story_SettleCinematics(3000, 120000) Then Return False
	If Map_GetMapID() <> $MAP_HEROES_END Then Return False
	If Not Story_WaitHasQuest($QUEST_AGAINST_DESTROYERS, 6000) Then Return False
	Ui_ActiveQuest($QUEST_AGAINST_DESTROYERS)
	Quest_RequestInfos($QUEST_AGAINST_DESTROYERS)
	Sleep(1500)
	Story_QuestMapTo($QUEST_AGAINST_DESTROYERS)
	Local $l_f_X = Number(Quest_GetQuestInfo($QUEST_AGAINST_DESTROYERS, "MarkerX"))
	Local $l_f_Y = Number(Quest_GetQuestInfo($QUEST_AGAINST_DESTROYERS, "MarkerY"))
	Local $l_f_Range = 800
	If ($l_f_X = 0 And $l_f_Y = 0) Or Agent_GetDistanceToXY($l_f_X, $l_f_Y) > 4000 Then
		$l_f_X = Agent_GetAgentInfo(-2, "X")
		$l_f_Y = Agent_GetAgentInfo(-2, "Y")
		$l_f_Range = 1500
	EndIf
	Out("[Quest] Looking for Droknar by " & Round($l_f_X) & ", " & Round($l_f_Y) & ".")
	Local $l_h = TimerInit()
	While Story_NpcNear($l_f_X, $l_f_Y, $l_f_Range) = 0 And TimerDiff($l_h) < 15000
		If $g_b_StoryPaused Then Return False
		Story_SkipCinematic()
		Sleep(500)
	WEnd
	Local $l_i_Named = Story_FindByName("Droknar", 3000)
	Local $l_s_Tried = "|"
	Local $l_i_Droknar = 0
	Local $i
	For $i = 1 To 8
		If $g_b_StoryPaused Or Map_GetMapID() <> $MAP_HEROES_END Then Return False
		Local $l_i_Npc = 0
		If $i = 1 And $l_i_Named <> 0 And Agent_GetAgentInfo($l_i_Named, "Allegiance") = $GC_I_ALLEGIANCE_NPC Then $l_i_Npc = $l_i_Named
		If $l_i_Npc = 0 Then $l_i_Npc = Story_NpcNear($l_f_X, $l_f_Y, $l_f_Range, $l_s_Tried)
		If $l_i_Npc = 0 Then ExitLoop
		$l_s_Tried &= $l_i_Npc & "|"
		Local $l_i_Model = Agent_GetAgentInfo($l_i_Npc, "PlayerNumber")
		Local $l_i_Try
		For $l_i_Try = 1 To ($i <= 2 ? 2 : 1)
			Out("[Quest] Handing in Against the Destroyers to the NPC " & $l_i_Model & " at " & Round(Agent_GetAgentInfo($l_i_Npc, "X")) & ", " & Round(Agent_GetAgentInfo($l_i_Npc, "Y")) & ".")
			If Not Msn_TalkToNpcOnce($l_i_Model, Agent_GetAgentInfo($l_i_Npc, "X"), Agent_GetAgentInfo($l_i_Npc, "Y"), "Droknar") Then
				Msn_WalkUpTo(Agent_GetAgentInfo($l_i_Npc, "X"), Agent_GetAgentInfo($l_i_Npc, "Y"), $l_i_Try)
				Agent_GoNPC($l_i_Npc)
				Sleep(1500)
			EndIf
			Sleep(800)
			Out("[Dialog] 0x" & Hex($DIALOG_DESTROYERS_REWARD, 6))
			Ui_Dialog($DIALOG_DESTROYERS_REWARD)
			$l_h = TimerInit()
			While Story_HasQuest($QUEST_AGAINST_DESTROYERS) And TimerDiff($l_h) < 4000
				Story_SkipCinematic()
				Sleep(250)
			WEnd
			If Not Story_HasQuest($QUEST_AGAINST_DESTROYERS) Then
				$l_i_Droknar = $l_i_Npc
				ExitLoop 2
			EndIf
		Next
	Next
	If $l_i_Droknar = 0 Then
		Out("[Quest] Droknar did not take Against the Destroyers.")
		Return False
	EndIf
	Out("[Quest] Droknar took Against the Destroyers (model " & Agent_GetAgentInfo($l_i_Droknar, "PlayerNumber") & ").")
	Story_SettleCinematics(2000, 60000)
	If Map_GetMapID() = $MAP_HEROES_END And Agent_GetAgentPtr($l_i_Droknar) <> 0 Then
		Out("[Quest] Taking Droknar's Key.")
		Agent_GoNPC($l_i_Droknar)
		Sleep(1500)
		Out("[Dialog] 0x" & Hex($DIALOG_YES, 2))
		Ui_Dialog($DIALOG_YES)
		Sleep(3000)
		Story_SettleCinematics(2000, 60000)
	EndIf
	Return True
EndFunc

; Out of the Epilogue to Eye of the North.
Func Story_LeaveEpilogue()
	If Map_GetMapID() <> $MAP_HEROES_END Then Return True
	Out("[Move] Leaving the Epilogue for Eye of the North.")
	Local $l_i_To = Story_ResolveMap($MAP_EOTN)
	Travel_To($l_i_To, False)
	If Story_WaitMap($l_i_To, 30000) Then Return True
	Return Story_Travel($MAP_EOTN)
EndFunc

Func Story_StepDestroyersReward()
	Story_WaitReady(30000)
	If Not Story_WaitHasQuest($QUEST_AGAINST_DESTROYERS, 4000) Then
		If $g_b_StoryPaused Then Return False
		Story_LeaveEpilogue()
		Return True
	EndIf
	If Map_GetMapID() <> $MAP_HEROES_END Then
		; The Epilogue is only reached by finishing A Time for Heroes.
		Out("[Quest] Droknar is only in the Epilogue. Running A Time for Heroes again to get there.")
		Story_MissionReady("A Time for Heroes")
		Story_EnsurePathfinder()
		Story_PrepareParty("Mission: A Time for Heroes")
		Msn_RunATimeForHeroes()
		$g_s_MsnCarryOn = ""
		$g_b_MsnJoinNearest = False
		$g_b_Vanquisher_TransitOnly = False
		If $g_b_StoryPaused Then Return False
		If Story_IsWiped() Then Story_RecoverWipe()
		If Map_GetMapID() <> $MAP_HEROES_END Then Return False
	EndIf
	If Not Story_DroknarReward() Then
		If Not $g_b_StoryPaused Then $g_s_StoryBlocked = "The Epilogue was reached but Droknar did not take Against the Destroyers."
		Return False
	EndIf
	Story_LeaveEpilogue()
	Return True
EndFunc

; First meeting with Renk, in Riven Earth. The quest stays in the log for the meeting in Alcazia Tangle.
; True when a step before this one, in the same arc, is still open.
Func Story_EarlierArcOpen($a_i_Step)
	Local $l_i_Row = Story_PlanRow($STORY_PLAN_STEP, $a_i_Step)
	Local $l_i_Umbrella = 0
	If $a_i_Step = $STORY_STEP_RENK Then $l_i_Umbrella = $QUEST_KNOWLEDGEABLE_ASURA
	If $l_i_Row >= 0 Then $l_i_Umbrella = $g_a_StoryPlan[$l_i_Row][$STORY_PLAN_UMBRELLA]
	If $l_i_Umbrella = 0 Then Return False
	Local $i
	For $i = 0 To $a_i_Step - 1
		Local $l_i_Earlier = Story_PlanRow($STORY_PLAN_STEP, $i)
		Local $l_b_Same = ($i = $STORY_STEP_RENK And $l_i_Umbrella = $QUEST_KNOWLEDGEABLE_ASURA)
		If $l_i_Earlier >= 0 And $g_a_StoryPlan[$l_i_Earlier][$STORY_PLAN_UMBRELLA] = $l_i_Umbrella Then $l_b_Same = True
		If Not $l_b_Same Then ContinueLoop
		If Story_StepState($i) = 0 Then Return True
	Next
	Return False
EndFunc

Func Story_StepRenk()
	If Story_RenkState() = 1 Then Return True
	If Not Story_EnsureUnlocked($MAP_VLOX) Or Not Story_EnsureUnlocked($MAP_RATA) Then Return False
	If Not Story_HasQuest($QUEST_LITTLE_HELP) Then
		If Not Story_EnsureOutpost($MAP_VLOX) Then Return False
		Story_MoveTo(16569, 15999, False)
		Story_DialogName("Plaxx", "0x833401")
		If Not Story_WaitHasQuest($QUEST_LITTLE_HELP, 5000) Then
			$g_s_StoryBlocked = "Plaxx did not give A Little Help."
			Return False
		EndIf
	EndIf
	If Story_RenkState() = 1 Then Return True
	; The recorded Riven Earth route, with the fights on the way. A straight walk from the entrance stalls.
	Story_MissionReady("A Little Help")
	Story_PrepareParty("Mission: G.O.L.E.M.")
	If Not Msn_GlMeetRenk() Then
		$g_s_StoryBlocked = "Renk was not met in Riven Earth."
		Return False
	EndIf
	Sleep(1500)
	If Story_RenkState() = 1 Then Return True
	$g_s_StoryBlocked = "Renk was not met in Riven Earth."
	Return False
EndFunc

; Second meeting, only once Gadd and Oola are recruited, then Mamp.
Func Story_StepLittleHelp()
	If Story_QuestSettled($QUEST_LITTLE_HELP) Then Return True
	If Story_KreweMissing() Then
		Out("[Quest] A Little Help waits until Gadd and Oola are recruited. Going back to that chain.")
		$g_b_NeedResume = True
		Return False
	EndIf
	If Story_RenkState() <> 1 Then
		If Not Story_StepRenk() Then Return False
	EndIf
	If Not Story_EnsureOutpost($MAP_RATA) Then Return False
	If Story_QuestReady($QUEST_LITTLE_HELP) Then
		Story_MoveTo(16093, 15293, False)
		If Story_FinishQuest($QUEST_LITTLE_HELP, "Mamp") Then Return Story_TakeNext($QUEST_GOLEM, "Mamp")
	EndIf
	If Not Story_HasQuest($QUEST_LITTLE_HELP) Then
		$g_s_StoryBlocked = "A Little Help is not in the quest log."
		Return False
	EndIf
	; Magus Stones and Alcazia Tangle on the recorded route. The short recipe walked straight across Riven Earth and stalled.
	Story_MissionReady("A Little Help")
	Story_PrepareParty("Mission: G.O.L.E.M.")
	If Not Msn_GlLittleHelp() And Not Story_QuestReady($QUEST_LITTLE_HELP) Then Return False
	If Story_HasQuest($QUEST_LITTLE_HELP) And Not Story_FinishQuest($QUEST_LITTLE_HELP, "Mamp") Then Return False
	If Not Story_HasQuest($QUEST_GOLEM) Then Sleep(2000)
	If Story_HasQuest($QUEST_LITTLE_HELP) Then Return False
	Return Story_TakeNext($QUEST_GOLEM, "Mamp")
EndFunc

Func Story_StepVision()
	If Story_QuestSettled($QUEST_VISION) Then Return True
	If Not Story_EnsureUnlocked($MAP_OLAFSTEAD) Then Return False
	; Already out in Varajar Fells with the quest and a party: carry on from here.
	If Not (Map_GetMapID() = $MSN_GT_FELLS And Story_HasQuest($QUEST_VISION) And Story_PartySize() > 1) Then
		If Not Story_EnsureOutpost($MAP_OLAFSTEAD) Then Return False
		If Not Story_RunRecipe("vision_of_the_raven_spirit", 0, $QUEST_VISION) Then Return False
		If Not Story_HasQuest($QUEST_VISION) Then
			$g_s_StoryBlocked = "Vision of the Raven Spirit is not in the quest log."
			Return False
		EndIf
	EndIf
	If Map_GetMapID() <> $MSN_GT_FELLS Then Return False
	Story_MissionReady("Vision of the Raven Spirit")
	Sleep(1500)
	Msn_MissionStart()
	$g_b_MsnFormations = True
	$g_h_MsnGtAsked = 0
	Local $l_b_Done = False
	If Msn_GtWalk($g_a_MsnGtToOlaf, "Varajar Fells, west to Olaf at Raven's Point") And Not Msn_ShouldStop() And Not Msn_MissionDown() Then
		$l_b_Done = Msn_GtVision()
	EndIf
	$g_i_MsnLeashR = 0
	Msn_FormHold(False)
	$g_b_MsnFormations = False
	$g_b_Vanquisher_TransitOnly = False
	If $l_b_Done Or Story_HasQuest($QUEST_GATE) Then Return True
	If $g_b_StoryPaused Then Return False
	; The retry starts again from Olafstead.
	If Map_GetInstanceInfo("IsExplorable") Then Story_Travel($MAP_OLAFSTEAD)
	Return False
EndFunc

Func Story_ExecuteStep($a_i_Step)
	$g_s_CurrentHeader = $g_as_StepNames[$a_i_Step]
	Out("=== " & $g_as_StepChain[$a_i_Step] & ": " & $g_s_CurrentHeader & " ===")
	$g_s_StoryBlocked = ""
	; Nobody gives a finished quest again, so look before walking to its giver. A picked row is run as asked.
	Local $l_i_Row = Story_PlanRow($STORY_PLAN_STEP, $a_i_Step)
	If $l_i_Row >= 0 And $a_i_Step <> $g_i_PickedStep And Story_PlanState($l_i_Row) = 1 Then
		Out("[Step] The quest log shows " & $g_s_CurrentHeader & " as finished.")
		Story_MarkDone($a_i_Step)
		$g_i_Step = $a_i_Step + 1
		Story_SaveProgress()
		Return True
	EndIf
	Local $l_b_Ok = False
	Switch $a_i_Step
		Case $STORY_STEP_ACCESS
			$l_b_Ok = Story_StepAccess()
			If $l_b_Ok And Map_GetMapID() = $MAP_BOREAL Then $l_b_Ok = Story_EnterNorthFromBoreal()
		Case $STORY_STEP_HUB
			$l_b_Ok = Story_StepHub()
		Case $STORY_STEP_GUNNAR To $STORY_STEP_TARNISHED, $STORY_STEP_DOOMLORE
			$l_b_Ok = Story_StepUnlock($a_i_Step)
		Case $STORY_STEP_FINDING_GADD
			If Not Story_EnsureOutpost($MAP_VLOX) Then
				$l_b_Ok = False
			ElseIf Not Story_EnsureUnlocked($MAP_GADDS) Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunQuestRecipe("finding_gadd", $QUEST_FINDING_GADD, "Inscription Stone", $QUEST_BLOODSTONE)
			EndIf
		Case $STORY_STEP_BLOODSTONE
			If Not Story_EnsureOutpost($MAP_GADDS) Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunMission("finding_the_bloodstone", $QUEST_BLOODSTONE, $MAP_GADDS)
			EndIf
		Case $STORY_STEP_LAB
			If Not Story_EnsureUnlocked($MAP_VLOX) Or Not Story_EnsureUnlocked($MAP_RATA) Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunQuestRecipe("lab_space", $QUEST_LAB, "Blimm", $QUEST_GOLEMANCER)
			EndIf
		Case $STORY_STEP_GOLEMANCER
			; Lab Space is handed in to Blimm in Magus Stones. The Elusive Golemancer carries on from him there.
			If Map_GetMapID() = $MAP_MAGUS And Story_HasQuest($QUEST_GOLEMANCER) And Story_PartySize() > 1 Then
				$l_b_Ok = Story_RunMission("the_elusive_golemancer", $QUEST_GOLEMANCER, $MAP_RATA)
			ElseIf Not Story_EnsureOutpost($MAP_RATA) Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunMission("the_elusive_golemancer", $QUEST_GOLEMANCER, $MAP_RATA)
			EndIf
		Case $STORY_STEP_RENK
			$l_b_Ok = Story_StepRenk()
		Case $STORY_STEP_LITTLE_HELP
			$l_b_Ok = Story_StepLittleHelp()
		Case $STORY_STEP_GOLEM
			If Not Story_EnsureOutpost($MAP_RATA) Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunMission("genius_operated_living_enchanted_manifestation", $QUEST_GOLEM, $MAP_RATA)
			EndIf
		Case $STORY_STEP_ASURA_REWARD
			$l_b_Ok = Story_StepArcReward($QUEST_KNOWLEDGEABLE_ASURA)
		Case $STORY_STEP_SEARCH
			If Not Story_EnsureOutpost($MAP_LONGEYE) Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunQuestRecipe("search_for_the_ebon_vanguard", $QUEST_SEARCH, "Vanguard Helmet", $QUEST_CHARR)
			EndIf
		Case $STORY_STEP_CHARR
			If Not Story_EnsureOutpost($MAP_LONGEYE) Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunMission("against_the_charr", $QUEST_CHARR, $MAP_LONGEYE)
			EndIf
		Case $STORY_STEP_DAWN
			; Pyre waits in Grothmar Wardowns, and this quest is what opens the gate to Doomlore Shrine.
			; After Against the Charr the party is already in that camp, so he is spoken to there.
			$l_b_Ok = True
			Local $l_i_DawnMap = Map_GetMapID()
			If $l_i_DawnMap <> $MAP_GROTHMAR And $l_i_DawnMap <> $MAP_DALADA And $l_i_DawnMap <> $MAP_DOOMLORE Then
				If Not Story_EnsureOutpost($MAP_LONGEYE) Then $l_b_Ok = False
			EndIf
			If $l_b_Ok And Map_GetMapID() = $MAP_GROTHMAR Then
				If Not Story_TalkToPyre() Then $l_b_Ok = False
			EndIf
			; Quest already taken, but the party is off the north road: walk the recorded road back to the camp, then go north.
			If $l_b_Ok And Map_GetMapID() = $MAP_GROTHMAR And (Story_HasQuest($QUEST_DAWN) Or Story_QuestReady($QUEST_DAWN)) Then
				If Not Story_DawnOnNorthRoad() Then
					If Not Story_WalkGrothmarToPyre() Then $l_b_Ok = False
				EndIf
			EndIf
			If $l_b_Ok Then
				$l_b_Ok = Story_RunQuestRecipe("the_dawn_of_rebellion", $QUEST_DAWN, "Gron Fierceclaw", $QUEST_WARBAND, $MAP_DOOMLORE, -19024, 17888)
			EndIf
		Case $STORY_STEP_WARBAND
			If Not Story_EnsureOutpost($MAP_DOOMLORE) Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunMission("warband_of_brothers", $QUEST_WARBAND, $MAP_DOOMLORE)
			EndIf
		Case $STORY_STEP_MUST_BE_DONE
			If Not Story_EnsureOutpost($MAP_DOOMLORE) Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunQuestRecipe("what_must_be_done", $QUEST_MUST_BE_DONE, "Bonwor Fierceblade", $QUEST_ASSAULT, $MAP_DOOMLORE, -14397, 17097)
			EndIf
		Case $STORY_STEP_ASSAULT
			If Not Story_EnsureOutpost($MAP_DOOMLORE) Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunMission("assault_on_the_stronghold", $QUEST_ASSAULT, $MAP_DOOMLORE)
			EndIf
		Case $STORY_STEP_VANGUARD_REWARD
			$l_b_Ok = Story_StepArcReward($QUEST_MISSING_VANGUARD)
		Case $STORY_STEP_TRACKING
			; Gunnar's Hold, then Sifhalla, before the Nornbear route.
			If Story_QuestSettled($QUEST_TRACKING) Then
				$l_b_Ok = True
			Else
				If Not Story_TakeTracking() Then
					$l_b_Ok = False
				ElseIf Not Story_EnsureOutpost($MAP_GUNNAR) Then
					$l_b_Ok = False
				ElseIf Not Story_EnsureUnlocked($MAP_SIFHALLA) Then
					$l_b_Ok = False
				Else
					$l_b_Ok = Story_RunQuestRecipe("tracking_the_nornbear", $QUEST_TRACKING, "Sif Shadowhunter", $QUEST_CURSE, $MAP_SIFHALLA, 14356, 23862)
				EndIf
			EndIf
		Case $STORY_STEP_CURSE
			If Not Story_EnsureOutpost($MAP_SIFHALLA) Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunMission("curse_of_the_nornbear", $QUEST_CURSE, $MAP_SIFHALLA)
			EndIf
		Case $STORY_STEP_FLAMES
			If Not Story_EnsureOutpost($MAP_SIFHALLA) Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunQuestRecipe("flames_of_the_bear_spirit", $QUEST_FLAMES, "Egil Fireteller", $QUEST_BLOOD)
			EndIf
		Case $STORY_STEP_BLOOD
			; Flames of the Bear Spirit ends at the Sacred Altar. Returning to Sifhalla leaves the Bear Spirit
			; before she is spoken to. Stay in Jaga Moraine or the quest's Bjora Marches and continue there.
			If Map_GetMapID() = $MAP_JAGA Or Map_GetMapID() = $MAP_BJORA Then
				Out("[Step] Already in the Blood Washes Blood area. Speaking with the Bear Spirit.")
				$l_b_Ok = Story_RunMission("blood_washes_blood", $QUEST_BLOOD, $MAP_SIFHALLA)
			ElseIf Not Story_EnsureOutpost($MAP_SIFHALLA) Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunMission("blood_washes_blood", $QUEST_BLOOD, $MAP_SIFHALLA)
			EndIf
		Case $STORY_STEP_VISION
			$l_b_Ok = Story_StepVision()
		Case $STORY_STEP_GATE
			; Vision of the Raven Spirit ends beside Olaf at Raven's Point. He takes the party in from there.
			If Msn_GtAtRavensPoint() Then
				Out("[Step] Already at Raven's Point with Olaf. Speaking with him to enter the Raven Shrine.")
				$l_b_Ok = Story_RunMission("a_gate_too_far", $QUEST_GATE, $MAP_OLAFSTEAD)
			ElseIf Not Story_EnsureOutpost($MAP_OLAFSTEAD) Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunMission("a_gate_too_far", $QUEST_GATE, $MAP_OLAFSTEAD)
			EndIf
		Case $STORY_STEP_ALLIES_REWARD
			$l_b_Ok = Story_StepArcReward($QUEST_NORTHERN_ALLIES)
		Case $STORY_STEP_FINAL_VISION
			$l_b_Ok = Story_StepFinalVision()
		Case $STORY_STEP_HEART
			$l_b_Ok = Story_StepHeart()
		Case $STORY_STEP_DEPTHS
			$l_b_Ok = Story_StepDepths()
		Case $STORY_STEP_HEROES
			$l_b_Ok = Story_StepHeroes()
		Case $STORY_STEP_DESTROYERS_REWARD
			$l_b_Ok = Story_StepDestroyersReward()
		Case Else
			$l_b_Ok = True
	EndSwitch

	If $l_b_Ok Then
		Story_MarkDone($a_i_Step)
		$g_ai_StepFails[$a_i_Step] = 0
		$g_i_Step = $a_i_Step + 1
		; The pool can move the story on past several steps at once.
		; A chain finished out of order leaves an earlier quest of the same arc still open.
		If $a_i_Step = $STORY_STEP_HUB Or Story_EarlierArcOpen($a_i_Step) Then $g_b_NeedResume = True
		Story_SaveProgress()
		Return True
	EndIf
	Story_SaveProgress()
	If $g_b_StoryPaused Or $g_b_NeedResume Then Return False
	$g_ai_StepFails[$a_i_Step] += 1
	Local $l_i_Limit = $STORY_FAIL_LIMIT
	If $g_s_StoryBlocked <> "" Then
		$l_i_Limit = $STORY_FAIL_LIMIT_BLOCKED
		Out("[Step] " & $g_s_StoryBlocked)
	EndIf
	If $g_ai_StepFails[$a_i_Step] < $l_i_Limit Then
		Out("[Step] " & $g_s_CurrentHeader & " did not finish. It will retry.")
		Return False
	EndIf
	Out("[Step] " & $g_s_CurrentHeader & " did not finish after " & $g_ai_StepFails[$a_i_Step] & " tries.")
	Out("[Step] If you have already finished it, click the row after it. If something before it is open, click that row. Then press Resume.")
	TogglePause()
	Return False
EndFunc
