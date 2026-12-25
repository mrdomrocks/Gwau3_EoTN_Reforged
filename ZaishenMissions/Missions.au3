#include-once
; Mission scripts shared by Zaishen and LegendaryGuardian (both include the Zaishen\Vanquish engine).
; Host bot supplies: Msn_Log, Msn_ShouldStop, Msn_NowAttempt($n, $of), Msn_ApplyEngineOptions, Msn_Attached,
; Msn_SetPaused, Msn_PrepareParty($mission) (False: skip); and sets $g_b_MsnHardMode, $g_i_MsnAttempts (0: mission's
; own), $g_s_TeamIni.
Global $g_b_MsnHardMode = True
Global $g_i_MsnAttempts = 0
; Reconnect carry-on (Msn_CarryOn): missions with numbered steps, the resumed mission/step, join-nearest flag
Global Const $g_s_MsnCarriesOn = "|Nahpui Quarter|Abaddon's Mouth|Augury Rock|Grand Court of Sebelkeh|Ice Caves of Sorrow|Raisu Palace|" & _
        "Sunjiang District|Thirsty River|Elona Reach|Blacktide Den|Consulate Docks|Nundu Bay|Pogahn Passage|Unwaking Waters|" & _
        "Imperial Sanctum|Against the Charr|Boreas Seabed|Arborstone|G.O.L.E.M.|Vizunah Square|Gate of Madness|Divinity Coast|" & _
        "Chahbek Village|Venta Cemetery|Abaddon's Gate|Gate of Pain|Tihark Orchard|Kodonur Crossroads|Gate of Desolation|Borlis Pass|" & _
        "Warband of Brothers|Curse of the Nornbear|Finding the Bloodstone|Assault on the Stronghold|A Gate Too Far|Blood Washes Blood|"
Global $g_s_MsnCarryOn = "", $g_i_MsnCarryStep = 0, $g_b_MsnJoinNearest = False
Global $g_i_MsnCinematics = 0 ; mid-mission cinematics skipped (Msn_MissionSkipCinematic)
Global $g_s_MsnMAt = "", $g_s_MsnMFought = "" ; walk target and last logged fight, for the log
Global Const $MSN_M_FIGHT_RANGE = 1200 ; foes nearer than this stop a mission's walk
Global $g_s_MsnFightHook = "" ; a mission's own fight in place of Msn_MissionFight
Global $g_s_MsnFightTick = "" ; a mission's per-turn fight check; True from it ends the fight
Global $g_b_MsnNoLoot = False ; a mission's choice: no loot after fights (an escort the walk to the drops would leave)
Global $g_b_MsnMonkBossFirst = False ; Msn_MonkBoss
Global $g_a_MsnPriorityModels[0] ; foe models set as UAI priority targets
Global $g_b_MsnResScrolls = False ; "Resurrection scrolls in missions" option (Msn_ResScroll)
Global $g_b_MsnResScrollNone = False, $g_h_MsnResScroll = 0, $g_b_MsnConsetNone = False
Global $g_i_MsnBossTried = 0 ; boss the current fight went for first (0: none)
Global $g_i_MsnBossLogged = 0
; A long fight with foes out of reach (no health lost, none attacking or casting) is given up, as in a vanquish;
; those foes (agent ids, "|" between) aren't stopped for again on the walk.
Global $g_b_MsnFightGaveUp = False, $g_s_MsnGaveUpFoes = "|"
Global Const $MSN_MONK = 3
; Heroes fanned out in big fights (Msn_FormFight), per mission
Global $g_b_MsnFormations = False
Global $g_b_MsnFormed = False, $g_b_MsnFormHeld = False, $g_f_MsnFormX = 0, $g_f_MsnFormY = 0
; Formation centred on us rather than a mission's spot: follows us mid-fight
Global $g_b_MsnFormOnUs = False, $g_h_MsnFormFollow = 0
; Off where the mission keeps us behind the heroes itself (Msn_FormFollow, Msn_BackToParty)
Global $g_b_MsnFormFollow = True
; Fight leash (Msn_MissionFightExit): beyond $g_i_MsnLeashR from the spot breaks off (0: none); Msn_MissionStart clears it
Global $g_f_MsnLeashX = 0, $g_f_MsnLeashY = 0, $g_i_MsnLeashR = 0
Global $g_s_MsnPartyBarrier = "" ; Party_LeadBarrier when leading a Multibox party
Global $g_s_MsnPartyResign = ""  ; Party_LeadResign when leading a Multibox party
Global $g_s_MsnPartyQuestLack = ""  ; Party_LeadQuestLacking when leading a Multibox party
Global $g_s_MsnPartyQuestFetch = "" ; Party_LeadQuestFetch when leading a Multibox party
Global $g_s_MsnPartyHold = ""    ; Party_LeadHoldTick when leading a Multibox party: holds for a dropped follower
Global $g_a_MsnFormSpots[1][2] ; hero n's flag in row n - 1 (Msn_FormSet)
; Declared before the mission includes that use them
Global Const $g_a_MsnFormWide[7][2] = [[200.1, 368.03], [270, 472.1], [243.43, 282.86], [180, 126.5], [116.57, 282.86], [159.9, 368.03], [90, 472.1]]
Global Const $g_a_MsnFormNarrow[7][2] = [[200.69, 445.83], [270, 253], [223.86, 227.55], [180, 219.1], [136.14, 227.55], [159.31, 445.83], [90, 253]]
Global Const $MSN_MAP_EMBARK_BEACH = 857
Global Const $MSN_TALK_RANGE = 180 ; close enough that the dialog has opened
Global Const $MSN_TALK_NEAR = 400 ; standing still this near after asking: the dialog opened from there
; Set by Teams.au3: Imperial Sanctum's Shiro-runner team applied; Tihark Orchard's solo spirit build (Team_SpiritsBuild)
Global $g_b_TeamShiroRunner = False
Global Const $g_a_TeamSpiritsSkills[8] = [1239, 1253, 1247, 911, 1745, 1232, 1228, 2100]

#include "Travel.au3"
#include "Update.au3"
#include "AbaddonsMouth.au3"
#include "AuguryRock.au3"
#include "AgainstTheCharr.au3"
#include "BlacktideDen.au3"
#include "DunesOfDespair.au3"
#include "ElonaReach.au3"
#include "GrandCourt.au3"
#include "HellsPrecipice.au3"
#include "IceCaves.au3"
#include "ImperialSanctum.au3"
#include "NahpuiQuarter.au3"
#include "NunduBay.au3"
#include "PogahnPassage.au3"
#include "ChahbekVillage.au3"
#include "ConsulateDocks.au3"
#include "DragonsLair.au3"
#include "RaisuPalace.au3"
#include "RingOfFire.au3"
#include "SanctumCay.au3"
#include "Arborstone.au3"
#include "Golem.au3"
#include "BoreasSeabed.au3"
#include "SunjiangDistrict.au3"
#include "TahnnakaiTemple.au3"
#include "GateOfMadness.au3"
#include "AbaddonsGate.au3"
#include "GateOfPain.au3"
#include "TiharkOrchard.au3"
#include "KodonurCrossroads.au3"
#include "RilohnRefuge.au3"
#include "ModdokCrevice.au3"
#include "DzagonurBastion.au3"
#include "GateOfDesolation.au3"
#include "DashaVestibule.au3"
#include "JokanurDiggings.au3"
#include "MinisterChosEstate.au3"
#include "GatesOfKryta.au3"
#include "FortRanik.au3"
#include "RuinsOfMorah.au3"
#include "GyalaHatchery.au3"
#include "EternalGrove.au3"
#include "ZenDaijun.au3"
#include "DivinityCoast.au3"
#include "BorlisPass.au3"
#include "FrostGate.au3"
#include "IronMines.au3"
#include "ThunderheadKeep.au3"
#include "VentaCemetery.au3"
#include "ThirstyRiver.au3"
#include "UnwakingWaters.au3"
#include "VizunahSquare.au3"
#include "WarbandOfBrothers.au3"
#include "CurseOfTheNornbear.au3"
#include "FindingTheBloodstone.au3"
#include "AssaultOnTheStronghold.au3"
#include "AGateTooFar.au3"
#include "BloodWashesBlood.au3"
#include "ElusiveGolemancer.au3"
#include "ATimeForHeroes.au3"
#include "DAlessioSeaboard.au3"
#include "GreatNorthernWall.au3"
#include "RuinsOfSurmia.au3"
#include "NolaniAcademy.au3"
#include "AuroraGlade.au3"
#include "TheWilds.au3"
#include "RiversideProvince.au3"
#include "ShiverpeaksQuest.au3"
#include "DestructionsDepths.au3"
#include "Teams.au3"

; Runs a mission by its name. True once it's completed.
Global $g_s_MsnRunning = ""
Global $g_i_MsnPartyReady = 0 ; outpost the party was set up for before travelling there (Msn_TravelInto)
Func Msn_RunMission($a_s_Name)
    Global $boolrun
    $g_s_MsnRunning = $a_s_Name
    Msn_ApplyEngineOptions()
    ; An earlier finished vanquish leaves the engine marked finished, which stops its walks and fights at once
    _Vanquisher_ResetZoneRouteState()
    ; The unlock walk in Msn_TravelInto stops at once when it's False (Msn_MissionStart sets it only after entry)
    If Not Msn_ShouldStop() Then $boolrun = True
    _Vanquisher_ShowTitle(Msn_MissionTitle($a_s_Name))
    If Not Msn_InfusionOk($a_s_Name) Then
        Msn_Log($a_s_Name & ": skipped — not infused for Hard Mode.")
        Return False
    EndIf
    If Not Msn_MissionSupported($a_s_Name) Then
        Msn_Log($a_s_Name & ": no mission script yet — skipping.")
        Return False
    EndIf
    Local $l_b_Done = False
    Switch $a_s_Name
        Case "Abaddon's Mouth"
            $l_b_Done = Msn_RunAbaddonsMouth()
        Case "Against the Charr"
            $l_b_Done = Msn_RunAgainstTheCharr()
        Case "Augury Rock"
            $l_b_Done = Msn_RunAuguryRock()
        Case "Blacktide Den"
            $l_b_Done = Msn_RunBlacktideDen()
        Case "Dunes of Despair"
            $l_b_Done = Msn_RunDunesOfDespair()
        Case "Elona Reach"
            $l_b_Done = Msn_RunElonaReach()
        Case "Grand Court of Sebelkeh"
            $l_b_Done = Msn_RunGrandCourt()
        Case "Hell's Precipice"
            $l_b_Done = Msn_RunHellsPrecipice()
        Case "Ice Caves of Sorrow"
            $l_b_Done = Msn_RunIceCaves()
        Case "Imperial Sanctum"
            $l_b_Done = Msn_RunImperialSanctum()
        Case "Raisu Palace"
            $l_b_Done = Msn_RunRaisuPalace()
        Case "Sunjiang District"
            $l_b_Done = Msn_RunSunjiangDistrict()
        Case "Thirsty River"
            $l_b_Done = Msn_RunThirstyRiver()
        Case "Unwaking Waters"
            $l_b_Done = Msn_RunUnwakingWaters()
        Case "Vizunah Square"
            $l_b_Done = Msn_RunVizunahSquare()
        Case "Nahpui Quarter"
            $l_b_Done = Msn_RunNahpuiQuarter()
        Case "The Dragon's Lair"
            $l_b_Done = Msn_RunDragonsLair()
        Case "G.O.L.E.M."
            $l_b_Done = Msn_RunGolem()
        Case "Arborstone"
            $l_b_Done = Msn_RunArborstone()
        Case "Boreas Seabed"
            $l_b_Done = Msn_RunBoreasSeabed()
        Case "Sanctum Cay"
            $l_b_Done = Msn_RunSanctumCay()
        Case "Ring of Fire"
            $l_b_Done = Msn_RunRingOfFire()
        Case "Chahbek Village"
            $l_b_Done = Msn_RunChahbekVillage()
        Case "Consulate Docks"
            $l_b_Done = Msn_RunConsulateDocks()
        Case "Pogahn Passage"
            $l_b_Done = Msn_RunPogahnPassage()
        Case "Nundu Bay"
            $l_b_Done = Msn_RunNunduBay()
        Case "Venta Cemetery"
            $l_b_Done = Msn_RunVentaCemetery()
        Case "Gate of Madness"
            $l_b_Done = Msn_RunGateOfMadness()
        Case "Abaddon's Gate"
            $l_b_Done = Msn_RunAbaddonsGate()
        Case "Gate of Pain"
            $l_b_Done = Msn_RunGateOfPain()
        Case "Tihark Orchard"
            $l_b_Done = Msn_RunTiharkOrchard()
        Case "Kodonur Crossroads"
            $l_b_Done = Msn_RunKodonurCrossroads()
        Case "Moddok Crevice"
            $l_b_Done = Msn_RunModdokCrevice()
        Case "Fort Ranik"
            $l_b_Done = Msn_RunFortRanik()
        Case "Gates of Kryta"
            $l_b_Done = Msn_RunGatesOfKryta()
        Case "Minister Cho's Estate"
            $l_b_Done = Msn_RunMinisterChosEstate()
        Case "Jokanur Diggings"
            $l_b_Done = Msn_RunJokanurDiggings()
        Case "Dasha Vestibule"
            $l_b_Done = Msn_RunDashaVestibule()
        Case "Gate of Desolation"
            $l_b_Done = Msn_RunGateOfDesolation()
        Case "Dzagonur Bastion"
            $l_b_Done = Msn_RunDzagonurBastion()
        Case "Rilohn Refuge"
            $l_b_Done = Msn_RunRilohnRefuge()
        Case "Ruins of Morah"
            $l_b_Done = Msn_RunRuinsOfMorah()
        Case "Gyala Hatchery"
            $l_b_Done = Msn_RunGyalaHatchery()
        Case "The Eternal Grove"
            $l_b_Done = Msn_RunEternalGrove()
        Case "Zen Daijun"
            $l_b_Done = Msn_RunZenDaijun()
        Case "Divinity Coast"
            $l_b_Done = Msn_RunDivinityCoast()
        Case "Borlis Pass"
            $l_b_Done = Msn_RunBorlisPass()
        Case "Tahnnakai Temple"
            $l_b_Done = Msn_RunTahnnakaiTemple()
        Case "Warband of Brothers"
            $l_b_Done = Msn_RunWarbandOfBrothers()
        Case "Curse of the Nornbear"
            $l_b_Done = Msn_RunCurseOfTheNornbear()
        Case "Finding the Bloodstone"
            $l_b_Done = Msn_RunFindingTheBloodstone()
        Case "Assault on the Stronghold"
            $l_b_Done = Msn_RunAssaultOnTheStronghold()
        Case "A Gate Too Far"
            $l_b_Done = Msn_RunAGateTooFar()
        Case "Blood Washes Blood"
            $l_b_Done = Msn_RunBloodWashesBlood()
        Case "The Elusive Golemancer"
            $l_b_Done = Msn_RunElusiveGolemancer()
        Case "A Time for Heroes"
            $l_b_Done = Msn_RunATimeForHeroes()
        Case "D'Alessio Seaboard"
            $l_b_Done = Msn_RunDAlessioSeaboard()
        Case "The Great Northern Wall"
            $l_b_Done = Msn_RunGreatNorthernWall()
        Case "Aurora Glade"
            $l_b_Done = Msn_RunAuroraGlade()
        Case "Ruins of Surmia"
            $l_b_Done = Msn_RunRuinsOfSurmia()
        Case "Nolani Academy"
            $l_b_Done = Msn_RunNolaniAcademy()
        Case "The Wilds"
            $l_b_Done = Msn_RunTheWilds()
        Case "Riverside Province"
            $l_b_Done = Msn_RunRiversideProvince()
        Case "Destruction's Depths"
            $l_b_Done = Msn_RunDestructionsDepths()
        Case "The Frost Gate"
            $l_b_Done = Msn_RunFrostGate()
        Case "Iron Mines of Moladune"
            $l_b_Done = Msn_RunIronMines()
        Case "Thunderhead Keep"
            $l_b_Done = Msn_RunThunderheadKeep()
    EndSwitch
    If $l_b_Done Then Msn_AwaitMissionEnd()
    $g_s_MsnCarryOn = ""
    $g_b_MsnJoinNearest = False
    Return $l_b_Done
EndFunc

; ---- Carrying on after a clean reconnect ----
; Back in the same mission after a crash/disconnect, the run resumes: steps are numbered (Msn_Step) and saved to
; resume.ini (WD_MissionStep); done steps are skipped and the current one restarts, its walk joining the path at the
; nearest point. Interactions check their effect first, so redoing a half-done step is safe.
; Only missions in $g_s_MsnCarriesOn; others are left and started over.

; Whether a mission has numbered steps
Func Msn_CanCarryOn($a_s_Name)
    Return StringInStr($g_s_MsnCarriesOn, "|" & $a_s_Name & "|") > 0
EndFunc

; Called by the bot after a reconnect into an explorable; leaves to start over if the mission can't carry on.
; $a_s_Saved, $a_i_Step: mission and step from resume.ini.
Func Msn_CarryOn($a_s_Name, $a_s_Saved, $a_i_Step)
    $g_s_MsnCarryOn = ""
    $g_b_MsnJoinNearest = False
    If Not Map_GetInstanceInfo("IsExplorable") Then Return
    If Not Msn_CanCarryOn($a_s_Name) Then
        Msn_Log("Back in an explorable area (map " & Map_GetMapID() & ") — " & $a_s_Name & " can't carry on after a reconnect yet, so leaving to start it over.")
        Msn_LeaveMission($MSN_MAP_EMBARK_BEACH)
        Return
    EndIf
    $g_s_MsnCarryOn = $a_s_Name
    $g_i_MsnCarryStep = $a_s_Saved = $a_s_Name ? Number($a_i_Step) : 0
EndFunc

; At the top of a mission's run: True when resuming in its map after a reconnect (skip travel and entry). In another
; explorable it leaves, and the run starts over.
Func Msn_CarryingOn($a_i_Map)
    If $g_s_MsnCarryOn = "" Or $g_s_MsnCarryOn <> $g_s_MsnRunning Then Return False
    If Map_GetMapID() = $a_i_Map And Map_GetInstanceInfo("IsExplorable") Then
        Msn_Log("Back in " & $g_s_MsnRunning & " after the reconnect — carrying on from step " & ($g_i_MsnCarryStep > 0 ? $g_i_MsnCarryStep : 1) & ".")
        Return True
    EndIf
    Msn_Log("Back in map " & Map_GetMapID() & ", not " & $g_s_MsnRunning & "'s — starting it over.")
    $g_s_MsnCarryOn = ""
    If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_MAP_EMBARK_BEACH)
    Return False
EndFunc

; Before numbered step $a_i_Step (from 1): False when it was done before the reconnect
Func Msn_Step($a_i_Step, $a_s_What)
    $g_b_MsnJoinNearest = False
    If $g_s_MsnCarryOn <> "" Then
        If $a_i_Step < $g_i_MsnCarryStep Then
            Msn_Log("Step " & $a_i_Step & " (" & $a_s_What & ") was done before the reconnect.")
            Return False
        EndIf
        Msn_Log("Carrying on with step " & $a_i_Step & ": " & $a_s_What & ".")
        $g_s_MsnCarryOn = ""
        $g_b_MsnJoinNearest = True
    EndIf
    Msn_SaveStep($a_i_Step)
    Return True
EndFunc

; Saves the step to resume.ini when the Watchdog's on (0: at entry)
Func Msn_SaveStep($a_i_Step)
    Call("WD_MissionStep", $g_s_MsnRunning, $a_i_Step)
EndFunc

; The point of $a_a_Path between $a_i_From and $a_i_To that's nearest us
Func Msn_NearestPoint(Const ByRef $a_a_Path, $a_i_From, $a_i_To)
    Local $l_i_Step = $a_i_To >= $a_i_From ? 1 : -1, $l_i_Best = $a_i_From, $l_f_Best = -1
    For $l_i_Idx = $a_i_From To $a_i_To Step $l_i_Step
        Local $l_f_Dist = Agent_GetDistanceToXY($a_a_Path[$l_i_Idx][0], $a_a_Path[$l_i_Idx][1])
        If $l_f_Best < 0 Or $l_f_Dist < $l_f_Best Then
            $l_f_Best = $l_f_Dist
            $l_i_Best = $l_i_Idx
        EndIf
    Next
    Return $l_i_Best
EndFunc

; Waits (up to 2 min, skipping cinematics) until loaded into the outpost after a mission ends: travels or Hard Mode
; sent during the end sequence are dropped or crash the client.
Func Msn_AwaitMissionEnd()
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 120000
        If Game_GetGameInfo("IsCinematic") Then
            Cinematic_SkipCinematic()
            Sleep(1000)
            ContinueLoop
        EndIf
        If Msn_MissionOut() And Agent_GetAgentPtr(-2) <> 0 Then ExitLoop
        Sleep(500)
    WEnd
    If Msn_MissionOut() Then
        Msn_Log("The mission's over — in map " & Map_GetMapID() & " after " & Round(TimerDiff($l_h_Wait) / 1000) & " s.")
        Sleep(2000) ; settled in
    Else
        Msn_Log("Still not out to an outpost 2 min after the mission ended — going on.")
    EndIf
EndFunc

; Out of a finished mission, loaded: in an outpost, or Abaddon's Gate's Throne of Secrets (an explorable)
Func Msn_MissionOut()
    If Map_GetInstanceInfo("IsLoading") Then Return False
    Return Map_GetInstanceInfo("IsOutpost") Or Map_GetMapID() = $MSN_AG_THRONE
EndFunc

; These missions need an infused character in Hard Mode (heroes always are). Armor isn't checked: a once-per-session
; prompt; False on Cancel, no answer in 2 min goes ahead.
Global Const $g_s_MsnNeedInfusion = "|Ice Caves of Sorrow|Iron Mines of Moladune|Thunderhead Keep|Ring of Fire|Abaddon's Mouth|Hell's Precipice|"
Global $g_s_MsnInfusionAsked = "|"
Func Msn_InfusionOk($a_s_Name)
    If Not $g_b_MsnHardMode Or Not StringInStr($g_s_MsnNeedInfusion, "|" & $a_s_Name & "|") Then Return True
    If StringInStr($g_s_MsnInfusionAsked, "|" & $a_s_Name & "|") Then Return True
    $g_s_MsnInfusionAsked &= $a_s_Name & "|"
    ; OK/Cancel, warning icon, on top
    Local $l_i_Answer = MsgBox(1 + 48 + 262144, $a_s_Name & " — Hard Mode", $a_s_Name & " in Hard Mode needs your character infused." & _
            @CRLF & @CRLF & "OK: go ahead (after 2 minutes too)." & @CRLF & "Cancel: skip it.", 120)
    Return $l_i_Answer <> 2
EndFunc

; Goes at a mission before giving up: the host's setting, or the mission's own
Func Msn_Attempts($a_i_Own)
    Return $g_i_MsnAttempts > 0 ? $g_i_MsnAttempts : $a_i_Own
EndFunc

; The title to show in a mission (-1: none). TODO: Deldrimor for the Destroyer missions.
Func Msn_MissionTitle($a_s_Name)
    Switch $a_s_Name
        Case "Grand Court of Sebelkeh", "Gate of Desolation", "Ruins of Morah", "Gate of Pain", "Gate of Madness", "Abaddon's Gate"
            Return $GC_E_TITLEID_LIGHTBRINGER
        Case "Against the Charr", "Warband of Brothers", "Assault on the Stronghold", "The Great Northern Wall", "Fort Ranik", "Ruins of Surmia", "Nolani Academy"
            Return $GC_E_TITLEID_VANGUARD
        ; EotN: the reputation each quest rewards; without one the previous title stays shown
        Case "G.O.L.E.M.", "Finding the Bloodstone", "The Elusive Golemancer"
            Return $GC_E_TITLEID_ASURAN
        Case "Curse of the Nornbear", "Blood Washes Blood", "A Gate Too Far"
            Return $GC_E_TITLEID_NORN
        Case "A Time for Heroes"
            Return $GC_E_TITLEID_DELDRIMOR
    EndSwitch
    Return -1
EndFunc

; Scripted missions: [name, outpost map, required hero ids ("|" between), solo]
Global Const $g_a_MsnScripted[67][4] = [["A Time for Heroes", 652, "", False], ["The Elusive Golemancer", 640, "", False], ["Borlis Pass", 25, "", False], ["Divinity Coast", 16, "", False], ["Zen Daijun", 213, "", False], ["The Eternal Grove", 222, "", False], ["Gyala Hatchery", 224, "", False], ["Venta Cemetery", 421, String($GC_I_HERO_ID_KOSS), False], ["Gate of Madness", 495, "", False], ["Abaddon's Gate", 496, "", False], ["Gate of Pain", 494, String($GC_I_HERO_ID_DUNKORO), False], ["Tihark Orchard", 428, "", True], ["G.O.L.E.M.", 640, "", False], ["Arborstone", 218, "", False], ["Boreas Seabed", 219, "", False], ["Sanctum Cay", 19, "", False], ["Against the Charr", 650, "", False], ["Warband of Brothers", 648, "", False], ["Curse of the Nornbear", 643, "", False], ["Finding the Bloodstone", 638, "", False], ["Assault on the Stronghold", 648, "", False], ["A Gate Too Far", 645, "", False], ["Blood Washes Blood", 643, "", False], ["Ring of Fire", 122, "", False], ["The Dragon's Lair", 120, "", False], ["Chahbek Village", 544, String($GC_I_HERO_ID_KOSS), False], ["Consulate Docks", 493, String($GC_I_HERO_ID_DUNKORO), False], ["Pogahn Passage", 426, String($GC_I_HERO_ID_MARGRID_THE_SLY), False], ["Nundu Bay", 477, String($GC_I_HERO_ID_MELONNI), False], ["Imperial Sanctum", 226, "", False],["Ice Caves of Sorrow", 22, "", False], ["Augury Rock", 38, "", True], ["Raisu Palace", 225, "", False], _
        ["Grand Court of Sebelkeh", 435, String($GC_I_HERO_ID_TAHLKORA), False], ["Blacktide Den", 492, String($GC_I_HERO_ID_TAHLKORA), False], _
        ["Thirsty River", 117, "", False], ["Abaddon's Mouth", 123, "", False], _
        ["Hell's Precipice", 124, "", False], ["Elona Reach", 118, "", False], _
        ["Unwaking Waters", 298, "", False], ["Sunjiang District", 220, "", False], _
        ["Dunes of Despair", 116, "", False], ["Vizunah Square", 292, "", False], _
        ["Nahpui Quarter", 216, "", False], ["Tahnnakai Temple", 217, "", False], _
        ["Kodonur Crossroads", 424, String($GC_I_HERO_ID_ZHED_SHADOWHOOF), False], _
        ["Rilohn Refuge", 425, String($GC_I_HERO_ID_MASTER_OF_WHISPERS), False], _
        ["Moddok Crevice", 427, String($GC_I_HERO_ID_DUNKORO), False], _
        ["Dzagonur Bastion", 433, String($GC_I_HERO_ID_MASTER_OF_WHISPERS), False], _
        ["Gate of Desolation", 478, String($GC_I_HERO_ID_ZHED_SHADOWHOOF), False], _
        ["Dasha Vestibule", 434, String($GC_I_HERO_ID_MARGRID_THE_SLY), False], _
        ["Jokanur Diggings", 491, String($GC_I_HERO_ID_MELONNI), False], _
        ["Minister Cho's Estate", 214, "", False], _
        ["Gates of Kryta", 14, "", False], _
        ["Fort Ranik", 29, "", False], _
        ["D'Alessio Seaboard", 15, "", False], ["The Great Northern Wall", 28, "", False], ["Ruins of Surmia", 30, "", False], ["Nolani Academy", 32, "", False], _
        ["The Wilds", 11, "", False], ["Riverside Province", 73, "", False], ["Aurora Glade", 12, "", False], _
        ["Ruins of Morah", 480, String($GC_I_HERO_ID_GENERAL_MORGAHN), False], _
        ["Destruction's Depths", 642, "", False], ["The Frost Gate", 21, "", False], _
        ["Iron Mines of Moladune", 24, "", False], ["Thunderhead Keep", 23, "", False]]

; Unscripted missions, same layout, so the Team tab can save their teams ahead of time (never run). EotN quests are
; entered in the field: outpost 0 until scripted.
Global Const $g_a_MsnStubs[2][4] = [ _
        ["Bloodstone Fen", 10, "", False], _
        ["Jennur's Horde", 476, String($GC_I_HERO_ID_KOSS), False]]

; Column $a_i_Col of the mission's row ($g_a_MsnScripted, else $g_a_MsnStubs); $a_v_None if in neither
Func Msn_MissionInfo($a_s_Name, $a_i_Col, $a_v_None)
    For $l_i_Idx = 0 To UBound($g_a_MsnScripted) - 1
        If $g_a_MsnScripted[$l_i_Idx][0] = $a_s_Name Then Return $g_a_MsnScripted[$l_i_Idx][$a_i_Col]
    Next
    For $l_i_Idx = 0 To UBound($g_a_MsnStubs) - 1
        If $g_a_MsnStubs[$l_i_Idx][0] = $a_s_Name Then Return $g_a_MsnStubs[$l_i_Idx][$a_i_Col]
    Next
    Return $a_v_None
EndFunc

; The heroes a mission needs in the party (hero ids, "|" between; "" none)
Func Msn_RequiredHeroes($a_s_Name)
    Return Msn_MissionInfo($a_s_Name, 2, "")
EndFunc

; Henchmen a mission invites in place of the last heroes: [mission, model, name]. None: in Imperial Sanctum Shiro
; teleports henchmen, spawning more foes.
Global $g_a_MsnHenchmen[0][3]

; The henchmen a mission takes (models, "|" between; "" none)
Func Msn_Henchmen($a_s_Name)
    Local $l_s_Out = ""
    For $l_i_Idx = 0 To UBound($g_a_MsnHenchmen) - 1
        If $g_a_MsnHenchmen[$l_i_Idx][0] = $a_s_Name Then $l_s_Out &= ($l_s_Out = "" ? "" : "|") & $g_a_MsnHenchmen[$l_i_Idx][1]
    Next
    Return $l_s_Out
EndFunc

Func Msn_HenchmanName($a_i_Model)
    For $l_i_Idx = 0 To UBound($g_a_MsnHenchmen) - 1
        If $g_a_MsnHenchmen[$l_i_Idx][1] = $a_i_Model Then Return $g_a_MsnHenchmen[$l_i_Idx][2]
    Next
    Return "henchman " & $a_i_Model
EndFunc

Func Msn_IsSolo($a_s_Name)
    Return Msn_MissionInfo($a_s_Name, 3, False)
EndFunc

Func Msn_MissionSupported($a_s_Name)
    For $l_i_Idx = 0 To UBound($g_a_MsnScripted) - 1
        If $g_a_MsnScripted[$l_i_Idx][0] = $a_s_Name Then Return True
    Next
    Return False
EndFunc

; Missions whose scripts have been seen finishing live (the GUIs read only this list)
Global Const $g_s_MsnWorking = "|Ice Caves of Sorrow|Raisu Palace|Grand Court of Sebelkeh|Augury Rock|Thirsty River|Abaddon's Mouth|Elona Reach|Blacktide Den|Consulate Docks|Nundu Bay|Pogahn Passage|Nahpui Quarter|Sunjiang District|Unwaking Waters|Imperial Sanctum|Against the Charr|Boreas Seabed|Arborstone|G.O.L.E.M.|Vizunah Square|Gate of Madness|Divinity Coast|Borlis Pass|Chahbek Village|Tihark Orchard|Gate of Pain|Abaddon's Gate|Venta Cemetery|Kodonur Crossroads|Gate of Desolation|Warband of Brothers|Assault on the Stronghold|Curse of the Nornbear|Finding the Bloodstone|Blood Washes Blood|A Gate Too Far|Zen Daijun|The Eternal Grove|Dunes of Despair|Moddok Crevice|Rilohn Refuge|Ruins of Morah|The Dragon's Lair|Tahnnakai Temple|Gyala Hatchery|A Time for Heroes|The Elusive Golemancer|Ring of Fire|Sanctum Cay|Gates of Kryta|Fort Ranik|D'Alessio Seaboard|The Great Northern Wall|Ruins of Surmia|Nolani Academy|Hell's Precipice|Jokanur Diggings|Dasha Vestibule|Minister Cho's Estate|The Wilds|The Frost Gate|Iron Mines of Moladune|Riverside Province|Thunderhead Keep|Dzagonur Bastion|"

Func Msn_MissionWorking($a_s_Name)
    Return StringInStr($g_s_MsnWorking, "|" & $a_s_Name & "|") > 0
EndFunc

; ---- NPCs and Embark Beach ----

Global Const $MSN_TALK_TRIES = 5
Global Const $MSN_WALKUP_NEAR = 200 ; Msn_WalkUpTo arrival radius

Func Msn_GoToEmbarkBeach()
    If Map_GetMapID() = $MSN_MAP_EMBARK_BEACH Then Return Msn_OutpostSettled($MSN_MAP_EMBARK_BEACH)
    Msn_Log("Travelling to Embark Beach.")
    Travel_To($MSN_MAP_EMBARK_BEACH)
    Return Msn_OutpostSettled($MSN_MAP_EMBARK_BEACH)
EndFunc

; True once in the outpost with map, agent and party all ready for 2 s straight. Party commands must wait for this:
; Hard Mode set mid-load crashes the client ("Assertion: m_partyClient").
Global Const $MSN_SETTLE_MS = 2000
Func Msn_OutpostSettled($a_i_Map, $a_i_WaitMs = 30000)
    Local $l_h_Wait = TimerInit(), $l_h_Steady = 0
    While TimerDiff($l_h_Wait) < $a_i_WaitMs
        If Map_GetMapID() = $a_i_Map And Map_GetInstanceInfo("IsOutpost") And Not Map_GetInstanceInfo("IsLoading") _
                And Agent_GetAgentPtr(-2) <> 0 And Party_GetPartyContextInfo("MyPartyPtr") <> 0 _
                And Party_GetMyPartyInfo("ArrayPlayerPartyMemberSize") >= 1 Then
            If $l_h_Steady = 0 Then $l_h_Steady = TimerInit()
            If TimerDiff($l_h_Steady) >= $MSN_SETTLE_MS Then Return True
        Else
            $l_h_Steady = 0
        EndIf
        Sleep(250)
    WEnd
    Return False
EndFunc

; Agent id of the NPC (its model, PlayerNumber) nearest the spot, or 0
Func Msn_FindNpc($a_i_Npc, $a_f_X, $a_f_Y)
    Local $l_a_Agents = Agent_GetAgentArray(0xDB)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Best = 0, $l_f_Best = 1e12
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber") <> $a_i_Npc Then ContinueLoop
        Local $l_f_Dist = Sqrt((Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X") - $a_f_X) ^ 2 + (Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y") - $a_f_Y) ^ 2)
        If $l_f_Dist >= $l_f_Best Then ContinueLoop
        $l_f_Best = $l_f_Dist
        $l_i_Best = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID")
    Next
    Return $l_i_Best
EndFunc

; Talks to an NPC, walking to its spot if out of sight. True once the dialog should be open.
Func Msn_TalkToNpc($a_i_Npc, $a_f_X, $a_f_Y, $a_s_Who)
    ; Each failed try walks right up to them, stepping round obstacles, and asks again
    For $l_i_Try = 1 To $MSN_TALK_TRIES
        If Msn_TalkToNpcOnce($a_i_Npc, $a_f_X, $a_f_Y, $a_s_Who) Then Return True
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If $l_i_Try = $MSN_TALK_TRIES Then ExitLoop
        Msn_Log("Didn't reach the " & $a_s_Who & " (try " & $l_i_Try & " of " & $MSN_TALK_TRIES & ") — walking up to them and asking again.")
        Local $l_i_Agent = Msn_FindNpc($a_i_Npc, $a_f_X, $a_f_Y)
        If $l_i_Agent <> 0 Then
            Msn_WalkUpTo(Agent_GetAgentInfo($l_i_Agent, "X"), Agent_GetAgentInfo($l_i_Agent, "Y"), $l_i_Try)
        Else
            Msn_WalkUpTo($a_f_X, $a_f_Y, $l_i_Try)
        EndIf
    Next
    Msn_Log("Couldn't talk to the " & $a_s_Who & " after " & $MSN_TALK_TRIES & " tries.")
    Return False
EndFunc

; Walks to within $MSN_WALKUP_NEAR of a spot (20 s max); stuck 1 s: sidestep, alternating sides, wider each try
Func Msn_WalkUpTo($a_f_X, $a_f_Y, $a_i_Try = 1)
    Local $l_h_Walk = TimerInit(), $l_h_Still = TimerInit(), $l_i_Side = 1
    Local $l_f_LastX = Agent_GetAgentInfo(-2, "X"), $l_f_LastY = Agent_GetAgentInfo(-2, "Y")
    While TimerDiff($l_h_Walk) < 20000
        If Agent_GetDistanceToXY($a_f_X, $a_f_Y) <= $MSN_WALKUP_NEAR Then Return
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return
        Move($a_f_X, $a_f_Y, 0)
        Sleep(300)
        If Agent_GetDistanceToXY($l_f_LastX, $l_f_LastY) > 30 Then
            $l_h_Still = TimerInit()
            $l_f_LastX = Agent_GetAgentInfo(-2, "X")
            $l_f_LastY = Agent_GetAgentInfo(-2, "Y")
        ElseIf TimerDiff($l_h_Still) > 1000 Then
            Local $l_f_DX = $a_f_X - $l_f_LastX, $l_f_DY = $a_f_Y - $l_f_LastY, $l_f_Len = Sqrt($l_f_DX ^ 2 + $l_f_DY ^ 2)
            If $l_f_Len < 1 Then Return
            Local $l_f_Off = (150 + 100 * $a_i_Try) * $l_i_Side
            Msn_MissionStepTo($l_f_LastX - $l_f_DY / $l_f_Len * $l_f_Off, $l_f_LastY + $l_f_DX / $l_f_Len * $l_f_Off)
            $l_i_Side = -$l_i_Side
            $l_h_Still = TimerInit()
            $l_f_LastX = Agent_GetAgentInfo(-2, "X")
            $l_f_LastY = Agent_GetAgentInfo(-2, "Y")
        EndIf
    WEnd
EndFunc

; One talk attempt via Agent_GoNPC; True once in reach
Func Msn_TalkToNpcOnce($a_i_Npc, $a_f_X, $a_f_Y, $a_s_Who)
    Local $l_i_Agent = Msn_FindNpc($a_i_Npc, $a_f_X, $a_f_Y)
    Local $l_h_Look = TimerInit()
    While $l_i_Agent = 0 And TimerDiff($l_h_Look) < 60000
        If Msn_ShouldStop() Then Return False
        If Agent_GetDistanceToXY($a_f_X, $a_f_Y) > 200 Then Map_Move($a_f_X, $a_f_Y)
        Sleep(500)
        $l_i_Agent = Msn_FindNpc($a_i_Npc, $a_f_X, $a_f_Y)
    WEnd
    If $l_i_Agent = 0 Then
        Msn_Log("Can't see the " & $a_s_Who & " (npc " & $a_i_Npc & ").")
        Return False
    EndIf
    Agent_GoNPC($l_i_Agent)
    ; Timeout scales with distance (~300/s, doubled): a fixed 15 s gave up on long walks that then opened the dialog anyway
    Local $l_h_Wait = TimerInit(), $l_i_Limit = 15000 + Agent_GetDistance($l_i_Agent) * 7
    Local $l_h_Moved = TimerInit(), $l_f_LastX = Agent_GetAgentInfo(-2, "X"), $l_f_LastY = Agent_GetAgentInfo(-2, "Y")
    Local $l_i_Stuck = 0
    While Agent_GetDistance($l_i_Agent) > $MSN_TALK_RANGE And TimerDiff($l_h_Wait) < $l_i_Limit
        If Msn_ShouldStop() Then Return False
        Sleep(250)
        If TimerDiff($l_h_Moved) > 3000 Then
            ; Stopped. Near: some NPCs open the dialog from further than $MSN_TALK_RANGE (~350). Further: alternate
            ; asking again and walking to them.
            If Agent_GetDistanceToXY($l_f_LastX, $l_f_LastY) < 40 Then
                If Agent_GetDistance($l_i_Agent) <= $MSN_TALK_NEAR Then
                    Sleep(750)
                    Return True
                EndIf
                $l_i_Stuck += 1
                If Mod($l_i_Stuck, 2) = 1 Then
                    Map_Move(Agent_GetAgentInfo($l_i_Agent, "X"), Agent_GetAgentInfo($l_i_Agent, "Y"))
                Else
                    Agent_GoNPC($l_i_Agent)
                EndIf
            EndIf
            $l_f_LastX = Agent_GetAgentInfo(-2, "X")
            $l_f_LastY = Agent_GetAgentInfo(-2, "Y")
            $l_h_Moved = TimerInit()
        EndIf
    WEnd
    Sleep(750)
    If Agent_GetDistance($l_i_Agent) <= $MSN_TALK_RANGE Then Return True
    Msn_Log("Couldn't get to the " & $a_s_Who & " — still " & Round(Agent_GetDistance($l_i_Agent)) & " away after " & Round(TimerDiff($l_h_Wait) / 1000) & " s.")
    Return False
EndFunc

; Consumables inside a mission. Missions run under TransitOnly, which makes the engine skip them, so it's lifted for
; the call. The engine renews Consets only while a vanquish counter shows foes left, so a lapsed set is redone here.
Func Msn_MissionConsumables($a_b_Force = False)
    Msn_ResScroll()
    If $g_s_MsnPartyHold <> "" Then Call($g_s_MsnPartyHold)
    _Vanquisher_InitCombatAI()
    UAI_UpkeepBetweenFights() ; Heroic Refrain between fights
    If _IsConsetEnabled() And $g_b_Vanquisher_ConsetAppliedThisZone And Not $g_b_MsnConsetNone And Not GetPartyDead() _
            And _Vanquisher_CountConsetEffects() < 3 Then
        If FindConset() Or Item_GetBagsItembyModelID($VANQUISHER_TRIFECTA_MODEL_ID) <> 0 Then
            Msn_Log("ConSets ran out (" & _Vanquisher_CountConsetEffects() & "/3 still on) — putting them back on.")
            $g_b_Vanquisher_ConsetAppliedThisZone = False
        Else
            Msn_Log("ConSets ran out and there's no full set left in bags 1-4.")
            $g_b_MsnConsetNone = True
        EndIf
    EndIf
    Local $l_b_Transit = $g_b_Vanquisher_TransitOnly
    $g_b_Vanquisher_TransitOnly = False
    _Vanquisher_ApplyConsumables($a_b_Force)
    $g_b_Vanquisher_TransitOnly = $l_b_Transit
EndFunc

; Living foes within range of the spot
Func Msn_FoesNear($a_f_X, $a_f_Y, $a_f_Range)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Count = 0
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        If ComputeDistance($a_f_X, $a_f_Y, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y")) <= $a_f_Range Then $l_i_Count += 1
    Next
    Return $l_i_Count
EndFunc

; Enter Mission via the game's own function, as the button calls it (Map_EnterChallenge's hand-built packet
; disconnected). Against 007s: the value is written before the command (Core_Enqueue_), and the Field Recorder's
; timer is paused until loaded so nothing else is queued. True once in the mission (waits up to $a_i_WaitMs).
Func Msn_EnterMission($a_i_WaitMs = 30000)
    ; 007 diagnostics
    Msn_Log("Enter diagnostics: EnterMission at " & Memory_GetValue("EnterMission") & ", command at " & Memory_GetValue("CommandEnterMission") & _
            "; map " & Map_GetMapID() & ", region " & Map_GetCharacterInfo("Region") & ", district " & Map_GetInstanceInfo("District") & _
            ", language " & Map_GetCharacterInfo("Language") & "; heroes " & Party_GetMyPartyInfo("ArrayHeroPartyMemberSize") & _
            ", Hard Mode " & GetIsHardMode() & ".")
    Msn_SaveStep(0)
    Local $l_b_Recorder = IsDeclared("GC_I_FR_TICK")
    If $l_b_Recorder Then
        AdlibUnRegister("FieldRecorder_Tick")
        Sleep(300) ; let its last queued command run
    EndIf
    DllStructSetData($g_d_EnterMission, 2, 1)
    Map_InitMapIsLoaded()
    Core_Enqueue_($g_p_EnterMission, 8)
    ; Other-campaign heroes raise a confirm prompt and nothing loads: after 4 s re-enter with 0 (= Yes)
    Local $l_i_Map = Map_GetMapID(), $l_b_Foreign = False
    Local $l_h_Wait = TimerInit()
    While Not (Map_GetInstanceInfo("IsExplorable") And Not Map_GetInstanceInfo("IsLoading")) And TimerDiff($l_h_Wait) < $a_i_WaitMs
        If Not $l_b_Foreign And TimerDiff($l_h_Wait) > 4000 And Not Map_GetInstanceInfo("IsLoading") And Map_GetMapID() = $l_i_Map _
                And Not Map_GetInstanceInfo("IsExplorable") Then
            Msn_Log("Not loading — the party has heroes from another campaign? Entering again, accepting them.")
            $l_b_Foreign = True
            DllStructSetData($g_d_EnterMission, 2, 0)
            Map_InitMapIsLoaded()
            Core_Enqueue_($g_p_EnterMission, 8)
        EndIf
        Sleep(250)
    WEnd
    If $l_b_Recorder Then AdlibRegister("FieldRecorder_Tick", Eval("GC_I_FR_TICK"))
    If Not Map_GetInstanceInfo("IsExplorable") Then Return False
    Msn_PartyBarrier("the mission")
    Return True
EndFunc

; Multibox leader: wait for the followers to load in where the leader is. No-op unless the Party code set the hook.
; The hero flag shapes, for code included before them (Multibox followers)
Func Msn_FormShape($a_b_Narrow)
    Return ($a_b_Narrow ? $g_a_MsnFormNarrow : $g_a_MsnFormWide)
EndFunc

Func Msn_PartyBarrier($a_s_Where)
    If $g_s_MsnPartyBarrier <> "" Then Call($g_s_MsnPartyBarrier, $a_s_Where)
EndFunc

; Nightfall entry through an outpost NPC: dialogs 0x81 then 0x84. True once in the mission.
Func Msn_EnterByNpc($a_i_Npc, $a_f_X, $a_f_Y, $a_s_Who, $a_i_WaitMs = 30000)
    If Not Msn_TalkToNpc($a_i_Npc, $a_f_X, $a_f_Y, $a_s_Who) Then Return False
    Msn_SaveStep(0)
    Ui_Dialog(0x81)
    Sleep(1000)
    Ui_Dialog(0x84)
    Local $l_h_Wait = TimerInit()
    While Not (Map_GetInstanceInfo("IsExplorable") And Not Map_GetInstanceInfo("IsLoading")) And TimerDiff($l_h_Wait) < $a_i_WaitMs
        If Msn_ShouldStop() Then Return False
        Sleep(250)
    WEnd
    If Not Map_GetInstanceInfo("IsExplorable") Then Return False
    Msn_PartyBarrier("the mission")
    Return True
EndFunc

; True (and logs) when out of the game for 5 s (disconnected or closed) or frozen; the run must stop
Func Msn_Disconnected()
    If Core_IsIngame() Then Return Msn_GameFrozen()
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 5000
        Sleep(500)
        If Core_IsIngame() Then Return Msn_GameFrozen()
    WEnd
    Msn_Log("Guild Wars is out of the game (disconnected? status code " & Core_GetStatusCode() & ") — stopping the run.")
    Return True
EndFunc

; Instance clock stuck for 6 s (60 s while loading). A crashed client's memory still reads as in-game.
Func Msn_GameFrozen()
    Local $l_i_Up = Map_GetInstanceUpTime(), $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < (Map_GetInstanceInfo("IsLoading") ? 60000 : 6000)
        Sleep(500)
        If Map_GetInstanceUpTime() <> $l_i_Up Then Return False
    WEnd
    Msn_Log("Guild Wars has stopped (its clock hasn't moved: crashed or frozen?) — stopping the run.")
    Return True
EndFunc

; Party defeated or all dead. Not GetPartyDead: outside a vanquish it treats our death alone as a wipe.
Func Msn_PartyWiped()
    Return GetPartyDefeated() Or Party_IsWiped()
EndFunc

; Scroll of Resurrection (missions only, if enabled): anyone in the party dead (in a small party one down is too many),
; no fight, nobody standing with a res skill. Walks into earshot of the nearest dead one first.
Global Const $MSN_RES_SCROLL_EVERY_MS = 5000
Global Const $MSN_RES_SCROLL_EARSHOT = 900 ; just inside earshot (~1000)
Global Const $MSN_RES_SCROLL_PAUSE_MS = 20000 ; after a scroll: energy back, the raised raise the rest
Global $g_b_MsnResPausing = False ; in that pause: no second scroll from a fight inside it
Func Msn_ResScroll()
    If Not $g_b_MsnResScrolls Or $g_b_MsnResScrollNone Or $g_b_MsnResPausing Then Return False
    If $g_h_MsnResScroll <> 0 And TimerDiff($g_h_MsnResScroll) < $MSN_RES_SCROLL_EVERY_MS Then Return False
    $g_h_MsnResScroll = TimerInit()
    If Not Map_GetInstanceInfo("IsExplorable") Or Agent_GetAgentInfo(-2, "IsDead") Then Return False
    Local $l_i_Party = 1 + Party_GetMyPartyInfo("ArrayHeroPartyMemberSize") + Party_GetMyPartyInfo("ArrayHenchmanPartyMemberSize")
    Local $l_i_Dead = _Vanquisher_CountDeadPartyMembers()
    If $l_i_Dead = 0 Then Return False
    If Msn_ResSkillStanding() Then Return False
    If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then Return False
    If Item_GetBagsItembyModelID($GC_I_MODELID_SCROLL_OF_RESURRECTION) = 0 Then
        Msn_Log($l_i_Dead & " of " & $l_i_Party & " dead and no one standing to resurrect them, but there's no Scroll of Resurrection in bags 1-4.")
        $g_b_MsnResScrollNone = True
        Return False
    EndIf
    Local $l_i_Near = _Vanquisher_GetNearestDeadPartyMember(), $l_h_Walk = TimerInit()
    While $l_i_Near > 0 And Agent_GetDistance($l_i_Near) > $MSN_RES_SCROLL_EARSHOT And TimerDiff($l_h_Walk) < 15000
        If Msn_MissionDown() Or GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then Return False
        Move(Agent_GetAgentInfo($l_i_Near, "X"), Agent_GetAgentInfo($l_i_Near, "Y"), 0)
        Sleep(250)
    WEnd
    ; It only raises those within earshot: not read unless one is (read from afar, three were wasted with nobody raised)
    If $l_i_Near > 0 And $l_i_Near <> -2 And Agent_GetDistance($l_i_Near) > $MSN_RES_SCROLL_EARSHOT Then
        Msn_Log($l_i_Dead & " of " & $l_i_Party & " dead, the nearest " & Round(Agent_GetDistance($l_i_Near)) & _
                " away and we couldn't get to them — keeping the Scroll of Resurrection.")
        Return False
    EndIf
    Msn_Log($l_i_Dead & " of " & $l_i_Party & " dead and no one standing has a resurrection skill — reading a Scroll of Resurrection.")
    If Not _Vanquisher_UseItemModelID($GC_I_MODELID_SCROLL_OF_RESURRECTION) Then Return False
    Sleep(1500)
    Msn_Log("After the scroll: " & _Vanquisher_CountDeadPartyMembers() & " still dead — holding " & Round($MSN_RES_SCROLL_PAUSE_MS / 1000) & _
            " s for energy and for heroes with a res skill to raise anyone still down.")
    ; A pause where we stand (fighting only what comes at us): the raised come back with no energy, and a hero now up
    ; with a res skill can bring back whoever the scroll missed
    Local $l_h_Pause = TimerInit()
    $g_b_MsnResPausing = True
    While TimerDiff($l_h_Pause) < $MSN_RES_SCROLL_PAUSE_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Or Not Map_GetInstanceInfo("IsExplorable") Then ExitLoop
        If Game_GetGameInfo("IsCinematic") Then Msn_MissionSkipCinematic()
        If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        Else
            Sleep(500)
        EndIf
    WEnd
    $g_b_MsnResPausing = False
    Return True
EndFunc

; We or a living hero carry a resurrection skill (recharged or not)
Func Msn_ResSkillStanding()
    If Not Agent_GetAgentInfo(-2, "IsDead") Then
        For $l_i_Slot = 1 To 8
            Local $l_i_Own = Skill_GetSkillbarInfo($l_i_Slot, "SkillID", 0)
            If $l_i_Own <> 0 And (_Vanquisher_SkillIsResurrection($l_i_Own) Or _Vanquisher_SkillIsPlayerRez($l_i_Own)) Then Return True
        Next
    EndIf
    For $l_i_Hero = 1 To Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
        Local $l_i_Agent = Party_GetMyPartyHeroInfo($l_i_Hero, "AgentID")
        If $l_i_Agent = 0 Or Agent_GetAgentInfo($l_i_Agent, "IsDead") Then ContinueLoop
        For $l_i_Slot = 1 To 8
            Local $l_i_Skill = Skill_GetSkillbarInfo($l_i_Slot, "SkillID", $l_i_Hero)
            If $l_i_Skill <> 0 And _Vanquisher_SkillIsResurrection($l_i_Skill) Then Return True
        Next
    Next
    Return False
EndFunc

; Safe to detour for a bonus: all heroes alive and us at 60%+ health. Waits up to $a_i_WaitMs, fighting what's near.
Func Msn_PartyReady($a_i_WaitMs = 0)
    Local $l_h_Wait = TimerInit()
    While 1
        Local $l_b_Ready = Agent_GetAgentInfo(-2, "HPPercent") >= 0.6 And Not GetIsDead(-2)
        For $l_i_Hero = 1 To Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
            If Not $l_b_Ready Then ExitLoop
            If GetIsDead(Party_GetMyPartyHeroInfo($l_i_Hero, "AgentID")) Then $l_b_Ready = False
        Next
        If $l_b_Ready Then Return True
        If TimerDiff($l_h_Wait) >= $a_i_WaitMs Or Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        Sleep(500)
    WEnd
EndFunc

; Missions' GetPartyDead: True on a wipe, or if we're dead and no hero resurrects us within 2 min
Func Msn_MissionDown()
    If Msn_PartyWiped() Then Return True
    If Not GetIsDead(-2) Then Return False
    Msn_Log("Dead — waiting for a hero to resurrect us.")
    Local $l_h_Dead = TimerInit()
    While GetIsDead(-2) And Not Msn_PartyWiped() And TimerDiff($l_h_Dead) < 120000
        If Msn_ShouldStop() Then Return True
        Sleep(500)
    WEnd
    If GetIsDead(-2) Then Return True
    Msn_Log("Resurrected after " & Round(TimerDiff($l_h_Dead) / 1000) & " s — carrying on.")
    Return False
EndFunc

; Leaves a failed mission for its outpost. "Return to outpost" before defeat disconnects, so resign first, else travel.
Func Msn_LeaveMission($a_i_Outpost)
    ; The next go is fresh (a carry-on whose steps were all skipped leaves this set)
    $g_s_MsnCarryOn = ""
    $g_b_MsnJoinNearest = False
    Local $l_h_Wait = TimerInit()
    While Map_GetInstanceInfo("IsLoading") And TimerDiff($l_h_Wait) < 15000
        Sleep(500)
    WEnd
    If Map_GetInstanceInfo("IsExplorable") And Not Msn_PartyWiped() Then
        Msn_Log("Resigning to leave the mission.")
        If $g_s_MsnPartyResign <> "" Then Call($g_s_MsnPartyResign)
        Chat_SendChat("resign", "/")
        $l_h_Wait = TimerInit()
        While Map_GetInstanceInfo("IsExplorable") And Not Msn_PartyWiped() And TimerDiff($l_h_Wait) < 30000
            Sleep(500)
        WEnd
    EndIf
    If Map_GetInstanceInfo("IsExplorable") And Msn_PartyWiped() Then Map_ReturnToOutpost(False)
    $l_h_Wait = TimerInit()
    While Not (Map_GetInstanceInfo("IsOutpost") And Not Map_GetInstanceInfo("IsLoading")) And TimerDiff($l_h_Wait) < 30000
        Sleep(500)
    WEnd
    If Map_GetInstanceInfo("IsExplorable") Then
        Msn_Log("Still in the mission — travelling out.")
        Travel_To($a_i_Outpost)
    EndIf
    Sleep(2000)
EndFunc

; Sets the chosen difficulty and party in the outpost. False if it can't (the mission is skipped, not run in the other mode).
Func Msn_SetMissionMode()
    Local $l_s_Mode = $g_b_MsnHardMode ? "Hard" : "Normal"
    ; Never mid-load: crashes the client
    If Not Msn_OutpostSettled(Map_GetMapID()) Then
        Msn_Log("The outpost hasn't finished loading in 30 s — not setting " & $l_s_Mode & " Mode; skipping this mission.")
        Return False
    EndIf
    If Not SwitchMode($g_b_MsnHardMode ? 1 : 0) Then
        Msn_Log("Couldn't set " & $l_s_Mode & " Mode — skipping this mission (in map " & Map_GetMapID() & _
                (Map_GetInstanceInfo("IsOutpost") ? ", an outpost" : ", not an outpost") & (Map_GetInstanceInfo("IsLoading") ? ", loading" : "") & _
                "; not party leader, or Hard Mode not unlocked?).")
        Return False
    EndIf
    ; Party already set up before travelling in (Msn_TravelInto)
    If $g_i_MsnPartyReady <> 0 And $g_i_MsnPartyReady = Map_GetMapID() Then
        $g_i_MsnPartyReady = 0
        Return True
    EndIf
    $g_i_MsnPartyReady = 0
    If Not Msn_PrepareParty($g_s_MsnRunning) Then Return False
    ; Party or build changes in the outpost make Enter Mission 007: out to Embark Beach and back first
    If $g_b_TeamChanged Then
        Local $l_i_Outpost = Map_GetMapID()
        Msn_Log("Party or builds changed here — out to Embark Beach and back before entering, so the game has them fresh.")
        Msn_GoToEmbarkBeach()
        If Not Msn_TravelInto($l_i_Outpost, $g_s_MsnRunning) Then Return False
        If Not SwitchMode($g_b_MsnHardMode ? 1 : 0) Then
            Msn_Log("Couldn't set " & $l_s_Mode & " Mode again after coming back — skipping this mission.")
            Return False
        EndIf
    EndIf
    Return True
EndFunc

; Travels into a mission's outpost, via Embark Beach if already there: entering right after login there gives 007.
; The party is set up before travelling in (changes in the outpost itself also give 007), unless the current outpost's
; party limit is too small. False if it couldn't get there.
Func Msn_TravelInto($a_i_Outpost, $a_s_Name)
    $g_i_MsnPartyReady = 0
    If Map_GetMapID() <> $a_i_Outpost And Not _Vanquisher_UnlockHave($a_i_Outpost) Then
        ; Unlocked here, the Embark Beach round trip below still applies
        If Not ($g_b_Vanquisher_UnlockOutposts And _Vanquisher_UnlockOutpost($a_i_Outpost, _Vanquisher_UnlockMinParty(True))) Then
            Msn_Log($a_s_Name & "'s outpost (map " & $a_i_Outpost & ") isn't unlocked on this character — skipping it.")
            Return False
        EndIf
    EndIf
    ; Current outpost's party limit too small to set the party up: go to Embark Beach first
    If $g_s_MsnRunning <> "" And Map_GetMapID() <> $a_i_Outpost And Map_GetInstanceInfo("IsOutpost") And Not Map_GetInstanceInfo("IsLoading") _
            And Map_GetAreaInfo(Map_GetMapID(), "MaxPartySize") < Map_GetAreaInfo($a_i_Outpost, "MaxPartySize") Then
        Msn_Log("This outpost's party limit is " & Map_GetAreaInfo(Map_GetMapID(), "MaxPartySize") & ", under " & $a_s_Name & "'s " & _
                Map_GetAreaInfo($a_i_Outpost, "MaxPartySize") & " — to Embark Beach to set the party up there.")
        Msn_GoToEmbarkBeach()
    EndIf
    If Map_GetMapID() = $a_i_Outpost And Map_GetInstanceInfo("IsOutpost") Then
        Msn_Log("Already in " & $a_s_Name & " — out to Embark Beach and back, so the bot travels in itself before entering.")
        Msn_GoToEmbarkBeach()
    ElseIf Not Map_GetInstanceInfo("IsOutpost") Then
        Msn_GoToEmbarkBeach()
    EndIf
    If $g_s_MsnRunning <> "" And Map_GetMapID() <> $a_i_Outpost And Map_GetInstanceInfo("IsOutpost") And Not Map_GetInstanceInfo("IsLoading") _
            And Map_GetAreaInfo(Map_GetMapID(), "MaxPartySize") >= Map_GetAreaInfo($a_i_Outpost, "MaxPartySize") Then
        Msn_Log("Setting up the party for " & $g_s_MsnRunning & " here, before travelling in.")
        If Not Msn_PrepareParty($g_s_MsnRunning, $a_i_Outpost) Then Return False
        $g_i_MsnPartyReady = $a_i_Outpost
    EndIf
    Msn_Log("Travelling to " & $a_s_Name & ".")
    Travel_To($a_i_Outpost)
    If Msn_OutpostSettled($a_i_Outpost) Then
        Msn_PartyBarrier("the outpost")
        Return True
    EndIf
    Msn_Log("Couldn't travel to " & $a_s_Name & ".")
    Return False
EndFunc

; ---- Walking a mission's recorded route ----


; Walks path points $a_i_From..$a_i_To, fighting, looting and opening chests. A blocked point is retried from different
; angles (Msn_MissionUnstick) before being skipped; the walk only gives up after $MSN_M_NO_PROGRESS_MS without reaching
; any point. A fight that carries us past the target resumes from the nearer point ahead (Msn_MissionAhead).
; $a_i_Aggro: foe stop range; a small one runs through spawning areas, without loot or chests.
; $a_s_AtPoint: called at each point reached; False from it stops the walk.
; False if dead, stopped, out of the map, or no progress.
Global Const $MSN_M_UNSTICK_TRIES = 4
Global Const $MSN_M_NO_PROGRESS_MS = 5 * 60000 ; fights excluded
Func Msn_MissionWalk(Const ByRef $a_a_Path, $a_i_From, $a_i_To, $a_s_Name, $a_i_Aggro = $MSN_M_FIGHT_RANGE, $a_s_AtPoint = "")
    Local $l_i_Map = Map_GetMapID()
    Local $l_i_Step = $a_i_To >= $a_i_From ? 1 : -1
    ; Resumed step after a reconnect (Msn_Step): join at the nearest point
    If $g_b_MsnJoinNearest Then
        $g_b_MsnJoinNearest = False
        Local $l_i_Join = Msn_NearestPoint($a_a_Path, $a_i_From, $a_i_To)
        If $l_i_Join <> $a_i_From Then Msn_Log("Joining " & $a_s_Name & " at waypoint " & ($l_i_Join + 1) & ", the nearest to us.")
        $a_i_From = $l_i_Join
    EndIf
    Local $l_i_Idx = $a_i_From - $l_i_Step, $l_i_Next = $a_i_From
    Local $l_h_Progress = TimerInit() ; since a point was last reached, or a fight
    While 1
        $l_i_Idx = $l_i_Next
        If ($l_i_Step = 1 And $l_i_Idx > $a_i_To) Or ($l_i_Step = -1 And $l_i_Idx < $a_i_To) Then ExitLoop
        $l_i_Next = $l_i_Idx + $l_i_Step
        Local $l_f_X = $a_a_Path[$l_i_Idx][0], $l_f_Y = $a_a_Path[$l_i_Idx][1]
        $g_s_MsnMAt = $a_s_Name & " waypoint " & ($l_i_Idx + 1)
        Msn_Log($g_s_MsnMAt & " (" & $l_f_X & ", " & $l_f_Y & ")")
        Local $l_h_Point = TimerInit(), $l_h_Stuck = TimerInit(), $l_b_Skipped = False, $l_i_Tries = 0, $l_i_MovingStill = 0
        Local $l_f_LastX = Agent_GetAgentInfo(-2, "X"), $l_f_LastY = Agent_GetAgentInfo(-2, "Y")
        ; Skip an unreachable point after 60 s, longer for a far one
        Local $l_i_Limit = 60000
        If Agent_GetDistanceToXY($l_f_X, $l_f_Y) * 10 > $l_i_Limit Then $l_i_Limit = Agent_GetDistanceToXY($l_f_X, $l_f_Y) * 10
        While 1
            If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
            If Map_GetMapID() <> $l_i_Map Or Not Map_GetInstanceInfo("IsExplorable") Then Return False
            If TimerDiff($l_h_Progress) > $MSN_M_NO_PROGRESS_MS Then
                Msn_Log("Stuck: no waypoint reached in " & Round($MSN_M_NO_PROGRESS_MS / 60000) & " min, " & _
                        Round(Agent_GetDistanceToXY($l_f_X, $l_f_Y)) & " short of " & $g_s_MsnMAt & ".")
                Return False
            EndIf
            If TimerDiff($l_h_Point) > $l_i_Limit Then
                Msn_Log("Couldn't reach " & $g_s_MsnMAt & " in " & Round($l_i_Limit / 1000) & " s (" & _
                        Round(Agent_GetDistanceToXY($l_f_X, $l_f_Y)) & " short) — going on to the next one.")
                ExitLoop
            EndIf
            If Game_GetGameInfo("IsCinematic") Then
                Msn_MissionSkipCinematic()
                $l_h_Point = TimerInit()
                $l_h_Stuck = TimerInit()
                ContinueLoop
            EndIf
            If Msn_FoesToFight($a_i_Aggro) > 0 Then
                Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $a_i_Aggro)
                Local $l_i_Ahead = Msn_MissionAhead($a_a_Path, $l_i_Idx, $a_i_To, $l_i_Step)
                If $l_i_Ahead <> $l_i_Idx Then
                    Msn_Log("The fight took us past " & $g_s_MsnMAt & " — on from waypoint " & ($l_i_Ahead + 1) & ".")
                    $l_i_Next = $l_i_Ahead
                    $l_b_Skipped = True
                    ExitLoop
                EndIf
                $l_h_Point = TimerInit()
                $l_h_Stuck = TimerInit()
                $l_h_Progress = TimerInit()
                $l_f_LastX = Agent_GetAgentInfo(-2, "X")
                $l_f_LastY = Agent_GetAgentInfo(-2, "Y")
                ContinueLoop
            EndIf
            If Agent_GetDistanceToXY($l_f_X, $l_f_Y) < 150 Then
                $l_h_Progress = TimerInit()
                ExitLoop
            EndIf
            If $g_b_MsnFormed Or $g_b_MsnFormHeld Then Msn_FormHold(False) ; heroes follow again
            Move($l_f_X, $l_f_Y, 0)
            Sleep(200)
            If TimerDiff($l_h_Stuck) > 3000 Then ; hardly moved in 3 s
                ; Position can read stale while the game has us moving: not stuck, unless it happens 3 times running
                Local $l_b_Still = Agent_GetDistanceToXY($l_f_LastX, $l_f_LastY) < 40
                If $l_b_Still And Agent_GetAgentInfo(-2, "IsMoving") Then
                    $l_i_MovingStill += 1
                    If $l_i_MovingStill = 1 Then Msn_Log("Our position reads (" & Round(Agent_GetAgentInfo(-2, "X")) & ", " & _
                            Round(Agent_GetAgentInfo(-2, "Y")) & ") and hasn't changed in 3 s, but the game has us moving (speed " & _
                            Round(Agent_GetAgentInfo(-2, "MoveX")) & ", " & Round(Agent_GetAgentInfo(-2, "MoveY")) & ", agent " & _
                            Agent_GetMyID() & ") — not taken as stuck.")
                    If $l_i_MovingStill < 3 Then $l_b_Still = False
                Else
                    $l_i_MovingStill = 0
                EndIf
                If $l_b_Still Then
                    If $l_i_Tries >= $MSN_M_UNSTICK_TRIES Then
                        Msn_Log("Still blocked " & Round(Agent_GetDistanceToXY($l_f_X, $l_f_Y)) & " short of " & $g_s_MsnMAt & _
                                " after " & $l_i_Tries & " tries — going on to the next one.")
                        ExitLoop
                    EndIf
                    $l_i_Tries += 1
                    Msn_MissionUnstick($a_a_Path, $l_i_Idx - $l_i_Step, $l_f_X, $l_f_Y, $l_i_Tries)
                EndIf
                $l_f_LastX = Agent_GetAgentInfo(-2, "X")
                $l_f_LastY = Agent_GetAgentInfo(-2, "Y")
                $l_h_Stuck = TimerInit()
            EndIf
        WEnd
        If $l_b_Skipped Then ContinueLoop
        Msn_MissionConsumables()
        If $a_i_Aggro >= $MSN_M_FIGHT_RANGE And _IsOpenChestsEnabled() And CheckForChest() Then Msn_Log("Opened a chest by " & $g_s_MsnMAt & ".")
        If $a_s_AtPoint <> "" And Not Call($a_s_AtPoint) Then Return False
    WEnd
    Return True
EndFunc

; After a fight: the nearest point up to $MSN_M_AHEAD ahead of $a_i_Idx that's nearer than it, else $a_i_Idx. Stops
; where the route doubles back (path > 1.5x straight line), so out-and-back spurs aren't skipped.
Global Const $MSN_M_AHEAD = 4
Func Msn_MissionAhead(Const ByRef $a_a_Path, $a_i_Idx, $a_i_To, $a_i_Step)
    Local $l_f_Best = Agent_GetDistanceToXY($a_a_Path[$a_i_Idx][0], $a_a_Path[$a_i_Idx][1]), $l_i_Best = $a_i_Idx
    Local $l_f_Route = 0
    For $l_i_K = 1 To $MSN_M_AHEAD
        Local $l_i_Pt = $a_i_Idx + $l_i_K * $a_i_Step
        If ($a_i_Step = 1 And $l_i_Pt > $a_i_To) Or ($a_i_Step = -1 And $l_i_Pt < $a_i_To) Then ExitLoop
        Local $l_i_Prev = $l_i_Pt - $a_i_Step
        $l_f_Route += ComputeDistance($a_a_Path[$l_i_Prev][0], $a_a_Path[$l_i_Prev][1], $a_a_Path[$l_i_Pt][0], $a_a_Path[$l_i_Pt][1])
        Local $l_f_Straight = ComputeDistance($a_a_Path[$a_i_Idx][0], $a_a_Path[$a_i_Idx][1], $a_a_Path[$l_i_Pt][0], $a_a_Path[$l_i_Pt][1])
        If $l_f_Route > $l_f_Straight * 1.5 + 200 Then ExitLoop ; turns back on itself from here
        Local $l_f_Dist = Agent_GetDistanceToXY($a_a_Path[$l_i_Pt][0], $a_a_Path[$l_i_Pt][1])
        If $l_f_Dist < $l_f_Best Then
            $l_f_Best = $l_f_Dist
            $l_i_Best = $l_i_Pt
        EndIf
    Next
    Return $l_i_Best
EndFunc

; Stuck short of (X, Y): try 1 backs off toward $a_i_Prev (or away from X, Y), 2 and 3 also sidestep left/right,
; 4 backs off further
Func Msn_MissionUnstick(Const ByRef $a_a_Path, $a_i_Prev, $a_f_X, $a_f_Y, $a_i_Try)
    Local $l_f_MyX = Agent_GetAgentInfo(-2, "X"), $l_f_MyY = Agent_GetAgentInfo(-2, "Y")
    Local $l_f_BX = $l_f_MyX - $a_f_X, $l_f_BY = $l_f_MyY - $a_f_Y
    If $a_i_Prev >= 0 And $a_i_Prev < UBound($a_a_Path) And _
            ComputeDistance($a_a_Path[$a_i_Prev][0], $a_a_Path[$a_i_Prev][1], $l_f_MyX, $l_f_MyY) > 100 Then
        $l_f_BX = $a_a_Path[$a_i_Prev][0] - $l_f_MyX
        $l_f_BY = $a_a_Path[$a_i_Prev][1] - $l_f_MyY
    EndIf
    Local $l_f_Len = Sqrt($l_f_BX ^ 2 + $l_f_BY ^ 2)
    If $l_f_Len < 1 Then Return
    $l_f_BX /= $l_f_Len
    $l_f_BY /= $l_f_Len
    Local $l_a_Ways[5] = ["", "backing off", "backing off to the left", "backing off to the right", "backing well off"]
    Msn_Log("Not moving, " & Round(Agent_GetDistanceToXY($a_f_X, $a_f_Y)) & " short of " & $g_s_MsnMAt & " at (" & _
            Round($l_f_MyX) & ", " & Round($l_f_MyY) & ", agent " & Agent_GetMyID() & ", speed " & Round(Agent_GetAgentInfo(-2, "MoveX")) & _
            ", " & Round(Agent_GetAgentInfo(-2, "MoveY")) & ") — " & $l_a_Ways[$a_i_Try] & " and trying again (" & $a_i_Try & _
            " of " & $MSN_M_UNSTICK_TRIES & ").")
    Local $l_f_Back = $a_i_Try = 4 ? 1000 : 450
    Msn_MissionStepTo($l_f_MyX + $l_f_BX * $l_f_Back, $l_f_MyY + $l_f_BY * $l_f_Back)
    If $a_i_Try = 2 Or $a_i_Try = 3 Then
        Local $l_f_Side = $a_i_Try = 2 ? 500 : -500
        Msn_MissionStepTo(Agent_GetAgentInfo(-2, "X") + $l_f_BY * $l_f_Side, Agent_GetAgentInfo(-2, "Y") - $l_f_BX * $l_f_Side)
    EndIf
EndFunc

; Short move: until there, stopped, or 4 s
Func Msn_MissionStepTo($a_f_X, $a_f_Y)
    Local $l_h_Step = TimerInit(), $l_f_LastX = Agent_GetAgentInfo(-2, "X"), $l_f_LastY = Agent_GetAgentInfo(-2, "Y")
    Move($a_f_X, $a_f_Y, 0)
    While TimerDiff($l_h_Step) < 4000
        Sleep(500)
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return
        If Agent_GetDistanceToXY($a_f_X, $a_f_Y) < 100 Then Return
        If Agent_GetDistanceToXY($l_f_LastX, $l_f_LastY) < 20 And TimerDiff($l_h_Step) > 1000 Then Return
        $l_f_LastX = Agent_GetAgentInfo(-2, "X")
        $l_f_LastY = Agent_GetAgentInfo(-2, "Y")
        Move($a_f_X, $a_f_Y, 0)
    WEnd
EndFunc

; Skips a mid-mission cinematic; counted in $g_i_MsnCinematics for scripts that need to know one played
Func Msn_MissionSkipCinematic()
    $g_i_MsnCinematics += 1
    Msn_Log("Cinematic — skipping it.")
    Local $l_h_Wait = TimerInit()
    While Game_GetGameInfo("IsCinematic") And TimerDiff($l_h_Wait) < 30000
        Cinematic_SkipCinematic()
        Sleep(1000)
    WEnd
    Sleep(1500)
    Msn_PartyBarrier("the cutscene")
EndFunc

; Fights at the spot via UAI, then loots (calling UAI directly skips the engine's pickup). Logs once per place.
Func Msn_MissionFight($a_f_X, $a_f_Y, $a_i_Range = $MSN_M_FIGHT_RANGE)
    If $g_s_MsnFightHook <> "" Then Return Call($g_s_MsnFightHook, $a_f_X, $a_f_Y, $a_i_Range)
    If Msn_MissionDown() Then Return
    If $g_s_MsnMAt <> $g_s_MsnMFought Then
        Local $l_i_Foes = GetNumberOfFoesInRangeOfAgent(-2, $a_i_Range)
        Msn_Log("Fighting " & $l_i_Foes & ($l_i_Foes = 1 ? " foe" : " foes") & " near " & $g_s_MsnMAt & ".")
        $g_s_MsnMFought = $g_s_MsnMAt
    EndIf
    _Vanquisher_InitCombatAI()
    If Not $g_b_Vanquisher_CombatAIReady Then
        Sleep(500)
        Return
    EndIf
    $g_h_Vanquisher_FightTimer = TimerInit()
    $g_h_Vanquisher_FightProgress = 0
    $g_i_Vanquisher_FightRange = $a_i_Range
    UAI_UpdateAgentCache($a_i_Range)
    ; UAI targets: ignored models negative, priority models and monk boss positive
    Local $l_v_Targets = 0, $l_a_Targets[0]
    For $l_i_Idx = 0 To UBound($g_a_Vanquisher_IgnoreModels) - 1
        _ArrayAdd($l_a_Targets, -$g_a_Vanquisher_IgnoreModels[$l_i_Idx])
    Next
    For $l_i_Idx = 0 To UBound($g_a_MsnPriorityModels) - 1
        _ArrayAdd($l_a_Targets, $g_a_MsnPriorityModels[$l_i_Idx])
    Next
    Local $l_i_Boss = $g_b_MsnMonkBossFirst ? Msn_MonkBoss($a_i_Range) : 0
    $g_i_MsnBossTried = $l_i_Boss
    If $l_i_Boss <> 0 Then
        If $l_i_Boss <> $g_i_MsnBossLogged Then
            Msn_Log("A monk boss (model " & Agent_GetAgentInfo($l_i_Boss, "PlayerNumber") & ") — killing it first.")
            $g_i_MsnBossLogged = $l_i_Boss
        EndIf
        _ArrayAdd($l_a_Targets, Agent_GetAgentInfo($l_i_Boss, "PlayerNumber"))
    EndIf
    If UBound($l_a_Targets) > 0 Then $l_v_Targets = $l_a_Targets
    If $g_b_MsnFormations Then Msn_FormFight($a_i_Range)
    $g_b_MsnFightGaveUp = False
    UAI_Fight($a_f_X, $a_f_Y, $a_i_Range, $a_i_Range + 300, $g_i_FinisherMode, False, $l_v_Targets, False, "Msn_MissionFightExit")
    If $g_b_MsnFightGaveUp Then Msn_GiveUpFoes($a_i_Range)
    Msn_BackToParty($a_i_Range, $a_f_X, $a_f_Y)
    If $g_b_MsnFormed And Not $g_b_MsnFormHeld And GetNumberOfFoesInRangeOfAgent(-2, $a_i_Range) = 0 Then Msn_FormClear()
    If Msn_MissionDown() Or Msn_ShouldStop() Then Return
    ; No loot with a tight range: only passing through
    If Not $g_b_MsnNoLoot And $a_i_Range >= $MSN_M_FIGHT_RANGE And GetNumberOfFoesInRangeOfAgent(-2, $a_i_Range) = 0 Then PickUpLoot()
EndFunc

; The engine's walk back to the fight anchor, skipped when the heroes are with us (they followed, so walking back
; would undo the progress)
Global Const $MSN_PARTY_NEAR = 1200 ; half the living heroes this near: the party's with us
Func Msn_BackToParty($a_i_Range, $a_f_X, $a_f_Y)
    If $g_b_MsnFormFollow And Msn_HeroesWithUs() Then Return
    _Vanquisher_BackToFightAnchor($a_i_Range, $a_f_X, $a_f_Y)
EndFunc

; Marks foes in range as given up on (Msn_MissionFightExit)
Func Msn_GiveUpFoes($a_i_Range)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Or Agent_GetDistance($l_a_Agents[$l_i_Idx]) > $a_i_Range + 300 Then ContinueLoop
        Local $l_s_ID = "|" & Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID") & "|"
        If Not StringInStr($g_s_MsnGaveUpFoes, $l_s_ID) Then $g_s_MsnGaveUpFoes &= StringTrimLeft($l_s_ID, 1)
    Next
EndFunc

; A foe in range attacking or casting: the fight is real even if healing keeps their health flat
Func Msn_FoeActing($a_i_Range)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return False
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Or Agent_GetDistance($l_a_Agents[$l_i_Idx]) > $a_i_Range Then ContinueLoop
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "IsAttacking") Or Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "IsCasting") Then Return True
    Next
    Return False
EndFunc

; Foes in range, minus given-up ones
Func Msn_FoesToFight($a_i_Range)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Count = 0
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Or Agent_GetDistance($l_a_Agents[$l_i_Idx]) > $a_i_Range Then ContinueLoop
        If $g_s_MsnGaveUpFoes <> "|" And StringInStr($g_s_MsnGaveUpFoes, "|" & Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID") & "|") Then ContinueLoop
        $l_i_Count += 1
    Next
    Return $l_i_Count
EndFunc

; At least half the living heroes within $MSN_PARTY_NEAR (no heroes: False)
Func Msn_HeroesWithUs()
    Local $l_i_Alive = 0, $l_i_Near = 0
    For $l_i_Hero = 1 To Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
        Local $l_i_Agent = Party_GetMyPartyHeroInfo($l_i_Hero, "AgentID")
        If $l_i_Agent = 0 Or Agent_GetAgentInfo($l_i_Agent, "IsDead") Then ContinueLoop
        $l_i_Alive += 1
        If Agent_GetDistance($l_i_Agent) <= $MSN_PARTY_NEAR Then $l_i_Near += 1
    Next
    Return $l_i_Alive > 0 And $l_i_Near * 2 >= $l_i_Alive
EndFunc

Func Msn_MissionFightExit()
    Msn_DodgeStorm()
    If $g_s_MsnFightTick <> "" And Call($g_s_MsnFightTick) = True Then Return True
    If Msn_ShouldStop() Or Msn_MissionDown() Then Return True
    If $g_h_Vanquisher_FightTimer <> 0 And TimerDiff($g_h_Vanquisher_FightTimer) > $VANQUISHER_FIGHT_MAX_MS And Not _Vanquisher_FightStillProgressing() _
            And Not Msn_FoeActing($g_i_Vanquisher_FightRange) Then
        Msn_Log("Giving the fight up after " & Round(TimerDiff($g_h_Vanquisher_FightTimer) / 1000) & " s: the foes in range aren't losing health (out of reach).")
        $g_b_MsnFightGaveUp = True
        Return True
    EndIf
    If $g_b_MsnFormations Then Msn_FormFollow()
    ; Leash: too far from the spot breaks off and walks back (stops melee chasing foes away from escorts)
    If $g_i_MsnLeashR > 0 And Agent_GetDistanceToXY($g_f_MsnLeashX, $g_f_MsnLeashY) > $g_i_MsnLeashR Then
        Move($g_f_MsnLeashX, $g_f_MsnLeashY, 0)
        Return True
    EndIf
    ; A monk boss came into range: restart the fight so it's targeted first
    If $g_b_MsnMonkBossFirst And $g_i_MsnBossTried = 0 And Msn_MonkBoss($g_i_Vanquisher_FightRange) <> 0 Then Return True
    ; Only ignored models left: UAI's own count still includes them
    Return UBound($g_a_Vanquisher_IgnoreModels) > 0 And GetNumberOfFoesInRangeOfAgent(-2, $g_i_Vanquisher_FightRange) = 0
EndFunc

; ---- A monk boss first ($g_b_MsnMonkBossFirst, a mission's choice) ----
; Healer bosses drag fights out; model unknown, so any Monk-primary boss qualifies (model logged).

; Agent id of a Monk-primary foe boss in range, or 0
Func Msn_MonkBoss($a_i_Range)
    Local $l_a_Agents = Agent_GetAgentArray(0xDB)
    If Not IsArray($l_a_Agents) Then Return 0
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Primary") <> $MSN_MONK Or Not Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "HasBossGlow") Then ContinueLoop
        If Agent_GetDistance($l_a_Agents[$l_i_Idx]) <= $a_i_Range Then Return Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID")
    Next
    Return 0
EndFunc

; ---- A boss gone for (Nahpui Quarter's celestials, Tahnnakai Temple's bound souls) ----

; Hunts the boss model until dead (up to $a_i_MaxMs): to it if visible, else to its spot; not seen there in 20 s means
; already dead. True once dead or the mission is ending; False if we died or were stopped.
Global Const $MSN_BOSS_BODY_RANGE = 2500 ; its body this near its spot: killed on the way
Func Msn_KillBoss($a_i_Model, $a_f_X, $a_f_Y, $a_s_Name, $a_i_Map, $a_i_MaxMs)
    Msn_Log("Going for " & $a_s_Name & ".")
    $g_s_MsnMAt = $a_s_Name
    Local $l_h_Wait = TimerInit(), $l_h_AtSpot = 0, $l_b_Seen = False
    While TimerDiff($l_h_Wait) < $a_i_MaxMs
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Map_GetMapID() <> $a_i_Map Or Not Map_GetInstanceInfo("IsExplorable") Or Game_GetGameInfo("IsCinematic") Then Return True
        Local $l_i_Agent = Msn_LivingModel($a_i_Model)
        If $l_i_Agent <> 0 Then
            $l_b_Seen = True
        ElseIf $l_b_Seen Then
            Msn_Log($a_s_Name & " is dead (" & Round(TimerDiff($l_h_Wait) / 1000) & " s).")
            Return True
        ElseIf Msn_DeadModelNear($a_i_Model, $a_f_X, $a_f_Y, $MSN_BOSS_BODY_RANGE) Then
            ; Body found: skip the 20 s wait at its spot
            Msn_Log($a_s_Name & " is dead already (its body's by its spot).")
            Return True
        EndIf
        If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        ElseIf $l_i_Agent <> 0 Then
            Move(Agent_GetAgentInfo($l_i_Agent, "X"), Agent_GetAgentInfo($l_i_Agent, "Y"), 0)
            Sleep(300)
        ElseIf Agent_GetDistanceToXY($a_f_X, $a_f_Y) > 300 Then
            Move($a_f_X, $a_f_Y, 0)
            Sleep(300)
        Else
            If $l_h_AtSpot = 0 Then $l_h_AtSpot = TimerInit()
            If TimerDiff($l_h_AtSpot) > 20000 Then
                Msn_Log("No sign of " & $a_s_Name & " at its spot — taken as dead already.")
                Return True
            EndIf
            Sleep(500)
        EndIf
    WEnd
    Msn_Log("Couldn't kill " & $a_s_Name & " in " & Round($a_i_MaxMs / 60000) & " min — going on.")
    Return True
EndFunc

; A dead agent with this model within range of the spot (range matters: some boss models appear in several places)
Func Msn_DeadModelNear($a_i_Model, $a_f_X, $a_f_Y, $a_f_Range)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return False
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber") <> $a_i_Model Or Not Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "IsDead") Then ContinueLoop
        If ComputeDistance($a_f_X, $a_f_Y, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y")) <= $a_f_Range Then Return True
    Next
    Return False
EndFunc

; Agent id of a living agent with this model, or 0
Func Msn_LivingModel($a_i_Model)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber") <> $a_i_Model Or Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "IsDead") Then ContinueLoop
        Return $l_a_Agents[$l_i_Idx]
    Next
    Return 0
EndFunc

; ---- The heroes fanned out ($g_b_MsnFormations, a mission's choice) ----
; Heroes flagged apart around us against AoE, using Toolbox's "7 Hero Wide"/"Narrow" shapes (angle, distance from the
; facing toward the foes). Spots without a near-straight Pathfinder path are pulled in. Cleared after the fight unless
; held (Msn_FormHold).
Global Const $MSN_FORM_FOES = 1 ; foes in range to form up
Global $g_i_MsnFormFoes = $MSN_FORM_FOES ; per mission
; Per mission: "" Wide where it fits else Narrow; "Wide"/"Narrow" forces one
Global $g_s_MsnFormShape = ""
; Per mission: skip the Pathfinder check (maps where the outpost shares the map id and the check always fails)
Global $g_b_MsnFormNoCheck = False
; Per mission: foe range for the first flagging (0: $MSN_FORM_ENGAGE); too far leaves the heroes behind the group
Global $g_i_MsnFormRange = 0
; Default first flagging: only once a foe is this near, i.e. we're fighting it, not on first sight (flagging at
; fight range left the heroes standing out of aggro while we ran in)
Global Const $MSN_FORM_ENGAGE = 600
Global Const $MSN_FORM_REAIM = 600 ; moved this far from where it was set: set again where we are
; Slots for fewer than 7 heroes: middle first, wings last
Global Const $g_a_MsnFormOrder[7] = [3, 2, 4, 0, 5, 1, 6]

; Each fight turn: fan the heroes out facing the foes in range, unless already formed near here
Func Msn_FormFight($a_i_Range, $a_b_Log = True)
    If $g_b_MsnFormed And ($g_b_MsnFormHeld Or Agent_GetDistanceToXY($g_f_MsnFormX, $g_f_MsnFormY) <= $MSN_FORM_REAIM) Then Return
    Local $l_i_First = ($g_i_MsnFormRange > 0) ? $g_i_MsnFormRange : $MSN_FORM_ENGAGE
    If $l_i_First > $a_i_Range Then $l_i_First = $a_i_Range
    If Not $g_b_MsnFormed And GetNumberOfFoesInRangeOfAgent(-2, $l_i_First) < $g_i_MsnFormFoes Then Return
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return
    Local $l_f_SumX = 0, $l_f_SumY = 0, $l_i_Count = 0
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Or Agent_GetDistance($l_a_Agents[$l_i_Idx]) > $a_i_Range Then ContinueLoop
        $l_f_SumX += Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X")
        $l_f_SumY += Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y")
        $l_i_Count += 1
    Next
    If $l_i_Count = 0 Then Return
    Msn_FormSet($l_f_SumX / $l_i_Count, $l_f_SumY / $l_i_Count, $l_i_Count, Default, Default, $a_b_Log)
    $g_b_MsnFormOnUs = True
EndFunc

; Mid-fight: re-flag around us once we've moved on, so heroes aren't left behind. Not for a mission's spot or a
; hold; every 2 s at most.
Global Const $MSN_FORM_FOLLOW_MS = 2000
Func Msn_FormFollow()
    If Not $g_b_MsnFormFollow Or $g_b_MsnFormHeld Or ($g_b_MsnFormed And Not $g_b_MsnFormOnUs) Then Return
    If $g_h_MsnFormFollow <> 0 And TimerDiff($g_h_MsnFormFollow) < $MSN_FORM_FOLLOW_MS Then Return
    $g_h_MsnFormFollow = TimerInit()
    Msn_FormFight($g_i_Vanquisher_FightRange, Not $g_b_MsnFormed)
EndFunc

; Flags the heroes round us (or $a_f_AtX, $a_f_AtY), facing ($a_f_ToX, $a_f_ToY)
Func Msn_FormSet($a_f_ToX, $a_f_ToY, $a_i_Foes, $a_f_AtX = Default, $a_f_AtY = Default, $a_b_Log = True)
    $g_b_MsnFormOnUs = False
    Local $l_i_Heroes = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
    If $l_i_Heroes < 1 Then Return
    If $l_i_Heroes > 7 Then $l_i_Heroes = 7
    Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
    If Not IsKeyword($a_f_AtX) Then
        $l_f_X = $a_f_AtX
        $l_f_Y = $a_f_AtY
    EndIf
    Local $l_f_Ref = 0
    If ComputeDistance($l_f_X, $l_f_Y, $a_f_ToX, $a_f_ToY) > 1 Then $l_f_Ref = ATan2($a_f_ToY - $l_f_Y, $a_f_ToX - $l_f_X)
    Local $l_b_Check = _Vanquisher_PathfinderReady() And Not $g_b_MsnFormNoCheck
    Local $l_s_Shape = "Wide", $l_i_Pulled = 0, $l_a_Spots
    If $g_s_MsnFormShape = "Narrow" Then
        $l_s_Shape = "Narrow"
        $l_a_Spots = Msn_FormSpots($g_a_MsnFormNarrow, $l_i_Heroes, $l_f_X, $l_f_Y, $l_f_Ref)
        If $l_b_Check Then $l_i_Pulled = Msn_FormMisfits($l_a_Spots, $l_f_X, $l_f_Y, True)
    Else
        $l_a_Spots = Msn_FormSpots($g_a_MsnFormWide, $l_i_Heroes, $l_f_X, $l_f_Y, $l_f_Ref)
        If $g_s_MsnFormShape = "Wide" Then
            If $l_b_Check Then $l_i_Pulled = Msn_FormMisfits($l_a_Spots, $l_f_X, $l_f_Y, True)
        ElseIf $l_b_Check And Msn_FormMisfits($l_a_Spots, $l_f_X, $l_f_Y, False) > 0 Then
            $l_s_Shape = "Narrow"
            $l_a_Spots = Msn_FormSpots($g_a_MsnFormNarrow, $l_i_Heroes, $l_f_X, $l_f_Y, $l_f_Ref)
            $l_i_Pulled = Msn_FormMisfits($l_a_Spots, $l_f_X, $l_f_Y, True)
        EndIf
    EndIf
    For $l_i_Hero = 1 To $l_i_Heroes
        Party_CommandHero($l_i_Hero, $l_a_Spots[$l_i_Hero - 1][0], $l_a_Spots[$l_i_Hero - 1][1])
        Sleep(100)
    Next
    If $a_b_Log Then Msn_Log("Heroes fanned out (" & $l_s_Shape & ($l_i_Pulled > 0 ? ", " & $l_i_Pulled & " pulled in" : "") & ") against " & _
            $a_i_Foes & " foes near " & $g_s_MsnMAt & ".")
    $g_a_MsnFormSpots = $l_a_Spots
    $g_b_MsnFormed = True
    $g_f_MsnFormX = $l_f_X
    $g_f_MsnFormY = $l_f_Y
EndFunc

; Hero spots ([n][2], hero n in row n - 1) for the shape, facing $a_f_Ref (radians)
Func Msn_FormSpots(Const ByRef $a_a_Shape, $a_i_Heroes, $a_f_X, $a_f_Y, $a_f_Ref)
    Local $l_a_Spots[$a_i_Heroes][2]
    For $l_i_Hero = 1 To $a_i_Heroes
        Local $l_i_Slot = ($a_i_Heroes = 7) ? $l_i_Hero - 1 : $g_a_MsnFormOrder[$l_i_Hero - 1]
        Local $l_f_Angle = $a_f_Ref - $a_a_Shape[$l_i_Slot][0] * 3.14159265358979 / 180
        $l_a_Spots[$l_i_Hero - 1][0] = $a_f_X + $a_a_Shape[$l_i_Slot][1] * Cos($l_f_Angle)
        $l_a_Spots[$l_i_Hero - 1][1] = $a_f_Y + $a_a_Shape[$l_i_Slot][1] * Sin($l_f_Angle)
    Next
    Return $l_a_Spots
EndFunc

; Count of spots that don't fit; $a_b_PullIn moves each halfway in, or onto us if that doesn't fit either
Func Msn_FormMisfits(ByRef $a_a_Spots, $a_f_X, $a_f_Y, $a_b_PullIn)
    Local $l_i_Misfits = 0
    For $l_i_Idx = 0 To UBound($a_a_Spots) - 1
        If Msn_FormFits($a_a_Spots[$l_i_Idx][0], $a_a_Spots[$l_i_Idx][1], $a_f_X, $a_f_Y) Then ContinueLoop
        $l_i_Misfits += 1
        If Not $a_b_PullIn Then ContinueLoop
        Local $l_f_HalfX = ($a_a_Spots[$l_i_Idx][0] + $a_f_X) / 2, $l_f_HalfY = ($a_a_Spots[$l_i_Idx][1] + $a_f_Y) / 2
        If Not Msn_FormFits($l_f_HalfX, $l_f_HalfY, $a_f_X, $a_f_Y) Then
            $l_f_HalfX = $a_f_X
            $l_f_HalfY = $a_f_Y
        EndIf
        $a_a_Spots[$l_i_Idx][0] = $l_f_HalfX
        $a_a_Spots[$l_i_Idx][1] = $l_f_HalfY
    Next
    Return $l_i_Misfits
EndFunc

; Reachable spot: the Pathfinder path ends by it and is at most 40% (+100) longer than the straight line
Func Msn_FormFits($a_f_X, $a_f_Y, $a_f_FromX, $a_f_FromY)
    Local $l_a_Path = _Vanquisher_FindWalkPath($a_f_X, $a_f_Y, -1, $a_f_FromX, $a_f_FromY, True)
    If @error Or Not IsArray($l_a_Path) Or UBound($l_a_Path) = 0 Then Return False
    Local $l_i_Last = UBound($l_a_Path) - 1
    If ComputeDistance($l_a_Path[$l_i_Last][0], $l_a_Path[$l_i_Last][1], $a_f_X, $a_f_Y) > 100 Then Return False
    Local $l_f_Len = ComputeDistance($a_f_FromX, $a_f_FromY, $l_a_Path[0][0], $l_a_Path[0][1])
    For $l_i_Idx = 1 To $l_i_Last
        $l_f_Len += ComputeDistance($l_a_Path[$l_i_Idx - 1][0], $l_a_Path[$l_i_Idx - 1][1], $l_a_Path[$l_i_Idx][0], $l_a_Path[$l_i_Idx][1])
    Next
    Return $l_f_Len <= ComputeDistance($a_f_FromX, $a_f_FromY, $a_f_X, $a_f_Y) * 1.4 + 100
EndFunc

Func Msn_FormClear()
    If Not $g_b_MsnFormed Then Return
    Msn_GcUnflagHeroes()
    $g_b_MsnFormed = False
EndFunc

; Keeps the formation up between fights (waves at one spot); False clears it
Func Msn_FormHold($a_b_Hold)
    $g_b_MsnFormHeld = $a_b_Hold
    If Not $a_b_Hold Then Msn_FormClear()
EndFunc

; ---- Chaos Storm ($g_b_MsnDodgeStorms, a mission's choice) ----
; When a foe finishes casting Chaos Storm, assume it landed on us and step $MSN_STORM_CLEAR away from the caster
; until it expires (the following hero comes out too).
Global $g_b_MsnDodgeStorms = False
Global Const $MSN_STORM_CLEAR = 500, $MSN_STORM_MS = 11000, $MSN_STORM_SEEN = 1500
Global $g_i_MsnStormCaster = 0
Global $g_f_MsnStormX = 0, $g_f_MsnStormY = 0, $g_f_MsnStormFromX = 0, $g_f_MsnStormFromY = 0, $g_h_MsnStorm = 0

Func Msn_DodgeStorm()
    If Not $g_b_MsnDodgeStorms Then Return
    ; A cast seen finishing: the storm's down where we stand
    If $g_i_MsnStormCaster <> 0 Then
        If Agent_GetAgentPtr($g_i_MsnStormCaster) = 0 Or Agent_GetAgentInfo($g_i_MsnStormCaster, "IsDead") Or _
                Agent_GetAgentInfo($g_i_MsnStormCaster, "Skill") <> $GC_I_SKILL_ID_CHAOS_STORM Then
            $g_f_MsnStormX = Agent_GetAgentInfo(-2, "X")
            $g_f_MsnStormY = Agent_GetAgentInfo(-2, "Y")
            $g_f_MsnStormFromX = Agent_GetAgentInfo($g_i_MsnStormCaster, "X")
            $g_f_MsnStormFromY = Agent_GetAgentInfo($g_i_MsnStormCaster, "Y")
            $g_h_MsnStorm = TimerInit()
            $g_i_MsnStormCaster = 0
            Msn_Log("Chaos Storm down where we stand — stepping out of it.")
        EndIf
    Else
        Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
        If IsArray($l_a_Agents) Then
            For $l_i_Idx = 1 To $l_a_Agents[0]
                If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Skill") <> $GC_I_SKILL_ID_CHAOS_STORM Then ContinueLoop
                If Not EnemyFilter($l_a_Agents[$l_i_Idx]) And Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Allegiance") <> 3 Then ContinueLoop
                If Agent_GetDistance($l_a_Agents[$l_i_Idx]) > $MSN_STORM_SEEN Then ContinueLoop
                $g_i_MsnStormCaster = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID")
                ExitLoop
            Next
        EndIf
    EndIf
    ; Out of a storm that's still there
    If $g_h_MsnStorm = 0 Or TimerDiff($g_h_MsnStorm) > $MSN_STORM_MS Then Return
    If Agent_GetDistanceToXY($g_f_MsnStormX, $g_f_MsnStormY) >= $MSN_STORM_CLEAR Then Return
    Local $l_f_DX = $g_f_MsnStormX - $g_f_MsnStormFromX, $l_f_DY = $g_f_MsnStormY - $g_f_MsnStormFromY
    Local $l_f_Len = Sqrt($l_f_DX ^ 2 + $l_f_DY ^ 2)
    If $l_f_Len < 1 Then
        $l_f_DX = 0
        $l_f_DY = 1
        $l_f_Len = 1
    EndIf
    Local $l_f_ToX = $g_f_MsnStormX + $l_f_DX / $l_f_Len * ($MSN_STORM_CLEAR + 100)
    Local $l_f_ToY = $g_f_MsnStormY + $l_f_DY / $l_f_Len * ($MSN_STORM_CLEAR + 100)
    Local $l_h_Step = TimerInit()
    While Agent_GetDistanceToXY($g_f_MsnStormX, $g_f_MsnStormY) < $MSN_STORM_CLEAR And TimerDiff($l_h_Step) < 3000
        If GetIsDead(-2) Then Return
        Move($l_f_ToX, $l_f_ToY, 0)
        Sleep(200)
    WEnd
EndFunc

; Holds position, fighting, until the mission ends (cinematic or map change), up to $a_i_WaitMs. True if it ended.
Func Msn_MissionAwaitEnd($a_i_Map, $a_i_WaitMs)
    Msn_Log("Waiting up to " & Round($a_i_WaitMs / 1000) & " s for the mission to end.")
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $a_i_WaitMs
        If Game_GetGameInfo("IsCinematic") Or Not Map_GetInstanceInfo("IsExplorable") Or Map_GetMapID() <> $a_i_Map Then Return True
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        Sleep(500)
    WEnd
    Return False
EndFunc

; Agent id of the gadget with this gadget id nearest the spot, or 0
Func Msn_MissionGadget($a_i_GadgetID, $a_f_X, $a_f_Y)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_GADGET)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Best = 0, $l_f_Best = 1e12
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "GadgetID") <> $a_i_GadgetID Then ContinueLoop
        Local $l_f_Dist = ComputeDistance($a_f_X, $a_f_Y, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y"))
        If $l_f_Dist < $l_f_Best Then
            $l_f_Best = $l_f_Dist
            $l_i_Best = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID")
        EndIf
    Next
    Return $l_i_Best
EndFunc

; With "Turn in faction" on: turns in Kurzick/Luxon faction within $MSN_FACTION_MARGIN of the cap before each run
; (MVR's 10k threshold would mean a trip every few quests here).
Global Const $MSN_FACTION_MARGIN = 20000
Global $g_b_MsnNoFactionTurnIn = False ; set while a storyline needs the unspent faction
Func Msn_TurnInFaction()
    If $g_b_MsnNoFactionTurnIn Then Return
    If Not $Bool_Donate Or $g_b_Vanquisher_FactionTurnInFailed Then Return
    If GetMaxKurzickFaction() > 0 And GetKurzickFaction() >= $VANQUISHER_FACTION_DONATE_CHUNK And GetKurzickFaction() > GetMaxKurzickFaction() - $MSN_FACTION_MARGIN Then
        Msn_Log("Kurzick faction " & GetKurzickFaction() & " of " & GetMaxKurzickFaction() & " — turning it in at House zu Heltzer first (" & ($Bool_FactionResource ? "Amber" : "donating") & ").")
        TurnInFactionKurzick()
    EndIf
    If Msn_ShouldStop() Or $g_b_Vanquisher_FactionTurnInFailed Then Return
    If GetMaxLuxonFaction() > 0 And GetLuxonFaction() >= $VANQUISHER_FACTION_DONATE_CHUNK And GetLuxonFaction() > GetMaxLuxonFaction() - $MSN_FACTION_MARGIN Then
        Msn_Log("Luxon faction " & GetLuxonFaction() & " of " & GetMaxLuxonFaction() & " — turning it in at Cavalon first (" & ($Bool_FactionResource ? "Jadeite" : "donating") & ").")
        TurnInFactionLuxon()
    EndIf
EndFunc

; Resets engine and per-mission state at the start of an instance
Func Msn_MissionStart()
    Global $boolrun
    $boolrun = True ; the engine's moves and fights stop when it's False
    If $g_s_MsnCarryOn = "" Then Msn_SaveStep(0) ; fresh go (missions that enter their own way)
    $g_b_Vanquisher_AbortRoute = False
    $g_i_Vanquisher_RouteMap = 0
    $g_b_Vanquisher_TransitOnly = True ; no vanquish bookkeeping
    $g_b_Vanquisher_CombatAIReady = False ; recache the skill bar (stale after a wipe, nothing was cast)
    $g_b_MsnConsetNone = False
    $g_b_MsnResScrollNone = False
    $g_h_MsnResScroll = 0
    $g_s_MsnFightHook = ""
    $g_s_MsnFightTick = ""
    $g_b_MsnNoLoot = False
    $g_s_UAI_HeldSkills = "|"
    $g_i_MsnLeashR = 0
    $g_b_Vanquisher_SkipCoins = False
    Local $l_a_None[0]
    $g_a_Vanquisher_IgnoreModels = $l_a_None
    $g_a_MsnPriorityModels = $l_a_None
    $g_b_MsnDodgeStorms = False
    $g_b_MsnMonkBossFirst = False
    $g_i_MsnBossTried = 0
    $g_i_MsnBossLogged = 0
    $g_b_MsnFightGaveUp = False
    $g_s_MsnGaveUpFoes = "|"
    $g_b_MsnFormations = False
    $g_i_MsnFormFoes = $MSN_FORM_FOES
    $g_s_MsnFormShape = ""
    $g_b_MsnFormNoCheck = False
    $g_i_MsnFormRange = 0
    $g_b_MsnFormFollow = True
    $g_b_MsnFormed = False
    $g_b_MsnFormHeld = False
    $g_i_MsnStormCaster = 0
    $g_h_MsnStorm = 0
    $g_b_Vanquisher_ConsetAppliedThisZone = False
    $g_b_Vanquisher_BirdsEyeAppliedThisZone = False ; otherwise left "done" from the last zone
    $g_i_Vanquisher_BirdsEyeMisses = 0
    For $l_i_Idx = 0 To UBound($g_a_Vanquisher_BUUsedThisZone) - 1
        $g_a_Vanquisher_BUUsedThisZone[$l_i_Idx] = False
    Next
    Msn_MissionConsumables(True)
EndFunc

; Multibox: how many followers lack quest $a_i_Quest (0 when not leading a party)
Func Msn_PartyQuestLacking($a_i_Quest)
    If $g_s_MsnPartyQuestLack = "" Then Return 0
    Return Call($g_s_MsnPartyQuestLack, $a_i_Quest)
EndFunc

; Multibox: after the leader got quest $a_i_Quest from an NPC, the followers get it from the same NPC and dialogs
; ($a_s_Dialogs: "0x64D,0x330"). Nothing when not leading a party.
Func Msn_PartyQuestFetch($a_i_Quest, $a_i_Npc, $a_f_X, $a_f_Y, $a_s_Dialogs)
    If $g_s_MsnPartyQuestFetch = "" Then Return
    Call($g_s_MsnPartyQuestFetch, $a_i_Quest, $a_i_Npc, $a_f_X, $a_f_Y, $a_s_Dialogs)
EndFunc
