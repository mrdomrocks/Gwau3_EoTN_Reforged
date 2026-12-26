#include-once

; The Team tab's saved teams in the story party. Teams.au3 loads them, TeamsGUI.au3 edits them.

Global Const $STORY_TEAM_TRIES = 2
Global $g_s_StoryTeamKey = ""
Global $g_s_StoryTeamParty = ""
Global $g_i_StoryTeamMap = 0
Global $g_i_StoryTeamTries = 0

; Every mission the story runs, for the "Team for" list
Func Story_TeamWhats()
	Return Team_DefaultWhat(8) & "|" & Team_DefaultWhat(6) & "|" & Team_DefaultWhat(4) & _
			"|Mission: Finding the Bloodstone|Mission: The Elusive Golemancer|Mission: G.O.L.E.M." & _
			"|Mission: Against the Charr|Mission: Warband of Brothers|Mission: Assault on the Stronghold" & _
			"|Mission: Curse of the Nornbear|Mission: Blood Washes Blood|Mission: A Gate Too Far" & _
			"|Mission: Heart of the Shiverpeaks|Mission: Destruction's Depths|Mission: A Time for Heroes"
EndFunc

; Party size to build for: this outpost's, or the destination's when that is smaller
Func Story_TeamSize($a_i_Outpost = 0)
	Local $l_i_Size = Number(Map_GetAreaInfo(Map_GetMapID(), "MaxPartySize"))
	If $l_i_Size < 2 Or $l_i_Size > 8 Then $l_i_Size = 8
	If $a_i_Outpost > 0 Then
		Local $l_i_There = Number(Map_GetAreaInfo($a_i_Outpost, "MaxPartySize"))
		If $l_i_There >= 2 And $l_i_There < $l_i_Size Then $l_i_Size = $l_i_There
	EndIf
	Return $l_i_Size
EndFunc

; False too for an entry saved with nothing in it, which is what saving an untouched mission page makes
Func Story_TeamFilled($a_s_Char, $a_s_What)
	If Not Team_IsSaved($a_s_Char, $a_s_What) Then Return False
	Local $l_a_Team = Team_Get($a_s_Char, $a_s_What)
	Return Story_TeamHeroes($l_a_Team) > 0 Or $l_a_Team[0][0] > 0 Or StringStripWS($l_a_Team[0][1], 3) <> ""
EndFunc

; The saved entry to load: the mission's, else the default for the size. "" when neither holds anything.
Func Story_TeamUsed($a_s_Char, $a_s_What, $a_i_Size)
	If $a_s_Char = "" Then Return ""
	If $a_s_What <> "" And Story_TeamFilled($a_s_Char, $a_s_What) Then Return $a_s_What
	Local $l_s_Default = Team_DefaultWhat($a_i_Size <= 4 ? 4 : ($a_i_Size <= 6 ? 6 : 8))
	Return Story_TeamFilled($a_s_Char, $l_s_Default) ? $l_s_Default : ""
EndFunc

Func Story_TeamHeroes(Const ByRef $a_a_Team)
	Local $l_i_Count = 0, $l_i_Slot
	For $l_i_Slot = 1 To $TEAM_HEROES
		If $a_a_Team[$l_i_Slot][0] > 0 Then $l_i_Count += 1
	Next
	Return $l_i_Count
EndFunc

; Heroes in order and every skill bar, to see whether the party changed since the team was loaded
Func Story_TeamPartyNow()
	Local $l_s = "", $l_i_Hero, $l_i_Skill
	Local $l_i_Heroes = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
	For $l_i_Hero = 0 To $l_i_Heroes
		If $l_i_Hero > 0 Then $l_s &= "|" & Party_GetMyPartyHeroInfo($l_i_Hero, "HeroID")
		For $l_i_Skill = 1 To 8
			$l_s &= "," & Skill_GetSkillbarInfo($l_i_Skill, "SkillID", $l_i_Hero)
		Next
	Next
	Return $l_s
EndFunc

; Loads the saved team. False: none is saved, or it has no heroes, so the story heroes fill the party.
; Loading takes up to half a minute, so a party that still holds the same team is left alone.
Func Story_LoadSavedTeam($a_s_What = "", $a_i_Outpost = 0)
	Local $l_s_Char = Story_NormName(Player_GetCharName())
	Local $l_i_Size = Story_TeamSize($a_i_Outpost)
	Local $l_s_Use = Story_TeamUsed($l_s_Char, $a_s_What, $l_i_Size)
	If $l_s_Use = "" Then
		$g_s_StoryTeamKey = ""
		$g_b_TeamChanged = False
		Return False
	EndIf
	Local $l_a_Team = Team_Get($l_s_Char, $l_s_Use), $l_a_Behav = Team_GetBehaviours($l_s_Char, $l_s_Use)
	Local $l_s_Key = $l_s_Char & "|" & $l_i_Size, $l_i_Slot
	For $l_i_Slot = 0 To $TEAM_HEROES
		$l_s_Key &= "|" & $l_a_Team[$l_i_Slot][0] & "," & $l_a_Team[$l_i_Slot][1]
	Next
	Local $l_i_Heroes = Story_TeamHeroes($l_a_Team)
	If $l_s_Key = $g_s_StoryTeamKey And $g_s_StoryTeamParty = Story_TeamPartyNow() Then
		; Still in the outpost the team was changed in: the mission has to leave and come back before it starts.
		$g_b_TeamChanged = $g_i_StoryTeamMap = Map_GetMapID()
		If Not $g_b_TeamChanged Then $g_i_StoryTeamMap = 0
		Story_TeamBehaviours($l_a_Team, $l_a_Behav)
		Return $l_i_Heroes > 0
	EndIf
	If $l_s_Key <> $g_s_StoryTeamKey Then $g_i_StoryTeamTries = 0
	$g_s_StoryTeamKey = ""
	If Not Team_Apply($l_s_Char, $l_s_Use, $l_i_Size) Then Return True
	$g_i_StoryTeamMap = $g_b_TeamChanged ? Map_GetMapID() : 0
	If $l_i_Heroes = 0 Then
		$g_s_StoryTeamKey = $l_s_Key
		Return False
	EndIf
	Local $l_i_Want = $l_i_Heroes < $l_i_Size - 1 ? $l_i_Heroes : $l_i_Size - 1
	$g_i_StoryTeamTries += 1
	; A hero that did not join is tried once more. After that it counts as not unlocked.
	If Party_GetMyPartyInfo("ArrayHeroPartyMemberSize") < $l_i_Want And $g_i_StoryTeamTries < $STORY_TEAM_TRIES Then Return True
	$g_s_StoryTeamKey = $l_s_Key
	Story_RememberTeam()
	Return True
EndFunc

Func Story_RememberTeam()
	If $g_s_StoryTeamKey <> "" Then $g_s_StoryTeamParty = Story_TeamPartyNow()
EndFunc

Func Story_TeamBehaviours(Const ByRef $a_a_Team, Const ByRef $a_a_Behav)
	Local $l_i_Slot, $l_i_Hero
	For $l_i_Hero = 1 To Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
		For $l_i_Slot = 1 To $TEAM_HEROES
			If $a_a_Team[$l_i_Slot][0] > 0 And $a_a_Team[$l_i_Slot][0] = Party_GetMyPartyHeroInfo($l_i_Hero, "HeroID") Then Team_SetBehaviour($l_i_Hero, Team_BehaviourNumber($a_a_Behav[$l_i_Slot]))
		Next
	Next
EndFunc
