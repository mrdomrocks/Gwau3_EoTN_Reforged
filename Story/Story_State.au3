#include-once

; Which steps are finished, read from the game first and from the progress file only where the game cannot say.
; Every check answers 1 (proven finished), 0 (proven open) or -1 (the game does not show it).

Func Story_IdInLog($a_s_Ids)
	If $a_s_Ids = "" Then Return False
	Local $l_as = StringSplit($a_s_Ids, ",", 2)
	Local $i
	For $i = 0 To UBound($l_as) - 1
		If Story_HasQuest(Number($l_as[$i])) Then Return True
	Next
	Return False
EndFunc

Func Story_PlanRow($a_i_Column, $a_i_Value)
	Local $i
	For $i = 0 To UBound($g_a_StoryPlan) - 1
		If $g_a_StoryPlan[$i][$a_i_Column] = $a_i_Value Then Return $i
	Next
	Return -1
EndFunc

Func Story_AnyUmbrellaInLog()
	Return Story_HasQuest($QUEST_KNOWLEDGEABLE_ASURA) Or Story_HasQuest($QUEST_MISSING_VANGUARD) Or Story_HasQuest($QUEST_NORTHERN_ALLIES)
EndFunc

; Any of the arc's own quests in the log. 0 looks at all three arcs.
Func Story_ArcChildInLog($a_i_Umbrella = 0)
	Local $i
	For $i = 0 To UBound($g_a_StoryPlan) - 1
		If $a_i_Umbrella <> 0 And $g_a_StoryPlan[$i][$STORY_PLAN_UMBRELLA] <> $a_i_Umbrella Then ContinueLoop
		If Story_HasQuest($g_a_StoryPlan[$i][$STORY_PLAN_QUEST]) Then Return True
	Next
	Return False
EndFunc

Func Story_FinaleQuestInLog()
	Return Story_HasQuest($QUEST_HEART) Or Story_HasQuest($QUEST_DEPTHS) Or Story_HasQuest($QUEST_HEROES)
EndFunc

Func Story_AnyStoryQuestInLog()
	Return Story_HasQuest($QUEST_AGAINST_DESTROYERS) Or Story_AnyUmbrellaInLog() Or Story_ArcChildInLog() Or Story_FinaleQuestInLog()
EndFunc

; The quest's objectives as the game stores them, one character per code word. Empty until the game has sent them.
Func Story_ObjectiveCodes($a_i_Quest)
	Local $l_i_Size = World_GetWorldInfo("QuestLogSize")
	Local $i
	For $i = 0 To $l_i_Size - 1
		Local $l_ai_Offset[5] = [0, 0x18, 0x2C, 0x52C, 0x34 * $i]
		Local $l_ap_Quest = Memory_ReadPtr($g_p_BasePointer, $l_ai_Offset, "long")
		If $l_ap_Quest[1] <> $a_i_Quest Then ContinueLoop
		Local $l_p_Entry = Ptr($l_ap_Quest[0])
		; Without this bit the entry is only a name, and the pointer can be left over from another quest.
		If BitAND(Memory_Read($l_p_Entry + 0x4, "long"), 0x1) = 0 Then Return ""
		Local $l_p_Text = Memory_Read($l_p_Entry + 0x30, "ptr")
		If $l_p_Text = 0 Then Return ""
		Return Story_ReadCodes($l_p_Text)
	Next
	Return ""
EndFunc

Func Story_ReadCodes($a_p_Text)
	Local $l_s = ""
	Local $i
	For $i = 0 To 400
		Local $l_i_Word = Memory_Read($a_p_Text + $i * 2, "word")
		If $l_i_Word = 0 Then ExitLoop
		$l_s &= ChrW($l_i_Word)
	Next
	Return $l_s
EndFunc

; String id of one objective. The sentence starts after the word 10A.
Func Story_LineStringId($a_s_Line)
	Local $l_i_At = StringInStr($a_s_Line, ChrW($STORY_CODE_ARGUMENT), 1)
	If $l_i_At = 0 Then Return 0
	Local $l_s = StringTrimLeft($a_s_Line, $l_i_At)
	Local $l_i_Val = 0
	Local $i
	For $i = 1 To StringLen($l_s)
		Local $l_i_Word = AscW(StringMid($l_s, $i, 1))
		If $l_i_Word < 0x100 Then ExitLoop
		$l_i_Val = $l_i_Val * 0x7F00 + BitAND($l_i_Word, 0x7FFF) - 0x100
		If BitAND($l_i_Word, 0x8000) = 0 Then Return $l_i_Val
	Next
	Return $l_i_Val
EndFunc

; Splits the stored objectives into lines of "+text" for a finished one and "-text" for an open one.
; The game separates them with the word 2. A finished line starts with 2AF5, an open line with 2AF6.
; The sentence itself is a string id. The wiki order of that quest names the line.
Func Story_ParseObjectives($a_s_Codes, $a_i_Quest = 0)
	Local $l_s_Out = ""
	If $a_s_Codes = "" Then Return ""
	Local $l_as = StringSplit($a_s_Codes, ChrW($STORY_CODE_NEXT), 2)
	Local $l_as_Text[1]
	Local $l_ab_Done[1]
	Local $l_i_Count = 0
	Local $i
	For $i = 0 To UBound($l_as) - 1
		If Not StringInStr($l_as[$i], ChrW($STORY_CODE_ARGUMENT), 1) Then ContinueLoop
		$l_i_Count += 1
		ReDim $l_as_Text[$l_i_Count]
		ReDim $l_ab_Done[$l_i_Count]
		$l_ab_Done[$l_i_Count - 1] = (AscW($l_as[$i]) = $STORY_CODE_FINISHED)
		Local $l_i_Id = Story_LineStringId($l_as[$i])
		If $l_i_Id <> 0 Then
			$l_as_Text[$l_i_Count - 1] = "string " & $l_i_Id
		Else
			$l_as_Text[$l_i_Count - 1] = ""
		EndIf
	Next
	$l_as_Text = Story_OrderObjectiveText($a_i_Quest, $l_as_Text, $l_i_Count)
	For $i = 0 To $l_i_Count - 1
		If $l_ab_Done[$i] Then
			$l_s_Out &= "+" & $l_as_Text[$i] & @LF
		Else
			$l_s_Out &= "-" & $l_as_Text[$i] & @LF
		EndIf
	Next
	Return $l_s_Out
EndFunc

; Names each objective from the wiki order of that quest. A line past the end of the list keeps its string id.
Func Story_OrderObjectiveText($a_i_Quest, $a_as_Text, $a_i_Count)
	Local $l_as_Wiki = $a_as_Text
	Switch $a_i_Quest
		Case $QUEST_KNOWLEDGEABLE_ASURA
			$l_as_Wiki = $g_as_AsuraObjectives
		Case $QUEST_MISSING_VANGUARD
			$l_as_Wiki = $g_as_VanguardObjectives
		Case $QUEST_NORTHERN_ALLIES
			If $a_i_Count < 1 Then Return $a_as_Text
			Local $l_i_Line, $l_i_Id
			For $l_i_Line = 0 To $a_i_Count - 1
				For $l_i_Id = 0 To UBound($g_ai_NornObjectiveIds) - 1
					If $a_as_Text[$l_i_Line] = "string " & $g_ai_NornObjectiveIds[$l_i_Id] Then
						$a_as_Text[$l_i_Line] = $g_as_NornObjectives[$l_i_Id]
						ExitLoop
					EndIf
				Next
			Next
			Return $a_as_Text
		Case $QUEST_AGAINST_DESTROYERS
			If $a_i_Count < 1 Then Return $a_as_Text
			Local $l_i_At, $l_i_Known, $l_i_Next = 0, $l_b_Known = False
			For $l_i_At = 0 To $a_i_Count - 1
				For $l_i_Known = 0 To UBound($g_ai_DestroyerObjectiveIds) - 1
					If $a_as_Text[$l_i_At] = "string " & $g_ai_DestroyerObjectiveIds[$l_i_Known] Then $l_b_Known = True
				Next
			Next
			If $l_b_Known Then
				For $l_i_At = 0 To $a_i_Count - 1
					Local $l_i_Found = -1
					For $l_i_Known = 0 To UBound($g_ai_DestroyerObjectiveIds) - 1
						If $a_as_Text[$l_i_At] = "string " & $g_ai_DestroyerObjectiveIds[$l_i_Known] Then $l_i_Found = $l_i_Known
					Next
					If $l_i_Found < 0 And $l_i_Next > $STORY_DESTROYER_POOL_LINE And $l_i_Next < UBound($g_as_DestroyerObjectives) Then $l_i_Found = $l_i_Next
					If $l_i_Found < 0 Then ContinueLoop
					$a_as_Text[$l_i_At] = $g_as_DestroyerObjectives[$l_i_Found]
					If $l_i_Found >= $l_i_Next Then $l_i_Next = $l_i_Found + 1
				Next
				Return $a_as_Text
			EndIf
			$l_as_Wiki = $g_as_DestroyerObjectives
		Case $QUEST_LITTLE_HELP
			$l_as_Wiki = $g_as_LittleHelpObjectives
		Case Else
			Return $a_as_Text
	EndSwitch
	If $a_i_Count < 1 Then Return $a_as_Text
	Local $i
	For $i = 0 To $a_i_Count - 1
		If $i < UBound($l_as_Wiki) Then $a_as_Text[$i] = $l_as_Wiki[$i]
	Next
	Return $a_as_Text
EndFunc

; The quest's objectives, from Story_ParseObjectives. Asks the game for them when it has not sent them yet.
Func Story_ObjectiveLines($a_i_Quest)
	If Not Story_HasQuest($a_i_Quest) Then Return ""
	Local $l_i_Slot = 0
	Local $i
	For $i = 0 To UBound($g_ai_ObjectiveQuest) - 1
		If $g_ai_ObjectiveQuest[$i] = $a_i_Quest Then
			If TimerDiff($g_ah_ObjectiveRead[$i]) < 15000 Then Return $g_as_ObjectiveText[$i]
			$l_i_Slot = $i
			ExitLoop
		EndIf
		If $g_ai_ObjectiveQuest[$i] = 0 Then
			$l_i_Slot = $i
			ExitLoop
		EndIf
	Next
	Local $l_s_Codes = Story_ObjectiveCodes($a_i_Quest)
	Local $l_h = TimerInit()
	Local $l_h_Ask = 0
	Local $l_i_Asked = 0
	While $l_s_Codes = "" And TimerDiff($l_h) < 4000 And Story_HasQuest($a_i_Quest)
		If $l_i_Asked = 0 Or TimerDiff($l_h_Ask) > 4000 Then
			; Making the quest the active one also has the game send them.
			If $l_i_Asked = 1 Then
				Ui_ActiveQuest($a_i_Quest)
			Else
				Quest_RequestInfos($a_i_Quest)
			EndIf
			$l_i_Asked += 1
			$l_h_Ask = TimerInit()
		EndIf
		Sleep(250)
		$l_s_Codes = Story_ObjectiveCodes($a_i_Quest)
	WEnd
	Local $l_s = Story_ParseObjectives($l_s_Codes, $a_i_Quest)
	$g_ai_ObjectiveQuest[$l_i_Slot] = $a_i_Quest
	$g_as_ObjectiveText[$l_i_Slot] = $l_s
	$g_ah_ObjectiveRead[$l_i_Slot] = TimerInit()
	Return $l_s
EndFunc

; Writes a quest's objectives to the log as the bot read them.
Func Story_LogObjectives($a_i_Quest, $a_s_Name)
	If Not Story_HasQuest($a_i_Quest) Then Return
	Local $l_s = Story_ObjectiveLines($a_i_Quest)
	If $l_s = "" Then
		Out("[Quest] " & $a_s_Name & ": the game did not send its objectives.")
		Return
	EndIf
	Out("[Quest] " & $a_s_Name & ":")
	Local $l_as = StringSplit(StringTrimRight($l_s, 1), @LF, 2)
	Local $i
	For $i = 0 To UBound($l_as) - 1
		Local $l_s_Text = StringTrimLeft($l_as[$i], 1)
		If $l_s_Text = "" Then $l_s_Text = "objective " & ($i + 1)
		If StringLeft($l_as[$i], 1) = "+" Then
			Out("    [finished] " & $l_s_Text)
		Else
			Out("    [open] " & $l_s_Text)
		EndIf
	Next
	; A line the wiki order did not name keeps its string id. Show the stored words for that read.
	If Not StringInStr($l_s, "string ") Then Return
	Local $l_s_Codes = Story_ObjectiveCodes($a_i_Quest)
	Local $l_s_Hex = ""
	For $i = 1 To StringLen($l_s_Codes)
		$l_s_Hex &= " " & Hex(AscW(StringMid($l_s_Codes, $i, 1)), 4)
	Next
	Out("    Stored as:" & $l_s_Hex)
EndFunc

Func Story_ForgetObjectives()
	Local $i
	For $i = 0 To UBound($g_ai_ObjectiveQuest) - 1
		$g_ai_ObjectiveQuest[$i] = 0
	Next
EndFunc

; 1 when the objective holding this text is finished, 0 when it is open, -1 when the quest does not show it.
Func Story_ObjectiveState($a_i_Quest, $a_s_Line)
	Local $l_s = Story_ObjectiveLines($a_i_Quest)
	If $l_s = "" Then Return -1
	Local $l_as = StringSplit($l_s, @LF, 2)
	Local $l_i_State = -1
	Local $i
	For $i = 0 To UBound($l_as) - 1
		If Not StringInStr($l_as[$i], $a_s_Line) Then ContinueLoop
		If StringLeft($l_as[$i], 1) = "-" Then Return 0
		$l_i_State = 1
	Next
	Return $l_i_State
EndFunc

; All three arcs are handed in and the Final Vision has been seen. Central Transfer Chamber being open is not proof:
; characters are run there before starting the story.
Func Story_FinaleReached()
	If Story_AnyUmbrellaInLog() Or Story_ArcChildInLog() Then Return False
	If Story_FinaleQuestInLog() Then Return True
	Return Story_DestroyersAt() > 0
EndFunc

; Where Against the Destroyers points once the arcs are over: 1 at King Jalis, 2 at the Great Destroyer, 0 anywhere else.
Func Story_DestroyersAt()
	If Not Story_HasQuest($QUEST_AGAINST_DESTROYERS) Then Return 0
	Local $l_i_To = Story_QuestMapTo($QUEST_AGAINST_DESTROYERS)
	If Story_QuestReady($QUEST_AGAINST_DESTROYERS) Then Return 2
	Switch $l_i_To
		Case $MAP_BATTLEDEPTHS, $MAP_HEART_1 To $MAP_HEART_1 + 2
			Return 1
		Case $MAP_CTC, $MAP_HEROES, $MAP_HEROES_END, $MAP_DEPTHS_1 To $MAP_DEPTHS_1 + 2
			Return 2
		Case $MAP_HOM, $MAP_EOTN, $MAP_EOTN_EVENT
			Return 0
	EndSwitch
	; The Final Vision finishes the scrying pool line and adds the one about King Jalis.
	If Story_ObjectiveState($QUEST_AGAINST_DESTROYERS, "scrying pool") = 1 And _
			(Story_ObjectiveState($QUEST_AGAINST_DESTROYERS, "Great Dwarf") >= 0 Or Story_ObjectiveState($QUEST_AGAINST_DESTROYERS, "Eliminate the Destroyers") >= 0) Then
		If Story_ObjectiveState($QUEST_AGAINST_DESTROYERS, "Great Dwarf") = 0 Then Return 1
		Return 2
	EndIf
	Return 0
EndFunc

; No story quest in the log and the last outpost open. That is a finished story, an abandoned quest or a log that
; did not load, so it only counts as finished when the last mission is also marked done.
Func Story_LooksFinished()
	If Story_AnyStoryQuestInLog() Then Return False
	Return Story_MapUnlocked($MAP_CTC) And Story_MapUnlocked($MAP_EOTN)
EndFunc

Func Story_Finished()
	If Map_GetMapID() = $MAP_HEROES_END And Not Map_GetInstanceInfo("IsLoading") And Not Story_AnyStoryQuestInLog() Then Return True
	If Not $g_ab_StepDone[$STORY_STEP_HEROES] And Not $g_ab_StepDone[$STORY_STEP_DESTROYERS_REWARD] Then Return False
	Return Story_LooksFinished()
EndFunc

; The Great Destroyer is dead and only Droknar's reward is left.
Func Story_HeroesOver()
	If Map_GetMapID() = $MAP_HEROES_END Then Return True
	If Story_HasQuest($QUEST_HEROES) Then Return False
	If Not Story_HasQuest($QUEST_AGAINST_DESTROYERS) Then Return False
	Local $l_i_To = Story_QuestMapTo($QUEST_AGAINST_DESTROYERS)
	Return Story_QuestReady($QUEST_AGAINST_DESTROYERS) Or $l_i_To = $MAP_HEROES_END
EndFunc

Func Story_ArcRewardStep($a_i_Umbrella)
	Switch $a_i_Umbrella
		Case $QUEST_KNOWLEDGEABLE_ASURA
			Return $STORY_STEP_ASURA_REWARD
		Case $QUEST_MISSING_VANGUARD
			Return $STORY_STEP_VANGUARD_REWARD
	EndSwitch
	Return $STORY_STEP_ALLIES_REWARD
EndFunc

; The First Vision gives the three umbrella quests together, so one missing beside another has been handed in.
Func Story_ArcState($a_i_Umbrella)
	If Story_HasQuest($a_i_Umbrella) Or Story_ArcChildInLog($a_i_Umbrella) Then Return 0
	If Story_AnyUmbrellaInLog() Or Story_FinaleReached() Or Story_Finished() Then Return 1
	Local $l_s_Line = "the Norn"
	If $a_i_Umbrella = $QUEST_KNOWLEDGEABLE_ASURA Then $l_s_Line = "the Asura"
	If $a_i_Umbrella = $QUEST_MISSING_VANGUARD Then $l_s_Line = "Ebon Vanguard"
	If Story_ObjectiveState($QUEST_AGAINST_DESTROYERS, $l_s_Line) = 1 Then Return 1
	Return -1
EndFunc

Func Story_ArcDone($a_i_Umbrella)
	Local $l_i = Story_ArcState($a_i_Umbrella)
	If $l_i >= 0 Then Return $l_i = 1
	Return $g_ab_StepDone[Story_ArcRewardStep($a_i_Umbrella)]
EndFunc

Func Story_HubState()
	If Story_ArcChildInLog() Or Story_FinaleReached() Or Story_Finished() Then Return 1
	If Story_AnyUmbrellaInLog() Then
		If Story_HasQuest($QUEST_KNOWLEDGEABLE_ASURA) And Story_HasQuest($QUEST_MISSING_VANGUARD) And Story_HasQuest($QUEST_NORTHERN_ALLIES) Then Return -1
		Return 1
	EndIf
	If Story_ArcDone($QUEST_KNOWLEDGEABLE_ASURA) And Story_ArcDone($QUEST_MISSING_VANGUARD) And Story_ArcDone($QUEST_NORTHERN_ALLIES) Then Return 1
	Return 0
EndFunc

Func Story_PlanState($a_i_Row)
	Local $l_i_Umbrella = $g_a_StoryPlan[$a_i_Row][$STORY_PLAN_UMBRELLA]
	If Story_HasQuest($g_a_StoryPlan[$a_i_Row][$STORY_PLAN_QUEST]) Then Return 0
	If Story_IdInLog($g_a_StoryPlan[$a_i_Row][$STORY_PLAN_EARLIER]) Then Return 0
	If Story_IdInLog($g_a_StoryPlan[$a_i_Row][$STORY_PLAN_LATER]) Then Return 1
	; Curse of the Nornbear leaves the log when it is rewarded. Jora on the hero roster means the quest is done.
	If $g_a_StoryPlan[$a_i_Row][$STORY_PLAN_QUEST] = $QUEST_CURSE And Story_HeroUnlocked($HERO_Jora) Then Return 1
	If Not Story_HasQuest($l_i_Umbrella) Then
		If Story_ArcState($l_i_Umbrella) = 1 Then Return 1
		Return -1
	EndIf
	If Story_QuestReady($l_i_Umbrella) Then Return 1
	Local $l_i_Obj = Story_ObjectiveState($l_i_Umbrella, $g_a_StoryPlan[$a_i_Row][$STORY_PLAN_OBJECTIVE])
	If $l_i_Obj = 1 Then Return 1
	; The objective for this quest is still open, so the quest is not finished.
	If $l_i_Obj = 0 Then Return 0
	Return -1
EndFunc

; Where a held quest points. 0 when the quest is not held or the game has not sent its details.
Func Story_QuestMapTo($a_i_Quest)
	If Not Story_HasQuest($a_i_Quest) Then Return 0
	If BitAND(Number(Quest_GetQuestInfo($a_i_Quest, "LogState")), 1) = 0 Then
		Quest_RequestInfos($a_i_Quest)
		Local $l_h = TimerInit()
		While BitAND(Number(Quest_GetQuestInfo($a_i_Quest, "LogState")), 1) = 0 And TimerDiff($l_h) < 8000
			If Not Story_HasQuest($a_i_Quest) Then Return 0
			Sleep(250)
		WEnd
	EndIf
	If BitAND(Number(Quest_GetQuestInfo($a_i_Quest, "LogState")), 1) = 0 Then Return 0
	Return Number(Quest_GetQuestInfo($a_i_Quest, "MapTo"))
EndFunc

; A Little Help's first meeting. Renk in Riven Earth is done once the quest no longer points there.
Func Story_RenkState()
	Local $l_i_End = Story_PlanRow($STORY_PLAN_STEP, $STORY_STEP_LITTLE_HELP)
	If $l_i_End >= 0 And Story_PlanState($l_i_End) = 1 Then Return 1
	If Story_HasQuest($QUEST_LITTLE_HELP) Then
		Local $l_i_To = Story_QuestMapTo($QUEST_LITTLE_HELP)
		Out("[Quest] A Little Help points at map " & $l_i_To & ".")
		If $l_i_To = $MAP_RIVEN_EARTH Then Return 0
		; The Riven Earth meeting stays open until that objective is finished, even if the marker already moved.
		Local $l_i_Seek = Story_ObjectiveState($QUEST_LITTLE_HELP, "Riven Earth")
		If $l_i_Seek = 0 Then Return 0
		If $l_i_To <> 0 Then Return 1
		If $l_i_Seek = 1 Then Return 1
		Return -1
	EndIf
	If Story_HasQuest($QUEST_KNOWLEDGEABLE_ASURA) Then
		Local $l_i_Renk = Story_ObjectiveState($QUEST_KNOWLEDGEABLE_ASURA, "Acquire Renk")
		If $l_i_Renk = 1 Then Return 1
		If $l_i_Renk = 0 Then Return 0
	EndIf
	If Story_ArcState($QUEST_KNOWLEDGEABLE_ASURA) = 1 Then Return 1
	Return -1
EndFunc

; Gadd and Oola still to recruit, so Renk's second meeting cannot start.
Func Story_KreweMissing()
	If Story_HasQuest($QUEST_FINDING_GADD) Or Story_HasQuest($QUEST_BLOODSTONE) Then Return True
	If Story_HasQuest($QUEST_LAB) Or Story_HasQuest($QUEST_GOLEMANCER) Then Return True
	If Not Story_HasQuest($QUEST_KNOWLEDGEABLE_ASURA) Then Return False
	If Story_ObjectiveState($QUEST_KNOWLEDGEABLE_ASURA, "Recruit Gadd") = 0 Then Return True
	If Story_ObjectiveState($QUEST_KNOWLEDGEABLE_ASURA, "Enlist Oola") = 0 Then Return True
	Return False
EndFunc

Func Story_HeartState()
	; Each of these two is only given after the one before it is rewarded.
	If Story_HasQuest($QUEST_DEPTHS) Or Story_HasQuest($QUEST_HEROES) Then Return 1
	If Story_HasQuest($QUEST_HEART) Then Return 0
	If Story_Finished() Then Return 1
	If Story_HeroesOver() Then Return 1
	If Not Story_FinaleReached() Then Return 0
	Local $l_i_At = Story_DestroyersAt()
	If $l_i_At = 2 Then Return 1
	If $l_i_At = 1 Then Return 0
	Return -1
EndFunc

Func Story_DepthsState()
	If Story_HasQuest($QUEST_DEPTHS) Then Return 0
	If Story_Finished() Or Story_HeroesOver() Then Return 1
	If Story_HeartState() = 0 Then Return 0
	If Story_HasQuest($QUEST_HEROES) Then Return 1
	; Heart of the Shiverpeaks is handed in and neither quest after it is held. Destruction's Depths is asked for again.
	If Story_HeartState() = 1 And Not $g_ab_StepDone[$STORY_STEP_DEPTHS] Then Return 0
	Return -1
EndFunc

; The outpost an unlock step opens, or 0 for any other step.
Func Story_UnlockMap($a_i_Step)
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

Func Story_UnlockState($a_i_Step)
	If Story_OutpostOpen(Story_UnlockMap($a_i_Step)) Then Return 1
	If Story_Finished() Or Map_GetMapID() = $MAP_HEROES_END Then Return 1
	; The unlock bit can stay clear after an outpost is open, so a finished unlock step is kept.
	If $g_ab_StepDone[$a_i_Step] Then Return 1
	Return 0
EndFunc

Func Story_StepState($a_i_Step)
	Local $l_i_Row = Story_PlanRow($STORY_PLAN_STEP, $a_i_Step)
	If $l_i_Row >= 0 Then Return Story_PlanState($l_i_Row)
	Switch $a_i_Step
		Case $STORY_STEP_ACCESS
			If Story_ReachedNorth() Then Return 1
			Return 0
		Case $STORY_STEP_HUB
			Return Story_HubState()
		Case $STORY_STEP_GUNNAR To $STORY_STEP_TARNISHED, $STORY_STEP_DOOMLORE
			Return Story_UnlockState($a_i_Step)
		Case $STORY_STEP_RENK
			Return Story_RenkState()
		Case $STORY_STEP_ASURA_REWARD
			Return Story_ArcState($QUEST_KNOWLEDGEABLE_ASURA)
		Case $STORY_STEP_VANGUARD_REWARD
			Return Story_ArcState($QUEST_MISSING_VANGUARD)
		Case $STORY_STEP_ALLIES_REWARD
			Return Story_ArcState($QUEST_NORTHERN_ALLIES)
		Case $STORY_STEP_FINAL_VISION
			If Story_FinaleReached() Or Story_Finished() Then Return 1
			Return 0
		Case $STORY_STEP_HEART
			Return Story_HeartState()
		Case $STORY_STEP_DEPTHS
			Return Story_DepthsState()
		Case $STORY_STEP_HEROES
			If Story_Finished() Or Story_HeroesOver() Then Return 1
			Return 0
		Case $STORY_STEP_DESTROYERS_REWARD
			; Droknar gives the reward in the Epilogue, which only the end of A Time for Heroes leads to.
			If Story_Finished() Then Return 1
			Return 0
	EndSwitch
	Return 0
EndFunc

Func Story_QuestSettled($a_i_Quest)
	Local $l_i_Row = Story_PlanRow($STORY_PLAN_QUEST, $a_i_Quest)
	If $l_i_Row < 0 Then Return False
	Return Story_PlanState($l_i_Row) = 1
EndFunc

; True when this hero id is on the character's hero roster.
Func Story_HeroUnlocked($a_i_HeroId)
	Local $l_p_Info = World_GetWorldInfo("HeroInfoArray")
	Local $l_i_Size = World_GetWorldInfo("HeroInfoArraySize")
	If $l_p_Info = 0 Or $l_i_Size <= 0 Then Return False
	Local $i
	For $i = 0 To $l_i_Size - 1
		If Memory_Read($l_p_Info + 0x9C * $i, "dword") = $a_i_HeroId Then Return True
	Next
	Return False
EndFunc

; Name of a story quest, or empty when the story does not use that quest.
Func Story_QuestTitle($a_i_Quest)
	Switch $a_i_Quest
		Case $QUEST_EARTH_MOVE
			Return "I Feel the Earth Move Under Cantha's Feet"
		Case $QUEST_HOLE_OF_ISTAN
			Return "Hole of Istan"
		Case $QUEST_WHAT_LIES_BENEATH
			Return "What Lies Beneath"
		Case $QUEST_BEGINNING_OF_THE_END
			Return "The Beginning of the End"
		Case $QUEST_AGAINST_DESTROYERS
			Return "Against the Destroyers"
		Case $QUEST_KNOWLEDGEABLE_ASURA
			Return "The Knowledgeable Asura"
		Case $QUEST_MISSING_VANGUARD
			Return "The Missing Vanguard"
		Case $QUEST_NORTHERN_ALLIES
			Return "Northern Allies"
		Case $QUEST_FINDING_GADD
			Return "Finding Gadd"
		Case $QUEST_BLOODSTONE
			Return "Finding the Bloodstone"
		Case $QUEST_LAB
			Return "Lab Space"
		Case $QUEST_GOLEMANCER
			Return "The Elusive Golemancer"
		Case $QUEST_LITTLE_HELP
			Return "A Little Help"
		Case $QUEST_GOLEM
			Return "G.O.L.E.M."
		Case $QUEST_SEARCH
			Return "Search for the Ebon Vanguard"
		Case $QUEST_CHARR
			Return "Against the Charr"
		Case $QUEST_DAWN
			Return "The Dawn of Rebellion"
		Case $QUEST_WARBAND
			Return "Warband of Brothers"
		Case $QUEST_MUST_BE_DONE
			Return "What Must Be Done"
		Case $QUEST_ASSAULT
			Return "Assault on the Stronghold"
		Case $QUEST_TRACKING
			Return "Tracking the Nornbear"
		Case $QUEST_CURSE
			Return "Curse of the Nornbear"
		Case $QUEST_FLAMES
			Return "Flames of the Bear Spirit"
		Case $QUEST_BLOOD
			Return "Blood Washes Blood"
		Case $QUEST_VISION
			Return "Vision of the Raven Spirit"
		Case $QUEST_GATE
			Return "A Gate Too Far"
		Case $QUEST_HEART
			Return "Heart of the Shiverpeaks"
		Case $QUEST_DEPTHS
			Return "Destruction's Depths"
		Case $QUEST_HEROES
			Return "A Time for Heroes"
	EndSwitch
	Return ""
EndFunc

; Every quest id in the log, the same walk the Zaishen runner uses: entries 0x34 apart, quest id first.
Func Story_QuestLogIds()
	Local $l_ai[1] = [0]
	Local $l_p_Log = World_GetWorldInfo("QuestLog")
	Local $l_i_Size = World_GetWorldInfo("QuestLogSize")
	If $l_p_Log = 0 Or $l_i_Size <= 0 Then Return $l_ai
	Local $l_i_Count = 0
	Local $i
	For $i = 0 To $l_i_Size - 1
		Local $l_i_Quest = Memory_Read($l_p_Log + $i * 0x34, "long")
		If $l_i_Quest <= 0 Then ContinueLoop
		$l_i_Count += 1
		ReDim $l_ai[$l_i_Count + 1]
		$l_ai[$l_i_Count] = $l_i_Quest
	Next
	$l_ai[0] = $l_i_Count
	Return $l_ai
EndFunc

Func Story_LogOpenQuests()
	Local $l_s = ""
	Local $i
	If Story_HasQuest($QUEST_AGAINST_DESTROYERS) Then $l_s &= ", Against the Destroyers"
	If Story_HasQuest($QUEST_KNOWLEDGEABLE_ASURA) Then $l_s &= ", The Knowledgeable Asura"
	If Story_HasQuest($QUEST_MISSING_VANGUARD) Then $l_s &= ", The Missing Vanguard"
	If Story_HasQuest($QUEST_NORTHERN_ALLIES) Then $l_s &= ", Northern Allies"
	For $i = 0 To UBound($g_a_StoryPlan) - 1
		If Story_HasQuest($g_a_StoryPlan[$i][$STORY_PLAN_QUEST]) Then $l_s &= ", " & $g_as_StepNames[$g_a_StoryPlan[$i][$STORY_PLAN_STEP]]
	Next
	If Story_HasQuest($QUEST_HEART) Then $l_s &= ", Heart of the Shiverpeaks"
	If Story_HasQuest($QUEST_DEPTHS) Then $l_s &= ", Destruction's Depths"
	If Story_HasQuest($QUEST_HEROES) Then $l_s &= ", A Time for Heroes"
	If $l_s = "" Then
		Out("[Quest] No Eye of the North primary quest is in the log.")
	Else
		Out("[Quest] In the log: " & StringTrimLeft($l_s, 2))
	EndIf
EndFunc

; When the arc quest's objectives cannot be read, nothing says whether an earlier quest was done long ago.
; A quest that is in the log is certain, so work on that one and leave the doubtful one open for later.
Func Story_PreferHeldQuest($a_i_Step)
	Local $l_i_Row = Story_PlanRow($STORY_PLAN_STEP, $a_i_Step)
	If $l_i_Row < 0 Then Return $a_i_Step
	If Story_PlanState($l_i_Row) >= 0 Then Return $a_i_Step
	Local $l_i_Umbrella = $g_a_StoryPlan[$l_i_Row][$STORY_PLAN_UMBRELLA]
	If Not Story_HasQuest($l_i_Umbrella) Then Return $a_i_Step
	If Story_ObjectiveState($l_i_Umbrella, $g_a_StoryPlan[$l_i_Row][$STORY_PLAN_OBJECTIVE]) >= 0 Then Return $a_i_Step
	Local $i
	For $i = $l_i_Row + 1 To UBound($g_a_StoryPlan) - 1
		If $g_a_StoryPlan[$i][$STORY_PLAN_UMBRELLA] <> $l_i_Umbrella Then ExitLoop
		If Not Story_HasQuest($g_a_StoryPlan[$i][$STORY_PLAN_QUEST]) Then ContinueLoop
		Out("[Step] The log does not show whether " & $g_as_StepNames[$a_i_Step] & " is finished. Doing the open quest from the same arc first.")
		Return $g_a_StoryPlan[$i][$STORY_PLAN_STEP]
	Next
	Return $a_i_Step
EndFunc

Func Story_InferStep()
	Story_WaitReady(15000)
	Local $i
	; A row clicked while stopped is where this start begins.
	If $g_i_ForcedStep >= 0 Then
		$g_i_Step = $g_i_ForcedStep
		$g_i_PickedStep = $g_i_ForcedStep
		$g_i_ForcedStep = -1
		Story_SaveProgress()
		Out("[Step] Starting at the row you picked: " & $g_as_StepNames[$g_i_Step])
		Return
	EndIf
	$g_i_PickedStep = -1
	For $i = 0 To $STORY_STEP_COUNT - 1
		$g_ab_StepDone[$i] = False
	Next
	Story_LoadProgress()
	; The log reads empty for a moment after a map load.
	If Not Story_AnyStoryQuestInLog() Then Sleep(3000)
	Story_ForgetObjectives()
	Out("[Quest] Reading the quest log.")
	Story_LogOpenQuests()
	Story_LogObjectives($QUEST_KNOWLEDGEABLE_ASURA, "The Knowledgeable Asura")
	Story_LogObjectives($QUEST_MISSING_VANGUARD, "The Missing Vanguard")
	Story_LogObjectives($QUEST_NORTHERN_ALLIES, "Northern Allies")
	If Story_HasQuest($QUEST_AGAINST_DESTROYERS) And Not Story_AnyUmbrellaInLog() And Not Story_ArcChildInLog() Then
		Story_LogObjectives($QUEST_AGAINST_DESTROYERS, "Against the Destroyers")
		Out("[Quest] Against the Destroyers points at map " & Story_QuestMapTo($QUEST_AGAINST_DESTROYERS) & ".")
	EndIf
	Local $l_ab[$STORY_STEP_COUNT]
	For $i = 0 To $STORY_STEP_RUN_END - 1
		Local $l_i_State = Story_StepState($i)
		$l_ab[$i] = $g_ab_StepDone[$i]
		If $l_i_State >= 0 Then $l_ab[$i] = ($l_i_State = 1)
	Next
	; Access and the hall are only used when no umbrella quest is in the log yet.
	If Story_HasQuest($QUEST_KNOWLEDGEABLE_ASURA) Or Story_ArcChildInLog($QUEST_KNOWLEDGEABLE_ASURA) Or Story_ArcState($QUEST_KNOWLEDGEABLE_ASURA) = 1 Then
		$l_ab[$STORY_STEP_ACCESS] = True
		$l_ab[$STORY_STEP_HUB] = True
	EndIf
	If Story_HasQuest($QUEST_MISSING_VANGUARD) Or Story_ArcChildInLog($QUEST_MISSING_VANGUARD) Or Story_ArcState($QUEST_MISSING_VANGUARD) = 1 Then
		$l_ab[$STORY_STEP_ACCESS] = True
		$l_ab[$STORY_STEP_HUB] = True
	EndIf
	If Story_HasQuest($QUEST_NORTHERN_ALLIES) Or Story_ArcChildInLog($QUEST_NORTHERN_ALLIES) Or Story_ArcState($QUEST_NORTHERN_ALLIES) = 1 Then
		$l_ab[$STORY_STEP_ACCESS] = True
		$l_ab[$STORY_STEP_HUB] = True
	EndIf
	For $i = 0 To $STORY_STEP_RUN_END - 1
		$g_ab_StepDone[$i] = $l_ab[$i]
	Next
	$g_i_Step = $STORY_STEP_RUN_END
	For $i = $STORY_STEP_RUN_END - 1 To 0 Step -1
		If Not $g_ab_StepDone[$i] Then $g_i_Step = $i
	Next
	If $g_i_Step >= $STORY_STEP_ASURA_FIRST And $g_i_Step <= $STORY_STEP_ALLIES_REWARD Then
		$g_i_Step = Story_PreferHeldQuest($g_i_Step)
	EndIf
	Story_SaveProgress()
	If $g_i_Step >= $STORY_STEP_RUN_END Then
		Out("[Step] The Eye of the North story is complete.")
	Else
		Out("[Step] Next step: " & $g_as_StepNames[$g_i_Step])
	EndIf
EndFunc

Func Story_ResetFails()
	Local $i
	For $i = 0 To $STORY_STEP_COUNT - 1
		$g_ai_StepFails[$i] = 0
	Next
EndFunc
