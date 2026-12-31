#include-once

; Consumables tab: consets, personal consumables, summoning stones and death penalty removers.
; They are used from bags 1-4 in explorable areas, on the story run and on repeats alike.

Global Const $CONS_COUNT = 7
Global Const $CONS_SET = 0
Global Const $CONS_PCON = 1
Global Const $CONS_ROCK = 2
Global Const $CONS_STONE = 3
Global Const $CONS_DP = 4
Global Const $CONS_POWER = 5
Global Const $CONS_RES = 6

Global Const $g_as_ConsKey[$CONS_COUNT] = ["Conset", "Pcons", "RockCandy", "SummoningStones", "DeathPenalty", "Powerstone", "ResScroll"]
Global Const $g_as_ConsName[$CONS_COUNT] = [ _
		"Conset", _
		"Personal consumables", _
		"Rock Candy", _
		"Summoning stones", _
		"Death penalty removers", _
		"Powerstone of Courage", _
		"Scroll of Resurrection in missions"]
Global Const $g_as_ConsAbout[$CONS_COUNT] = [ _
		"Heroes' Trifecta, or Essence of Celerity, Armor of Salvation and Grail of Might, for the whole party.", _
		"Empowering Feast, or Birthday Cupcake, Candy Apple, Candy Corn, Golden Egg, Slice of Pumpkin Pie and War Supplies. " & _
				"Also Drake Kabob, Bowl of Skalefin Soup and Pahnai Salad.", _
		"Green, Blue and Red Rock Candy.", _
		"One summoning stone whenever no summon of ours is out.", _
		"Four-Leaf Clover first, then Oath of Purity, Honeycomb, candy canes, Pumpkin Cookie, Seal of the Dragon Empire, " & _
				"Shining Blade Rations and Refined Jelly.", _
		"Clears the party's death penalty once no other ticked remover is left.", _
		"Raises dead party members when nobody standing has a resurrection skill."]

Global Const $CONS_POLL_MS = 5000
Global Const $CONS_FIGHT_POLL_MS = 3000
Global Const $CONS_WAIT_MS = 2500 ; for an effect to show after an item is used
Global Const $CONS_STONE_RETRY_MS = 120000

; Buffs: model, effect, name. The first 3 are the conset, the next 6 an Empowering Feast's, the last 3 Rock Candy.
Global Const $CONS_BUFFS = 15
Global Const $CONS_FEAST_FIRST = 3
Global Const $CONS_FEAST_LAST = 8
Global Const $CONS_PCON_LAST = 11
Global Const $g_a_ConsBuffs[$CONS_BUFFS][3] = [ _
		[$GC_I_MODELID_ESSENCE_OF_CELERITY, 2522, "Essence of Celerity"], _
		[$GC_I_MODELID_ARMOR_OF_SALVATION, 2520, "Armor of Salvation"], _
		[$GC_I_MODELID_GRAIL_OF_MIGHT, 2521, "Grail of Might"], _
		[$GC_I_MODELID_CUPCAKE, $GC_I_SKILL_ID_BIRTHDAY_CUPCAKE_SKILL, "Birthday Cupcake"], _
		[$GC_I_MODELID_CANDY_APPLE, $GC_I_SKILL_ID_CANDY_APPLE_SKILL, "Candy Apple"], _
		[$GC_I_MODELID_CANDY_CORN, $GC_I_SKILL_ID_CANDY_CORN_SKILL, "Candy Corn"], _
		[$GC_I_MODELID_GOLDEN_EGG, $GC_I_SKILL_ID_GOLDEN_EGG_SKILL, "Golden Egg"], _
		[$GC_I_MODELID_PUMPKIN_PIE, $GC_I_SKILL_ID_PIE_INDUCED_ECSTASY, "Slice of Pumpkin Pie"], _
		[$GC_I_MODELID_WAR_SUPPLIES, $GC_I_SKILL_ID_WELL_SUPPLIED, "War Supplies"], _
		[$GC_I_MODELID_DRAKE_KABOB, $GC_I_SKILL_ID_DRAKE_SKIN, "Drake Kabob"], _
		[$GC_I_MODELID_SKALEFIN_SOUP, $GC_I_SKILL_ID_SKALE_VIGOR, "Bowl of Skalefin Soup"], _
		[$GC_I_MODELID_PAHNAI_SALAD, $GC_I_SKILL_ID_PAHNAI_SALAD_ITEM_EFFECT, "Pahnai Salad"], _
		[$GC_I_MODELID_GREEN_ROCK, $GC_I_SKILL_ID_GREEN_ROCK_CANDY_RUSH, "Green Rock Candy"], _
		[$GC_I_MODELID_BLUE_ROCK, $GC_I_SKILL_ID_BLUE_ROCK_CANDY_RUSH, "Blue Rock Candy"], _
		[$GC_I_MODELID_RED_ROCK, $GC_I_SKILL_ID_RED_ROCK_CANDY_RUSH, "Red Rock Candy"]]

; Death penalty removers in the order they are eaten. The last is the Powerstone of Courage.
Global Const $CONS_DP_COUNT = 11
Global Const $g_a_ConsDP[$CONS_DP_COUNT][2] = [ _
		[$GC_I_MODELID_FOUR_LEAF_CLOVER, "Four-Leaf Clover"], _
		[$GC_I_MODELID_OATH_OF_PURITY, "Oath of Purity"], _
		[$GC_I_MODELID_HONEYCOMB, "Honeycomb"], _
		[$GC_I_MODELID_RAINBOW_CC, "Rainbow Candy Cane"], _
		[$GC_I_MODELID_SEAL_OF_THE_DRAGON_EMPIRE, "Seal of the Dragon Empire"], _
		[$GC_I_MODELID_PUMPKIN_COOKIE, "Pumpkin Cookie"], _
		[$GC_I_MODELID_SHINING_BLADE_RATION, "Shining Blade Rations"], _
		[$GC_I_MODELID_WINTERGREEN_CC, "Wintergreen Candy Cane"], _
		[$GC_I_MODELID_REFINED_JELLY, "Refined Jelly"], _
		[$GC_I_MODELID_PEPPERMINT_CC, "Peppermint Candy Cane"], _
		[$GC_I_MODELID_POWERSTONE_OF_COURAGE, "Powerstone of Courage"]]

Global $g_s_ConsIni = @ScriptDir & "\Consumables.ini"
Global $g_ah_ConsBox[$CONS_COUNT]
Global $g_ab_ConsOn[$CONS_COUNT]
Global $g_h_ConsAll = 0
Global $g_h_ConsNone = 0
Global $g_h_ConsDPAt = 0
Global $g_h_ConsLast = 0
Global $g_i_ConsDPAt = 15 ; death penalty, in percent, at which removers are used
Global $g_b_ConsAny = False

Global $g_i_ConsMap = 0
Global $g_i_ConsUpTime = 0
Global $g_h_ConsClock = 0
Global $g_h_ConsPoll = 0
Global $g_h_ConsFightPoll = 0
Global $g_h_ConsStone = 0
Global $g_s_ConsRefused = "|" ; models that did not take in this instance
Global $g_s_ConsMissing = "|" ; groups already reported missing in this instance
Global $g_b_ConsBusy = False
Global $g_b_ConsClearing = False ; a death penalty is being cleared away

Global $g_ai_ConsBagModel[0]
Global $g_ai_ConsBagItem[0]
Global $g_ai_ConsBagCount[0]

Func Cons_CreateGui()
	GUICtrlCreateLabel("Tick the consumables to use. They are taken from bags 1-4 in explorable areas, on the story run and on repeats. " & _
			"Changes apply straight away.", 24, 40, 712, 32)
	Local $l_i_Y = 80, $i
	For $i = 0 To $CONS_COUNT - 1
		$g_ah_ConsBox[$i] = GUICtrlCreateCheckbox($g_as_ConsName[$i], 24, $l_i_Y, 210, 22)
		GUICtrlSetOnEvent($g_ah_ConsBox[$i], "Cons_OnButton")
		If IniRead($g_s_ConsIni, "Use", $g_as_ConsKey[$i], "0") = "1" Then GUICtrlSetState($g_ah_ConsBox[$i], $GUI_CHECKED)
		GUICtrlCreateLabel($g_as_ConsAbout[$i], 240, $l_i_Y + 3, 496, 34)
		$l_i_Y += 40
	Next

	GUICtrlCreateLabel("Remove death penalty at:", 24, $l_i_Y + 8, 140, 20)
	$g_h_ConsDPAt = GUICtrlCreateCombo("", 168, $l_i_Y + 5, 70, 25, $CBS_DROPDOWNLIST)
	Local $l_i_At = Int(IniRead($g_s_ConsIni, "Use", "DeathPenaltyAt", "15"))
	If $l_i_At <> 30 And $l_i_At <> 45 And $l_i_At <> 60 Then $l_i_At = 15
	GUICtrlSetData($g_h_ConsDPAt, "15%|30%|45%|60%", $l_i_At & "%")
	GUICtrlSetOnEvent($g_h_ConsDPAt, "Cons_OnButton")
	GUICtrlSetTip($g_h_ConsDPAt, "Once your death penalty reaches this, removers are used until it is gone.")

	$g_h_ConsAll = GUICtrlCreateButton("Select all", 24, $l_i_Y + 42, 100, 25)
	GUICtrlSetOnEvent($g_h_ConsAll, "Cons_OnButton")
	$g_h_ConsNone = GUICtrlCreateButton("Clear", 132, $l_i_Y + 42, 100, 25)
	GUICtrlSetOnEvent($g_h_ConsNone, "Cons_OnButton")
	$g_h_ConsLast = GUICtrlCreateLabel("", 24, $l_i_Y + 80, 712, 40)
	Cons_Read()
EndFunc

Func Cons_OnButton()
	Local $i
	Switch @GUI_CtrlId
		Case $g_h_ConsAll
			For $i = 0 To $CONS_COUNT - 1
				GUICtrlSetState($g_ah_ConsBox[$i], $GUI_CHECKED)
			Next
		Case $g_h_ConsNone
			For $i = 0 To $CONS_COUNT - 1
				GUICtrlSetState($g_ah_ConsBox[$i], $GUI_UNCHECKED)
			Next
	EndSwitch
	Cons_Read()
	For $i = 0 To $CONS_COUNT - 1
		IniWrite($g_s_ConsIni, "Use", $g_as_ConsKey[$i], ($g_ab_ConsOn[$i] ? "1" : "0"))
	Next
	IniWrite($g_s_ConsIni, "Use", "DeathPenaltyAt", $g_i_ConsDPAt)
	$g_h_ConsPoll = 0
EndFunc

Func Cons_Read()
	Local $i, $l_b_Any = False
	For $i = 0 To $CONS_COUNT - 1
		$g_ab_ConsOn[$i] = (GUICtrlRead($g_ah_ConsBox[$i]) = $GUI_CHECKED)
		If $g_ab_ConsOn[$i] Then $l_b_Any = True
	Next
	$g_b_ConsAny = $l_b_Any
	$g_i_ConsDPAt = Int(GUICtrlRead($g_h_ConsDPAt))
	If $g_i_ConsDPAt < 15 Then $g_i_ConsDPAt = 15
	$g_b_MsnResScrolls = $g_ab_ConsOn[$CONS_RES]
	GUICtrlSetState($g_h_ConsDPAt, (($g_ab_ConsOn[$CONS_DP] Or $g_ab_ConsOn[$CONS_POWER]) ? $GUI_ENABLE : $GUI_DISABLE))
EndFunc

Func Cons_Log($a_s_Text)
	Out("[Consumables] " & $a_s_Text)
	If $g_h_ConsLast <> 0 Then GUICtrlSetData($g_h_ConsLast, $a_s_Text)
EndFunc

; Alive in a loaded explorable where there is fighting to do.
Func Cons_CanUse()
	If Msn_ShouldStop() Or Story_ClientGone() Then Return False
	If Map_GetInstanceInfo("IsLoading") Or Not Map_GetInstanceInfo("IsExplorable") Then Return False
	Local $l_i_Map = Map_GetMapID()
	If $l_i_Map = 0 Or $l_i_Map = $MAP_HOM Or $l_i_Map = $MAP_HEROES_END Or Story_OnCinematicMap() Then Return False
	If Agent_GetAgentPtr(-2) = 0 Or Agent_GetAgentInfo(-2, "IsDead") Then Return False
	If Story_IsWiped() Or Story_PlayingCinematic() Then Return False
	Return True
EndFunc

; Clears what was learnt in the last instance when a new one has loaded.
Func Cons_CheckInstance()
	Local $l_i_Map = Map_GetMapID(), $l_i_Up = Map_GetInstanceUpTime()
	Local $l_b_New = ($l_i_Map <> $g_i_ConsMap Or $g_h_ConsClock = 0)
	If Not $l_b_New And $l_i_Up < $g_i_ConsUpTime + TimerDiff($g_h_ConsClock) - 10000 Then $l_b_New = True
	$g_i_ConsMap = $l_i_Map
	$g_i_ConsUpTime = $l_i_Up
	$g_h_ConsClock = TimerInit()
	If Not $l_b_New Then Return
	$g_s_ConsRefused = "|"
	$g_s_ConsMissing = "|"
	$g_h_ConsStone = 0
	$g_b_ConsClearing = False
	Local $l_a_None[0]
	$g_a_Vanquisher_OurSummons = $l_a_None
	$g_i_Vanquisher_OurSummonsMap = $l_i_Map
EndFunc

Func Cons_ScanBags()
	Local $l_ai_Model[0], $l_ai_Item[0], $l_ai_Count[0], $l_i_N = 0, $l_i_Bag, $i
	For $l_i_Bag = 1 To 4
		Local $l_ap = Item_GetBagItemArray($l_i_Bag)
		If Not IsArray($l_ap) Then ContinueLoop
		For $i = 1 To $l_ap[0]
			If $l_ap[$i] = 0 Then ContinueLoop
			ReDim $l_ai_Model[$l_i_N + 1]
			ReDim $l_ai_Item[$l_i_N + 1]
			ReDim $l_ai_Count[$l_i_N + 1]
			$l_ai_Model[$l_i_N] = Item_GetItemInfoByPtr($l_ap[$i], "ModelID")
			$l_ai_Item[$l_i_N] = Item_ItemID($l_ap[$i])
			$l_ai_Count[$l_i_N] = Item_GetItemInfoByPtr($l_ap[$i], "Quantity")
			$l_i_N += 1
		Next
	Next
	$g_ai_ConsBagModel = $l_ai_Model
	$g_ai_ConsBagItem = $l_ai_Item
	$g_ai_ConsBagCount = $l_ai_Count
EndFunc

; An item of this model that can still be tried in this instance.
Func Cons_Find($a_i_Model)
	If StringInStr($g_s_ConsRefused, "|" & $a_i_Model & "|") Then Return 0
	Local $i
	For $i = 0 To UBound($g_ai_ConsBagModel) - 1
		If $g_ai_ConsBagModel[$i] = $a_i_Model Then Return $g_ai_ConsBagItem[$i]
	Next
	Return 0
EndFunc

Func Cons_Count($a_i_Model)
	Local $i, $l_i_Count = 0
	For $i = 0 To UBound($g_ai_ConsBagModel) - 1
		If $g_ai_ConsBagModel[$i] = $a_i_Model Then $l_i_Count += $g_ai_ConsBagCount[$i]
	Next
	Return $l_i_Count
EndFunc

Func Cons_Refuse($a_i_Model, $a_s_Name)
	$g_s_ConsRefused &= $a_i_Model & "|"
	Cons_Log($a_s_Name & " did not take. Leaving it for the rest of this area.")
EndFunc

Func Cons_Missing($a_i_Group, $a_s_What)
	If StringInStr($g_s_ConsMissing, "|" & $a_i_Group & "|") Then Return
	$g_s_ConsMissing &= $a_i_Group & "|"
	Cons_Log("No " & $a_s_What & " left in bags 1-4.")
EndFunc

Func Cons_Has($a_i_Effect)
	Return Agent_GetAgentEffectInfo(-2, $a_i_Effect, "HasEffect") = True
EndFunc

Func Cons_On($a_i_From, $a_i_To)
	Local $i, $l_i_On = 0
	For $i = $a_i_From To $a_i_To
		If Cons_Has($g_a_ConsBuffs[$i][1]) Then $l_i_On += 1
	Next
	Return $l_i_On
EndFunc

; Uses one item and waits for one of the buffs in $a_i_From to $a_i_To to show.
Func Cons_UseBuff($a_i_Model, $a_s_Name, $a_i_From, $a_i_To)
	Local $l_i_Item = Cons_Find($a_i_Model)
	If $l_i_Item = 0 Or Not Cons_CanUse() Then Return False
	Local $l_i_Before = Cons_On($a_i_From, $a_i_To)
	Item_UseItem($l_i_Item)
	Local $l_h = TimerInit()
	While TimerDiff($l_h) < $CONS_WAIT_MS
		Sleep(150)
		If Cons_On($a_i_From, $a_i_To) > $l_i_Before Then
			Cons_Log("Used " & $a_s_Name & ".")
			Cons_ScanBags()
			Return True
		EndIf
		If Map_GetMapID() <> $g_i_ConsMap Or Map_GetInstanceInfo("IsLoading") Then Return False
	WEnd
	If Cons_CanUse() Then Cons_Refuse($a_i_Model, $a_s_Name)
	Return False
EndFunc

Func Cons_Buffs($a_i_Group, $a_i_From, $a_i_To, $a_i_All, $a_s_All, $a_i_AllTo, $a_s_What)
	Local $l_i_On = Cons_On($a_i_From, $a_i_To)
	If $l_i_On = $a_i_To - $a_i_From + 1 Then Return
	Local $l_b_Had = False, $i
	If $a_i_All <> 0 And Cons_Find($a_i_All) <> 0 Then
		$l_b_Had = True
		; The bundle is only worth it when none of its effects is on.
		If Cons_On($a_i_From, $a_i_AllTo) = 0 Then Cons_UseBuff($a_i_All, $a_s_All, $a_i_From, $a_i_AllTo)
	EndIf
	For $i = $a_i_From To $a_i_To
		If Cons_Has($g_a_ConsBuffs[$i][1]) Then ContinueLoop
		If Cons_Find($g_a_ConsBuffs[$i][0]) = 0 Then ContinueLoop
		$l_b_Had = True
		Cons_UseBuff($g_a_ConsBuffs[$i][0], $g_a_ConsBuffs[$i][2], $i, $i)
	Next
	If Not $l_b_Had And $l_i_On = 0 Then Cons_Missing($a_i_Group, $a_s_What)
EndFunc

Func Cons_Stone()
	If Cons_Has($GC_I_SKILL_ID_SUMMONING_SICKNESS) Then Return
	If $g_h_ConsStone <> 0 And TimerDiff($g_h_ConsStone) < $CONS_STONE_RETRY_MS Then Return
	If _Vanquisher_HasLivingSummon() Or HasImp(-2) Then Return
	Local $l_i_Model = 0, $l_i_Stone
	For $l_i_Stone In $VANQUISHER_STONE_MODEL_IDS
		If $l_i_Stone = $GC_I_MODELID_IGNEOUS_SUMMONING_STONE And Agent_GetAgentInfo(-2, "Level") >= $g_i_MaxXPFarmLevel Then ContinueLoop
		If Cons_Find($l_i_Stone) <> 0 Then
			$l_i_Model = $l_i_Stone
			ExitLoop
		EndIf
	Next
	If $l_i_Model = 0 Then
		Cons_Missing($CONS_STONE, "summoning stone")
		Return
	EndIf
	Local $l_i_Before = Cons_Count($l_i_Model)
	Local $l_a_Before = _Vanquisher_PartyNpcs()
	$g_h_ConsStone = TimerInit()
	Item_UseItem(Cons_Find($l_i_Model))
	Sleep(1500)
	_Vanquisher_NoteNewSummons($l_a_Before)
	Cons_ScanBags()
	If Cons_Count($l_i_Model) < $l_i_Before Or Cons_Has($GC_I_SKILL_ID_SUMMONING_SICKNESS) Then
		Cons_Log("Used a summoning stone.")
	Else
		Cons_Log("The summoning stone did not take. Trying again in " & Round($CONS_STONE_RETRY_MS / 60000) & " minutes.")
	EndIf
EndFunc

Func Cons_Morale()
	Local $l_i_Raw = Party_GetMoraleInfo(-2, "RawMorale")
	If $l_i_Raw < 40 Or $l_i_Raw > 110 Then Return 0
	Return $l_i_Raw - 100
EndFunc

Func Cons_DPDue()
	If Not $g_ab_ConsOn[$CONS_DP] And Not $g_ab_ConsOn[$CONS_POWER] Then Return False
	Local $l_i_DP = -Cons_Morale()
	If $l_i_DP <= 0 Then $g_b_ConsClearing = False
	If $l_i_DP >= $g_i_ConsDPAt Then $g_b_ConsClearing = True
	Return $g_b_ConsClearing
EndFunc

; Eats removers until the death penalty is gone. $a_i_Most limits how many are eaten in one go.
Func Cons_RemoveDP($a_i_Most = 12)
	If Not Cons_DPDue() Then Return
	Local $l_i_Morale = Cons_Morale(), $l_i_Used = 0, $i
	Local $l_i_First = ($g_ab_ConsOn[$CONS_DP] ? 0 : $CONS_DP_COUNT - 1)
	Local $l_i_Last = ($g_ab_ConsOn[$CONS_POWER] ? $CONS_DP_COUNT - 1 : $CONS_DP_COUNT - 2)
	For $i = $l_i_First To $l_i_Last
		; Not spent on what a few removers left over.
		If $i = $CONS_DP_COUNT - 1 And -$l_i_Morale < $g_i_ConsDPAt Then ExitLoop
		While $l_i_Morale < 0 And $l_i_Used < $a_i_Most
			Local $l_i_Item = Cons_Find($g_a_ConsDP[$i][0])
			If $l_i_Item = 0 Then ExitLoop
			If Not Cons_CanUse() Then Return
			Local $l_i_Before = $l_i_Morale
			Item_UseItem($l_i_Item)
			Local $l_h = TimerInit()
			Do
				Sleep(150)
				$l_i_Morale = Cons_Morale()
			Until $l_i_Morale > $l_i_Before Or TimerDiff($l_h) > $CONS_WAIT_MS
			If Map_GetMapID() <> $g_i_ConsMap Or Map_GetInstanceInfo("IsLoading") Then Return
			If $l_i_Morale <= $l_i_Before Then
				If Cons_CanUse() Then Cons_Refuse($g_a_ConsDP[$i][0], $g_a_ConsDP[$i][1])
				ExitLoop
			EndIf
			$l_i_Used += 1
			Cons_Log("Used " & $g_a_ConsDP[$i][1] & ". Morale is now " & $l_i_Morale & "%.")
			Cons_ScanBags()
		WEnd
		If $l_i_Morale >= 0 Or $l_i_Used >= $a_i_Most Then Return
	Next
	$g_b_ConsClearing = False
	If $l_i_Used = 0 And -$l_i_Morale >= $g_i_ConsDPAt Then Cons_Missing($CONS_DP, "death penalty remover")
EndFunc

; Called while walking and around fights. Cheap to call often.
Func Cons_Tick($a_b_Now = False)
	If Not $g_b_ConsAny Or $g_b_ConsBusy Then Return
	If Not $a_b_Now And $g_h_ConsPoll <> 0 And TimerDiff($g_h_ConsPoll) < $CONS_POLL_MS Then Return
	If Not Cons_CanUse() Then Return
	$g_h_ConsPoll = TimerInit()
	$g_b_ConsBusy = True
	Cons_CheckInstance()
	Cons_ScanBags()
	; Bags can read empty for a moment after a load.
	If UBound($g_ai_ConsBagModel) = 0 Then
		$g_b_ConsBusy = False
		Return
	EndIf
	Cons_RemoveDP()
	If $g_ab_ConsOn[$CONS_SET] Then Cons_Buffs($CONS_SET, 0, 2, $GC_I_MODELID_HEROES_TRIFECTA, "Heroes' Trifecta", 2, "conset")
	If $g_ab_ConsOn[$CONS_PCON] Then Cons_Buffs($CONS_PCON, $CONS_FEAST_FIRST, $CONS_PCON_LAST, $GC_I_MODELID_EMPOWERING_FEAST, "Empowering Feast", $CONS_FEAST_LAST, "personal consumables")
	If $g_ab_ConsOn[$CONS_ROCK] Then Cons_Buffs($CONS_ROCK, $CONS_PCON_LAST + 1, $CONS_BUFFS - 1, 0, "", 0, "Rock Candy")
	If $g_ab_ConsOn[$CONS_STONE] And Cons_CanUse() Then Cons_Stone()
	$g_h_ConsPoll = TimerInit()
	$g_b_ConsBusy = False
EndFunc

; Inside a long fight only the death penalty is seen to, one item at a time.
Func Cons_FightTick()
	If Not $g_b_ConsAny Or $g_b_ConsBusy Then Return
	If $g_h_ConsFightPoll <> 0 And TimerDiff($g_h_ConsFightPoll) < $CONS_FIGHT_POLL_MS Then Return
	$g_h_ConsFightPoll = TimerInit()
	If Not $g_ab_ConsOn[$CONS_DP] And Not $g_ab_ConsOn[$CONS_POWER] Then Return
	If Not Cons_CanUse() Then Return
	Cons_CheckInstance()
	If Not Cons_DPDue() Then Return
	$g_b_ConsBusy = True
	Cons_ScanBags()
	If UBound($g_ai_ConsBagModel) > 0 Then Cons_RemoveDP(1)
	$g_b_ConsBusy = False
EndFunc
