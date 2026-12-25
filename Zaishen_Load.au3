#include-once

; Zaishen mission runtime for the Eye of the North story missions.
; The vanquish map scripts are not loaded. Zone exits are stubbed in EotnStubs.au3.

#include <Array.au3>
#include <Crypt.au3>
#include <Date.au3>
#include <EditConstants.au3>
#include <File.au3>
#include <GuiEdit.au3>
#include <GuiRichEdit.au3>
#include <Math.au3>
#include <ScrollBarsConstants.au3>
#include <String.au3>
#include <WindowsConstants.au3>

Global $boolrun = False

; Names the imported engine reads. The Zaishen window declares the sell and travel ones.
Global $LeaderName = ""
Global $Map_To_Zone = 0
Global $Map_To_Farm = 0
Global $AvgTime[1] = [0]
Global $ModelID = 0
Global $isBlueSell = False
Global $isPurpleSell = False
Global $isGoldSell = False
Global $isBlackSell = False
Global $isWhiteSell = False
Global $isOtherSell = False
Global $isCSalvSell = False
Global $isCBagSell = False
Global $isCollSell = False
Global $isPconsSell = False
Global Const $g_a_MsnProfessionNames[11] = ["", "Warrior", "Ranger", "Monk", "Necromancer", "Mesmer", "Elementalist", "Assassin", "Ritualist", "Paragon", "Dervish"]
Global Const $g_a_MsnAuguryTemplates[11] = ["", "OQITEZKbHSXcXsW05oX76A4K4B", "OgATcV8lZSXcXsW05oX76A4K4BA", "OwITgTbCZSXcXsW05oX76A4K4B", "OAJTgTbaYSXcXsW05oX76A4K4B", "OQJTgTbCYSXcXsW05oX76A4K4B", "OgJTgTbyYSXcXsW05oX76A4K4B", "OwJjglW5IT6i7i1iOH9aXHAXBP", "OAKjglWJJT6i7i1iOH9aXHAXBP", "OQKjglWZJT6i7i1iOH9aXHAXBP", "OgKjglWJLT6i7i1iOH9aXHAXBP"]
Global Const $g_a_MsnIsRunnerTemplates[11] = ["", "", "", "", "", "", "", "", "", "", ""]
Global Const $MSN_IS_CELESTIAL_BUILD = ""
Global Const $MSN_AG_THRONE = 0

#include "ZaishenMissions\Zaishen\Vanquish\Core\Vanquisher_Globals.au3"
#include "ZaishenMissions\Zaishen\Vanquish\Core\Vanquisher_Compat.au3"
#include "ZaishenMissions\Zaishen\Vanquish\Core\GwAu3_AddOns.au3"
#include "ZaishenMissions\Zaishen\Vanquish\Core\Vanquisher_Caravans.au3"
#include "ZaishenMissions\Zaishen\Vanquish\Core\Vanquisher_WalkNet.au3"
#include "ZaishenMissions\Zaishen\Vanquish\Core\GUI_Zones.au3"
#include "ZaishenMissions\Zaishen\Vanquish\Vanquish_GUIShim.au3"
#include "ZaishenMissions\Zaishen\Vanquish\Maps\LocationsIDS.au3"
#include "ZaishenMissions\Zaishen\Vanquish\Maps\CaravanLinks.au3"
#include "ZaishenMissions\Zaishen\Vanquish\Moving\GoOut.au3"
#include "ZaishenMissions\Zaishen\Vanquish\Moving\MoveFunctions.au3"
#include "ZaishenMissions\Zaishen\Vanquish\Moving\OutpostUnlock.au3"
#include "ZaishenMissions\Zaishen\Vanquish\Fighting\Fight.au3"
#include "ZaishenMissions\Missions\Missions.au3"

$g_b_MsnHardMode = False
$g_b_Vanquisher_UnlockOutposts = False
$g_b_Vanquisher_UsePathfinder = True
$g_s_TeamIni = @ScriptDir & "\Teams.ini"

Func Msn_Log($a_s_Text)
	Out($a_s_Text)
EndFunc

Func Msn_ShouldStop()
	Return $g_b_StoryPaused Or Not $g_b_StoryRunning
EndFunc

Func Msn_NowAttempt($a_i_Attempt, $a_i_Attempts)
	Out("Attempt " & $a_i_Attempt & " of " & $a_i_Attempts & ".")
EndFunc

Func Msn_ApplyEngineOptions()
	$g_b_MsnHardMode = False
	$boolrun = True
	$g_b_Vanquisher_Paused = False
	$g_b_Vanquisher_AbortRoute = False
	$g_b_Vanquisher_UnlockOutposts = False
	Ui_SetDifficulty(False)
EndFunc

Func Msn_Attached()
	Return $g_b_BotCoreInitialized
EndFunc

Func Msn_SetPaused($a_b_Paused)
	$g_b_StoryPaused = $a_b_Paused
EndFunc

Func Msn_PrepareParty($a_s_Mission, $a_i_Outpost = 0)
	#forceref $a_s_Mission, $a_i_Outpost
	If Not Map_GetInstanceInfo("IsOutpost") Then Return False
	Story_PrepareParty()
	Return Story_PartySize() > 0
EndFunc

Func Story_ZaishenMission($a_s_Name, $a_i_Quest, $a_s_RewardNpc = "")
	If Story_QuestSettled($a_i_Quest) And Not Story_HasQuest($a_i_Quest) And Story_LaterQuestInLog($a_i_Quest) Then Return True
	If Story_HasQuest($a_i_Quest) And Story_QuestReady($a_i_Quest) Then Return Story_FinishQuest($a_i_Quest, $a_s_RewardNpc)
	$g_b_MsnHardMode = False
	Ui_SetDifficulty(False)
	Story_EnsurePathfinder()
	Story_PrepareParty()
	Local $l_b_Done = Msn_RunMission($a_s_Name)
	Story_WaitCinematic(4000, 120000)
	If Story_HasQuest($a_i_Quest) Then Return Story_FinishQuest($a_i_Quest, $a_s_RewardNpc)
	Return $l_b_Done Or Not Story_HasQuest($a_i_Quest)
EndFunc
