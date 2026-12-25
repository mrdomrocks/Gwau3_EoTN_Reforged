#include-once
#include "DungeonTeams.au3"

; Per-character team comps in Teams.ini ($g_s_TeamIni), shared by all three bots.
; [<character> | <what>]   what: "Default 4|6|8", "Mission: <name>", "Bounty: <boss>", "Vanquish: <zone>", "Dungeon: <dungeon>"
;   Player = build code ("": as is; or $TEAM_SNIPER / $TEAM_SPIRITS / ...), WeaponSet = 1..4 ("": as is)
;   Hero1..Hero7 = hero name, Build1..Build7 = build code ("": the hero's own)
; Nothing saved: the default for the party size; EotN dungeons use their recommended team (DungeonTeams.au3), which
; their scripts need. Required heroes replace the last hero if the team is full.
; [<character> | Dungeons]  RazahStandIn = hero name ("": Razah)

Global $g_s_TeamIni = "" ; set by each host
Global $g_s_TeamPlayersHook = "" ; Multibox leader: Party_LeadPlayers, the accounts due in the party (followers not back yet too)
Global Const $TEAM_SNIPER = "Sniper" ; Augury Rock's Ebon Vanguard Sniper build
Global Const $TEAM_SPIRITS = "Signet of Spirits" ; Tihark Orchard's solo spirit build (Team_SpiritsBuild)
Global Const $TEAM_RECOMMENDED = "Recommended" ; the dungeon's build for the primary profession
Global Const $TEAM_SHIRO_RUNNER = "Shiro runner" ; Imperial Sanctum's runner build (ImperialSanctum.au3)
Global Const $TEAM_CELESTIAL = "Celestial Storm" ; Imperial Sanctum's E/Me Kuunavang build (ImperialSanctum.au3)
; $g_b_TeamShiroRunner is declared in Missions.au3, before the mission scripts that read it
Global Const $TEAM_DUNGEONS = "Dungeons" ; section holding the Razah stand-in
Global Const $TEAM_HEROES = 7

Func Team_Section($a_s_Char, $a_s_What)
    Return $a_s_Char & " | " & $a_s_What
EndFunc

Func Team_DefaultWhat($a_i_Size)
    Return "Default " & $a_i_Size
EndFunc

; The mission's name from a "Mission: <name>" (else "")
Func Team_MissionOf($a_s_What)
    Return StringLeft($a_s_What, 9) = "Mission: " ? StringTrimLeft($a_s_What, 9) : ""
EndFunc

Func Team_IsSaved($a_s_Char, $a_s_What)
    IniReadSection($g_s_TeamIni, Team_Section($a_s_Char, $a_s_What))
    Return @error = 0
EndFunc

; [0] = [weapon set (0: as is), player build], [1..7] = [hero id, build]. Nothing saved: empty team (with mission and
; dungeon defaults).
Func Team_Get($a_s_Char, $a_s_What)
    Local $l_i_Dungeon = Team_DungeonOf($a_s_What)
    If $l_i_Dungeon >= 0 And Not Team_IsSaved($a_s_Char, $a_s_What) Then Return Team_DungeonTeam($a_s_Char, $l_i_Dungeon)
    Local $l_a_Team[$TEAM_HEROES + 1][2]
    Local $l_s_Section = Team_Section($a_s_Char, $a_s_What)
    $l_a_Team[0][0] = Number(IniRead($g_s_TeamIni, $l_s_Section, "WeaponSet", ""))
    $l_a_Team[0][1] = IniRead($g_s_TeamIni, $l_s_Section, "Player", Chr(1))
    If $l_a_Team[0][1] = Chr(1) Then
        Switch Team_MissionOf($a_s_What)
            Case "Augury Rock"
                $l_a_Team[0][1] = $TEAM_SNIPER
            Case "Tihark Orchard"
                $l_a_Team[0][1] = $TEAM_SPIRITS
            Case Else
                $l_a_Team[0][1] = ""
        EndSwitch
    EndIf
    For $l_i_Slot = 1 To $TEAM_HEROES
        $l_a_Team[$l_i_Slot][0] = Team_HeroID(IniRead($g_s_TeamIni, $l_s_Section, "Hero" & $l_i_Slot, ""))
        $l_a_Team[$l_i_Slot][1] = IniRead($g_s_TeamIni, $l_s_Section, "Build" & $l_i_Slot, "")
    Next
    Return $l_a_Team
EndFunc

; Party-size defaults with no hero in them, e.g. "Default 6, Default 8"; "" when all three are set up
Func Team_MissingDefaults($a_s_Char)
    Local $l_s_Out = ""
    For $l_i_Size = 4 To 8 Step 2
        Local $l_a_Team = Team_Get($a_s_Char, Team_DefaultWhat($l_i_Size)), $l_b_Any = False
        For $l_i_Slot = 1 To $TEAM_HEROES
            If $l_a_Team[$l_i_Slot][0] > 0 Then $l_b_Any = True
        Next
        If Not $l_b_Any Then $l_s_Out &= ($l_s_Out = "" ? "" : ", ") & Team_DefaultWhat($l_i_Size)
    Next
    Return $l_s_Out
EndFunc

; At Start: a pop-up when a character ("|" between) is missing a party-size default. Without one the bot keeps the
; party as it is, which an outpost with a smaller party limit can have cut down. False: Cancel, don't start.
Func Team_DefaultsWarning($a_s_Chars, $a_h_Gui, $a_s_Title, $a_s_Into = "a mission")
    Local $l_s_List = ""
    For $l_s_Char In StringSplit($a_s_Chars, "|", 2)
        If StringStripWS($l_s_Char, 3) = "" Then ContinueLoop
        Local $l_s_Missing = Team_MissingDefaults($l_s_Char)
        If $l_s_Missing <> "" Then $l_s_List &= @CRLF & $l_s_Char & ": " & $l_s_Missing
    Next
    If $l_s_List = "" Then Return True
    Local $l_s_Warn = "****** WARNING: You are missing 1 or more default team setups, this could cause you to go into " & $a_s_Into & " with less than a full party ******"
    Msn_Log($l_s_Warn)
    ; OK/Cancel, warning icon, on top
    Local $l_i_Answer = MsgBox(1 + 48 + 262144, $a_s_Title, $l_s_Warn & @CRLF & @CRLF & "Missing:" & $l_s_List & @CRLF & @CRLF & _
            "Set them up in the Team tab." & @CRLF & "OK starts anyway, Cancel doesn't start.", 0, $a_h_Gui)
    If $l_i_Answer = 1 Then Return True
    Msn_Log("Not started — set up the default teams in the Team tab.")
    Return False
EndFunc

Func Team_Save($a_s_Char, $a_s_What, Const ByRef $a_a_Team)
    Local $l_s_Section = Team_Section($a_s_Char, $a_s_What)
    IniDelete($g_s_TeamIni, $l_s_Section)
    IniWrite($g_s_TeamIni, $l_s_Section, "Player", StringStripWS($a_a_Team[0][1], 3))
    If Number($a_a_Team[0][0]) >= 1 And Number($a_a_Team[0][0]) <= 4 Then IniWrite($g_s_TeamIni, $l_s_Section, "WeaponSet", Number($a_a_Team[0][0]))
    For $l_i_Slot = 1 To $TEAM_HEROES
        If $a_a_Team[$l_i_Slot][0] <= 0 Then ContinueLoop
        IniWrite($g_s_TeamIni, $l_s_Section, "Hero" & $l_i_Slot, Team_HeroName($a_a_Team[$l_i_Slot][0]))
        IniWrite($g_s_TeamIni, $l_s_Section, "Build" & $l_i_Slot, StringStripWS($a_a_Team[$l_i_Slot][1], 3))
    Next
EndFunc

Func Team_Clear($a_s_Char, $a_s_What)
    IniDelete($g_s_TeamIni, Team_Section($a_s_Char, $a_s_What))
EndFunc

; ---- Each hero's behaviour (Fight, Guard or Avoid) ----
; Saved as Behaviour1..7, applied in Team_Apply and restored after wurms. None saved: left as the game has it.
; Behaviour persists across maps, so setting it with the team is enough.
Global Const $TEAM_BEHAVIOURS = "Fight|Guard|Avoid" ; Party_SetHeroAggression's 0, 1, 2
Global Const $TEAM_BEHAVIOUR_ASIS = "As it is"

; Party hero's current behaviour name, or "" if unreadable
Func Team_PartyBehaviour($a_i_Number)
    If $a_i_Number < 1 Or $a_i_Number > Party_GetMyPartyInfo("ArrayHeroPartyMemberSize") Then Return ""
    Local $l_a_Names = StringSplit($TEAM_BEHAVIOURS, "|", 2), $l_i_Behav = Number(Party_GetHeroFlagInfo($a_i_Number, "Behavior"))
    Return ($l_i_Behav >= 0 And $l_i_Behav < UBound($l_a_Names)) ? $l_a_Names[$l_i_Behav] : ""
EndFunc

; 0 Fight, 1 Guard, 2 Avoid, -1 none
Func Team_BehaviourNumber($a_s_Name)
    Local $l_a_Names = StringSplit($TEAM_BEHAVIOURS, "|", 2)
    For $l_i_Idx = 0 To UBound($l_a_Names) - 1
        If $a_s_Name = $l_a_Names[$l_i_Idx] Then Return $l_i_Idx
    Next
    Return -1
EndFunc

; Saved behaviours by row [1..7] ("": as is)
Func Team_GetBehaviours($a_s_Char, $a_s_What)
    Local $l_a_Behav[$TEAM_HEROES + 1]
    Local $l_s_Section = Team_Section($a_s_Char, $a_s_What)
    For $l_i_Slot = 1 To $TEAM_HEROES
        $l_a_Behav[$l_i_Slot] = IniRead($g_s_TeamIni, $l_s_Section, "Behaviour" & $l_i_Slot, "")
        If Team_BehaviourNumber($l_a_Behav[$l_i_Slot]) < 0 Then $l_a_Behav[$l_i_Slot] = ""
    Next
    Return $l_a_Behav
EndFunc

; Call after Team_Save (which clears the section)
Func Team_SaveBehaviours($a_s_Char, $a_s_What, Const ByRef $a_a_Team, Const ByRef $a_a_Behav)
    Local $l_s_Section = Team_Section($a_s_Char, $a_s_What)
    For $l_i_Slot = 1 To $TEAM_HEROES
        If $a_a_Team[$l_i_Slot][0] <= 0 Or Team_BehaviourNumber($a_a_Behav[$l_i_Slot]) < 0 Then
            IniDelete($g_s_TeamIni, $l_s_Section, "Behaviour" & $l_i_Slot)
        Else
            IniWrite($g_s_TeamIni, $l_s_Section, "Behaviour" & $l_i_Slot, $a_a_Behav[$l_i_Slot])
        EndIf
    Next
EndFunc

; Sets and verifies a hero's behaviour, up to 3 tries. True once set.
Func Team_SetBehaviour($a_i_Number, $a_i_Behav)
    If $a_i_Behav < 0 Then Return True
    For $l_i_Try = 1 To 3
        If Party_GetHeroFlagInfo($a_i_Number, "Behavior") = $a_i_Behav Then Return True
        Party_SetHeroAggression($a_i_Number, $a_i_Behav)
        Sleep(300)
    Next
    Return Party_GetHeroFlagInfo($a_i_Number, "Behavior") = $a_i_Behav
EndFunc

; A hero's saved behaviour in the team Team_Apply would use for $a_s_What; -1 for none
Func Team_BehaviourFor($a_s_Char, $a_s_What, $a_i_Size, $a_i_HeroID)
    Local $l_s_Use = Team_IsSaved($a_s_Char, $a_s_What) ? $a_s_What : Team_DefaultWhat($a_i_Size <= 4 ? 4 : ($a_i_Size <= 6 ? 6 : 8))
    Local $l_a_Team = Team_Get($a_s_Char, $l_s_Use), $l_a_Behav = Team_GetBehaviours($a_s_Char, $l_s_Use)
    For $l_i_Slot = 1 To $TEAM_HEROES
        If $l_a_Team[$l_i_Slot][0] = $a_i_HeroID Then Return Team_BehaviourNumber($l_a_Behav[$l_i_Slot])
    Next
    Return -1
EndFunc

; ---- In a Junundu wurm: every hero on Fight ----
; Heroes in wurms must be on Fight. Afterwards they're restored from Teams.ini (survives a restart), else from the
; behaviour kept before. The engine calls Team_WurmCheck at each fight and waypoint.
Global $g_a_TeamWurmWas[$TEAM_HEROES + 1] = [-1, -1, -1, -1, -1, -1, -1, -1] ; behaviour before the wurm
Global $g_b_TeamInWurm = False
Global $g_s_TeamLastWhat = "" ; last Team_Apply target, for restoring
Global $g_h_TeamWurmCheck = 0
Global Const $TEAM_WURM_CHECK_MS = 2000

; At most every 2 s
Func Team_WurmCheck()
    If $g_h_TeamWurmCheck <> 0 And TimerDiff($g_h_TeamWurmCheck) < $TEAM_WURM_CHECK_MS Then Return
    $g_h_TeamWurmCheck = TimerInit()
    If Not Map_GetInstanceInfo("IsExplorable") Then
        If $g_b_TeamInWurm Then Team_WurmBack()
        Return
    EndIf
    If _Vanquisher_IsInJunundu() Then
        Team_WurmFight()
    ElseIf $g_b_TeamInWurm Then
        Team_WurmBack()
    EndIf
EndFunc

; ---- Alcohol for the bar's drunk skills ----
; Drunk level can't be read, so it's timed from the last drink: about a minute per level.
Global Const $TEAM_DRUNK_SKILLS[3] = [$GC_I_SKILL_ID_DRUNKEN_MASTER, $GC_I_SKILL_ID_DWARVEN_STABILITY, $GC_I_SKILL_ID_FEEL_NO_PAIN]
Global $g_h_TeamDrank = 0, $g_i_TeamDrunkMs = 0

; Before a fight: one drink if the bar has a drunk skill and the last has worn off; verified by the stack dropping
Func Team_DrinkForBar()
    If $g_h_TeamDrank <> 0 And TimerDiff($g_h_TeamDrank) < $g_i_TeamDrunkMs - 5000 Then Return
    If Not Map_GetInstanceInfo("IsExplorable") Then Return
    Local $l_b_Needs = False
    For $l_i_Slot = 1 To 8
        Local $l_i_Skill = Skill_GetSkillbarInfo($l_i_Slot, "SkillID")
        For $l_i_Drunk In $TEAM_DRUNK_SKILLS
            If $l_i_Skill = $l_i_Drunk Then $l_b_Needs = True
        Next
    Next
    If Not $l_b_Needs Then Return
    For $l_i_Try = 1 To 2
        Local $l_i_Bag = 0, $l_i_Slot2 = 0, $l_i_Model = 0, $l_i_Had = 0
        If Not Team_FindDrink($l_i_Bag, $l_i_Slot2, $l_i_Model, $l_i_Had) Then
            ; Don't look again for a minute
            $g_h_TeamDrank = TimerInit()
            $g_i_TeamDrunkMs = 65000
            If $l_i_Try = 1 Then Msn_Log("No alcohol in bags 1-4 for the bar's drunk skill.")
            Return
        EndIf
        Item_UseItem(Item_GetItemBySlot($l_i_Bag, $l_i_Slot2))
        Local $l_h_Wait = TimerInit()
        While TimerDiff($l_h_Wait) < 2000
            Sleep(250)
            Local $l_p_Now = Item_GetItemBySlot($l_i_Bag, $l_i_Slot2)
            If $l_p_Now = 0 Or Item_GetItemInfoByPtr($l_p_Now, "ModelID") <> $l_i_Model Or Item_GetItemInfoByPtr($l_p_Now, "Quantity") < $l_i_Had Then
                Local $l_i_Levels = Team_DrinkLevels($l_i_Model)
                $g_h_TeamDrank = TimerInit()
                $g_i_TeamDrunkMs = $l_i_Levels * 60000
                Msn_Log("A drink for the bar's drunk skill (" & $l_i_Levels & " level" & ($l_i_Levels > 1 ? "s" : "") & ").")
                Return
            EndIf
        WEnd
    Next
    Msn_Log("The drink didn't take (its stack didn't go down).")
    $g_h_TeamDrank = TimerInit()
    $g_i_TeamDrunkMs = 65000
EndFunc

; First alcohol in bags 1-4 (bag, slot, model, quantity); False if none
Func Team_FindDrink(ByRef $a_i_Bag, ByRef $a_i_Slot, ByRef $a_i_Model, ByRef $a_i_Had)
    For $l_i_Bag = 1 To 4
        For $l_i_Slot = 1 To Item_GetBagInfo($l_i_Bag, "Slots")
            Local $l_p_Item = Item_GetItemBySlot($l_i_Bag, $l_i_Slot)
            If $l_p_Item = 0 Then ContinueLoop
            Local $l_i_Model = Item_GetItemInfoByPtr($l_p_Item, "ModelID")
            For $l_i_Idx = 1 To $GC_AI_ALL_ALCOHOL[0]
                If $l_i_Model <> $GC_AI_ALL_ALCOHOL[$l_i_Idx] Then ContinueLoop
                $a_i_Bag = $l_i_Bag
                $a_i_Slot = $l_i_Slot
                $a_i_Model = $l_i_Model
                $a_i_Had = Item_GetItemInfoByPtr($l_p_Item, "Quantity")
                Return True
            Next
        Next
    Next
    Return False
EndFunc

; Levels a drink gives (the "fifty-point" list caps at 5)
Func Team_DrinkLevels($a_i_Model)
    For $l_i_Idx = 1 To $GC_AI_THREEPOINT_ALCOHOL[0]
        If $GC_AI_THREEPOINT_ALCOHOL[$l_i_Idx] = $a_i_Model Then Return 3
    Next
    For $l_i_Idx = 1 To $GC_AI_FIFTYPOINT_ALCOHOL[0]
        If $GC_AI_FIFTYPOINT_ALCOHOL[$l_i_Idx] = $a_i_Model Then Return 5
    Next
    Return 1
EndFunc

; Puts every hero on Fight, keeping the previous behaviour the first time. $a_b_Log: log even if nothing changed.
Func Team_WurmFight($a_b_Log = False)
    Local $l_i_Heroes = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
    If $l_i_Heroes > $TEAM_HEROES Then $l_i_Heroes = $TEAM_HEROES
    Local $l_i_Set = 0, $l_i_Off = 0
    For $l_i_Hero = 1 To $l_i_Heroes
        If Party_GetMyPartyHeroInfo($l_i_Hero, "AgentID") = 0 Then ContinueLoop
        Local $l_i_Now = Party_GetHeroFlagInfo($l_i_Hero, "Behavior")
        If $l_i_Now = 0 Then ContinueLoop
        If $g_a_TeamWurmWas[$l_i_Hero] < 0 Then $g_a_TeamWurmWas[$l_i_Hero] = $l_i_Now
        $g_b_TeamInWurm = True
        If Team_SetBehaviour($l_i_Hero, 0) Then
            $l_i_Set += 1
        Else
            $l_i_Off += 1
        EndIf
    Next
    If $l_i_Set > 0 Or $l_i_Off > 0 Or $a_b_Log Then Msn_Log("Heroes on Fight for the wurms" & ($l_i_Set > 0 ? " (" & $l_i_Set & " set)" : "") & _
            ($l_i_Off > 0 ? " — " & $l_i_Off & " wouldn't take it, tried again shortly" : "") & ".")
EndFunc

; Restores hero behaviours from the team for $a_s_What (Default: last applied), else the kept one. Returns the count.
Func Team_WurmBack($a_s_What = Default)
    If $a_s_What = Default Then $a_s_What = $g_s_TeamLastWhat
    Local $l_s_Char = Player_GetCharName(), $l_i_Back = 0
    Local $l_i_Heroes = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
    If $l_i_Heroes > $TEAM_HEROES Then $l_i_Heroes = $TEAM_HEROES
    For $l_i_Hero = 1 To $l_i_Heroes
        Local $l_i_Want = -1
        If $l_s_Char <> "" Then $l_i_Want = Team_BehaviourFor($l_s_Char, $a_s_What, $l_i_Heroes + 1, Party_GetMyPartyHeroInfo($l_i_Hero, "HeroID"))
        If $l_i_Want < 0 Then $l_i_Want = $g_a_TeamWurmWas[$l_i_Hero]
        If $l_i_Want >= 0 And Party_GetMyPartyHeroInfo($l_i_Hero, "AgentID") <> 0 And Team_SetBehaviour($l_i_Hero, $l_i_Want) Then $l_i_Back += 1
    Next
    Team_WurmForget()
    If $l_i_Back > 0 Then Msn_Log("Out of the wurms — heroes back on their own behaviour (" & $l_i_Back & ").")
    Return $l_i_Back
EndFunc

Func Team_WurmForget()
    For $l_i_Hero = 0 To $TEAM_HEROES
        $g_a_TeamWurmWas[$l_i_Hero] = -1
    Next
    $g_b_TeamInWurm = False
EndFunc

; The characters with anything saved, "|" between
Func Team_Characters()
    Local $l_a_Sections = IniReadSectionNames($g_s_TeamIni)
    If @error Then Return ""
    Local $l_s_Out = "|"
    For $l_i_Idx = 1 To $l_a_Sections[0]
        Local $l_i_Bar = StringInStr($l_a_Sections[$l_i_Idx], " | ")
        If $l_i_Bar = 0 Or StringTrimLeft($l_a_Sections[$l_i_Idx], $l_i_Bar + 2) = $TEAM_DUNGEONS Then ContinueLoop
        Local $l_s_Char = StringLeft($l_a_Sections[$l_i_Idx], $l_i_Bar - 1)
        If Not StringInStr($l_s_Out, "|" & $l_s_Char & "|") Then $l_s_Out &= $l_s_Char & "|"
    Next
    Return StringTrimLeft(StringTrimRight($l_s_Out, 1), 1)
EndFunc

; Team tab notice: required heroes, solo, or tips
Func Team_Notice($a_s_What)
    Local $l_s_Mission = Team_MissionOf($a_s_What)
    If StringLeft($a_s_What, 8) = "Default " Then Return "Party of " & StringTrimLeft($a_s_What, 8) & "."
    If Team_DungeonOf($a_s_What) >= 0 Then Return "Needs this team: these heroes, in this order, with these builds. Hero 7 must be a Mesmer."
    If $l_s_Mission = "" Then Return ""
    If Msn_IsSolo($l_s_Mission) Then Return "Solo." & _
            ($l_s_Mission = "Augury Rock" ? " ""Sniper"": the Ebon Vanguard Sniper build." : "") & _
            ($l_s_Mission = "Tihark Orchard" ? " """ & $TEAM_SPIRITS & """: the solo spirit build (Ritualist secondary)." : "")
    Local $l_s_Need = Team_NeedsText($l_s_Mission), $l_s_Tip = Team_Tip($l_s_Mission, 1)
    If $l_s_Need <> "" Then $l_s_Need = "Needs " & $l_s_Need & "."
    Return $l_s_Need & (($l_s_Need <> "" And $l_s_Tip <> "") ? " " : "") & $l_s_Tip
EndFunc

; [mission, note, last hero's build code ("" none)]
Global Const $g_a_TeamTips[3][3] = [["Dunes of Despair", "Last hero: a spirit spammer build.", ""], _
        ["Unwaking Waters", "Bring Pain Inverter.", ""], _
        ["Imperial Sanctum", "Player ""Celestial Storm"": the E/Me Kuunavang build (Elementalists only).", ""]]

; A mission's note ($a_i_Col 1) or its last hero's build code (2), or ""
Func Team_Tip($a_s_Mission, $a_i_Col)
    For $l_i_Idx = 0 To UBound($g_a_TeamTips) - 1
        If $g_a_TeamTips[$l_i_Idx][0] = $a_s_Mission Then Return $g_a_TeamTips[$l_i_Idx][$a_i_Col]
    Next
    Return ""
EndFunc

; Required heroes and henchmen by name, ", " between
Func Team_NeedsText($a_s_Mission)
    Local $l_s_Need = Msn_RequiredHeroes($a_s_Mission), $l_s_Hench = Msn_Henchmen($a_s_Mission), $l_s_Out = ""
    If $l_s_Need <> "" Then
        For $l_s_ID In StringSplit($l_s_Need, "|", 2)
            $l_s_Out &= ($l_s_Out = "" ? "" : ", ") & Team_HeroName(Number($l_s_ID))
        Next
    EndIf
    If $l_s_Hench <> "" Then
        For $l_s_Model In StringSplit($l_s_Hench, "|", 2)
            $l_s_Out &= ($l_s_Out = "" ? "" : ", ") & Msn_HenchmanName(Number($l_s_Model)) & " (henchman)"
        Next
    EndIf
    Return $l_s_Out
EndFunc

; ---- build codes, read off the party ----

; Party member's build as a template code (0: player, n: hero n), "" if unreadable; base attributes only (no runes)
Func Team_PartyBuild($a_i_HeroNumber)
    Local $l_i_Agent = $a_i_HeroNumber = 0 ? World_GetWorldInfo("MyID") : Party_GetMyPartyHeroInfo($a_i_HeroNumber, "AgentID")
    If $l_i_Agent = 0 Then Return ""
    Local $l_i_Primary = Party_GetPartyProfessionInfo($l_i_Agent, "Primary")
    If $l_i_Primary < 1 Or $l_i_Primary > 10 Then Return ""
    Local $l_a_Attrs[0][2]
    For $l_i_Attr = 0 To 44
        Local $l_i_Level = Attribute_GetPartyAttributeInfo($l_i_Attr, $a_i_HeroNumber, "BaseLevel")
        If $l_i_Level < 1 Or $l_i_Level > 12 Then ContinueLoop
        Utils_ArrayAdd2D($l_a_Attrs, $l_i_Attr, $l_i_Level)
    Next
    Local $l_a_Skills[8]
    For $l_i_Slot = 1 To 8
        $l_a_Skills[$l_i_Slot - 1] = Skill_GetSkillbarInfo($l_i_Slot, "SkillID", $a_i_HeroNumber)
    Next
    Return Team_EncodeTemplate($l_i_Primary, Party_GetPartyProfessionInfo($l_i_Agent, "Secondary"), $l_a_Attrs, $l_a_Skills)
EndFunc

; Skill template code (type 14, version 0, fields low bit first). $a_a_Attrs: [id, points] rows; $a_a_Skills: 8 ids.
Func Team_EncodeTemplate($a_i_Primary, $a_i_Secondary, Const ByRef $a_a_Attrs, Const ByRef $a_a_Skills)
    Local $l_s_Bits = Team_Bits(14, 4) & Team_Bits(0, 4)
    ; Professions (1-10) in 4 bits: a size field of 0
    $l_s_Bits &= Team_Bits(0, 2) & Team_Bits($a_i_Primary, 4) & Team_Bits($a_i_Secondary, 4)
    Local $l_i_MaxAttr = 0
    For $l_i_Idx = 0 To UBound($a_a_Attrs) - 1
        If $a_a_Attrs[$l_i_Idx][0] > $l_i_MaxAttr Then $l_i_MaxAttr = $a_a_Attrs[$l_i_Idx][0]
    Next
    Local $l_i_AttrBits = Team_BitsFor($l_i_MaxAttr, 4)
    $l_s_Bits &= Team_Bits(UBound($a_a_Attrs), 4) & Team_Bits($l_i_AttrBits - 4, 4)
    For $l_i_Idx = 0 To UBound($a_a_Attrs) - 1
        $l_s_Bits &= Team_Bits($a_a_Attrs[$l_i_Idx][0], $l_i_AttrBits) & Team_Bits($a_a_Attrs[$l_i_Idx][1], 4)
    Next
    Local $l_i_MaxSkill = 0
    For $l_i_Idx = 0 To 7
        If $a_a_Skills[$l_i_Idx] > $l_i_MaxSkill Then $l_i_MaxSkill = $a_a_Skills[$l_i_Idx]
    Next
    Local $l_i_SkillBits = Team_BitsFor($l_i_MaxSkill, 8)
    $l_s_Bits &= Team_Bits($l_i_SkillBits - 8, 4)
    For $l_i_Idx = 0 To 7
        $l_s_Bits &= Team_Bits($a_a_Skills[$l_i_Idx], $l_i_SkillBits)
    Next
    $l_s_Bits &= "0" ; the tail bit
    While Mod(StringLen($l_s_Bits), 6) <> 0
        $l_s_Bits &= "0"
    WEnd
    Local Const $l_s_Base64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    Local $l_s_Code = ""
    For $l_i_Pos = 1 To StringLen($l_s_Bits) Step 6
        $l_s_Code &= StringMid($l_s_Base64, Utils_Bin64ToDec(StringMid($l_s_Bits, $l_i_Pos, 6)) + 1, 1)
    Next
    Return $l_s_Code
EndFunc

; $a_i_Value in $a_i_Count bits, low bit first
Func Team_Bits($a_i_Value, $a_i_Count)
    Local $l_s_Out = ""
    For $l_i_Bit = 1 To $a_i_Count
        $l_s_Out &= Mod($a_i_Value, 2)
        $a_i_Value = Floor($a_i_Value / 2)
    Next
    Return $l_s_Out
EndFunc

; The fewest bits $a_i_Value fits in, at least $a_i_Min
Func Team_BitsFor($a_i_Value, $a_i_Min)
    Local $l_i_Bits = $a_i_Min
    While $a_i_Value >= 2 ^ $l_i_Bits
        $l_i_Bits += 1
    WEnd
    Return $l_i_Bits
EndFunc

; ---- heroes, from the API's hero table ----

Func Team_HeroName($a_i_Hero)
    For $l_i_Idx = 1 To $GC_AM2_HERO_DATA[0][0]
        If $GC_AM2_HERO_DATA[$l_i_Idx][0] = $a_i_Hero Then Return $GC_AM2_HERO_DATA[$l_i_Idx][1]
    Next
    Return ""
EndFunc

Func Team_HeroID($a_s_Name)
    If $a_s_Name = "" Then Return 0
    For $l_i_Idx = 1 To $GC_AM2_HERO_DATA[0][0]
        If $GC_AM2_HERO_DATA[$l_i_Idx][1] = $a_s_Name Then Return $GC_AM2_HERO_DATA[$l_i_Idx][0]
    Next
    Return 0
EndFunc

; Every hero's name, "|" between, for a combo ("(none)" first)
Func Team_HeroList()
    Local $l_s_List = "(none)"
    For $l_i_Idx = 1 To $GC_AM2_HERO_DATA[0][0]
        $l_s_List &= "|" & $GC_AM2_HERO_DATA[$l_i_Idx][1]
    Next
    Return $l_s_List
EndFunc

; ---- putting the team together, in an outpost ----

; Builds the character's team for $a_s_What (or the size default), adds required heroes, loads builds. $a_i_Size 1:
; solo. $g_b_TeamChanged: set if heroes or builds changed.
Global $g_b_TeamChanged = False
Func Team_Apply($a_s_Char, $a_s_What, $a_i_Size)
    $g_b_TeamChanged = False
    $g_s_TeamLastWhat = $a_s_What
    Team_WurmForget()
    Local $l_s_Mission = Team_MissionOf($a_s_What)
    Local $l_i_Dungeon = Team_DungeonOf($a_s_What)
    Local $l_s_Use = $a_s_What
    If Not Team_IsSaved($a_s_Char, $a_s_What) And Not ($l_s_Mission = "Augury Rock") And $l_i_Dungeon < 0 Then $l_s_Use = Team_DefaultWhat($a_i_Size <= 4 ? 4 : ($a_i_Size <= 6 ? 6 : 8))
    Local $l_a_Team = Team_Get($a_s_Char, $l_s_Use)
    Local $l_a_TeamBehav = Team_GetBehaviours($a_s_Char, $l_s_Use)
    $g_b_TeamShiroRunner = $l_s_Mission = "Imperial Sanctum" And StringStripWS($l_a_Team[0][1], 3) = $TEAM_SHIRO_RUNNER
    If $l_i_Dungeon >= 0 And Not Team_IsDungeonTeam($l_a_Team, $l_i_Dungeon) Then _
            Msn_Log("WARNING: the team saved for " & $g_a_DgTeamDungeons[$l_i_Dungeon][0] & " isn't its recommended one — the bot will most likely fail. ""Use default"" on the Team tab puts it back.")

    If $a_i_Size <= 1 Then
        If Party_GetMyPartyInfo("ArrayHeroPartyMemberSize") > 0 Then
            Msn_Log("Played alone — the heroes leave the party.")
            Party_KickAllHeroes()
            $g_b_TeamChanged = True
            Sleep(1000)
        EndIf
        Team_DropHenchmen("", False)
        Team_LoadPlayerBuild($l_a_Team[0][1])
        Team_UseWeaponSet($l_a_Team[0][0])
        Return True
    EndIf

    ; Mission henchmen take the last places; drop unwanted ones first
    ; (parenthesised: otherwise AutoIt yields True, i.e. henchman "0")
    Local $l_s_Hench = ($l_s_Mission = "" Or $g_b_TeamShiroRunner) ? "" : Msn_Henchmen($l_s_Mission)
    Local $l_b_AsItIs = True
    For $l_i_Slot = 1 To $TEAM_HEROES
        If $l_a_Team[$l_i_Slot][0] > 0 Then $l_b_AsItIs = False
    Next
    Team_DropHenchmen($l_s_Hench, $l_b_AsItIs)
    Local $l_i_Slots = $a_i_Size - Team_Players() - Team_HenchmenPlaces($l_s_Hench) ; Party_HeroPlaces' formula
    If $l_i_Slots < 0 Then $l_i_Slots = 0
    Local $l_a_Heroes[0], $l_a_Builds[0], $l_a_Behavs[0]
    For $l_i_Slot = 1 To $TEAM_HEROES
        If $l_a_Team[$l_i_Slot][0] <= 0 Then ContinueLoop
        If UBound($l_a_Heroes) >= $l_i_Slots Then
            Msn_Log("Only " & $l_i_Slots & " heroes fit — " & Team_HeroName($l_a_Team[$l_i_Slot][0]) & " is left out.")
            ContinueLoop
        EndIf
        _ArrayAdd($l_a_Heroes, $l_a_Team[$l_i_Slot][0])
        _ArrayAdd($l_a_Builds, $l_a_Team[$l_i_Slot][1])
        _ArrayAdd($l_a_Behavs, $l_a_TeamBehav[$l_i_Slot])
    Next

    Local $l_s_Need = $l_s_Mission = "" ? "" : Msn_RequiredHeroes($l_s_Mission)

    ; No team saved: keep the party, only add required heroes
    If UBound($l_a_Heroes) = 0 Then
        Msn_Log("No " & $a_i_Size & "-player team set up for " & $a_s_Char & " (Team tab) — keeping the party as it is.")
        ; Set up elsewhere (Msn_TravelInto), the party may be too big: kick the last heroes
        While Party_GetMyPartyInfo("ArrayHeroPartyMemberSize") > $l_i_Slots
            Local $l_i_Last = Party_GetMyPartyHeroInfo(Party_GetMyPartyInfo("ArrayHeroPartyMemberSize"), "HeroID")
            Msn_Log("Only " & $l_i_Slots & " heroes fit — " & Team_HeroName($l_i_Last) & " leaves the party.")
            Party_KickHero($l_i_Last)
            $g_b_TeamChanged = True
            Sleep(1000)
            If Party_GetMyPartyHeroInfo(Party_GetMyPartyInfo("ArrayHeroPartyMemberSize"), "HeroID") = $l_i_Last Then ExitLoop
        WEnd
        Team_LoadPlayerBuild($l_a_Team[0][1])
        Team_UseWeaponSet($l_a_Team[0][0])
        Team_AddNeeded($l_s_Mission, $l_s_Need, $l_i_Slots)
        Team_AddHenchmen($l_s_Mission, $l_s_Hench)
        Return True
    EndIf

    ; Missing required heroes replace the last hero if full, keeping the team's build for them if it has one
    If $l_s_Need <> "" Then
        For $l_s_ID In StringSplit($l_s_Need, "|", 2)
            Local $l_i_Need = Number($l_s_ID)
            If $l_i_Need <= 0 Or _ArraySearch($l_a_Heroes, $l_i_Need) >= 0 Then ContinueLoop
            Local $l_s_NeedBuild = "", $l_s_NeedBehav = ""
            For $l_i_Slot = 1 To $TEAM_HEROES
                If $l_a_Team[$l_i_Slot][0] <> $l_i_Need Then ContinueLoop
                $l_s_NeedBuild = $l_a_Team[$l_i_Slot][1]
                $l_s_NeedBehav = $l_a_TeamBehav[$l_i_Slot]
            Next
            If UBound($l_a_Heroes) >= $l_i_Slots Then
                For $l_i_Idx = UBound($l_a_Heroes) - 1 To 0 Step -1
                    If Not StringInStr("|" & $l_s_Need & "|", "|" & $l_a_Heroes[$l_i_Idx] & "|") Then
                        Msn_Log($l_s_Mission & " needs " & Team_HeroName($l_i_Need) & " — taking them in place of " & Team_HeroName($l_a_Heroes[$l_i_Idx]) & ".")
                        $l_a_Heroes[$l_i_Idx] = $l_i_Need
                        $l_a_Builds[$l_i_Idx] = $l_s_NeedBuild
                        $l_a_Behavs[$l_i_Idx] = $l_s_NeedBehav
                        ExitLoop
                    EndIf
                Next
            Else
                Msn_Log($l_s_Mission & " needs " & Team_HeroName($l_i_Need) & " — adding them.")
                _ArrayAdd($l_a_Heroes, $l_i_Need)
                _ArrayAdd($l_a_Builds, $l_s_NeedBuild)
                _ArrayAdd($l_a_Behavs, $l_s_NeedBehav)
            EndIf
        Next
    EndIf

    If Not Team_LoadPlayerBuild($l_a_Team[0][1], $l_i_Dungeon) And $l_i_Dungeon >= 0 Then
        Msn_Log($g_a_DgTeamDungeons[$l_i_Dungeon][0] & "'s scripts fail on any other bar — not going in.")
        Return False
    EndIf
    Team_UseWeaponSet($l_a_Team[0][0])
    If $l_i_Dungeon >= 0 And Not Team_IsSaved($a_s_Char, $a_s_What) Then
        Msn_Log("Team: the recommended one for " & $g_a_DgTeamDungeons[$l_i_Dungeon][0] & ".")
    Else
        Msn_Log("Team: " & ($l_s_Use = $a_s_What ? "the one saved for " & StringRegExpReplace($a_s_What, "^\w+: ", "") : "the " & $a_i_Size & "-player default") & ".")
    EndIf

    ; Same heroes in order: keep them (builds still reload, they may have been edited)
    Local $l_b_Same = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize") = UBound($l_a_Heroes)
    For $l_i_Idx = 0 To UBound($l_a_Heroes) - 1
        If Not $l_b_Same Then ExitLoop
        If Party_GetMyPartyHeroInfo($l_i_Idx + 1, "HeroID") <> $l_a_Heroes[$l_i_Idx] Then $l_b_Same = False
    Next
    If Not $l_b_Same Then
        Party_KickAllHeroes()
        $g_b_TeamChanged = True
        Sleep(1000)
        For $l_i_Idx = 0 To UBound($l_a_Heroes) - 1
            If Msn_ShouldStop() Then Return False
            Party_AddHero($l_a_Heroes[$l_i_Idx])
            Sleep(500)
        Next
        ; All heroes joined before loading builds
        Local $l_h_Join = TimerInit()
        While Party_GetMyPartyInfo("ArrayHeroPartyMemberSize") < UBound($l_a_Heroes) And TimerDiff($l_h_Join) < 10000
            Sleep(250)
        WEnd
        Sleep(1000)
    EndIf

    Local $l_i_InParty = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
    Local $l_a_Loaded[0][2] ; [hero number, build] of those loaded, to wait on
    For $l_i_Idx = 0 To UBound($l_a_Heroes) - 1
        Local $l_i_Number = 0
        For $l_i_P = 1 To $l_i_InParty
            If Party_GetMyPartyHeroInfo($l_i_P, "HeroID") = $l_a_Heroes[$l_i_Idx] Then $l_i_Number = $l_i_P
        Next
        If $l_i_Number = 0 Then
            Msn_Log(Team_HeroName($l_a_Heroes[$l_i_Idx]) & " didn't join the party (not unlocked on this account?).")
            ContinueLoop
        EndIf
        ; A behaviour change counts as a party change, like a build
        Local $l_i_Behav = Team_BehaviourNumber($l_a_Behavs[$l_i_Idx])
        If $l_i_Behav >= 0 And Party_GetHeroFlagInfo($l_i_Number, "Behavior") <> $l_i_Behav Then
            If Team_SetBehaviour($l_i_Number, $l_i_Behav) Then
                Msn_Log(Team_HeroName($l_a_Heroes[$l_i_Idx]) & " set to " & $l_a_Behavs[$l_i_Idx] & ".")
            Else
                Msn_Log("Couldn't set " & Team_HeroName($l_a_Heroes[$l_i_Idx]) & " to " & $l_a_Behavs[$l_i_Idx] & ".")
            EndIf
            $g_b_TeamChanged = True
        EndIf
        If $l_a_Builds[$l_i_Idx] = "" Then ContinueLoop
        If Attribute_LoadSkillTemplate($l_a_Builds[$l_i_Idx], $l_i_Number) Then
            Msn_Log("Loaded " & Team_HeroName($l_a_Heroes[$l_i_Idx]) & "'s build.")
            $g_b_TeamChanged = True
            Utils_ArrayAdd2D($l_a_Loaded, $l_i_Number, $l_a_Builds[$l_i_Idx])
        Else
            Msn_Log("Couldn't load " & Team_HeroName($l_a_Heroes[$l_i_Idx]) & "'s build (" & $l_a_Builds[$l_i_Idx] & ") — wrong profession, or a skill not unlocked?")
        EndIf
        Sleep(500)
    Next
    Team_AddHenchmen($l_s_Mission, $l_s_Hench)
    ; Shiro runner: hero skills off except signets, here before travelling in (done in the outpost the mission won't start)
    If $g_b_TeamShiroRunner Then
        Msn_Log("Shiro runner: the heroes' skills off but their signets.")
        Msn_IsQuietHeroes()
    EndIf
    Team_WaitBuilds($l_a_Loaded)
    Return True
EndFunc

; Team tab "Load into party": puts $a_a_Team (Team_Get layout) into the party as is, in row order. Outpost only.
; True if every hero joined.
Func Team_LoadRows(Const ByRef $a_a_Team, Const ByRef $a_a_Behav)
    $g_b_TeamChanged = False
    Team_DropHenchmen("", False)
    Local $l_a_Heroes[0], $l_a_Builds[0], $l_a_Behavs[0]
    For $l_i_Slot = 1 To $TEAM_HEROES
        If $a_a_Team[$l_i_Slot][0] <= 0 Then ContinueLoop
        _ArrayAdd($l_a_Heroes, $a_a_Team[$l_i_Slot][0])
        _ArrayAdd($l_a_Builds, $a_a_Team[$l_i_Slot][1])
        _ArrayAdd($l_a_Behavs, $a_a_Behav[$l_i_Slot])
    Next
    If StringStripWS($a_a_Team[0][1], 3) <> "" Then Team_LoadPlayerBuild($a_a_Team[0][1])
    Team_UseWeaponSet($a_a_Team[0][0])
    Local $l_b_Same = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize") = UBound($l_a_Heroes)
    For $l_i_Idx = 0 To UBound($l_a_Heroes) - 1
        If Not $l_b_Same Then ExitLoop
        If Party_GetMyPartyHeroInfo($l_i_Idx + 1, "HeroID") <> $l_a_Heroes[$l_i_Idx] Then $l_b_Same = False
    Next
    If Not $l_b_Same Then
        Party_KickAllHeroes()
        Sleep(1000)
        For $l_i_Idx = 0 To UBound($l_a_Heroes) - 1
            Party_AddHero($l_a_Heroes[$l_i_Idx])
            Sleep(500)
        Next
        Local $l_h_Join = TimerInit()
        While Party_GetMyPartyInfo("ArrayHeroPartyMemberSize") < UBound($l_a_Heroes) And TimerDiff($l_h_Join) < 10000
            Sleep(250)
        WEnd
        Sleep(1000)
    EndIf
    Local $l_i_InParty = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
    Local $l_a_Loaded[0][2], $l_i_Missing = 0
    For $l_i_Idx = 0 To UBound($l_a_Heroes) - 1
        Local $l_i_Number = 0
        For $l_i_P = 1 To $l_i_InParty
            If Party_GetMyPartyHeroInfo($l_i_P, "HeroID") = $l_a_Heroes[$l_i_Idx] Then $l_i_Number = $l_i_P
        Next
        If $l_i_Number = 0 Then
            Msn_Log(Team_HeroName($l_a_Heroes[$l_i_Idx]) & " didn't join the party (not unlocked, or no room in this outpost's party?).")
            $l_i_Missing += 1
            ContinueLoop
        EndIf
        If Not Team_SetBehaviour($l_i_Number, Team_BehaviourNumber($l_a_Behavs[$l_i_Idx])) Then _
                Msn_Log("Couldn't set " & Team_HeroName($l_a_Heroes[$l_i_Idx]) & " to " & $l_a_Behavs[$l_i_Idx] & ".")
        If $l_a_Builds[$l_i_Idx] = "" Then ContinueLoop
        If Attribute_LoadSkillTemplate($l_a_Builds[$l_i_Idx], $l_i_Number) Then
            Utils_ArrayAdd2D($l_a_Loaded, $l_i_Number, $l_a_Builds[$l_i_Idx])
        Else
            Msn_Log("Couldn't load " & Team_HeroName($l_a_Heroes[$l_i_Idx]) & "'s build (" & $l_a_Builds[$l_i_Idx] & ") — wrong profession, or a skill not unlocked?")
        EndIf
        Sleep(500)
    Next
    Team_WaitBuilds($l_a_Loaded)
    Return $l_i_Missing = 0
EndFunc

; ---- henchmen (Msn_Henchmen: a mission's, by model) ----

Func Team_HasHenchman($a_i_Model)
    For $l_i_H = 1 To Party_GetMyPartyInfo("ArrayHenchmanPartyMemberSize")
        If Agent_GetAgentInfo(Party_GetMyPartyHenchmanInfo($l_i_H, "AgentID"), "PlayerNumber") = $a_i_Model Then Return True
    Next
    Return False
EndFunc

; Kicks henchmen not in $a_s_Want ("model|model"); $a_b_OnlyOurs: only mission henchmen
Func Team_DropHenchmen($a_s_Want, $a_b_OnlyOurs)
    For $l_i_H = Party_GetMyPartyInfo("ArrayHenchmanPartyMemberSize") To 1 Step -1
        Local $l_i_Agent = Party_GetMyPartyHenchmanInfo($l_i_H, "AgentID")
        Local $l_i_Model = Agent_GetAgentInfo($l_i_Agent, "PlayerNumber")
        If StringInStr("|" & $a_s_Want & "|", "|" & $l_i_Model & "|") Then ContinueLoop
        If $a_b_OnlyOurs And Msn_HenchmanName($l_i_Model) = "henchman " & $l_i_Model Then ContinueLoop
        Msn_Log("Henchman " & Msn_HenchmanName($l_i_Model) & " leaves the party.")
        Party_KickNpc($l_i_Agent)
        $g_b_TeamChanged = True
        Sleep(1000)
    Next
EndFunc

; Party slots henchmen will take (present plus still to invite)
Func Team_HenchmenPlaces($a_s_Want)
    Local $l_i_Places = Party_GetMyPartyInfo("ArrayHenchmanPartyMemberSize")
    If $a_s_Want = "" Then Return $l_i_Places
    For $l_s_Model In StringSplit($a_s_Want, "|", 2)
        If Not Team_HasHenchman(Number($l_s_Model)) Then $l_i_Places += 1
    Next
    Return $l_i_Places
EndFunc

; Invites missing mission henchmen from the outpost (5 s each to join)
Func Team_AddHenchmen($a_s_Mission, $a_s_Want)
    If $a_s_Want = "" Then Return
    For $l_s_Model In StringSplit($a_s_Want, "|", 2)
        Local $l_i_Model = Number($l_s_Model)
        If Team_HasHenchman($l_i_Model) Then ContinueLoop
        Local $l_i_Agent = Msn_LivingModel($l_i_Model)
        If $l_i_Agent = 0 Then
            Msn_Log($a_s_Mission & " takes " & Msn_HenchmanName($l_i_Model) & " along, but they aren't in this outpost — going without.")
            ContinueLoop
        EndIf
        Msn_Log($a_s_Mission & " takes henchman " & Msn_HenchmanName($l_i_Model) & " along — inviting them.")
        Party_AddNpc($l_i_Agent)
        $g_b_TeamChanged = True
        Local $l_h_Join = TimerInit()
        While Not Team_HasHenchman($l_i_Model) And TimerDiff($l_h_Join) < 5000
            Sleep(250)
        WEnd
        If Not Team_HasHenchman($l_i_Model) Then Msn_Log(Msn_HenchmanName($l_i_Model) & " didn't join the party (is it full?).")
    Next
EndFunc

; Entering right after loading builds gives 007: wait until each shows on its hero's bar (15 s max), then 3 s more
; for attributes.
Func Team_WaitBuilds(Const ByRef $a_a_Loaded)
    If UBound($a_a_Loaded) = 0 Then Return
    Local $l_h_Wait = TimerInit(), $l_b_All = False
    While Not $l_b_All And TimerDiff($l_h_Wait) < 15000
        Sleep(500)
        $l_b_All = True
        For $l_i_Idx = 0 To UBound($a_a_Loaded) - 1
            If Not Team_BarIs($a_a_Loaded[$l_i_Idx][0], $a_a_Loaded[$l_i_Idx][1]) Then
                $l_b_All = False
                ExitLoop
            EndIf
        Next
    WEnd
    Msn_Log($l_b_All ? "Builds in place after " & Round(TimerDiff($l_h_Wait) / 1000, 1) & " s — letting them settle." : _
            "Not every build showed on its hero's bar after 15 s — letting them settle and going on.")
    Sleep(3000)
EndFunc

; Hero's bar matches the build's 8 skills, in order
Func Team_BarIs($a_i_Number, $a_s_Build)
    Local $l_a_Skills = Team_TemplateSkills($a_s_Build)
    If Not IsArray($l_a_Skills) Then Return True ; not readable: nothing to wait on
    For $l_i_Slot = 1 To 8
        If Skill_GetSkillbarInfo($l_i_Slot, "SkillID", $a_i_Number) <> $l_a_Skills[$l_i_Slot - 1] Then Return False
    Next
    Return True
EndFunc

; A build code's 8 skill ids, 0 if invalid
Func Team_TemplateSkills($a_s_Build)
    Local $l_s_Bits = ""
    For $l_s_Char In StringSplit(StringStripWS($a_s_Build, 8), "", 2)
        Local $l_s_Six = Utils_Base64ToBin64($l_s_Char)
        If @error Then Return 0
        $l_s_Bits &= $l_s_Six
    Next
    If Utils_Bin64ToDec(StringLeft($l_s_Bits, 4)) <> 14 Then Return 0
    Local $l_i_Pos = 9
    Local $l_i_ProfBits = Utils_Bin64ToDec(StringMid($l_s_Bits, $l_i_Pos, 2)) * 2 + 4
    $l_i_Pos += 2 + 2 * $l_i_ProfBits
    Local $l_i_Attrs = Utils_Bin64ToDec(StringMid($l_s_Bits, $l_i_Pos, 4))
    Local $l_i_AttrBits = Utils_Bin64ToDec(StringMid($l_s_Bits, $l_i_Pos + 4, 4)) + 4
    $l_i_Pos += 8 + $l_i_Attrs * ($l_i_AttrBits + 4)
    Local $l_i_SkillBits = Utils_Bin64ToDec(StringMid($l_s_Bits, $l_i_Pos, 4)) + 8
    $l_i_Pos += 4
    Local $l_a_Skills[8]
    For $l_i_Idx = 0 To 7
        $l_a_Skills[$l_i_Idx] = Utils_Bin64ToDec(StringMid($l_s_Bits, $l_i_Pos, $l_i_SkillBits))
        $l_i_Pos += $l_i_SkillBits
    Next
    Return $l_a_Skills
EndFunc

; Adds required heroes ("id|id") to the party as is; when full, replaces the last non-required hero
Func Team_AddNeeded($a_s_Mission, $a_s_Need, $a_i_Slots)
    If $a_s_Need = "" Then Return
    For $l_s_ID In StringSplit($a_s_Need, "|", 2)
        Local $l_i_Need = Number($l_s_ID)
        If $l_i_Need <= 0 Then ContinueLoop
        Local $l_i_InParty = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
        Local $l_b_Have = False
        For $l_i_P = 1 To $l_i_InParty
            If Party_GetMyPartyHeroInfo($l_i_P, "HeroID") = $l_i_Need Then $l_b_Have = True
        Next
        If $l_b_Have Then ContinueLoop
        If $l_i_InParty >= $a_i_Slots Then
            For $l_i_P = $l_i_InParty To 1 Step -1
                Local $l_i_Hero = Party_GetMyPartyHeroInfo($l_i_P, "HeroID")
                If StringInStr("|" & $a_s_Need & "|", "|" & $l_i_Hero & "|") Then ContinueLoop
                Msn_Log($a_s_Mission & " needs " & Team_HeroName($l_i_Need) & " — taking them in place of " & Team_HeroName($l_i_Hero) & ".")
                Party_KickHero($l_i_Hero)
                $g_b_TeamChanged = True
                Sleep(1000)
                ExitLoop
            Next
        Else
            Msn_Log($a_s_Mission & " needs " & Team_HeroName($l_i_Need) & " — adding them.")
        EndIf
        Party_AddHero($l_i_Need)
        $g_b_TeamChanged = True
        Sleep(1000)
    Next
EndFunc

; Our profession ("Primary"/"Secondary"), 1..10, 0 if unreadable. Agent first, then the party list (keyed by -2:
; MyID reads nothing in outposts); retried up to $a_i_WaitMs as neither may be ready right after a map change.
Func Team_MyProfession($a_s_Which = "Primary", $a_i_WaitMs = 5000)
    Local $l_h_Wait = TimerInit()
    While 1
        Local $l_i_Prof = Agent_GetAgentInfo(-2, $a_s_Which)
        If $l_i_Prof >= 1 And $l_i_Prof <= 10 Then Return $l_i_Prof
        $l_i_Prof = Party_GetPartyProfessionInfo(-2, $a_s_Which)
        If $l_i_Prof >= 1 And $l_i_Prof <= 10 Then Return $l_i_Prof
        If TimerDiff($l_h_Wait) >= $a_i_WaitMs Then Return 0
        Sleep(250)
    WEnd
EndFunc

; Loads the player build ("" keeps the bar; named builds resolve per profession). False only when a dungeon build
; fails to load: its scripts need it.
Func Team_LoadPlayerBuild($a_s_Build, $a_i_Dungeon = -1)
    $a_s_Build = StringStripWS($a_s_Build, 3)
    If $a_s_Build = "" Then Return True
    Local $l_s_What = "your build"
    If $a_s_Build = $TEAM_RECOMMENDED Then
        If $a_i_Dungeon < 0 Then
            Msn_Log("""" & $TEAM_RECOMMENDED & """ is only for a dungeon's team — keeping your bar.")
            Return True
        EndIf
        Local $l_i_Primary = Team_MyProfession()
        If $l_i_Primary < 1 Or $l_i_Primary > 10 Then
            Msn_Log("Couldn't read your profession for the recommended " & $g_a_DgTeamDungeons[$a_i_Dungeon][0] & " build.")
            Return False
        EndIf
        $a_s_Build = $g_a_DgTeamPlayer[$a_i_Dungeon][$l_i_Primary]
        $l_s_What = "the recommended " & $g_a_DgTeamDungeons[$a_i_Dungeon][0] & " build for your " & $g_a_MsnProfessionNames[$l_i_Primary]
    ElseIf $a_s_Build = $TEAM_SNIPER Then
        Local $l_i_Prof = Team_MyProfession()
        If $l_i_Prof < 1 Or $l_i_Prof > 10 Then
            Msn_Log("Couldn't read your profession for the Sniper build — keeping your bar.")
            Return True
        EndIf
        $a_s_Build = $g_a_MsnAuguryTemplates[$l_i_Prof]
        $l_s_What = "the Ebon Vanguard Sniper build for your " & $g_a_MsnProfessionNames[$l_i_Prof]
    ElseIf $a_s_Build = $TEAM_SPIRITS Then
        Local $l_i_Main = Team_MyProfession()
        If $l_i_Main < 1 Or $l_i_Main > 10 Then
            Msn_Log("Couldn't read your profession for the Signet of Spirits build — keeping your bar.")
            Return True
        EndIf
        $a_s_Build = Team_SpiritsBuild($l_i_Main, Team_MyProfession("Secondary", 0))
        $l_s_What = "the Signet of Spirits build for your " & $g_a_MsnProfessionNames[$l_i_Main]
    ElseIf $a_s_Build = $TEAM_SHIRO_RUNNER Then
        Local $l_i_Runner = Team_MyProfession()
        If $l_i_Runner < 1 Or $l_i_Runner > 10 Then
            Msn_Log("Couldn't read your profession for the Shiro runner build — keeping your bar.")
            Return True
        EndIf
        $a_s_Build = $g_a_MsnIsRunnerTemplates[$l_i_Runner]
        If $a_s_Build = "" Then
            Msn_Log("There's no Shiro runner build for your " & $g_a_MsnProfessionNames[$l_i_Runner] & " — keeping your bar.")
            Return True
        EndIf
        $l_s_What = "the Shiro runner build for your " & $g_a_MsnProfessionNames[$l_i_Runner]
    ElseIf $a_s_Build = $TEAM_CELESTIAL Then
        If Team_MyProfession() <> 6 Then
            Msn_Log("The Celestial Storm build is for an Elementalist — keeping your bar.")
            Return True
        EndIf
        $a_s_Build = $MSN_IS_CELESTIAL_BUILD
        $l_s_What = "the Celestial Storm build (E/Me)"
    EndIf
    If Attribute_LoadSkillTemplate($a_s_Build) Then
        Msn_Log("Loaded " & $l_s_What & ".")
        $g_b_TeamChanged = True
        Sleep(1000)
    Else
        Msn_Log("Couldn't load " & $l_s_What & " (" & $a_s_Build & ") — wrong profession, or a skill not unlocked?" & ($a_i_Dungeon >= 0 ? "" : " Keeping your bar."))
        If $a_i_Dungeon >= 0 Then Return False
    EndIf
    Return True
EndFunc

; Tihark Orchard's solo build (based on OggiAyiMdNVO9N94EtBNxMRDCA: 12 Communing, 12 Channeling). Uses no primary
; skills, so it goes on our primary with Rt secondary; a Ritualist keeps its secondary (Ranger if none).
; $g_a_TeamSpiritsSkills is declared in Missions.au3.
Func Team_SpiritsBuild($a_i_Primary, $a_i_Secondary)
    Local $l_a_Attrs[2][2] = [[$GC_I_ATTRIBUTE_COMMUNING, 12], [$GC_I_ATTRIBUTE_CHANNELING_MAGIC, 12]]
    Local $l_i_Second = 8
    If $a_i_Primary = 8 Then $l_i_Second = ($a_i_Secondary >= 1 And $a_i_Secondary <= 10 And $a_i_Secondary <> 8) ? $a_i_Secondary : 2
    Return Team_EncodeTemplate($a_i_Primary, $l_i_Second, $l_a_Attrs, $g_a_TeamSpiritsSkills)
EndFunc

; Switches to weapon set 1..4 (0: as is) via the key action, verified by the items in hand
Func Team_UseWeaponSet($a_i_Set)
    $a_i_Set = Number($a_i_Set)
    If $a_i_Set < 1 Or $a_i_Set > 4 Then Return
    Local $l_i_Weapon = Number(Item_GetInventoryInfo("WeaponSet" & ($a_i_Set - 1) & "WeaponItemID"))
    Local $l_i_Offhand = Number(Item_GetInventoryInfo("WeaponSet" & ($a_i_Set - 1) & "OffhandItemID"))
    If $l_i_Weapon = 0 And $l_i_Offhand = 0 Then
        Msn_Log("Weapon set " & $a_i_Set & " is empty — keeping the weapons in hand.")
        Return
    EndIf
    If Team_HoldingSet($l_i_Weapon, $l_i_Offhand) Then Return
    Local $l_i_Active = Item_GetInventoryInfo("ActiveWeaponSet")
    Local $l_h_Wait = TimerInit()
    Do
        Core_PerformAction($GC_I_CONTROL_INVENTORY_ACTIVATE_WEAPON_SET_1 + $a_i_Set - 1, $GC_I_CONTROL_TYPE_ACTIVATE)
        Sleep(250)
        If Team_HoldingSet($l_i_Weapon, $l_i_Offhand) Then
            Msn_Log("Switched to weapon set " & $a_i_Set & ".")
            Return
        EndIf
    Until TimerDiff($l_h_Wait) > 3000
    ; In-hand items can read 0 on some clients though the switch works: don't warn then
    If Agent_GetAgentInfo(-2, "WeaponItemId") = 0 And Agent_GetAgentInfo(-2, "OffhandItemId") = 0 Then
        Msn_Log("Switched to weapon set " & $a_i_Set & " (sent; the weapon in hand can't be read to confirm it).")
        Return
    EndIf
    Msn_Log("Couldn't see weapon set " & $a_i_Set & " in hand — going in as it is. (Set " & $a_i_Set & ": weapon " & $l_i_Weapon & _
            ", off-hand " & $l_i_Offhand & "; in hand: " & Agent_GetAgentInfo(-2, "WeaponItemId") & ", " & Agent_GetAgentInfo(-2, "OffhandItemId") & _
            "; active set " & $l_i_Active & " before, " & Item_GetInventoryInfo("ActiveWeaponSet") & " after.)")
EndFunc

; The agent stores in-hand item ids as 16-bit, so compare the low 16 bits
Func Team_HoldingSet($a_i_Weapon, $a_i_Offhand)
    Return BitAND(Agent_GetAgentInfo(-2, "WeaponItemId"), 0xFFFF) = BitAND($a_i_Weapon, 0xFFFF) And _
            BitAND(Agent_GetAgentInfo(-2, "OffhandItemId"), 0xFFFF) = BitAND($a_i_Offhand, 0xFFFF)
EndFunc

; ---- dungeon teams (DungeonTeams.au3) ----

; $g_a_DgTeamDungeons row for a "Bounty: <boss>" or "Dungeon: <dungeon>"; -1 otherwise
Func Team_DungeonOf($a_s_What)
    Local $l_i_Col = -1
    If StringLeft($a_s_What, 8) = "Bounty: " Then $l_i_Col = 1
    If StringLeft($a_s_What, 9) = "Dungeon: " Then $l_i_Col = 0
    If $l_i_Col < 0 Then Return -1
    Local $l_s_Name = StringTrimLeft($a_s_What, $l_i_Col = 1 ? 8 : 9)
    For $l_i_Row = 0 To UBound($g_a_DgTeamDungeons) - 1
        If $g_a_DgTeamDungeons[$l_i_Row][$l_i_Col] = $l_s_Name Then Return $l_i_Row
    Next
    Return -1
EndFunc

; Hero in Razah's slot (7) for dungeon teams
Func Team_RazahStandIn($a_s_Char)
    Local $l_i_Hero = Team_HeroID(IniRead($g_s_TeamIni, Team_Section($a_s_Char, $TEAM_DUNGEONS), "RazahStandIn", ""))
    Return $l_i_Hero > 0 ? $l_i_Hero : $GC_I_HERO_ID_RAZAH
EndFunc

Func Team_SetRazahStandIn($a_s_Char, $a_i_Hero)
    IniWrite($g_s_TeamIni, Team_Section($a_s_Char, $TEAM_DUNGEONS), "RazahStandIn", Team_HeroName($a_i_Hero))
EndFunc

; The dungeon's recommended team, with the Razah stand-in
Func Team_DungeonTeam($a_s_Char, $a_i_Dungeon)
    Local $l_a_Team[$TEAM_HEROES + 1][2]
    $l_a_Team[0][1] = $TEAM_RECOMMENDED
    For $l_i_Slot = 1 To $TEAM_HEROES
        $l_a_Team[$l_i_Slot][0] = $g_a_DgTeamHeroes[$a_i_Dungeon][$l_i_Slot - 1]
        If $l_a_Team[$l_i_Slot][0] = $GC_I_HERO_ID_RAZAH Then $l_a_Team[$l_i_Slot][0] = Team_RazahStandIn($a_s_Char)
        $l_a_Team[$l_i_Slot][1] = $g_a_DgTeamBuilds[$a_i_Dungeon][$l_i_Slot - 1]
    Next
    Return $l_a_Team
EndFunc

; Notes box text for an EotN dungeon (Notes.au3 markup): weapon set 4 staff, the player build's skills ($a_i_Primary
; 0: unknown), hero order. Dungeons 4 and 6 switch to the staff to drop the Powder Keg.
Func Team_DungeonNote($a_i_Dungeon, $a_s_Char, $a_i_Primary)
    Local $l_s_Keg = ($a_i_Dungeon = 4 Or $a_i_Dungeon = 6) ? " The bot switches to it to drop the Powder Keg." : ""
    Local $l_s_Note = "{red}**Weapon set 4: a staff.**{/} Any staff will do; the scripts' author uses a high-energy staff." & $l_s_Keg & "\n"
    $l_s_Note &= "**Your build:** the bot loads the dungeon's recommended build for your primary profession itself."
    If $a_i_Primary >= 1 And $a_i_Primary <= 10 Then
        Local $l_s_Build = $g_a_DgTeamPlayer[$a_i_Dungeon][$a_i_Primary], $l_s_Skills = ""
        Local $l_a_Skills = Team_TemplateSkills($l_s_Build)
        If IsArray($l_a_Skills) Then
            For $l_i_Slot = 0 To 7
                Local $l_i_Skill = $l_a_Skills[$l_i_Slot]
                If $l_i_Skill <= 0 Then ContinueLoop
                Local $l_s_Name = ($l_i_Skill < $GC_I_SKILL_DATA_ROWS And $GC_AMX2_SKILL_DATA[$l_i_Skill][0] = $l_i_Skill) ? $GC_AMX2_SKILL_DATA[$l_i_Skill][1] : "skill " & $l_i_Skill
                $l_s_Skills &= ($l_s_Skills = "" ? "" : ", ") & $l_s_Name
            Next
        EndIf
        $l_s_Note &= " For your " & $g_a_MsnProfessionNames[$a_i_Primary] & ": " & ($l_s_Skills = "" ? $l_s_Build : $l_s_Skills) & "."
    Else
        $l_s_Note &= " Attach to the character to see its skills here."
    EndIf
    $l_s_Note &= "\n**Heroes, in this order:** "
    For $l_i_Slot = 1 To $TEAM_HEROES
        Local $l_i_Hero = $g_a_DgTeamHeroes[$a_i_Dungeon][$l_i_Slot - 1]
        If $l_i_Hero = $GC_I_HERO_ID_RAZAH And $a_s_Char <> "" Then $l_i_Hero = Team_RazahStandIn($a_s_Char)
        $l_s_Note &= ($l_i_Slot = 1 ? "" : ", ") & $l_i_Slot & " " & Team_HeroName($l_i_Hero)
    Next
    Return $l_s_Note & " (hero 7 a Mesmer: Razah, or a Mesmer mercenary picked on the Team tab)."
EndFunc

; Team matches the dungeon's recommended heroes, order and builds (any hero in Razah's slot) and player build
Func Team_IsDungeonTeam(Const ByRef $a_a_Team, $a_i_Dungeon)
    If $a_a_Team[0][1] <> $TEAM_RECOMMENDED Then
        Local $l_b_Known = False
        For $l_i_Prof = 1 To 10
            If $a_a_Team[0][1] = $g_a_DgTeamPlayer[$a_i_Dungeon][$l_i_Prof] Then $l_b_Known = True
        Next
        If Not $l_b_Known Then Return False
    EndIf
    For $l_i_Slot = 1 To $TEAM_HEROES
        Local $l_i_Hero = $g_a_DgTeamHeroes[$a_i_Dungeon][$l_i_Slot - 1]
        If $a_a_Team[$l_i_Slot][0] <> $l_i_Hero And $l_i_Hero <> $GC_I_HERO_ID_RAZAH Then Return False
        If $a_a_Team[$l_i_Slot][0] <= 0 Then Return False
        If StringStripWS($a_a_Team[$l_i_Slot][1], 3) <> $g_a_DgTeamBuilds[$a_i_Dungeon][$l_i_Slot - 1] Then Return False
    Next
    Return True
EndFunc

; Accounts in the party (Multibox: the leader plus its followers, counting ones still on their way), at least 1
Func Team_Players()
    Local $l_i_N = Party_GetPartyContextInfo("PlayerCount")
    If $g_s_TeamPlayersHook <> "" Then
        Local $l_i_Due = Call($g_s_TeamPlayersHook)
        If $l_i_Due > $l_i_N Then $l_i_N = $l_i_Due
    EndIf
    Return ($l_i_N < 1 ? 1 : $l_i_N)
EndFunc
