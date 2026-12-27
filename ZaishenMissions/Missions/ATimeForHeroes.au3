#include-once

; A Time for Heroes (Zaishen Mission 1010), EotN quest 869: the Great Destroyer. Recorded run plus the user's notes.
; - Quest from the Scrying Pool if missing (0x64D, 0x365). Central Transfer Chamber (652): High Priest Alkar (6227)
;   0x86, 0x84 takes the party in (map 673).
; - The first Destroyers (three Destroyers of Lives in the pools by the entrance, and those with them) are cleared from
;   the shore before going near the Great Destroyer (npc 6132), who is left out of fights till then.
; - The boss: heroes fanned out (only for him, not the pools). Pain Inverter, if it's on the bar, is kept from the fight AI and cast by us on him as
;   he starts a damaging skill (Searing Breath, Lava Blast, Flame Jet), so the hit lands and he takes it back. Never
;   during Lava Wave (submerged, immune). No interrupts from us: the heroes' AI uses theirs.
; - His death ends the quest; the game takes the party to the Epilogue (710): Droknar's reward, then travelled out of.

Global Const $MSN_ATFH_QUEST = 869
Global Const $MSN_ATFH_POOL_QUEST = 0x365
Global Const $MSN_ATFH_OUTPOST = 652 ; Central Transfer Chamber
Global Const $MSN_ATFH_MAP = 673
Global Const $MSN_ATFH_EPILOGUE = 710
Global Const $MSN_ATFH_ATTEMPTS = 2
Global Const $MSN_ATFH_ALKAR = 6227, $MSN_ATFH_ALKAR_X = -5, $MSN_ATFH_ALKAR_Y = -911
Global Const $MSN_ATFH_GD = 6132, $MSN_ATFH_GD_X = -14574, $MSN_ATFH_GD_Y = 14698
Global Const $MSN_ATFH_PAIN_INVERTER = 2418
; His skills worth turning back on him (the hit has to land): Searing Breath, Lava Blast, Flame Jet (HM)
Global Const $MSN_ATFH_HITS = "|2331|2364|2345|"
; He's huge: casts from the recorded stand (1196 from his centre) land, so his centre can be well past spell range
Global Const $MSN_ATFH_PI_RANGE = 1500
Global Const $MSN_ATFH_POOL_NEAR = 1000 ; foes this near a pool are its group
Global Const $MSN_ATFH_CLEAR_MS = 3 * 60000 ; per pool
Global Const $MSN_ATFH_BOSS_MS = 8 * 60000
; Where the Destroyers of Lives sat in the pools by the entrance (killed there, recorded)
Global Const $g_a_MsnAtfhPools[3][2] = [[-14690, 17456], [-16163, 16883], [-14730, 16604]]
; Where the boss is fought: the side the party comes in, as in the recorded run that killed him (23 s after getting
; there: stood at -14657,15891, coming straight down from the shore, heroes round about). The heroes held just behind us there, spread, never fanned out toward him (Wide
; flags put them in the middle of the room, over-aggroed and died); fights leashed to the stand, never walked into him.
Global Const $MSN_ATFH_STAND_X = -14657, $MSN_ATFH_STAND_Y = 15891
; Where the heroes stood in that run
Global Const $g_a_MsnAtfhHeroSpots[7][2] = [[-14543, 16247], [-14389, 15934], [-14399, 16039], [-14637, 15872], [-14817, 15836], _
        [-14672, 16000], [-15112, 15854]]
Global Const $MSN_ATFH_LEASH = 400
; From the shore straight down to the stand (the recorded way)
Global Const $g_a_MsnAtfhToStand[4][2] = [[-15039, 17452], [-14888, 17202], [-14789, 16418], [$MSN_ATFH_STAND_X, $MSN_ATFH_STAND_Y]]

; The recorded way in: to the shore (index 15), then on to where the boss was fought
Global Const $MSN_ATFH_SHORE = 15
Global Const $g_a_MsnAtfhPath[22][2] = [ _
    [-18133, 20011], [-17806, 20026], [-17472, 20041], [-17143, 20002], [-16821, 19912], [-16499, 19811], [-16184, 19706], _
    [-15924, 19538], [-15694, 19316], [-15540, 19058], [-15303, 18863], [-15126, 18572], [-15298, 18284], [-15474, 18000], _
    [-15380, 17714], [-15133, 17508], [-14899, 17296], [-14861, 16990], [-14821, 16667], [-14779, 16337], [-14738, 16008], _
    [-14657, 15891]]

Global $g_i_MsnAtfhPiSlot = 0, $g_i_MsnAtfhPiCasts = 0
; Central Transfer Chamber: from where the party arrives to High Priest Alkar, and from the chamber's way out to him
Global Const $g_a_MsnAtfhToAlkar[8][2] = [[-1858, 2863], [-1400, 2250], [-900, 1700], [-850, 950], [-1150, 250], [-950, -50], _
        [-400, -600], [17, -820]]
Global Const $g_a_MsnAtfhOutToAlkar[13][2] = [[45, 4049], [250, 4050], [1000, 4050], [1550, 4000], [1550, 3450], [1550, 2700], _
        [1150, 2300], [900, 1600], [1250, 1200], [1250, 450], [1000, 100], [550, -250], [17, -820]]

; True once completed; False when out of attempts or stopped
Func Msn_RunATimeForHeroes()
    For $l_i_Attempt = 1 To Msn_Attempts($MSN_ATFH_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_ATFH_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        Local $l_h_Load = TimerInit()
        While (Map_GetInstanceInfo("IsLoading") Or Agent_GetAgentPtr(-2) = 0) And TimerDiff($l_h_Load) < 30000
            Sleep(500)
        WEnd
        Sleep(2000)
        If Map_GetMapID() = $MSN_ATFH_EPILOGUE Then Return Msn_AtfhFinish()
        If Map_GetMapID() = $MSN_ATFH_MAP And Map_GetInstanceInfo("IsExplorable") And Quest_GetQuestInfo($MSN_ATFH_QUEST, "HasQuest") Then
            Msn_Log("Already in A Time for Heroes — carrying on from here.")
            If Msn_AtfhInside(True) Then Return True
        Else
            If Not Msn_PoolQuest($MSN_ATFH_QUEST, $MSN_ATFH_POOL_QUEST, "A Time for Heroes") Then Return False
            If Not Msn_TravelInto($MSN_ATFH_OUTPOST, "Central Transfer Chamber") Then Return False
            If Not Msn_SetMissionMode() Then Return False
            Msn_Log("A Time for Heroes (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_ATFH_ATTEMPTS) & "): to High Priest Alkar.")
            Sleep(3000)
            If Msn_AtfhEnter() Then
                If Msn_AtfhInside() Then Return True
            Else
                Msn_Log("High Priest Alkar didn't take us in.")
            EndIf
        EndIf
        If Msn_ShouldStop() Then Return False
        If Map_GetInstanceInfo("IsExplorable") Then Msn_LeaveMission($MSN_ATFH_OUTPOST)
    Next
    Return False
EndFunc

; Alkar 0x86, 0x84; asked again from beside him till the mission loads. True once in.
Func Msn_AtfhEnter()
    Msn_SaveStep(0)
    If Agent_GetDistanceToXY($MSN_ATFH_ALKAR_X, $MSN_ATFH_ALKAR_Y) > 800 Then
        If Msn_HsPathDist($g_a_MsnAtfhOutToAlkar) < Msn_HsPathDist($g_a_MsnAtfhToAlkar) Then
            If Not Msn_DdpOutpostWalk($g_a_MsnAtfhOutToAlkar) Then Return False
        ElseIf Not Msn_DdpOutpostWalk($g_a_MsnAtfhToAlkar) Then
            Return False
        EndIf
    EndIf
    For $l_i_Try = 1 To 4
        If Msn_ShouldStop() Then Return False
        If $l_i_Try > 1 Then
            Msn_Log("Not in yet — up to High Priest Alkar again (try " & $l_i_Try & " of 4).")
            If Not Msn_OutpostSettled($MSN_ATFH_OUTPOST, 15000) Then Return False
            Msn_WalkUpTo($MSN_ATFH_ALKAR_X, $MSN_ATFH_ALKAR_Y, $l_i_Try)
        EndIf
        If Msn_TalkToNpc($MSN_ATFH_ALKAR, $MSN_ATFH_ALKAR_X, $MSN_ATFH_ALKAR_Y, "High Priest Alkar") Then
            Sleep(1000)
            Ui_Dialog(0x86) ; "We plan to strike the Great Destroyer head on."
            Sleep(1000)
            Ui_Dialog(0x84) ; "The Great Destroyer must be stopped."
        EndIf
        If Msn_AtcAwaitMap($MSN_ATFH_MAP, 30000) Then Return True
    Next
    Return False
EndFunc

; In the mission. True once the Great Destroyer's dead and the quest's done.
Func Msn_AtfhInside($a_b_Resume = False)
    Msn_MissionStart()
    ; Settled: loaded, near the spawn and the quest back in the log (it reads empty mid-load, which looks like "done")
    Local $l_h_Settle = TimerInit()
    While TimerDiff($l_h_Settle) < 30000
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        If Not Map_GetInstanceInfo("IsLoading") And Agent_GetAgentPtr(-2) <> 0 And Quest_GetQuestInfo($MSN_ATFH_QUEST, "HasQuest") _
                And ($a_b_Resume Or Agent_GetDistanceToXY($g_a_MsnAtfhPath[0][0], $g_a_MsnAtfhPath[0][1]) < 2000) Then ExitLoop
        Sleep(250)
    WEnd
    Sleep(1000)
    Story_SettleCinematics(2000, 120000)
    $g_b_MsnFormations = False ; fanned out only against the boss (Msn_AtfhSteps), not the pool Destroyers
    $g_i_MsnAtfhPiCasts = 0
    $g_i_MsnAtfhPiSlot = Msn_AtfhPiSlot()
    If $g_i_MsnAtfhPiSlot > 0 Then
        $g_s_UAI_HeldSkills = "|" & $MSN_ATFH_PAIN_INVERTER & "|" ; ours, for the boss
        Msn_Log("Pain Inverter in slot " & $g_i_MsnAtfhPiSlot & " — kept for the Great Destroyer.")
    Else
        Msn_Log("No Pain Inverter on the bar — fighting the Great Destroyer without it.")
    EndIf
    Local $l_b_Done = Msn_AtfhSteps()
    $g_s_UAI_HeldSkills = "|"
    $g_s_MsnFightTick = ""
    Local $l_a_None[0]
    $g_a_Vanquisher_IgnoreModels = $l_a_None
    Party_CancelAll()
    Msn_FormHold(False)
    $g_b_MsnFormations = False
    $g_b_Vanquisher_TransitOnly = False
    Return $l_b_Done
EndFunc

Func Msn_AtfhSteps()
    ; The Destroyers first, him left out of every fight till they're done
    Local $l_a_Leave[1] = [$MSN_ATFH_GD], $l_a_None[0]
    $g_a_Vanquisher_IgnoreModels = $l_a_Leave
    If Not Msn_MissionWalk($g_a_MsnAtfhPath, Msn_NearestPoint($g_a_MsnAtfhPath, 0, $MSN_ATFH_SHORE), $MSN_ATFH_SHORE, "To the shore") Then Return Msn_AtfhEnded()
    For $l_i_Pool = 0 To UBound($g_a_MsnAtfhPools) - 1
        If Msn_AtfhOver() Then Return Msn_AtfhFinish()
        If Not Msn_AtfhClearPool($l_i_Pool) Then Return Msn_AtfhEnded()
    Next
    $g_a_Vanquisher_IgnoreModels = $l_a_None
    Msn_Log("The first Destroyers are down — on to the Great Destroyer.")
    $g_b_MsnFormations = False ; heroes held behind us on the west side (Msn_AtfhBoss), not fanned out
    $g_s_MsnFightTick = "Msn_AtfhPainTick"
    If Not Msn_AtfhBoss() Then Return Msn_AtfhEnded()
    Return Msn_AtfhFinish()
EndFunc

; Foes (not him) within range of a spot
Func Msn_AtfhFoesNear($a_f_X, $a_f_Y, $a_f_Range)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Count = 0
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber") = $MSN_ATFH_GD Then ContinueLoop
        If ComputeDistance($a_f_X, $a_f_Y, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y")) <= $a_f_Range Then $l_i_Count += 1
    Next
    Return $l_i_Count
EndFunc

; A pool's Destroyers: walked toward till they're in reach, fought till none are left by it. True once clear.
Func Msn_AtfhClearPool($a_i_Pool)
    Local $l_f_X = $g_a_MsnAtfhPools[$a_i_Pool][0], $l_f_Y = $g_a_MsnAtfhPools[$a_i_Pool][1]
    $g_s_MsnMAt = "the pool Destroyers (" & ($a_i_Pool + 1) & " of 3)"
    Local $l_h_Pool = TimerInit(), $l_b_Said = False
    While TimerDiff($l_h_Pool) < $MSN_ATFH_CLEAR_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_AtfhOver() Then Return True
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
            ContinueLoop
        EndIf
        If Msn_AtfhFoesNear($l_f_X, $l_f_Y, $MSN_ATFH_POOL_NEAR) = 0 Then
            If $l_b_Said Then Msn_Log("Pool " & ($a_i_Pool + 1) & " is clear.")
            Return True
        EndIf
        If Not $l_b_Said Then Msn_Log("Destroyers at pool " & ($a_i_Pool + 1) & " — clearing them before the boss.")
        $l_b_Said = True
        ; Up to the pool's edge, not into it
        Move($l_f_X, $l_f_Y, 0)
        Sleep(300)
    WEnd
    Msn_Log("Pool " & ($a_i_Pool + 1) & " not cleared in " & Round($MSN_ATFH_CLEAR_MS / 60000) & " min — on to the boss anyway.")
    Return True
EndFunc

; The boss: down the west side to the stand, heroes held just behind us there, fought from there (leashed; Pain
; Inverter by the fight tick) till he's dead. Never walked toward him into the middle.
Func Msn_AtfhBoss()
    $g_s_MsnMAt = "the Great Destroyer"
    If Not Msn_MissionWalk($g_a_MsnAtfhToStand, Msn_NearestPoint($g_a_MsnAtfhToStand, 0, UBound($g_a_MsnAtfhToStand) - 1), _
            UBound($g_a_MsnAtfhToStand) - 1, "To the stand") Then Return Msn_AtfhOver()
    Msn_Log("At the stand on the side we came in — the heroes on their recorded spots round us, fighting him from here.")
    Msn_AtfhFlagBehind()
    $g_f_MsnLeashX = $MSN_ATFH_STAND_X
    $g_f_MsnLeashY = $MSN_ATFH_STAND_Y
    $g_i_MsnLeashR = $MSN_ATFH_LEASH
    Local $l_h_Boss = TimerInit(), $l_b_Done = False
    While TimerDiff($l_h_Boss) < $MSN_ATFH_BOSS_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then ExitLoop
        If Msn_AtfhOver() Then
            $l_b_Done = True
            ExitLoop
        EndIf
        $g_s_MsnMAt = "the Great Destroyer"
        Msn_AtfhPainTick()
        If Msn_FoesToFight(2000) > 0 Then
            Msn_MissionFight($MSN_ATFH_STAND_X, $MSN_ATFH_STAND_Y, 2000)
            ContinueLoop
        EndIf
        ; Nothing in reach (he's under, or out of range): back to the stand and wait for him there
        If Agent_GetDistanceToXY($MSN_ATFH_STAND_X, $MSN_ATFH_STAND_Y) > 150 Then Move($MSN_ATFH_STAND_X, $MSN_ATFH_STAND_Y, 0)
        Sleep(300)
    WEnd
    $g_i_MsnLeashR = 0
    Msn_GcUnflagHeroes()
    If $l_b_Done Then Return True
    If TimerDiff($l_h_Boss) >= $MSN_ATFH_BOSS_MS Then Msn_Log("The Great Destroyer's not dead in " & Round($MSN_ATFH_BOSS_MS / 60000) & " min.")
    Return Msn_AtfhOver()
EndFunc

; The heroes on the spots they stood on in the recorded winning run, not on one point and not fanned out toward him
Func Msn_AtfhFlagBehind()
    Local $l_i_Heroes = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
    For $l_i_Hero = 1 To ($l_i_Heroes > 7 ? 7 : $l_i_Heroes)
        Party_CommandHero($l_i_Hero, $g_a_MsnAtfhHeroSpots[$l_i_Hero - 1][0], $g_a_MsnAtfhHeroSpots[$l_i_Hero - 1][1])
        Sleep(100)
    Next
EndFunc

; Pain Inverter's slot on our bar, 0 if it isn't there
Func Msn_AtfhPiSlot()
    For $l_i_Slot = 1 To 8
        If Skill_GetSkillbarInfo($l_i_Slot, "SkillID") = $MSN_ATFH_PAIN_INVERTER Then Return $l_i_Slot
    Next
    Return 0
EndFunc

; Fight tick (and each boss turn): Pain Inverter on him as he starts a damaging skill, recharged and in range. Never
; while he's under (Lava Wave is not one of the hits, so a cast never starts then).
Func Msn_AtfhPainTick()
    If $g_i_MsnAtfhPiSlot = 0 Then Return False
    Local $l_p_GD = Msn_LivingModel($MSN_ATFH_GD)
    If $l_p_GD = 0 Then Return False
    Local $l_i_Skill = Agent_GetAgentInfo($l_p_GD, "Skill")
    If $l_i_Skill = 0 Or Not StringInStr($MSN_ATFH_HITS, "|" & $l_i_Skill & "|") Then Return False
    If Not Skill_GetSkillbarInfo($g_i_MsnAtfhPiSlot, "IsRecharged") Then Return False
    If Agent_GetDistance($l_p_GD) > $MSN_ATFH_PI_RANGE Or GetIsDead(-2) Then Return False
    Local $l_i_ID = Agent_GetAgentInfo($l_p_GD, "ID"), $l_f_HP = Agent_GetAgentInfo($l_p_GD, "HP")
    Skill_UseSkill($g_i_MsnAtfhPiSlot, $l_i_ID)
    $g_i_MsnAtfhPiCasts += 1
    Msn_Log("Pain Inverter on the Great Destroyer as he casts skill " & $l_i_Skill & " (" & $g_i_MsnAtfhPiCasts & "; his health " & Round($l_f_HP * 100) & "%).")
    Sleep(1200)
    Return False
EndFunc

; The quest's reward given (it leaves the log), his end cinematic, or the Epilogue. Not just "out of 673": a wipe
; also leaves it (back to the Central Transfer Chamber, the go's lost).
Func Msn_AtfhOver()
    If Map_GetInstanceInfo("IsLoading") Then Return False
    If Map_GetMapID() = $MSN_ATFH_EPILOGUE Then Return True
    If Map_GetMapID() <> $MSN_ATFH_MAP Then Return False
    Return Not Quest_GetQuestInfo($MSN_ATFH_QUEST, "HasQuest") Or Game_GetGameInfo("IsCinematic")
EndFunc

; Done: past the cinematic into the Epilogue, where the party stays for Droknar's reward (Story_DroknarReward).
; True once the quest's done.
Func Msn_AtfhFinish()
    If Not Msn_AtfhOver() Then Return False
    Msn_Log("A Time for Heroes is done.")
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 180000
        If Msn_ShouldStop() Then Return False
        If Map_GetMapID() = $MSN_ATFH_EPILOGUE And Not Map_GetInstanceInfo("IsLoading") And Not Game_GetGameInfo("IsCinematic") Then ExitLoop
        If Map_GetInstanceInfo("IsOutpost") And Not Map_GetInstanceInfo("IsLoading") Then ExitLoop
        If Game_GetGameInfo("IsCinematic") Or Story_OnCinematicMap() Then Cinematic_SkipCinematic()
        Sleep(1000)
    WEnd
    If Map_GetMapID() = $MSN_ATFH_EPILOGUE Then
        Msn_Log("In the Epilogue.")
        Sleep(2000)
        Return True
    EndIf
    Msn_Log("The Epilogue didn't load (map " & Map_GetMapID() & ").")
    Return Not Quest_GetQuestInfo($MSN_ATFH_QUEST, "HasQuest")
EndFunc

; A step failed: True only if the quest got done anyway (over for 5 s running). A wipe ends the go: the game sends
; the party back to the Central Transfer Chamber, and the next go starts from there.
Func Msn_AtfhEnded()
    If Msn_ShouldStop() Then Return False
    If Msn_PartyWiped() Or Map_GetMapID() = $MSN_ATFH_OUTPOST Then
        Msn_Log("The party wiped — back in the Central Transfer Chamber.")
        Return False
    EndIf
    Local $l_h_Over = TimerInit()
    While TimerDiff($l_h_Over) < 5000
        If Not Msn_AtfhOver() Then Return False
        Sleep(250)
    WEnd
    Return Msn_AtfhFinish()
EndFunc
