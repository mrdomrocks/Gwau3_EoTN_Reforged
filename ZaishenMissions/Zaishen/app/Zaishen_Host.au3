#include-once

; Host hooks for Scripts\Missions and the vanquish engine (see top of Missions.au3).

Func Msn_Log($a_s_Text)
    Zaishen_Log($a_s_Text)
EndFunc

Func Msn_ShouldStop()
    Return Zaishen_ShouldStop()
EndFunc

Func Msn_NowAttempt($a_i_Attempt, $a_i_Attempts)
    Zaishen_NowAttempt($a_i_Attempt, $a_i_Attempts)
EndFunc

Func Msn_ApplyEngineOptions()
    Zaishen_ApplyEngineOptions()
EndFunc

Func Msn_Attached()
    Return $g_b_ZaishenAttached
EndFunc

; A run is going (Team tab's "Load into party" is blocked then)
Func Msn_Busy()
    Return $g_b_ZaishenRunning
EndFunc

; Loads the mission's team (or the party-size default) plus required heroes.
; $a_i_Outpost: the mission's outpost when set up elsewhere (0: current).
Func Msn_PrepareParty($a_s_Mission, $a_i_Outpost = 0)
    Local $l_b_Ok = Team_Apply($g_s_ZaishenChar, "Mission: " & $a_s_Mission, Msn_IsSolo($a_s_Mission) ? 1 : Zaishen_OutpostPartySize($a_i_Outpost))
    Zaishen_PartyPrep("Mission: " & $a_s_Mission, Map_GetMapID() = $MSN_MAP_EMBARK_BEACH, $l_b_Ok) ; Multibox: members' builds and quest
    Return $l_b_Ok
EndFunc

; An outpost's party size (0: current): 4, 6 or 8
Func Zaishen_OutpostPartySize($a_i_Outpost = 0)
    Local $l_i_Max = Map_GetAreaInfo($a_i_Outpost = 0 ? Map_GetMapID() : $a_i_Outpost, "MaxPartySize")
    If $l_i_Max <= 1 Then Return 8
    Return $l_i_Max <= 4 ? 4 : ($l_i_Max <= 6 ? 6 : 8)
EndFunc

; Engine hook before leaving the outpost: loads the team for $g_s_ZaishenTeamWhat (set by Zaishen_RunJob)
Func Zaishen_OutpostTeam()
    If $g_s_ZaishenTeamWhat = "" Or Not Map_GetInstanceInfo("IsOutpost") Then Return
    Local $l_s_What = $g_s_ZaishenTeamWhat
    $g_s_ZaishenTeamWhat = ""
    Local $l_b_Ok = Team_Apply($g_s_ZaishenChar, $l_s_What, Zaishen_OutpostPartySize())
    If Not $g_b_ZaishenPartyOn Then Return
    Zaishen_PartyPrep($l_s_What, True, $l_b_Ok) ; vanquish/bounty outposts: no Enter Mission, builds may change
    Msn_PartyBarrier("the outpost")
EndFunc

; Engine hook in bigger outposts on the unlock walk: the team for the outpost's size
Func Zaishen_UnlockTeam()
    Team_Apply($g_s_ZaishenChar, Team_DefaultWhat(Zaishen_OutpostPartySize()), Zaishen_OutpostPartySize())
EndFunc

Func Msn_SetPaused($a_b_Paused)
    $g_b_ZaishenPaused = $a_b_Paused
EndFunc

; Runs a Zaishen Mission; the quest log decides success (a mission can complete without the objective updating).
Func Zaishen_RunMissionQuest($a_i_Row, $a_s_Name)
    $g_b_MsnHardMode = $g_b_ZaishenHardMode
    $g_i_MsnAttempts = 0 ; mission's own default
    Local $l_i_QuestID = $g_a_ZaishenMissions[$a_i_Row][0]
    If Not Msn_RunMission($a_s_Name) Then Return False
    Local $l_h_Wait = TimerInit()
    If $g_b_ZaishenPartyOn And $g_b_ZaishenPartyForOthers Then ; only for members: their logs decide
        While Not Zaishen_PartyDone($l_i_QuestID) And TimerDiff($l_h_Wait) < $ZAISHEN_QUEST_WAIT_MS
            Sleep(250)
        WEnd
        Local $l_b_Done = Zaishen_PartyDone($l_i_QuestID)
        Return $l_b_Done And @extended = 0 ; every member dropped out: nobody finished it
    EndIf
    While Zaishen_LogState($l_i_QuestID) <> 1 And TimerDiff($l_h_Wait) < $ZAISHEN_QUEST_WAIT_MS
        Sleep(250)
    WEnd
    Return Zaishen_LogState($l_i_QuestID) = 1
EndFunc

; Party size for the quest's area: 1 solo mission, 0 unknown (no map, or not attached)
Func Zaishen_QuestPartySize($a_s_Kind, $a_i_Row)
    If $a_s_Kind = $ZAISHEN_KIND_MISSION Then
        Local $l_s_Solo = $g_a_ZaishenMissions[$a_i_Row][1]
        If Msn_MissionSupported($l_s_Solo) And Msn_IsSolo($l_s_Solo) Then Return 1
    EndIf
    Local $l_i_Map = Zaishen_JobOutpost($a_s_Kind, $a_i_Row)
    If $l_i_Map <= 0 Or Not $g_b_ZaishenAttached Then Return 0
    Return Number(Map_GetAreaInfo($l_i_Map, "MaxPartySize"))
EndFunc

; The outpost a job starts from (its party is made there), 0 for none
Func Zaishen_JobOutpost($a_s_Kind, $a_i_Row)
    Local $l_i_Map = 0
    Switch $a_s_Kind
        Case $ZAISHEN_KIND_VANQUISH
            $l_i_Map = Zaishen_TitleMap($g_a_ZaishenVanquishes[$a_i_Row][2])
        Case $ZAISHEN_KIND_BOUNTY
            $l_i_Map = Zaishen_TitleMap($g_a_ZaishenBountyPlan[$a_i_Row][0])
            Local $l_i_Direct = Zaishen_BountyDirectRow($a_i_Row)
            If $l_i_Direct >= 0 Then $l_i_Map = $g_a_ZaishenBountyDirect[$l_i_Direct][2]
            If Zaishen_BountyDungeonRow($a_i_Row) >= 0 Then $l_i_Map = Zaishen_DungeonOutpost(Zaishen_BountyDungeonRow($a_i_Row))
        Case $ZAISHEN_KIND_MISSION
            Local $l_s_Mission = $g_a_ZaishenMissions[$a_i_Row][1]
            For $l_i_Idx = 0 To UBound($g_a_MsnScripted) - 1
                If $g_a_MsnScripted[$l_i_Idx][0] = $l_s_Mission Then $l_i_Map = $g_a_MsnScripted[$l_i_Idx][1]
            Next
    EndSwitch
    Return ($l_i_Map > 0 ? $l_i_Map : 0)
EndFunc

; An MVR zone title's map for party size, 0 for none. Uses $<Title>_Outpost when set: the party is made there, and
; an explorable's size can differ from it (Kessex Peak from Temple of the Ages: 8).
Func Zaishen_TitleMap($a_s_Title)
    If $a_s_Title = "" Then Return 0
    If IsDeclared($a_s_Title & "_Outpost") Then Return Eval($a_s_Title & "_Outpost")
    If Not IsDeclared($a_s_Title & "_Map") Then Return 0
    Return Eval($a_s_Title & "_Map")
EndFunc
