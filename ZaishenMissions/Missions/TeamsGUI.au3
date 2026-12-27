#include-once
#include "Teams.au3"

; The Team tab, shared by every bot (built inside the host's tab); edits Teams.ini (Teams.au3).

Global $g_h_TeamCmbChar, $g_h_TeamCmbWhat, $g_h_TeamLblNotice, $g_h_TeamLblSaved, $g_h_TeamInpPlayer, $g_h_TeamBtnTip
Global $g_h_TeamCmbWeapons
Global Const $TEAM_WEAPONS_ASIS = "As it is"
Global Const $TEAM_NOTE_COLOR = 0xC00000
Global $g_ah_TeamHero[$TEAM_HEROES + 1], $g_ah_TeamBuild[$TEAM_HEROES + 1], $g_ah_TeamLabel[$TEAM_HEROES + 1]
Global $g_ah_TeamBehav[$TEAM_HEROES + 1]

; At ($a_i_X, $a_i_Y), $a_i_W wide (~340 high). $a_s_Whats: team targets, "|" between.
Func TeamGui_Create($a_i_X, $a_i_Y, $a_i_W, $a_s_Whats, $a_s_Char)
    Local $l_i_BtnX = $a_i_X + $a_i_W - 100, $l_i_BuildX = $a_i_X + 300, $l_i_BuildW = $a_i_W - 300 - 110
    GUICtrlCreateLabel("Character", $a_i_X, $a_i_Y + 3, 55, 18)
    $g_h_TeamCmbChar = GUICtrlCreateCombo("", $a_i_X + 60, $a_i_Y, 190, 25, BitOR($CBS_DROPDOWN, $CBS_AUTOHSCROLL))
    GUICtrlSetOnEvent(-1, "TeamGui_OnPick")
    GUICtrlCreateLabel("Team for", $a_i_X + 265, $a_i_Y + 3, 55, 18)
    $g_h_TeamCmbWhat = GUICtrlCreateCombo("", $a_i_X + 325, $a_i_Y, $a_i_W - 325, 25, BitOR($CBS_DROPDOWNLIST, $WS_VSCROLL))
    GUICtrlSetData(-1, $a_s_Whats, StringSplit($a_s_Whats, "|")[1])
    GUICtrlSetOnEvent(-1, "TeamGui_OnPick")

    $g_h_TeamLblNotice = GUICtrlCreateLabel("", $a_i_X, $a_i_Y + 32, $a_i_W, 32)
    GUICtrlSetFont(-1, 9, 700)
    GUICtrlSetColor(-1, $TEAM_NOTE_COLOR)
    $g_h_TeamLblSaved = GUICtrlCreateLabel("", $a_i_X, $a_i_Y + 66, $a_i_W, 18)

    GUICtrlCreateLabel("Hero", $a_i_X + 60, $a_i_Y + 92, 150, 16)
    GUICtrlCreateLabel("Behaviour", $a_i_X + 215, $a_i_Y + 92, 75, 16)
    GUICtrlCreateLabel("Build code", $l_i_BuildX, $a_i_Y + 92, $l_i_BuildW, 16)
    GUICtrlCreateLabel("You", $a_i_X, $a_i_Y + 116, 55, 18)
    GUICtrlCreateLabel("Weapon set", $a_i_X + 60, $a_i_Y + 116, 65, 18)
    $g_h_TeamCmbWeapons = GUICtrlCreateCombo("", $a_i_X + 130, $a_i_Y + 112, 70, 25, $CBS_DROPDOWNLIST)
    GUICtrlSetData(-1, $TEAM_WEAPONS_ASIS & "|1|2|3|4", $TEAM_WEAPONS_ASIS)
    $g_h_TeamInpPlayer = GUICtrlCreateInput("", $l_i_BuildX, $a_i_Y + 112, $l_i_BuildW, 22)
    For $l_i_Slot = 1 To $TEAM_HEROES
        Local $l_i_Y = $a_i_Y + 112 + $l_i_Slot * 29
        $g_ah_TeamLabel[$l_i_Slot] = GUICtrlCreateLabel("Hero " & $l_i_Slot, $a_i_X, $l_i_Y + 4, 55, 18)
        $g_ah_TeamHero[$l_i_Slot] = GUICtrlCreateCombo("", $a_i_X + 60, $l_i_Y, 150, 25, BitOR($CBS_DROPDOWNLIST, $WS_VSCROLL))
        GUICtrlSetData(-1, Team_HeroList(), "(none)")
        $g_ah_TeamBehav[$l_i_Slot] = GUICtrlCreateCombo("", $a_i_X + 215, $l_i_Y, 75, 25, $CBS_DROPDOWNLIST)
        GUICtrlSetData(-1, $TEAM_BEHAVIOUR_ASIS & "|" & $TEAM_BEHAVIOURS, $TEAM_BEHAVIOUR_ASIS)
        $g_ah_TeamBuild[$l_i_Slot] = GUICtrlCreateInput("", $l_i_BuildX, $l_i_Y, $l_i_BuildW, 22)
    Next

    GUICtrlCreateButton("Save team", $l_i_BtnX, $a_i_Y + 112, 100, 25)
    GUICtrlSetOnEvent(-1, "TeamGui_OnSave")
    GUICtrlCreateButton("Fill from party", $l_i_BtnX, $a_i_Y + 142, 100, 25)
    GUICtrlSetOnEvent(-1, "TeamGui_OnFromParty")
    GUICtrlCreateButton("Use default", $l_i_BtnX, $a_i_Y + 172, 100, 25)
    GUICtrlSetOnEvent(-1, "TeamGui_OnClear")
    GUICtrlCreateButton("Load into party", $l_i_BtnX, $a_i_Y + 202, 100, 25)
    GUICtrlSetOnEvent(-1, "TeamGui_OnLoad")
    $g_h_TeamBtnTip = GUICtrlCreateButton("Suggested build", $l_i_BtnX, $a_i_Y + 236, 100, 25)
    GUICtrlSetOnEvent(-1, "TeamGui_OnTip")

    TeamGui_SetChar($a_s_Char)
EndFunc

; Fills the character list (saved ones plus this one) and picks this one
Func TeamGui_SetChar($a_s_Char)
    Local $l_s_Chars = Team_Characters()
    If $a_s_Char <> "" And Not StringInStr("|" & $l_s_Chars & "|", "|" & $a_s_Char & "|") Then $l_s_Chars = $a_s_Char & ($l_s_Chars = "" ? "" : "|" & $l_s_Chars)
    GUICtrlSetData($g_h_TeamCmbChar, "")
    GUICtrlSetData($g_h_TeamCmbChar, $l_s_Chars, $a_s_Char)
    TeamGui_OnPick()
EndFunc

Func TeamGui_OnPick()
    Local $l_s_Char = StringStripWS(GUICtrlRead($g_h_TeamCmbChar), 3), $l_s_What = GUICtrlRead($g_h_TeamCmbWhat)
    Local $l_s_Mission = Team_MissionOf($l_s_What)
    Local $l_b_Solo = $l_s_Mission <> "" And Msn_IsSolo($l_s_Mission)
    Local $l_a_Team = Team_Get($l_s_Char, $l_s_What)
    Local $l_a_Behav = Team_GetBehaviours($l_s_Char, $l_s_What)
    GUICtrlSetData($g_h_TeamLblNotice, Team_Notice($l_s_What))
    GUICtrlSetData($g_h_TeamBtnTip, $l_s_Mission = "Imperial Sanctum" ? "Shiro builds" : "Suggested build")
    GUICtrlSetState($g_h_TeamBtnTip, ($l_s_Mission = "Imperial Sanctum" Or ($l_s_Mission <> "" And Team_Tip($l_s_Mission, 2) <> "")) ? $GUI_SHOW : $GUI_HIDE)
    Local $l_s_Saved = ""
    If StringLeft($l_s_What, 8) <> "Default " Then
        If $l_s_Char = "" Then
            $l_s_Saved = "Pick or type the character first."
        ElseIf Team_IsSaved($l_s_Char, $l_s_What) Then
            $l_s_Saved = "Saved."
        ElseIf $l_b_Solo Then
            $l_s_Saved = "Nothing saved."
        Else
            $l_s_Saved = "Nothing saved: using the default team."
        EndIf
    EndIf
    GUICtrlSetData($g_h_TeamLblSaved, $l_s_Saved)
    GUICtrlSetData($g_h_TeamInpPlayer, $l_a_Team[0][1])
    GUICtrlSetData($g_h_TeamCmbWeapons, Number($l_a_Team[0][0]) >= 1 ? String(Number($l_a_Team[0][0])) : $TEAM_WEAPONS_ASIS)
    For $l_i_Slot = 1 To $TEAM_HEROES
        Local $l_s_Hero = Team_HeroName($l_a_Team[$l_i_Slot][0])
        GUICtrlSetData($g_ah_TeamHero[$l_i_Slot], $l_s_Hero = "" ? "(none)" : $l_s_Hero)
        GUICtrlSetData($g_ah_TeamBuild[$l_i_Slot], $l_a_Team[$l_i_Slot][1])
        GUICtrlSetData($g_ah_TeamBehav[$l_i_Slot], $l_a_Behav[$l_i_Slot] = "" ? $TEAM_BEHAVIOUR_ASIS : $l_a_Behav[$l_i_Slot])
        Local $l_i_Size = TeamGui_Size($l_s_What)
        Local $l_i_State = (Not $l_b_Solo And $l_i_Slot <= $l_i_Size - 1) ? $GUI_ENABLE : $GUI_DISABLE
        GUICtrlSetState($g_ah_TeamLabel[$l_i_Slot], $l_i_State)
        GUICtrlSetState($g_ah_TeamHero[$l_i_Slot], $l_i_State)
        GUICtrlSetState($g_ah_TeamBehav[$l_i_Slot], $l_i_State)
        GUICtrlSetState($g_ah_TeamBuild[$l_i_Slot], $l_i_State)
    Next
EndFunc

; Row behaviours [1..7] ("" for as-is or disabled rows)
Func TeamGui_ReadBehaviours()
    Local $l_a_Behav[$TEAM_HEROES + 1]
    For $l_i_Slot = 1 To $TEAM_HEROES
        Local $l_s_Behav = GUICtrlRead($g_ah_TeamBehav[$l_i_Slot])
        $l_a_Behav[$l_i_Slot] = (Team_BehaviourNumber($l_s_Behav) >= 0 And BitAND(GUICtrlGetState($g_ah_TeamBehav[$l_i_Slot]), $GUI_ENABLE) = $GUI_ENABLE) ? $l_s_Behav : ""
    Next
    Return $l_a_Behav
EndFunc

Func TeamGui_BehavioursAsIs()
    For $l_i_Slot = 1 To $TEAM_HEROES
        GUICtrlSetData($g_ah_TeamBehav[$l_i_Slot], $TEAM_BEHAVIOUR_ASIS)
    Next
EndFunc

Func TeamGui_OnSave()
    Local $l_s_Char = StringStripWS(GUICtrlRead($g_h_TeamCmbChar), 3), $l_s_What = GUICtrlRead($g_h_TeamCmbWhat)
    If $l_s_Char = "" Then
        Msn_Log("Pick or type the character the team is for first.")
        Return
    EndIf
    Local $l_a_Team[$TEAM_HEROES + 1][2]
    $l_a_Team[0][0] = Number(GUICtrlRead($g_h_TeamCmbWeapons)) ; "As it is": 0
    $l_a_Team[0][1] = GUICtrlRead($g_h_TeamInpPlayer)
    For $l_i_Slot = 1 To $TEAM_HEROES
        Local $l_b_Used = BitAND(GUICtrlGetState($g_ah_TeamHero[$l_i_Slot]), $GUI_ENABLE) = $GUI_ENABLE
        $l_a_Team[$l_i_Slot][0] = $l_b_Used ? Team_HeroID(GUICtrlRead($g_ah_TeamHero[$l_i_Slot])) : 0
        $l_a_Team[$l_i_Slot][1] = $l_b_Used ? GUICtrlRead($g_ah_TeamBuild[$l_i_Slot]) : ""
    Next
    Team_Save($l_s_Char, $l_s_What, $l_a_Team)
    Local $l_a_Behav = TeamGui_ReadBehaviours()
    Team_SaveBehaviours($l_s_Char, $l_s_What, $l_a_Team, $l_a_Behav)
    Msn_Log("Saved " & $l_s_Char & "'s team for " & $l_s_What & ".")
    TeamGui_SetChar($l_s_Char)
EndFunc

; Party size for a team target: a mission's comes from its outpost's MaxPartySize (needs attaching; not always 8)
Func TeamGui_Size($a_s_What)
    If StringLeft($a_s_What, 8) = "Default " Then Return Number(StringTrimLeft($a_s_What, 8))
    Local $l_s_Mission = Team_MissionOf($a_s_What)
    If $l_s_Mission = "" Or Not Msn_Attached() Then Return 8
    Local $l_i_Outpost = Number(Msn_MissionInfo($l_s_Mission, 1, 0)) ; stubs too; 0: none
    If $l_i_Outpost <= 0 Then Return 8
    Local $l_i_Max = Number(Map_GetAreaInfo($l_i_Outpost, "MaxPartySize"))
    If $l_i_Max >= 2 And $l_i_Max <= 8 Then Return $l_i_Max
    Return 8
EndFunc

; Fills the rows from the current party's heroes, builds and behaviours
Func TeamGui_OnFromParty()
    If Not Msn_Attached() Then
        Msn_Log("Attach to a character first.")
        Return
    EndIf
    Local $l_i_InParty = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
    For $l_i_Slot = 1 To $TEAM_HEROES
        Local $l_i_Hero = $l_i_Slot <= $l_i_InParty ? Party_GetMyPartyHeroInfo($l_i_Slot, "HeroID") : 0
        Local $l_s_Name = Team_HeroName($l_i_Hero)
        GUICtrlSetData($g_ah_TeamHero[$l_i_Slot], $l_s_Name = "" ? "(none)" : $l_s_Name)
        Local $l_s_Build = $l_s_Name = "" ? "" : Team_PartyBuild($l_i_Slot)
        If $l_s_Name <> "" And $l_s_Build = "" Then Msn_Log("Couldn't read " & $l_s_Name & "'s build — fill it in by hand.")
        GUICtrlSetData($g_ah_TeamBuild[$l_i_Slot], $l_s_Build)
        Local $l_s_Behav = $l_s_Name = "" ? "" : Team_PartyBehaviour($l_i_Slot)
        GUICtrlSetData($g_ah_TeamBehav[$l_i_Slot], $l_s_Behav = "" ? $TEAM_BEHAVIOUR_ASIS : $l_s_Behav)
    Next
    ; Always log, or an empty party looks like the button did nothing
    Msn_Log($l_i_InParty > 0 ? "Filled the rows from the party's " & $l_i_InParty & " hero(es) — Save team to keep them." : _
            "No heroes in the party to fill from (map " & Map_GetMapID() & ").")
EndFunc

; Loads the rows into the party (Team_LoadRows): attached, in an outpost, no run going
Func TeamGui_OnLoad()
    If Not Msn_Attached() Then
        Msn_Log("Attach to a character first.")
        Return
    EndIf
    If Msn_Busy() Then
        Msn_Log("A run is going — stop it before loading a team into the party.")
        Return
    EndIf
    If Map_GetInstanceInfo("IsExplorable") Or Map_GetInstanceInfo("IsLoading") Then
        Msn_Log("Go to an outpost first — heroes can only be added there.")
        Return
    EndIf
    Local $l_a_Team[$TEAM_HEROES + 1][2]
    $l_a_Team[0][0] = Number(GUICtrlRead($g_h_TeamCmbWeapons)) ; "As it is": 0
    $l_a_Team[0][1] = GUICtrlRead($g_h_TeamInpPlayer)
    Local $l_i_Heroes = 0
    For $l_i_Slot = 1 To $TEAM_HEROES
        Local $l_b_Used = BitAND(GUICtrlGetState($g_ah_TeamHero[$l_i_Slot]), $GUI_ENABLE) = $GUI_ENABLE
        $l_a_Team[$l_i_Slot][0] = $l_b_Used ? Team_HeroID(GUICtrlRead($g_ah_TeamHero[$l_i_Slot])) : 0
        $l_a_Team[$l_i_Slot][1] = $l_b_Used ? GUICtrlRead($g_ah_TeamBuild[$l_i_Slot]) : ""
        If $l_a_Team[$l_i_Slot][0] > 0 Then $l_i_Heroes += 1
    Next
    Msn_Log("Loading the team shown for " & GUICtrlRead($g_h_TeamCmbWhat) & " into the party (" & $l_i_Heroes & " hero(es))...")
    Local $l_a_Behav = TeamGui_ReadBehaviours()
    Local $l_b_All = Team_LoadRows($l_a_Team, $l_a_Behav)
    Msn_Log($l_b_All ? "Team loaded. Change what you like in the game, then ""Fill from party"", pick where it goes, and Save team." : _
            "Team loaded, but not every hero joined (see above).")
EndFunc

; Fills the suggested build into the last used hero slot; for Imperial Sanctum, the whole team
Func TeamGui_OnTip()
    ; Imperial Sanctum: Shiro runner plus two bonders, or (clicked again) the Celestial Storm build (ImperialSanctum.au3)
    If Team_MissionOf(GUICtrlRead($g_h_TeamCmbWhat)) = "Imperial Sanctum" Then
        If StringStripWS(GUICtrlRead($g_h_TeamInpPlayer), 3) = $TEAM_SHIRO_RUNNER Then
            GUICtrlSetData($g_h_TeamInpPlayer, $TEAM_CELESTIAL)
            Msn_Log("Put the Celestial Storm build in your row (E/Me, Elementalists only; the heroes are up to you) — Save team to keep it. Click again for the Shiro runner team.")
            Return
        EndIf
        GUICtrlSetData($g_h_TeamInpPlayer, $TEAM_SHIRO_RUNNER)
        For $l_i_Slot = 1 To $TEAM_HEROES
            Local $l_s_Hero = $l_i_Slot <= 2 ? Team_HeroName($g_a_MsnIsBonders[$l_i_Slot - 1][0]) : "(none)"
            GUICtrlSetData($g_ah_TeamHero[$l_i_Slot], $l_s_Hero)
            GUICtrlSetData($g_ah_TeamBuild[$l_i_Slot], $l_i_Slot <= 2 ? $g_a_MsnIsBonders[$l_i_Slot - 1][1] : "")
        Next
        TeamGui_BehavioursAsIs()
        Msn_Log("Put the Shiro runner team in the rows: you on the runner build for your profession, and two Monk bonders " & _
                "(any Monk-primary heroes will do) — Save team to keep it. Click again for the Celestial Storm build.")
        Return
    EndIf
    Local $l_s_Code = Team_Tip(Team_MissionOf(GUICtrlRead($g_h_TeamCmbWhat)), 2)
    If $l_s_Code = "" Then Return
    Local $l_i_Last = 0
    For $l_i_Slot = 1 To $TEAM_HEROES
        If BitAND(GUICtrlGetState($g_ah_TeamHero[$l_i_Slot]), $GUI_ENABLE) <> $GUI_ENABLE Then ContinueLoop
        If $l_i_Last = 0 Or GUICtrlRead($g_ah_TeamHero[$l_i_Slot]) <> "(none)" Then $l_i_Last = $l_i_Slot
    Next
    If $l_i_Last = 0 Then Return
    GUICtrlSetData($g_ah_TeamBuild[$l_i_Last], $l_s_Code)
    Msn_Log("Put the suggested build in hero " & $l_i_Last & "'s slot — Save team to keep it.")
EndFunc

; Deletes the saved team (a default is emptied)
Func TeamGui_OnClear()
    Local $l_s_Char = StringStripWS(GUICtrlRead($g_h_TeamCmbChar), 3), $l_s_What = GUICtrlRead($g_h_TeamCmbWhat)
    If $l_s_Char = "" Then Return
    Team_Clear($l_s_Char, $l_s_What)
    Msn_Log(StringLeft($l_s_What, 8) = "Default " ? "Cleared " & $l_s_Char & "'s " & StringLower($l_s_What) & " team." : _
            $l_s_Char & "'s " & $l_s_What & " goes back to the default team.")
    TeamGui_OnPick()
EndFunc
