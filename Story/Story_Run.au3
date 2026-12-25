#include-once

; Quest-gated story steps. Recorded routes come from Story_Recipes.au3.

Func Story_RunRecipe($a_s_Key, $a_i_OpenMap = 0)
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
	Local $i
	For $i = 0 To UBound($l_as) - 1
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
		If Not Story_DoAction($l_as[$i]) Then
			If $a_i_OpenMap <> 0 And Story_OutpostOpen($a_i_OpenMap) Then Return True
			Out("[Step] Action failed: " & $l_as[$i])
			Return False
		EndIf
	Next
	Return True
EndFunc

Func Story_DoAction($a_s_Step)
	Local $l_as = StringSplit($a_s_Step, "|", 2)
	If UBound($l_as) < 1 Then Return True
	Local $l_s_Cmd = $l_as[0]
	Switch $l_s_Cmd
		Case "travel"
			Local $l_i_Map = Number($l_as[1])
			If Story_MapMatches(Map_GetMapID(), $l_i_Map) Then Return True
			If Not Story_MapUnlocked($l_i_Map) Then
				Out("[Move] Map " & $l_i_Map & " is locked. Not walking from here.")
				Return False
			EndIf
			Story_PrepareParty()
			Return Story_Travel($l_i_Map)
		Case "move"
			Return Story_MoveTo(Number($l_as[1]), Number($l_as[2]), True)
		Case "exit"
			Return Story_Exit(Number($l_as[1]), Number($l_as[2]), Number($l_as[3]))
		Case "dialog"
			Return Story_DialogName($l_as[1], $l_as[2])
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

; A quest still in the log is unfinished. The three arcs run together, so a quest
; from another arc is not proof that this one was handed in.
Func Story_AnyQuestInLog($a_ai_Quests)
	Local $i
	For $i = 0 To UBound($a_ai_Quests) - 1
		If Story_HasQuest($a_ai_Quests[$i]) Then Return True
	Next
	Return False
EndFunc

Func Story_FinaleStarted()
	If Story_HasQuest($QUEST_HEART) Or Story_HasQuest($QUEST_DEPTHS) Or Story_HasQuest($QUEST_HEROES) Then Return True
	If Story_MapUnlocked($MAP_CTC) Or Map_GetMapID() = $MAP_CTC Then Return True
	If Story_QuestReady($QUEST_AGAINST_DESTROYERS) Then Return True
	Return False
EndFunc

Func Story_AsuraChildInLog()
	Local $l_ai[6] = [$QUEST_FINDING_GADD, $QUEST_BLOODSTONE, $QUEST_LAB, $QUEST_GOLEMANCER, $QUEST_LITTLE_HELP, $QUEST_GOLEM]
	Return Story_AnyQuestInLog($l_ai)
EndFunc

Func Story_VanguardChildInLog()
	Local $l_ai[6] = [$QUEST_SEARCH, $QUEST_CHARR, $QUEST_DAWN, $QUEST_WARBAND, $QUEST_MUST_BE_DONE, $QUEST_ASSAULT]
	Return Story_AnyQuestInLog($l_ai)
EndFunc

Func Story_NornChildInLog()
	Local $l_ai[6] = [$QUEST_TRACKING, $QUEST_CURSE, $QUEST_FLAMES, $QUEST_BLOOD, $QUEST_VISION, $QUEST_GATE]
	Return Story_AnyQuestInLog($l_ai)
EndFunc

; The first scrying-pool vision gives all three umbrella quests together.
; An umbrella that is gone while another is still in the log has been handed in.
Func Story_ArcRewarded($a_i_Umbrella)
	If Story_HasQuest($a_i_Umbrella) Then Return False
	If Story_FinaleStarted() Then Return True
	If $a_i_Umbrella <> $QUEST_KNOWLEDGEABLE_ASURA And Story_HasQuest($QUEST_KNOWLEDGEABLE_ASURA) Then Return True
	If $a_i_Umbrella <> $QUEST_MISSING_VANGUARD And Story_HasQuest($QUEST_MISSING_VANGUARD) Then Return True
	If $a_i_Umbrella <> $QUEST_NORTHERN_ALLIES And Story_HasQuest($QUEST_NORTHERN_ALLIES) Then Return True
	If Story_HasQuest($QUEST_AGAINST_DESTROYERS) And Not Story_AsuraChildInLog() And Not Story_VanguardChildInLog() And Not Story_NornChildInLog() Then
		If Story_OutpostOpen($MAP_RATA) And Story_OutpostOpen($MAP_DOOMLORE) And Story_OutpostOpen($MAP_OLAFSTEAD) Then Return True
	EndIf
	Return False
EndFunc

Func Story_HubDone()
	If Story_FinaleStarted() Then Return True
	If Story_HasQuest($QUEST_MISSING_VANGUARD) And Story_HasQuest($QUEST_NORTHERN_ALLIES) And Story_HasQuest($QUEST_KNOWLEDGEABLE_ASURA) Then Return True
	If Story_ArcRewarded($QUEST_MISSING_VANGUARD) And Story_ArcRewarded($QUEST_KNOWLEDGEABLE_ASURA) And Story_ArcRewarded($QUEST_NORTHERN_ALLIES) Then Return True
	Return False
EndFunc

Func Story_LaterQuestInLog($a_i_Quest)
	If Story_HasQuest($a_i_Quest) Then Return False
	Switch $a_i_Quest
		Case $QUEST_EARTH_MOVE, $QUEST_HOLE_OF_ISTAN, $QUEST_WHAT_LIES_BENEATH, $QUEST_BEGINNING_OF_THE_END
			Return Story_ReachedNorth() Or Story_HasQuest($QUEST_AGAINST_DESTROYERS)
		Case $QUEST_FINDING_GADD
			If Story_HasQuest($QUEST_BLOODSTONE) Or Story_HasQuest($QUEST_GOLEM) Then Return True
			Return Story_ArcRewarded($QUEST_KNOWLEDGEABLE_ASURA)
		Case $QUEST_BLOODSTONE
			If Story_HasQuest($QUEST_GOLEM) Then Return True
			Return Story_ArcRewarded($QUEST_KNOWLEDGEABLE_ASURA)
		Case $QUEST_LAB
			If Story_HasQuest($QUEST_GOLEMANCER) Or Story_HasQuest($QUEST_GOLEM) Then Return True
			Return Story_ArcRewarded($QUEST_KNOWLEDGEABLE_ASURA)
		Case $QUEST_GOLEMANCER
			If Story_HasQuest($QUEST_GOLEM) Then Return True
			Return Story_ArcRewarded($QUEST_KNOWLEDGEABLE_ASURA)
		Case $QUEST_LITTLE_HELP, $QUEST_GOLEM
			Return Story_ArcRewarded($QUEST_KNOWLEDGEABLE_ASURA)
		Case $QUEST_KNOWLEDGEABLE_ASURA
			Return Story_ArcRewarded($QUEST_KNOWLEDGEABLE_ASURA)
		Case $QUEST_SEARCH
			If Story_HasQuest($QUEST_CHARR) Or Story_HasQuest($QUEST_DAWN) Or Story_HasQuest($QUEST_WARBAND) Or Story_HasQuest($QUEST_MUST_BE_DONE) Or Story_HasQuest($QUEST_ASSAULT) Then Return True
			Return Story_ArcRewarded($QUEST_MISSING_VANGUARD)
		Case $QUEST_CHARR
			If Story_HasQuest($QUEST_DAWN) Or Story_HasQuest($QUEST_WARBAND) Or Story_HasQuest($QUEST_MUST_BE_DONE) Or Story_HasQuest($QUEST_ASSAULT) Then Return True
			Return Story_ArcRewarded($QUEST_MISSING_VANGUARD)
		Case $QUEST_DAWN
			If Story_HasQuest($QUEST_WARBAND) Or Story_HasQuest($QUEST_MUST_BE_DONE) Or Story_HasQuest($QUEST_ASSAULT) Then Return True
			Return Story_ArcRewarded($QUEST_MISSING_VANGUARD)
		Case $QUEST_WARBAND
			If Story_HasQuest($QUEST_MUST_BE_DONE) Or Story_HasQuest($QUEST_ASSAULT) Then Return True
			Return Story_ArcRewarded($QUEST_MISSING_VANGUARD)
		Case $QUEST_MUST_BE_DONE
			If Story_HasQuest($QUEST_ASSAULT) Then Return True
			Return Story_ArcRewarded($QUEST_MISSING_VANGUARD)
		Case $QUEST_ASSAULT, $QUEST_MISSING_VANGUARD
			Return Story_ArcRewarded($QUEST_MISSING_VANGUARD)
		Case $QUEST_TRACKING
			If Story_HasQuest($QUEST_CURSE) Or Story_HasQuest($QUEST_FLAMES) Or Story_HasQuest($QUEST_BLOOD) Or Story_HasQuest($QUEST_VISION) Or Story_HasQuest($QUEST_GATE) Then Return True
			Return Story_ArcRewarded($QUEST_NORTHERN_ALLIES)
		Case $QUEST_CURSE
			If Story_HasQuest($QUEST_FLAMES) Or Story_HasQuest($QUEST_BLOOD) Or Story_HasQuest($QUEST_VISION) Or Story_HasQuest($QUEST_GATE) Then Return True
			Return Story_ArcRewarded($QUEST_NORTHERN_ALLIES)
		Case $QUEST_FLAMES
			If Story_HasQuest($QUEST_BLOOD) Then Return True
			Return Story_ArcRewarded($QUEST_NORTHERN_ALLIES)
		Case $QUEST_VISION
			If Story_HasQuest($QUEST_GATE) Then Return True
			Return Story_ArcRewarded($QUEST_NORTHERN_ALLIES)
		Case $QUEST_BLOOD, $QUEST_GATE, $QUEST_NORTHERN_ALLIES
			Return Story_ArcRewarded($QUEST_NORTHERN_ALLIES)
		Case $QUEST_HEART
			If Story_HasQuest($QUEST_DEPTHS) Or Story_HasQuest($QUEST_HEROES) Then Return True
			Return Story_MapUnlocked($MAP_CTC) Or Story_QuestReady($QUEST_AGAINST_DESTROYERS)
		Case $QUEST_DEPTHS
			If Story_HasQuest($QUEST_HEROES) Then Return True
			Return Story_MapUnlocked($MAP_CTC) Or Story_QuestReady($QUEST_AGAINST_DESTROYERS)
		Case $QUEST_HEROES
			If Story_QuestReady($QUEST_AGAINST_DESTROYERS) Then Return True
			Return Not Story_HasQuest($QUEST_AGAINST_DESTROYERS) And Story_FinaleStarted()
		Case $QUEST_AGAINST_DESTROYERS
			Return Not Story_HasQuest($QUEST_AGAINST_DESTROYERS) And Story_ReachedNorth()
	EndSwitch
	Return False
EndFunc

Func Story_QuestSettled($a_i_Quest)
	If Story_HasQuest($a_i_Quest) Then Return False
	If Story_LaterQuestInLog($a_i_Quest) Then Return True
	Return False
EndFunc

Func Story_QuestStepDone($a_i_Quest)
	If Story_HasQuest($a_i_Quest) Then Return False
	Return Story_QuestSettled($a_i_Quest)
EndFunc

Func Story_LogOpenQuests()
	Local $l_as_Name[28] = ["Against the Destroyers", "The Missing Vanguard", "The Knowledgeable Asura", "Northern Allies", "Finding Gadd", "Finding the Bloodstone", "Lab Space", "The Elusive Golemancer", "A Little Help", "G.O.L.E.M.", "Search for the Ebon Vanguard", "Against the Charr", "The Dawn of Rebellion", "Warband of Brothers", "What Must Be Done", "Assault on the Stronghold", "Tracking the Nornbear", "Curse of the Nornbear", "Flames of the Bear Spirit", "Blood Washes Blood", "Vision of the Raven Spirit", "A Gate Too Far", "Heart of the Shiverpeaks", "Destruction's Depths", "A Time for Heroes", "I Feel the Earth Move", "Hole of Istan", "What Lies Beneath"]
	Local $l_ai[28] = [$QUEST_AGAINST_DESTROYERS, $QUEST_MISSING_VANGUARD, $QUEST_KNOWLEDGEABLE_ASURA, $QUEST_NORTHERN_ALLIES, $QUEST_FINDING_GADD, $QUEST_BLOODSTONE, $QUEST_LAB, $QUEST_GOLEMANCER, $QUEST_LITTLE_HELP, $QUEST_GOLEM, $QUEST_SEARCH, $QUEST_CHARR, $QUEST_DAWN, $QUEST_WARBAND, $QUEST_MUST_BE_DONE, $QUEST_ASSAULT, $QUEST_TRACKING, $QUEST_CURSE, $QUEST_FLAMES, $QUEST_BLOOD, $QUEST_VISION, $QUEST_GATE, $QUEST_HEART, $QUEST_DEPTHS, $QUEST_HEROES, $QUEST_EARTH_MOVE, $QUEST_HOLE_OF_ISTAN, $QUEST_WHAT_LIES_BENEATH]
	Local $l_s = ""
	Local $i
	For $i = 0 To UBound($l_ai) - 1
		If Story_HasQuest($l_ai[$i]) Then
			If $l_s <> "" Then $l_s &= ", "
			$l_s &= $l_as_Name[$i]
		EndIf
	Next
	If $l_s = "" Then
		Out("[Quest] No Eye of the North primary quest is in the log.")
	Else
		Out("[Quest] In the log: " & $l_s)
	EndIf
EndFunc

Func Story_StepComplete($a_i_Step)
	Local $l_i_Map = Story_UnlockStepMap($a_i_Step)
	If $l_i_Map <> 0 Then Return Story_OutpostOpen($l_i_Map)
	Switch $a_i_Step
		Case $STORY_STEP_ACCESS
			Return Story_ReachedNorth()
		Case $STORY_STEP_HUB
			Return Story_HubDone()
		Case $STORY_STEP_FINDING_GADD
			Return Story_QuestStepDone($QUEST_FINDING_GADD)
		Case $STORY_STEP_BLOODSTONE
			Return Story_QuestStepDone($QUEST_BLOODSTONE)
		Case $STORY_STEP_LAB
			Return Story_QuestStepDone($QUEST_LAB)
		Case $STORY_STEP_GOLEMANCER
			Return Story_QuestStepDone($QUEST_GOLEMANCER)
		Case $STORY_STEP_LITTLE_HELP
			Return Story_QuestStepDone($QUEST_LITTLE_HELP)
		Case $STORY_STEP_GOLEM
			Return Story_QuestStepDone($QUEST_GOLEM)
		Case $STORY_STEP_ASURA_REWARD
			Return Story_ArcRewarded($QUEST_KNOWLEDGEABLE_ASURA)
		Case $STORY_STEP_SEARCH
			Return Story_QuestStepDone($QUEST_SEARCH)
		Case $STORY_STEP_CHARR
			Return Story_QuestStepDone($QUEST_CHARR)
		Case $STORY_STEP_DAWN
			Return Story_QuestStepDone($QUEST_DAWN)
		Case $STORY_STEP_WARBAND
			Return Story_QuestStepDone($QUEST_WARBAND)
		Case $STORY_STEP_MUST_BE_DONE
			Return Story_QuestStepDone($QUEST_MUST_BE_DONE)
		Case $STORY_STEP_ASSAULT
			Return Story_QuestStepDone($QUEST_ASSAULT)
		Case $STORY_STEP_VANGUARD_REWARD
			Return Story_ArcRewarded($QUEST_MISSING_VANGUARD)
		Case $STORY_STEP_TRACKING
			Return Story_QuestStepDone($QUEST_TRACKING)
		Case $STORY_STEP_CURSE
			Return Story_QuestStepDone($QUEST_CURSE)
		Case $STORY_STEP_FLAMES
			Return Story_QuestStepDone($QUEST_FLAMES)
		Case $STORY_STEP_BLOOD
			Return Story_QuestStepDone($QUEST_BLOOD)
		Case $STORY_STEP_VISION
			Return Story_QuestStepDone($QUEST_VISION)
		Case $STORY_STEP_GATE
			Return Story_QuestStepDone($QUEST_GATE)
		Case $STORY_STEP_ALLIES_REWARD
			Return Story_ArcRewarded($QUEST_NORTHERN_ALLIES)
		Case $STORY_STEP_FINAL_VISION
			Return Story_FinaleStarted()
		Case $STORY_STEP_HEART
			Return Story_QuestStepDone($QUEST_HEART)
		Case $STORY_STEP_DEPTHS
			If Story_HasQuest($QUEST_DEPTHS) Then Return False
			Return Story_MapUnlocked($MAP_CTC) Or Story_QuestStepDone($QUEST_DEPTHS)
		Case $STORY_STEP_HEROES
			Return Story_QuestStepDone($QUEST_HEROES)
		Case $STORY_STEP_DESTROYERS_REWARD
			If Story_HasQuest($QUEST_AGAINST_DESTROYERS) Then Return False
			Return Story_ReachedNorth() And Story_FinaleStarted()
		Case $STORY_STEP_DONE
			Return False
	EndSwitch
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

; Outpost an unlock step is only there to open. Quest steps return 0.
Func Story_UnlockStepMap($a_i_Step)
	Switch $a_i_Step
		Case $STORY_STEP_GUNNAR
			Return $MAP_GUNNAR
		Case $STORY_STEP_LONGEYE
			Return $MAP_LONGEYE
		Case $STORY_STEP_DOOMLORE
			Return $MAP_DOOMLORE
		Case $STORY_STEP_SIFHALLA
			Return $MAP_SIFHALLA
		Case $STORY_STEP_OLAFSTEAD
			Return $MAP_OLAFSTEAD
		Case $STORY_STEP_UMBRAL
			Return $MAP_UMBRAL
		Case $STORY_STEP_VLOX
			Return $MAP_VLOX
		Case $STORY_STEP_GADDS
			Return $MAP_GADDS
		Case $STORY_STEP_TARNISHED
			Return $MAP_TARNISHED
		Case $STORY_STEP_RATA
			Return $MAP_RATA
	EndSwitch
	Return 0
EndFunc

; Mark every unlock step whose outpost is already open, and move on.
; Does not travel. A later locked outpost still gets its own unlock walk.
Func Story_SkipOpenOutposts()
	Story_WaitReady(15000)
	Local $l_b_Skipped = False
	Local $l_i_Map = 0
	While $g_i_Step < $STORY_STEP_DONE
		$l_i_Map = Story_UnlockStepMap($g_i_Step)
		If $l_i_Map = 0 Then ExitLoop
		If Not Story_OutpostOpen($l_i_Map) Then ExitLoop
		Out("[Step] " & $g_as_StepNames[$g_i_Step] & " is already unlocked. Skipping the unlock walk.")
		$g_ab_StepDone[$g_i_Step] = True
		$g_i_Step += 1
		$l_b_Skipped = True
	WEnd
	If $l_b_Skipped Then Story_SaveProgress()
	Return $l_b_Skipped
EndFunc

; Travel straight to an outpost that is already open. Walk the unlock route only when it is still locked.
Func Story_EnsureOutpost($a_i_Map, $a_s_Route)
	Story_WaitReady(15000)
	If Story_OutpostOpen($a_i_Map) Then
		If Story_MapMatches(Map_GetMapID(), $a_i_Map) And Map_GetInstanceInfo("IsOutpost") Then Return True
		Return Story_Travel($a_i_Map)
	EndIf
	Return Story_UnlockByRoute($a_s_Route, $a_i_Map)
EndFunc

; Open an outpost if it is still locked. Do not travel there when it is already unlocked.
Func Story_EnsureUnlocked($a_i_Map, $a_s_Route)
	Story_WaitReady(15000)
	If Story_OutpostOpen($a_i_Map) Then Return True
	Return Story_UnlockByRoute($a_s_Route, $a_i_Map)
EndFunc

Func Story_InferStep()
	Story_WaitReady(15000)
	Local $l_b_File = Story_LoadProgress()
	Local $i
	For $i = 0 To $STORY_STEP_COUNT - 1
		$g_ab_StepDone[$i] = False
	Next
	Story_LogOpenQuests()
	For $i = 0 To $STORY_STEP_DONE - 1
		$g_ab_StepDone[$i] = Story_StepComplete($i)
	Next
	$g_i_Step = $STORY_STEP_DONE
	For $i = 0 To $STORY_STEP_DONE - 1
		If Not $g_ab_StepDone[$i] Then
			$g_i_Step = $i
			ExitLoop
		EndIf
	Next
	If $g_i_Step >= $STORY_STEP_DONE Then $g_ab_StepDone[$STORY_STEP_DONE] = True
	Story_SkipOpenOutposts()
	Story_SaveProgress()
	If $l_b_File Then
		Out("[Step] Quest log checked. Resuming at " & $g_as_StepNames[$g_i_Step])
	Else
		Out("[Step] No progress file. Starting at " & $g_as_StepNames[$g_i_Step])
	EndIf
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
			Story_DialogName("Imperial Guardsman Linro", "0x833501")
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
		Map_Move(-5198, 5595, 0)
		If Map_WaitMapLoading($MAP_HOM, -1, 4000) Then Return True
	Next
	Return Map_GetMapID() = $MAP_HOM
EndFunc

Func Story_StepHub()
	If Not Story_EnterHall() Then Return False
	Story_MoveTo(-6572.70, 6588.83, False)
	If Not Story_HasQuest($QUEST_MISSING_VANGUARD) And Not Story_QuestSettled($QUEST_MISSING_VANGUARD) Then
		Story_DialogName("Gwen", "0x800001")
		Story_UseScryingPool()
		Story_WaitCinematic()
		If Map_GetMapID() <> $MAP_HOM Then Map_WaitMapLoading($MAP_HOM, -1, 30000)
	EndIf
	Story_DialogName("Gwen", "0x89")
	If Not Story_HasQuest($QUEST_MISSING_VANGUARD) Then Story_DialogName("Gwen", "0x831904")
	If Item_FindItemByModelID($MODEL_KEIRAN_BOW) = 0 Then Story_DialogName("Gwen", "0x8A")
	If Not Story_HasQuest($QUEST_NORTHERN_ALLIES) And Not Story_QuestSettled($QUEST_NORTHERN_ALLIES) Then Story_DialogName("Ogden Stonehealer", "0x838904")
	If Not Story_HasQuest($QUEST_KNOWLEDGEABLE_ASURA) And Not Story_QuestSettled($QUEST_KNOWLEDGEABLE_ASURA) Then Story_DialogName("Vekk", "0x839304")
	Local $l_i_Bow = Item_FindItemByModelID($MODEL_KEIRAN_BOW)
	If $l_i_Bow <> 0 Then Item_EquipItem($l_i_Bow)
	If Story_IsEotn() Or Map_GetMapID() = $MAP_HOM Then
		If Map_GetMapID() = $MAP_HOM Then Story_Travel($MAP_EOTN)
	EndIf
	If Not Story_HasQuest($QUEST_TRACKING) And Not Story_QuestSettled($QUEST_TRACKING) Then
		If Story_IsEotn() Then Story_Exit(1522, 464, $MAP_ICE_CLIFF)
		If Map_GetMapID() = $MAP_ICE_CLIFF Then
			Story_MoveTo(2825, -481, True)
			Story_DialogName("Jora", "0x832801")
		EndIf
	EndIf
	Return Story_HubDone()
EndFunc

Func Story_UnlockByRoute($a_s_Key, $a_i_Map)
	Story_WaitReady(15000)
	If Story_OutpostOpen($a_i_Map) Then
		Out("[Step] Map " & $a_i_Map & " is already unlocked. Not walking the unlock route.")
		Return True
	EndIf
	If Not Story_RunRecipe($a_s_Key, $a_i_Map) Then
		If Story_OutpostOpen($a_i_Map) Then Return True
		Return False
	EndIf
	Return Story_OutpostOpen($a_i_Map)
EndFunc

Func Story_RunQuestRecipe($a_s_Key, $a_i_Quest, $a_s_RewardNpc = "")
	If Story_QuestSettled($a_i_Quest) Then Return True
	If Story_HasQuest($a_i_Quest) And Story_QuestReady($a_i_Quest) Then Return Story_FinishQuest($a_i_Quest, $a_s_RewardNpc)
	If Not Story_RunRecipe($a_s_Key) Then
		If Story_QuestReady($a_i_Quest) Then
			; The recorded route can end before the hand-in.
		Else
			Return False
		EndIf
	EndIf
	If Story_HasQuest($a_i_Quest) Then Return Story_FinishQuest($a_i_Quest, $a_s_RewardNpc)
	Return Story_QuestSettled($a_i_Quest)
EndFunc

Func Story_RunMission($a_s_Key, $a_i_Quest, $a_i_Outpost, $a_s_RewardNpc = "")
	If Story_QuestSettled($a_i_Quest) Then Return True
	If Story_HasQuest($a_i_Quest) And Story_QuestReady($a_i_Quest) Then Return Story_FinishQuest($a_i_Quest, $a_s_RewardNpc)
	If $a_i_Outpost <> 0 And Map_GetInstanceInfo("IsOutpost") Then
		If Not Story_MapMatches(Map_GetMapID(), $a_i_Outpost) And Story_MapUnlocked($a_i_Outpost) Then Story_Travel($a_i_Outpost)
		Story_PrepareParty()
	EndIf
	If Not Story_HasQuest($a_i_Quest) And Not Story_QuestSettled($a_i_Quest) Then
		Local $l_f_X = Quest_GetQuestInfo($a_i_Quest, "MarkerX")
		Local $l_f_Y = Quest_GetQuestInfo($a_i_Quest, "MarkerY")
		If $l_f_X <> 0 Or $l_f_Y <> 0 Then Story_MoveTo($l_f_X, $l_f_Y, False)
	EndIf
	Local $l_s_Zaishen = Story_ZaishenName($a_s_Key)
	If $l_s_Zaishen = "" Then
		Out("[Step] No Zaishen mission script for " & $a_s_Key)
		Return False
	EndIf
	Return Story_ZaishenMission($l_s_Zaishen, $a_i_Quest, $a_s_RewardNpc)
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

Func Story_StepFinalVision()
	If Story_HasQuest($QUEST_HEART) Or Story_HasQuest($QUEST_DEPTHS) Or Story_HasQuest($QUEST_HEROES) Or Story_MapUnlocked($MAP_CTC) Then Return True
	If Not Story_EnterHall() Then Return False
	Story_UseScryingPool()
	Story_WaitCinematic(12000, 180000)
	If Map_GetMapID() <> $MAP_HOM Then Map_WaitMapLoading($MAP_HOM, -1, 30000)
	Return True
EndFunc

Func Story_StepHeart()
	If Story_QuestSettled($QUEST_HEART) Or Story_HasQuest($QUEST_DEPTHS) Or Story_MapUnlocked($MAP_CTC) Then
		If Story_HasQuest($QUEST_HEART) Then Return Story_FinishQuest($QUEST_HEART, "Jalis Ironhammer")
		Return True
	EndIf
	If Not Story_HasQuest($QUEST_HEART) Then
		If Not Story_TravelIfUnlocked($MAP_EOTN) Then Story_Travel($MAP_EOTN)
		Story_PrepareParty()
		Story_RunRecipe("eotn_to_jalis")
		Story_DialogName("Jalis Ironhammer", "0x833101")
	EndIf
	$g_b_MsnHardMode = False
	Ui_SetDifficulty(False)
	Story_PrepareParty()
	If Not Msn_HsHeart() Then
		If Story_IsWiped() Then Story_RecoverWipe()
		If Story_HasQuest($QUEST_HEART) And Not Story_QuestReady($QUEST_HEART) Then Return False
	EndIf
	If Story_HasQuest($QUEST_HEART) Then Return Story_FinishQuest($QUEST_HEART, "Jalis Ironhammer")
	Return True
EndFunc

Func Story_StepDepths()
	If Story_MapUnlocked($MAP_CTC) And Not Story_HasQuest($QUEST_DEPTHS) Then Return True
	If Not Story_HasQuest($QUEST_DEPTHS) And Not Story_MapUnlocked($MAP_CTC) Then
		If Map_GetMapID() <> $MAP_HALL_OF_MISTS Then
			Story_TravelIfUnlocked($MAP_EOTN)
			Story_RunRecipe("eotn_to_jalis")
		EndIf
		Story_DialogName("Jalis Ironhammer", "0x86,0x84")
		Story_WaitMap($MAP_DEPTHS_1, 30000)
	EndIf
	$g_b_MsnHardMode = False
	If Not Msn_RunMission("Destruction's Depths") Then
		If Story_IsWiped() Then Story_RecoverWipe()
		If Not Story_MapUnlocked($MAP_CTC) And Map_GetMapID() <> $MAP_CTC Then Return False
	EndIf
	Story_WaitCinematic(4000, 120000)
	If Story_HasQuest($QUEST_DEPTHS) Then Story_FinishQuest($QUEST_DEPTHS, "")
	Return Story_MapUnlocked($MAP_CTC) Or Map_GetMapID() = $MAP_CTC Or Not Story_HasQuest($QUEST_DEPTHS)
EndFunc

Func Story_StepHeroes()
	If Not Story_HasQuest($QUEST_HEROES) And Not Story_HasQuest($QUEST_AGAINST_DESTROYERS) And Story_MapUnlocked($MAP_CTC) Then
		; Already finished if the reward was taken. The next step checks the log.
	EndIf
	If Story_HasQuest($QUEST_HEROES) And Story_QuestReady($QUEST_HEROES) Then
		If Not Story_Travel($MAP_CTC) Then Return False
		Return Story_FinishQuest($QUEST_HEROES, "High Priest Alkar")
	EndIf
	$g_b_MsnHardMode = False
	If Not Msn_RunMission("A Time for Heroes") Then
		If Story_IsWiped() Then Story_RecoverWipe()
		If Story_HasQuest($QUEST_HEROES) And Not Story_QuestReady($QUEST_HEROES) Then Return False
	EndIf
	Story_WaitCinematic(8000, 180000)
	If Map_GetMapID() <> $MAP_CTC And Story_MapUnlocked($MAP_CTC) Then Story_Travel($MAP_CTC)
	If Story_HasQuest($QUEST_HEROES) Then Return Story_FinishQuest($QUEST_HEROES, "High Priest Alkar")
	Return Not Story_HasQuest($QUEST_HEROES)
EndFunc

Func Story_StepDestroyersReward()
	If Not Story_HasQuest($QUEST_AGAINST_DESTROYERS) Then Return True
	If Not Story_QuestReady($QUEST_AGAINST_DESTROYERS) Then
		If Story_HasQuest($QUEST_HEROES) Then Return False
		Story_WaitQuestReady($QUEST_AGAINST_DESTROYERS, 15000)
	EndIf
	If Story_EnterHall() Then
		Story_UseScryingPool()
		Story_DialogName("Gwen", "0x839107")
	EndIf
	If Story_HasQuest($QUEST_AGAINST_DESTROYERS) Then Story_FinishQuest($QUEST_AGAINST_DESTROYERS, "Jora")
	Return Not Story_HasQuest($QUEST_AGAINST_DESTROYERS)
EndFunc

Func Story_ExecuteStep($a_i_Step)
	$g_s_CurrentHeader = $g_as_StepNames[$a_i_Step]
	Out("=== " & $g_s_CurrentHeader & " ===")
	Local $l_b_Ok = False
	Switch $a_i_Step
		Case $STORY_STEP_ACCESS
			$l_b_Ok = Story_StepAccess()
			If $l_b_Ok And Map_GetMapID() = $MAP_BOREAL Then $l_b_Ok = Story_EnterNorthFromBoreal()
		Case $STORY_STEP_HUB
			$l_b_Ok = Story_StepHub()
		Case $STORY_STEP_GUNNAR
			$l_b_Ok = Story_UnlockByRoute("eotn_to_gunnars", $MAP_GUNNAR)
		Case $STORY_STEP_LONGEYE
			$l_b_Ok = Story_UnlockByRoute("gunnars_to_longeyes", $MAP_LONGEYE)
		Case $STORY_STEP_DOOMLORE
			$l_b_Ok = Story_UnlockByRoute("longeyes_to_doomlore", $MAP_DOOMLORE)
		Case $STORY_STEP_SIFHALLA
			$l_b_Ok = Story_UnlockByRoute("gunnars_to_sifhala", $MAP_SIFHALLA)
		Case $STORY_STEP_OLAFSTEAD
			$l_b_Ok = Story_UnlockByRoute("sifhalla_to_olafstead", $MAP_OLAFSTEAD)
		Case $STORY_STEP_UMBRAL
			$l_b_Ok = Story_UnlockByRoute("olafstead_to_umbral_grotto", $MAP_UMBRAL)
		Case $STORY_STEP_VLOX
			$l_b_Ok = Story_UnlockByRoute("umbral_grotto_to_vlox", $MAP_VLOX)
		Case $STORY_STEP_GADDS
			$l_b_Ok = Story_UnlockByRoute("vlox_to_gadds", $MAP_GADDS)
		Case $STORY_STEP_TARNISHED
			$l_b_Ok = Story_UnlockByRoute("vlox_to_tarnished", $MAP_TARNISHED)
		Case $STORY_STEP_RATA
			$l_b_Ok = Story_UnlockByRoute("tarnished_to_rata", $MAP_RATA)
		Case $STORY_STEP_FINDING_GADD
			If Not Story_EnsureOutpost($MAP_VLOX, "umbral_grotto_to_vlox") Then
				$l_b_Ok = False
			ElseIf Not Story_EnsureUnlocked($MAP_GADDS, "vlox_to_gadds") Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunQuestRecipe("finding_gadd", $QUEST_FINDING_GADD, "Livia")
			EndIf
		Case $STORY_STEP_BLOODSTONE
			If Not Story_EnsureOutpost($MAP_GADDS, "vlox_to_gadds") Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunMission("finding_the_bloodstone", $QUEST_BLOODSTONE, $MAP_GADDS, "Livia")
			EndIf
		Case $STORY_STEP_LAB
			If Not Story_EnsureUnlocked($MAP_RATA, "tarnished_to_rata") Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunQuestRecipe("lab_space", $QUEST_LAB, "Blimm")
			EndIf
		Case $STORY_STEP_GOLEMANCER
			If Not Story_EnsureOutpost($MAP_RATA, "tarnished_to_rata") Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunMission("the_elusive_golemancer", $QUEST_GOLEMANCER, $MAP_RATA, "Blimm")
			EndIf
		Case $STORY_STEP_LITTLE_HELP
			If Not Story_EnsureUnlocked($MAP_RATA, "tarnished_to_rata") Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunQuestRecipe("a_little_help", $QUEST_LITTLE_HELP, "Mamp")
			EndIf
			If $l_b_Ok And Story_HasQuest($QUEST_LITTLE_HELP) Then $l_b_Ok = False
		Case $STORY_STEP_GOLEM
			If Not Story_EnsureOutpost($MAP_RATA, "tarnished_to_rata") Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunMission("genius_operated_living_enchanted_manifestation", $QUEST_GOLEM, $MAP_RATA, "Mamp")
			EndIf
		Case $STORY_STEP_ASURA_REWARD
			If Story_HasQuest($QUEST_KNOWLEDGEABLE_ASURA) Then
				If Story_EnsureOutpost($MAP_RATA, "tarnished_to_rata") Then $l_b_Ok = Story_FinishQuest($QUEST_KNOWLEDGEABLE_ASURA, "Mamp")
			Else
				$l_b_Ok = True
			EndIf
		Case $STORY_STEP_SEARCH
			If Not Story_EnsureOutpost($MAP_LONGEYE, "gunnars_to_longeyes") Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunQuestRecipe("search_for_the_ebon_vanguard", $QUEST_SEARCH, "Vanguard Helmet")
			EndIf
		Case $STORY_STEP_CHARR
			If Not Story_EnsureOutpost($MAP_LONGEYE, "gunnars_to_longeyes") Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunMission("against_the_charr", $QUEST_CHARR, $MAP_LONGEYE, "")
			EndIf
		Case $STORY_STEP_DAWN
			$l_b_Ok = Story_RunQuestRecipe("the_dawn_of_rebellion", $QUEST_DAWN, "Gron Fierceclaw")
		Case $STORY_STEP_WARBAND
			If Not Story_EnsureOutpost($MAP_DOOMLORE, "longeyes_to_doomlore") Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunMission("warband_of_brothers", $QUEST_WARBAND, $MAP_DOOMLORE, "Gron Fierceclaw")
			EndIf
		Case $STORY_STEP_MUST_BE_DONE
			If Not Story_EnsureOutpost($MAP_DOOMLORE, "longeyes_to_doomlore") Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunQuestRecipe("what_must_be_done", $QUEST_MUST_BE_DONE, "Bonwor Fierceblade")
			EndIf
		Case $STORY_STEP_ASSAULT
			If Not Story_EnsureUnlocked($MAP_DOOMLORE, "longeyes_to_doomlore") Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunMission("assault_on_the_stronghold", $QUEST_ASSAULT, $MAP_DOOMLORE, "Captain Langmar")
			EndIf
		Case $STORY_STEP_VANGUARD_REWARD
			If Story_HasQuest($QUEST_MISSING_VANGUARD) Then
				If Story_TravelIfUnlocked($MAP_DALADA) Or Story_Travel($MAP_EOTN) Then
					$l_b_Ok = Story_FinishQuest($QUEST_MISSING_VANGUARD, "Captain Langmar")
				EndIf
			Else
				$l_b_Ok = True
			EndIf
		Case $STORY_STEP_TRACKING
			If Story_QuestSettled($QUEST_TRACKING) Then
				$l_b_Ok = True
			Else
				If Not Story_HasQuest($QUEST_TRACKING) Then
					If Story_IsEotn() Or Map_GetMapID() = $MAP_HOM Then Story_Travel($MAP_EOTN)
					If Story_IsEotn() Then Story_Exit(1522, 464, $MAP_ICE_CLIFF)
					If Map_GetMapID() = $MAP_ICE_CLIFF Then
						Story_MoveTo(2825, -481, True)
						Story_DialogName("Jora", "0x832801")
					EndIf
				EndIf
				If Not Story_HasQuest($QUEST_TRACKING) Then
					$l_b_Ok = False
				ElseIf Not Story_EnsureOutpost($MAP_GUNNAR, "eotn_to_gunnars") Then
					$l_b_Ok = False
				ElseIf Not Story_EnsureUnlocked($MAP_SIFHALLA, "gunnars_to_sifhala") Then
					$l_b_Ok = False
				Else
					$l_b_Ok = Story_RunQuestRecipe("tracking_the_nornbear", $QUEST_TRACKING, "Sif Shadowhunter")
				EndIf
			EndIf
		Case $STORY_STEP_CURSE
			If Not Story_EnsureOutpost($MAP_SIFHALLA, "gunnars_to_sifhala") Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunMission("curse_of_the_nornbear", $QUEST_CURSE, $MAP_SIFHALLA, "Sif Shadowhunter")
			EndIf
		Case $STORY_STEP_FLAMES
			If Not Story_EnsureOutpost($MAP_SIFHALLA, "gunnars_to_sifhala") Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunQuestRecipe("flames_of_the_bear_spirit", $QUEST_FLAMES, "Egil Fireteller")
			EndIf
		Case $STORY_STEP_BLOOD
			If Not Story_EnsureOutpost($MAP_SIFHALLA, "gunnars_to_sifhala") Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunMission("blood_washes_blood", $QUEST_BLOOD, $MAP_SIFHALLA, "Egil Fireteller")
			EndIf
		Case $STORY_STEP_VISION
			If Not Story_EnsureOutpost($MAP_OLAFSTEAD, "sifhalla_to_olafstead") Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunQuestRecipe("vision_of_the_raven_spirit", $QUEST_VISION, "Olaf Olafson")
			EndIf
		Case $STORY_STEP_GATE
			If Not Story_EnsureOutpost($MAP_OLAFSTEAD, "sifhalla_to_olafstead") Then
				$l_b_Ok = False
			Else
				$l_b_Ok = Story_RunMission("a_gate_too_far", $QUEST_GATE, $MAP_OLAFSTEAD, "Olaf Olafson")
			EndIf
		Case $STORY_STEP_ALLIES_REWARD
			If Story_NornChildInLog() Then
				$l_b_Ok = False
			ElseIf Story_HasQuest($QUEST_NORTHERN_ALLIES) Then
				Story_TravelIfUnlocked($MAP_EOTN)
				Story_RunRecipe("eotn_to_jalis")
				$l_b_Ok = Story_FinishQuest($QUEST_NORTHERN_ALLIES, "Jalis Ironhammer")
				If Not $l_b_Ok Then
					Story_DialogName("Jalis Ironhammer", "0x838907")
					$l_b_Ok = Not Story_HasQuest($QUEST_NORTHERN_ALLIES)
				EndIf
			Else
				$l_b_Ok = Story_ArcRewarded($QUEST_NORTHERN_ALLIES)
			EndIf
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
		$g_i_Step = $a_i_Step + 1
		Story_SaveProgress()
		Return True
	EndIf
	Out("[Step] " & $g_s_CurrentHeader & " did not finish. It will retry.")
	Story_SaveProgress()
	Return False
EndFunc
