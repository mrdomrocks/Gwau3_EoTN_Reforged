#include-once

; Helpers the Eye of the North scripts call from Grand Court and Dasha Vestibule.
; Those two mission files are kept beside this one, but they are not included:
; they call Nightfall helpers that the story completer does not run.

Func Msn_GcUnflagHeroes()
	For $l_i_Hero = 1 To Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
		Party_CancelHero($l_i_Hero)
		Sleep(100)
	Next
	Party_CancelAll()
EndFunc

Func Msn_DvItemsNear($a_f_X, $a_f_Y, $a_f_Range)
	Local $l_a_Out[0]
	Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_ITEM)
	If Not IsArray($l_a_Agents) Then Return $l_a_Out
	For $l_i_Idx = 1 To $l_a_Agents[0]
		If ComputeDistance($a_f_X, $a_f_Y, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y")) > $a_f_Range Then ContinueLoop
		_ArrayAdd($l_a_Out, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID"))
	Next
	Return $l_a_Out
EndFunc

Func Msn_DvPickUp($a_i_Item)
	For $l_i_Try = 1 To 3
		If Agent_GetAgentPtr($a_i_Item) = 0 Then Return True
		Item_PickUpItem($a_i_Item)
		Local $l_h_Wait = TimerInit(), $l_i_Limit = 5000 + Agent_GetDistance($a_i_Item) * 7
		While Agent_GetAgentPtr($a_i_Item) <> 0 And TimerDiff($l_h_Wait) < $l_i_Limit
			If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
			Sleep(250)
		WEnd
	Next
	Return Agent_GetAgentPtr($a_i_Item) = 0
EndFunc
