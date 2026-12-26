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

; The quest's objectives as text, without colour tags. Asks the game for them when it has not sent them yet.
Func Story_ObjectiveText($a_i_Quest)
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
	If Not Quest_GetQuestInfo($a_i_Quest, "HasInfo") Then
		Quest_RequestInfos($a_i_Quest)
		Local $l_h = TimerInit()
		While Not Quest_GetQuestInfo($a_i_Quest, "HasInfo") And TimerDiff($l_h) < 3000
			Sleep(150)
		WEnd
	EndIf
	Local $l_s = String(Quest_GetQuestInfo($a_i_Quest, "Objectives"))
	If StringLen($l_s) < 4 Then $l_s = String(Quest_GetQuestInfo($a_i_Quest, "Objectives"))
	$l_s = StringRegExpReplace($l_s, "<[^>]*>", "")
	$g_ai_ObjectiveQuest[$l_i_Slot] = $a_i_Quest
	$g_as_ObjectiveText[$l_i_Slot] = $l_s
	$g_ah_ObjectiveRead[$l_i_Slot] = TimerInit()
	Return $l_s
EndFunc

Func Story_ForgetObjectives()
	Local $i
	For $i = 0 To UBound($g_ai_ObjectiveQuest) - 1
		$g_ai_ObjectiveQuest[$i] = 0
	Next
EndFunc

; The log writes {sc} before a finished objective and {s} before an open one.
; An unfinished quest always has an open one, so text without any is not trusted.
Func Story_ObjectiveState($a_i_Quest, $a_s_Line)
	Local $l_s = Story_ObjectiveText($a_i_Quest)
	If $l_s = "" Or Not StringInStr($l_s, "{s}") Then Return -1
	Local $l_i_At = StringInStr($l_s, $a_s_Line)
	If $l_i_At = 0 Then Return -1
	Local $l_i_Tag = StringInStr(StringLeft($l_s, $l_i_At), "{s", 0, -1)
	If $l_i_Tag = 0 Then Return -1
	If StringMid($l_s, $l_i_Tag, 4) = "{sc}" Then Return 1
	If StringMid($l_s, $l_i_Tag, 3) = "{s}" Then Return 0
	Return -1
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
	Switch Number(Quest_GetQuestInfo($QUEST_AGAINST_DESTROYERS, "MapTo"))
		Case $MAP_BATTLEDEPTHS
			Return 1
		Case $MAP_CTC, $MAP_HEROES, $MAP_HEROES_END
			Return 2
	EndSwitch
	Return 0
EndFunc

; No story quest in the log and the last outpost open. That is a finished story, an abandoned quest or a log that
; did not load, so it only counts as finished when the last mission is also marked done.
Func Story_LooksFinished()
	If Story_AnyStoryQuestInLog() Then Return False
	Return Story_MapUnlocked($MAP_CTC) And Story_MapUnlocked($MAP_EOTN)
EndFunc

Func Story_Finished()
	If Not $g_ab_StepDone[$STORY_STEP_HEROES] And Not $g_ab_StepDone[$STORY_STEP_DESTROYERS_REWARD] Then Return False
	Return Story_LooksFinished()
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
	If Not Story_HasQuest($l_i_Umbrella) Then
		If Story_ArcState($l_i_Umbrella) = 1 Then Return 1
		Return -1
	EndIf
	If Story_QuestReady($l_i_Umbrella) Then Return 1
	If Story_ObjectiveState($l_i_Umbrella, $g_a_StoryPlan[$a_i_Row][$STORY_PLAN_OBJECTIVE]) = 1 Then Return 1
	Return -1
EndFunc

Func Story_HeartState()
	; Each of these two is only given after the one before it is rewarded.
	If Story_HasQuest($QUEST_DEPTHS) Or Story_HasQuest($QUEST_HEROES) Then Return 1
	If Story_HasQuest($QUEST_HEART) Then Return 0
	If Story_Finished() Then Return 1
	If Not Story_FinaleReached() Then Return 0
	If Story_ObjectiveState($QUEST_AGAINST_DESTROYERS, "Great Dwarf") = 1 Then Return 1
	If Story_DestroyersAt() = 2 Then Return 1
	If Story_DestroyersAt() = 1 Then Return 0
	Return -1
EndFunc

Func Story_DepthsState()
	If Story_HasQuest($QUEST_DEPTHS) Then Return 0
	If Story_Finished() Then Return 1
	If Story_HeartState() = 0 Then Return 0
	If Story_HasQuest($QUEST_HEROES) Then Return 1
	Return -1
EndFunc

Func Story_StepState($a_i_Step)
	Local $l_i_Map = Story_UnlockStepMap($a_i_Step)
	If $l_i_Map <> 0 Then
		If Story_OutpostOpen($l_i_Map) Or Story_FinaleReached() Or Story_Finished() Then Return 1
		Return 0
	EndIf
	Local $l_i_Row = Story_PlanRow($STORY_PLAN_STEP, $a_i_Step)
	If $l_i_Row >= 0 Then Return Story_PlanState($l_i_Row)
	Switch $a_i_Step
		Case $STORY_STEP_ACCESS
			If Story_ReachedNorth() Then Return 1
			Return 0
		Case $STORY_STEP_HUB
			Return Story_HubState()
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
		Case $STORY_STEP_HEROES, $STORY_STEP_DESTROYERS_REWARD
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

Func Story_InferStep()
	Story_WaitReady(15000)
	Local $i
	; A row clicked while stopped is where this start begins.
	If $g_i_ForcedStep >= 0 Then
		$g_i_Step = $g_i_ForcedStep
		$g_i_ForcedStep = -1
		Story_SaveProgress()
		Out("[Step] Starting at the row you picked: " & $g_as_StepNames[$g_i_Step])
		Return
	EndIf
	For $i = 0 To $STORY_STEP_COUNT - 1
		$g_ab_StepDone[$i] = False
	Next
	Story_LoadProgress()
	; The log reads empty for a moment after a map load.
	If Not Story_AnyStoryQuestInLog() Then Sleep(3000)
	Story_ForgetObjectives()
	Story_LogOpenQuests()
	If Story_LooksFinished() And Not Story_Finished() Then
		$g_i_Step = 0
		Out("[Step] Central Transfer Chamber is open but the log has no story quest, so the bot cannot tell where this character is.")
		Out("[Step] If the story is finished, click Done. If not, click the row to start from. Then press Resume.")
		If Not $g_b_StoryPaused Then TogglePause()
		Return
	EndIf
	Local $l_ab[$STORY_STEP_COUNT]
	For $i = 0 To $STORY_STEP_DONE - 1
		Local $l_i_State = Story_StepState($i)
		$l_ab[$i] = $g_ab_StepDone[$i]
		If $l_i_State >= 0 Then $l_ab[$i] = ($l_i_State = 1)
	Next
	$g_i_Step = $STORY_STEP_DONE
	For $i = $STORY_STEP_DONE - 1 To 0 Step -1
		$g_ab_StepDone[$i] = $l_ab[$i]
		If Not $l_ab[$i] Then $g_i_Step = $i
	Next
	$g_ab_StepDone[$STORY_STEP_DONE] = ($g_i_Step = $STORY_STEP_DONE)
	Story_SaveProgress()
	If $g_i_Step = $STORY_STEP_DONE Then
		Out("[Step] Against the Destroyers is handed in and no story quest is open.")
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
