#include-once
#include <StaticConstants.au3>
#include <EditConstants.au3>

; Storage tab: tops up the consumables ticked on the Consumables tab from Xunlai storage at Embark Beach.
; Trips are made between story steps and repeats, only from an outpost or the Hall of Monuments.
; Nothing is sold, salvaged or put into storage.

Global Const $STORAGE_TRIES = 3
Global Const $STORAGE_WAIT_MS = 4000 ; for a move to show
Global Const $STORAGE_STACK = 250
Global Const $STORAGE_MOST_SLOTS = 350
Global Const $STORAGE_CHEST = 5052 ; Xunlai Chest PlayerNumber on Embark Beach
Global Const $STORAGE_STONES = 0
Global Const $STORAGE_OTHER_DP = -1

; Embark Beach camps: name, Xunlai Chest x, y
Global Const $g_a_StorageCamps[3][3] = [ _
		["Tyrian camp", 1958, -2044], _
		["Canthan camp", -2887, 723], _
		["Elonian camp", 2183, 3615]]

; Supplies: ini key, label, model, consumable option, group
Global Const $STORAGE_SUPPLIES = 23
Global Const $g_a_StorageSupplies[$STORAGE_SUPPLIES][5] = [ _
		["Essence", "Essence of Celerity", $GC_I_MODELID_ESSENCE_OF_CELERITY, $CONS_SET, "Conset"], _
		["Armor", "Armor of Salvation", $GC_I_MODELID_ARMOR_OF_SALVATION, $CONS_SET, "Conset"], _
		["Grail", "Grail of Might", $GC_I_MODELID_GRAIL_OF_MIGHT, $CONS_SET, "Conset"], _
		["Trifecta", "Heroes' Trifecta", $GC_I_MODELID_HEROES_TRIFECTA, $CONS_SET, "Conset"], _
		["Feast", "Empowering Feast", $GC_I_MODELID_EMPOWERING_FEAST, $CONS_PCON, "Pcons"], _
		["Cupcake", "Birthday Cupcake", $GC_I_MODELID_CUPCAKE, $CONS_PCON, "Pcons"], _
		["CandyApple", "Candy Apple", $GC_I_MODELID_CANDY_APPLE, $CONS_PCON, "Pcons"], _
		["CandyCorn", "Candy Corn", $GC_I_MODELID_CANDY_CORN, $CONS_PCON, "Pcons"], _
		["GoldenEgg", "Golden Egg", $GC_I_MODELID_GOLDEN_EGG, $CONS_PCON, "Pcons"], _
		["PumpkinPie", "Pumpkin Pie", $GC_I_MODELID_PUMPKIN_PIE, $CONS_PCON, "Pcons"], _
		["WarSupplies", "War Supplies", $GC_I_MODELID_WAR_SUPPLIES, $CONS_PCON, "Pcons"], _
		["DrakeKabob", "Drake Kabob", $GC_I_MODELID_DRAKE_KABOB, $CONS_PCON, "Pcons"], _
		["SkalefinSoup", "Skalefin Soup", $GC_I_MODELID_SKALEFIN_SOUP, $CONS_PCON, "Pcons"], _
		["PahnaiSalad", "Pahnai Salad", $GC_I_MODELID_PAHNAI_SALAD, $CONS_PCON, "Pcons"], _
		["GreenRock", "Green Rock Candy", $GC_I_MODELID_GREEN_ROCK, $CONS_ROCK, "Rock Candy"], _
		["BlueRock", "Blue Rock Candy", $GC_I_MODELID_BLUE_ROCK, $CONS_ROCK, "Rock Candy"], _
		["RedRock", "Red Rock Candy", $GC_I_MODELID_RED_ROCK, $CONS_ROCK, "Rock Candy"], _
		["Stones", "Summoning stones", $STORAGE_STONES, $CONS_STONE, "Other"], _
		["Clover", "Four-Leaf Clover", $GC_I_MODELID_FOUR_LEAF_CLOVER, $CONS_DP, "Other"], _
		["Honeycomb", "Honeycomb", $GC_I_MODELID_HONEYCOMB, $CONS_DP, "Other"], _
		["OtherDP", "Other DP removers", $STORAGE_OTHER_DP, $CONS_DP, "Other"], _
		["Powerstone", "Powerstone of Courage", $GC_I_MODELID_POWERSTONE_OF_COURAGE, $CONS_POWER, "Other"], _
		["ResScroll", "Scroll of Resurrection", $GC_I_MODELID_SCROLL_OF_RESURRECTION, $CONS_RES, "Other"]]

Global $g_h_StorageOn = 0
Global $g_h_StorageSlots = 0
Global $g_h_StorageLow = 0
Global $g_h_StorageSave = 0
Global $g_h_StorageCheck = 0
Global $g_h_StorageStatus = 0
Global $g_h_StorageList = 0
Global $g_ah_StorageCount[$STORAGE_SUPPLIES]

Global $g_b_StorageOn = False
Global $g_i_StorageSlots = $STORAGE_MOST_SLOTS
Global $g_i_StorageLow = 50 ; percent of a supply's count at which another trip is made
Global $g_ai_StorageWant[$STORAGE_SUPPLIES]
Global $g_ab_StorageShort[$STORAGE_SUPPLIES] ; could not be filled on the last trip

Global $g_b_StorageCheck = False ; Check storage was pressed
Global $g_b_StorageManual = False
Global $g_b_StorageFirst = True ; the next chance tops everything up
Global $g_b_StorageOff = False ; Embark Beach or storage could not be reached this run
Global $g_i_StorageBack = 0 ; outpost to go back to after a story trip

Func Storage_CreateGui()
	$g_h_StorageOn = GUICtrlCreateCheckbox("Top up consumables from Xunlai storage at Embark Beach", 24, 40, 420, 22)
	GUICtrlSetFont($g_h_StorageOn, 9, 700)
	GUICtrlSetOnEvent($g_h_StorageOn, "Storage_OnButton")
	If IniRead($g_s_ConsIni, "Storage", "On", "0") = "1" Then GUICtrlSetState($g_h_StorageOn, $GUI_CHECKED)
	$g_h_StorageCheck = GUICtrlCreateButton("Check storage", 520, 39, 120, 25)
	GUICtrlSetOnEvent($g_h_StorageCheck, "Storage_OnButton")
	GUICtrlSetTip($g_h_StorageCheck, "Counts the consumables in your bags and in storage without taking any." & @CRLF & _
			"If storage cannot be read from here, the character goes to Embark Beach and comes back.")
	$g_h_StorageSave = GUICtrlCreateButton("Save", 648, 39, 88, 25)
	GUICtrlSetOnEvent($g_h_StorageSave, "Storage_OnButton")

	GUICtrlCreateLabel("Xunlai slots to use:", 24, 74, 110, 18)
	$g_h_StorageSlots = Storage_Number(136, 71, 44, IniRead($g_s_ConsIni, "Storage", "Slots", $STORAGE_MOST_SLOTS))
	GUICtrlSetTip($g_h_StorageSlots, "Counted from the first slot of the first pane. 350 is all of storage, 0 is none.")
	GUICtrlCreateLabel("Go back when a supply is down to", 200, 74, 180, 18)
	$g_h_StorageLow = Storage_Number(382, 71, 36, IniRead($g_s_ConsIni, "Storage", "LowAt", "50"))
	GUICtrlCreateLabel("% of its count", 424, 74, 90, 18)
	GUICtrlSetTip($g_h_StorageLow, "Everything is topped up when a run starts. After that, a trip is made when a supply falls to this share.")

	GUICtrlCreateGroup("How many to carry in bags 1-4", 20, 98, 720, 194)
	GUICtrlCreateGroup("", -99, -99, 1, 1)
	Local $l_i_Y = 96, $l_i_Col = 0, $l_s_Group = "", $i
	For $i = 0 To $STORAGE_SUPPLIES - 1
		If $g_a_StorageSupplies[$i][4] <> $l_s_Group Or $l_i_Col = 4 Then
			$l_i_Y += 24
			If $g_a_StorageSupplies[$i][4] <> $l_s_Group Then
				$l_s_Group = $g_a_StorageSupplies[$i][4]
				GUICtrlCreateLabel($l_s_Group & ":", 30, $l_i_Y + 3, 70, 18)
				GUICtrlSetFont(-1, 8.5, 700)
			EndIf
			$l_i_Col = 0
		EndIf
		Local $l_i_X = 102 + $l_i_Col * 158
		GUICtrlCreateLabel($g_a_StorageSupplies[$i][1], $l_i_X, $l_i_Y + 3, 116, 18, $SS_LEFTNOWORDWRAP)
		GUICtrlSetTip(-1, Storage_Tip($i))
		$g_ah_StorageCount[$i] = Storage_Number($l_i_X + 116, $l_i_Y, 34, IniRead($g_s_ConsIni, "Storage", $g_a_StorageSupplies[$i][0], "10"))
		GUICtrlSetTip($g_ah_StorageCount[$i], Storage_Tip($i))
		$l_i_Col += 1
	Next

	$g_h_StorageStatus = GUICtrlCreateLabel("Only consumables ticked on the Consumables tab are taken. Set a count to 0 to leave that one out.", 24, 298, 712, 32)
	$g_h_StorageList = GUICtrlCreateListView("Consumable|In bags|In storage|To carry", 20, 332, 720, 168, BitOR($LVS_REPORT, $LVS_SINGLESEL, $LVS_NOSORTHEADER), $WS_EX_CLIENTEDGE)
	_GUICtrlListView_SetExtendedListViewStyle($g_h_StorageList, $LVS_EX_FULLROWSELECT)
	_GUICtrlListView_SetColumnWidth($g_h_StorageList, 0, 330)
	_GUICtrlListView_SetColumnWidth($g_h_StorageList, 1, 120)
	_GUICtrlListView_SetColumnWidth($g_h_StorageList, 2, 120)
	_GUICtrlListView_SetColumnWidth($g_h_StorageList, 3, 120)
	Storage_Read()
EndFunc

Func Storage_Number($a_i_X, $a_i_Y, $a_i_W, $a_v_Value)
	Local $l_h = GUICtrlCreateInput($a_v_Value, $a_i_X, $a_i_Y, $a_i_W, 20, $ES_NUMBER)
	GUICtrlSetLimit($l_h, 3)
	Return $l_h
EndFunc

Func Storage_Tip($a_i)
	Local $l_s = $g_a_StorageSupplies[$a_i][1] & ": taken when """ & $g_as_ConsName[$g_a_StorageSupplies[$a_i][3]] & """ is ticked on the Consumables tab."
	Switch $g_a_StorageSupplies[$a_i][2]
		Case $STORAGE_STONES
			$l_s &= @CRLF & "Any summoning stone but the Igneous Summoning Stone."
		Case $STORAGE_OTHER_DP
			$l_s &= @CRLF & "Oath of Purity, candy canes, Pumpkin Cookie, Seal of the Dragon Empire, Shining Blade Rations and Refined Jelly."
	EndSwitch
	Return $l_s
EndFunc

Func Storage_OnButton()
	Switch @GUI_CtrlId
		Case $g_h_StorageCheck
			$g_b_StorageCheck = True
			GUICtrlSetData($g_h_StorageStatus, "Checking storage...")
		Case $g_h_StorageSave
			Storage_Save()
			GUICtrlSetData($g_h_StorageStatus, "Storage settings saved.")
		Case Else
			Storage_Save()
	EndSwitch
EndFunc

Func Storage_Clamp($a_h, $a_i_Most)
	Local $l_i = Int(GUICtrlRead($a_h))
	If $l_i < 0 Then $l_i = 0
	If $l_i > $a_i_Most Then $l_i = $a_i_Most
	If GUICtrlRead($a_h) <> String($l_i) Then GUICtrlSetData($a_h, $l_i)
	Return $l_i
EndFunc

Func Storage_Read()
	If $g_h_StorageOn = 0 Then Return
	$g_b_StorageOn = (GUICtrlRead($g_h_StorageOn) = $GUI_CHECKED)
	$g_i_StorageSlots = Storage_Clamp($g_h_StorageSlots, $STORAGE_MOST_SLOTS)
	$g_i_StorageLow = Storage_Clamp($g_h_StorageLow, 100)
	Local $i
	For $i = 0 To $STORAGE_SUPPLIES - 1
		$g_ai_StorageWant[$i] = Storage_Clamp($g_ah_StorageCount[$i], $STORAGE_STACK)
	Next
EndFunc

Func Storage_Save()
	If $g_h_StorageOn = 0 Then Return
	Storage_Read()
	IniWrite($g_s_ConsIni, "Storage", "On", ($g_b_StorageOn ? 1 : 0))
	IniWrite($g_s_ConsIni, "Storage", "Slots", $g_i_StorageSlots)
	IniWrite($g_s_ConsIni, "Storage", "LowAt", $g_i_StorageLow)
	Local $i
	For $i = 0 To $STORAGE_SUPPLIES - 1
		IniWrite($g_s_ConsIni, "Storage", $g_a_StorageSupplies[$i][0], $g_ai_StorageWant[$i])
		$g_ab_StorageShort[$i] = False
	Next
	$g_b_StorageOff = False
EndFunc

Func Storage_NewRun()
	Storage_Save()
	$g_b_StorageFirst = True
	If Map_GetMapID() <> $MSN_MAP_EMBARK_BEACH Then $g_i_StorageBack = 0
EndFunc

Func Storage_Log($a_s_Text)
	Out("[Storage] " & $a_s_Text)
	If $g_h_StorageStatus <> 0 Then GUICtrlSetData($g_h_StorageStatus, $a_s_Text)
EndFunc

Func Storage_Stopped()
	If Story_ClientGone() Then Return True
	If $g_b_StorageManual Then Return False
	Return Msn_ShouldStop()
EndFunc

Func Storage_CanLeave()
	If Map_GetInstanceInfo("IsLoading") Or Agent_GetAgentPtr(-2) = 0 Then Return False
	Local $l_i_Map = Map_GetMapID()
	If $l_i_Map = $MAP_HOM Then Return True
	If Not Map_GetInstanceInfo("IsOutpost") Then Return False
	Return $l_i_Map = $MSN_MAP_EMBARK_BEACH Or Story_MapUnlocked($l_i_Map)
EndFunc

Func Storage_BackFrom()
	Local $l_i_Map = Map_GetMapID()
	If $l_i_Map = $MAP_HOM Then Return $MAP_EOTN
	If $l_i_Map = $MSN_MAP_EMBARK_BEACH Then Return 0
	Return $l_i_Map
EndFunc

; Called between story steps and before each repeat. Repeats travel on from Embark Beach by themselves.
Func Storage_Maybe($a_b_GoBack = True)
	If $g_b_StorageBusy Or Msn_ShouldStop() Or Story_ClientGone() Then Return False
	; A trip cut short by a pause is finished before going back.
	If $g_i_StorageBack <> 0 And (Not $a_b_GoBack Or Map_GetMapID() <> $MSN_MAP_EMBARK_BEACH) Then $g_i_StorageBack = 0
	Local $l_s_Why = ""
	If $g_h_StorageOn <> 0 And GUICtrlRead($g_h_StorageOn) = $GUI_CHECKED And Not $g_b_StorageOff And Storage_CanLeave() Then
		Storage_Read()
		If $g_i_StorageSlots > 0 And Item_GetBagPtr(1) <> 0 Then
			Cons_ScanBags()
			$l_s_Why = Storage_Why()
			If $l_s_Why = "" Then $g_b_StorageFirst = False
		EndIf
	EndIf
	If $l_s_Why = "" Then
		If $g_i_StorageBack <> 0 Then Storage_GoBack()
		Return False
	EndIf

	$g_b_StorageBusy = True
	If $a_b_GoBack And $g_i_StorageBack = 0 Then $g_i_StorageBack = Storage_BackFrom()
	Storage_Log($l_s_Why & ". Going to Embark Beach.")
	Local $l_b_Open = Storage_Open()
	If $l_b_Open Then
		Storage_TopUp()
		If Not Storage_Stopped() Then
			$g_b_StorageFirst = False
			Storage_ShowCounts()
		EndIf
	ElseIf Not Storage_Stopped() Then
		$g_b_StorageOff = True
		Storage_Log("Could not reach Xunlai storage at Embark Beach. Carrying on without restocking for this run.")
	EndIf
	$g_b_StorageBusy = False
	If $a_b_GoBack And Not Msn_ShouldStop() Then Storage_GoBack()
	Return $l_b_Open
EndFunc

Func Storage_GoBack()
	If $g_i_StorageBack = 0 Then Return True
	If Map_GetMapID() <> $MSN_MAP_EMBARK_BEACH And Not Map_GetInstanceInfo("IsLoading") Then
		$g_i_StorageBack = 0
		Return True
	EndIf
	Out("[Storage] Going back to map " & $g_i_StorageBack & ".")
	$g_b_StorageBusy = True
	Local $l_b_Back = Story_Travel($g_i_StorageBack)
	$g_b_StorageBusy = False
	If Not Msn_ShouldStop() Then $g_i_StorageBack = 0
	Return $l_b_Back
EndFunc

Func Storage_Active($a_i)
	Return $g_ai_StorageWant[$a_i] > 0 And $g_ab_ConsOn[$g_a_StorageSupplies[$a_i][3]]
EndFunc

; Why a trip is due, or "" for none. Reads the bags scanned by Cons_ScanBags.
Func Storage_Why()
	Local $i
	For $i = 0 To $STORAGE_SUPPLIES - 1
		If Not Storage_Active($i) Or $g_ab_StorageShort[$i] Then ContinueLoop
		Local $l_a_Models = Storage_Models($i)
		Local $l_i_Have = Storage_InBags($l_a_Models)
		Local $l_i_Want = $g_ai_StorageWant[$i]
		If $l_i_Have >= $l_i_Want Then ContinueLoop
		If Not $g_b_StorageFirst And $l_i_Have > Int($l_i_Want * $g_i_StorageLow / 100) Then ContinueLoop
		Return $g_a_StorageSupplies[$i][1] & ": " & $l_i_Have & " of " & $l_i_Want
	Next
	Return ""
EndFunc

Func Storage_Models($a_i)
	Local $l_a_Out[0], $l_i_N = 0, $l_i_Model, $i
	Switch $g_a_StorageSupplies[$a_i][2]
		Case $STORAGE_STONES
			For $l_i_Model In $VANQUISHER_STONE_MODEL_IDS
				If $l_i_Model = $GC_I_MODELID_IGNEOUS_SUMMONING_STONE Then ContinueLoop
				ReDim $l_a_Out[$l_i_N + 1]
				$l_a_Out[$l_i_N] = $l_i_Model
				$l_i_N += 1
			Next
			Return $l_a_Out
		Case $STORAGE_OTHER_DP
			For $i = 0 To $CONS_DP_COUNT - 2
				$l_i_Model = $g_a_ConsDP[$i][0]
				If $l_i_Model = $GC_I_MODELID_FOUR_LEAF_CLOVER Or $l_i_Model = $GC_I_MODELID_HONEYCOMB Then ContinueLoop
				ReDim $l_a_Out[$l_i_N + 1]
				$l_a_Out[$l_i_N] = $l_i_Model
				$l_i_N += 1
			Next
			Return $l_a_Out
	EndSwitch
	Local $l_a_One[1] = [$g_a_StorageSupplies[$a_i][2]]
	Return $l_a_One
EndFunc

Func Storage_InBags(Const ByRef $a_a_Models)
	Local $l_i_Count = 0, $l_i_Model
	For $l_i_Model In $a_a_Models
		$l_i_Count += Cons_Count($l_i_Model)
	Next
	Return $l_i_Count
EndFunc

Func Storage_Travel($a_i_Map)
	$a_i_Map = Story_ResolveMap($a_i_Map)
	If Story_ArrivedTravel($a_i_Map) Then Return Msn_OutpostSettled($a_i_Map)
	Local $l_i_Try
	For $l_i_Try = 1 To 2
		If Storage_Stopped() Then Return False
		Travel_Move($a_i_Map, ($l_i_Try > 1))
		Local $l_h = TimerInit()
		While TimerDiff($l_h) < 30000
			If Storage_Stopped() Then Return False
			If Story_ArrivedTravel($a_i_Map) Then
				$g_b_SkillCacheReady = False
				Return Msn_OutpostSettled($a_i_Map)
			EndIf
			Sleep(250)
		WEnd
	Next
	Return False
EndFunc

Func Storage_Open()
	If Not Storage_Travel($MSN_MAP_EMBARK_BEACH) Then Return False
	Local $l_i_Camp = 0, $l_f_Best = 1e12, $i
	For $i = 0 To UBound($g_a_StorageCamps) - 1
		Local $l_f_Dist = Agent_GetDistanceToXY($g_a_StorageCamps[$i][1], $g_a_StorageCamps[$i][2])
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Camp = $i
		EndIf
	Next
	Out("[Storage] Opening the Xunlai Chest in the " & $g_a_StorageCamps[$l_i_Camp][0] & ".")
	If Not Storage_OpenChest($g_a_StorageCamps[$l_i_Camp][1], $g_a_StorageCamps[$l_i_Camp][2]) Then
		If Storage_Stopped() Then Return False
		Out("[Storage] Did not reach the Xunlai Chest. Trying storage from here.")
	EndIf
	Local $l_h = TimerInit()
	While TimerDiff($l_h) < $STORAGE_WAIT_MS
		If Item_GetBagPtr($GC_I_INVENTORY_STORAGE1) <> 0 Then Return True
		Sleep(250)
	WEnd
	Return False
EndFunc

Func Storage_OpenChest($a_f_X, $a_f_Y)
	Local $l_i_Chest = Msn_FindNpc($STORAGE_CHEST, $a_f_X, $a_f_Y)
	Local $l_h = TimerInit()
	While $l_i_Chest = 0 And TimerDiff($l_h) < 30000
		If Storage_Stopped() Then Return False
		If Agent_GetDistanceToXY($a_f_X, $a_f_Y) > 200 Then Msn_PathStep($a_f_X, $a_f_Y)
		Sleep(500)
		$l_i_Chest = Msn_FindNpc($STORAGE_CHEST, $a_f_X, $a_f_Y)
	WEnd
	If $l_i_Chest = 0 Then Return False
	Local $l_i_Try
	For $l_i_Try = 1 To $STORAGE_TRIES
		Agent_GoNPC($l_i_Chest)
		$l_h = TimerInit()
		Local $l_i_Limit = 10000 + Agent_GetDistance($l_i_Chest) * 7
		Local $l_h_Still = TimerInit()
		Local $l_f_LastX = Agent_GetAgentInfo(-2, "X"), $l_f_LastY = Agent_GetAgentInfo(-2, "Y")
		While TimerDiff($l_h) < $l_i_Limit
			If Storage_Stopped() Then Return False
			If Agent_GetDistance($l_i_Chest) <= $MSN_TALK_RANGE Then
				Sleep(750)
				Return True
			EndIf
			Sleep(250)
			If Agent_GetDistanceToXY($l_f_LastX, $l_f_LastY) > 30 Then
				$l_h_Still = TimerInit()
				$l_f_LastX = Agent_GetAgentInfo(-2, "X")
				$l_f_LastY = Agent_GetAgentInfo(-2, "Y")
			ElseIf TimerDiff($l_h_Still) > 2500 Then
				If Agent_GetDistance($l_i_Chest) <= $MSN_TALK_NEAR Then Return True
				ExitLoop
			EndIf
		WEnd
		Map_Move(Agent_GetAgentInfo($l_i_Chest, "X"), Agent_GetAgentInfo($l_i_Chest, "Y"), 0)
		Sleep(1500)
	Next
	Return False
EndFunc

; The items in the storage slots in use: [bag, slot, model, quantity]
Func Storage_Items()
	Local $l_a[0][4], $l_i_N = 0, $l_i_Seen = 0, $l_i_Bag, $l_i_Slot
	For $l_i_Bag = $GC_I_INVENTORY_STORAGE1 To $GC_I_INVENTORY_STORAGE14
		If Item_GetBagPtr($l_i_Bag) = 0 Then ContinueLoop
		For $l_i_Slot = 1 To Item_GetBagInfo($l_i_Bag, "Slots")
			If $l_i_Seen >= $g_i_StorageSlots Then Return $l_a
			$l_i_Seen += 1
			Local $l_p = Item_GetItemBySlot($l_i_Bag, $l_i_Slot)
			If $l_p = 0 Then ContinueLoop
			ReDim $l_a[$l_i_N + 1][4]
			$l_a[$l_i_N][0] = $l_i_Bag
			$l_a[$l_i_N][1] = $l_i_Slot
			$l_a[$l_i_N][2] = Item_GetItemInfoByPtr($l_p, "ModelID")
			$l_a[$l_i_N][3] = Item_GetItemInfoByPtr($l_p, "Quantity")
			$l_i_N += 1
		Next
	Next
	Return $l_a
EndFunc

Func Storage_TopUp()
	Local $l_a_Items = Storage_Items(), $i, $l_i_Model, $l_i_Row
	Cons_ScanBags()
	For $i = 0 To $STORAGE_SUPPLIES - 1
		If Storage_Stopped() Then Return
		$g_ab_StorageShort[$i] = False
		If Not Storage_Active($i) Then ContinueLoop
		Local $l_i_Want = $g_ai_StorageWant[$i]
		Local $l_a_Models = Storage_Models($i)
		Local $l_i_Had = Storage_InBags($l_a_Models)
		If $l_i_Had >= $l_i_Want Then ContinueLoop
		Local $l_b_Failed = False
		For $l_i_Model In $l_a_Models
			For $l_i_Row = 0 To UBound($l_a_Items) - 1
				If $l_a_Items[$l_i_Row][2] <> $l_i_Model Then ContinueLoop
				While Storage_InBags($l_a_Models) < $l_i_Want
					If Storage_Stopped() Then Return
					Local $l_p = Item_GetItemBySlot($l_a_Items[$l_i_Row][0], $l_a_Items[$l_i_Row][1])
					If $l_p = 0 Or Item_GetItemInfoByPtr($l_p, "ModelID") <> $l_i_Model Then ExitLoop
					Local $l_i_Need = $l_i_Want - Storage_InBags($l_a_Models)
					Local $l_i_Qty = Item_GetItemInfoByPtr($l_p, "Quantity")
					If $l_i_Qty < $l_i_Need Then $l_i_Need = $l_i_Qty
					If Not Storage_Withdraw($l_p, $l_i_Model, $l_i_Need) Then
						$l_b_Failed = True
						ExitLoop
					EndIf
				WEnd
				If $l_b_Failed Or Storage_InBags($l_a_Models) >= $l_i_Want Then ExitLoop 2
			Next
		Next
		Local $l_i_Have = Storage_InBags($l_a_Models)
		If $l_i_Have > $l_i_Had Then Storage_Log("Took " & ($l_i_Have - $l_i_Had) & " " & $g_a_StorageSupplies[$i][1] & " from storage (" & $l_i_Have & " of " & $l_i_Want & ").")
		If $l_i_Have < $l_i_Want Then
			$g_ab_StorageShort[$i] = True
			Out("[Storage] " & $g_a_StorageSupplies[$i][1] & ": only " & $l_i_Have & " of " & $l_i_Want & ". No more in the storage slots in use, or no room in the bags.")
		EndIf
	Next
EndFunc

; Onto a part stack of the same item if there is one, else into an empty slot. [bag, slot, room]
Func Storage_BagSpot($a_p_Item, $a_i_Model)
	Local $l_a_Empty[3] = [0, 0, 0], $l_i_Bag, $l_i_Slot
	Local $l_b_Stacks = Item_GetItemInfoByPtr($a_p_Item, "IsStackable")
	For $l_i_Bag = 1 To 4
		If Item_GetBagPtr($l_i_Bag) = 0 Then ContinueLoop
		For $l_i_Slot = 1 To Item_GetBagInfo($l_i_Bag, "Slots")
			Local $l_p = Item_GetItemBySlot($l_i_Bag, $l_i_Slot)
			If $l_p = 0 Then
				If $l_a_Empty[0] = 0 Then
					$l_a_Empty[0] = $l_i_Bag
					$l_a_Empty[1] = $l_i_Slot
					$l_a_Empty[2] = $STORAGE_STACK
				EndIf
				ContinueLoop
			EndIf
			If Not $l_b_Stacks Or Item_GetItemInfoByPtr($l_p, "ModelID") <> $a_i_Model Then ContinueLoop
			Local $l_i_Room = $STORAGE_STACK - Item_GetItemInfoByPtr($l_p, "Quantity")
			If $l_i_Room <= 0 Then ContinueLoop
			Local $l_a_Stack[3] = [$l_i_Bag, $l_i_Slot, $l_i_Room]
			Return $l_a_Stack
		Next
	Next
	Return $l_a_Empty
EndFunc

Func Storage_Withdraw($a_p_Item, $a_i_Model, $a_i_Amount)
	Local $l_a_Spot = Storage_BagSpot($a_p_Item, $a_i_Model)
	If $l_a_Spot[0] = 0 Then
		Storage_Log("No empty bag slot to take consumables into.")
		Return False
	EndIf
	If $a_i_Amount > $l_a_Spot[2] Then $a_i_Amount = $l_a_Spot[2]
	Local $l_i_Item = Item_ItemID($a_p_Item), $l_i_Try
	Local $l_i_Before = Cons_Count($a_i_Model)
	For $l_i_Try = 1 To $STORAGE_TRIES
		Item_MoveItem_($l_i_Item, $l_a_Spot[0], $l_a_Spot[1], $a_i_Amount)
		Local $l_h = TimerInit()
		While TimerDiff($l_h) < $STORAGE_WAIT_MS
			Sleep(250)
			Cons_ScanBags()
			If Cons_Count($a_i_Model) > $l_i_Before Then Return True
		WEnd
		If Storage_Stopped() Then Return False
	Next
	Storage_Log("Taking an item from storage did not work after " & $STORAGE_TRIES & " tries.")
	Return False
EndFunc

Func Storage_ShowCounts()
	Local $l_a_Items = Storage_Items(), $i, $l_i_Model, $l_i_Row
	Cons_ScanBags()
	_GUICtrlListView_DeleteAllItems($g_h_StorageList)
	For $i = 0 To $STORAGE_SUPPLIES - 1
		Local $l_a_Models = Storage_Models($i)
		Local $l_i_Stored = 0
		For $l_i_Model In $l_a_Models
			For $l_i_Row = 0 To UBound($l_a_Items) - 1
				If $l_a_Items[$l_i_Row][2] = $l_i_Model Then $l_i_Stored += $l_a_Items[$l_i_Row][3]
			Next
		Next
		Local $l_s_Want = (Storage_Active($i) ? $g_ai_StorageWant[$i] : "Off")
		_GUICtrlListView_AddItem($g_h_StorageList, $g_a_StorageSupplies[$i][1])
		_GUICtrlListView_AddSubItem($g_h_StorageList, $i, Storage_InBags($l_a_Models), 1)
		_GUICtrlListView_AddSubItem($g_h_StorageList, $i, $l_i_Stored, 2)
		_GUICtrlListView_AddSubItem($g_h_StorageList, $i, $l_s_Want, 3)
	Next
EndFunc

; The Check storage button. Reads only.
Func Storage_Check()
	$g_b_StorageCheck = False
	If $g_b_StoryRunning Or $g_b_RepeatBusy Or $g_b_StorageBusy Then
		GUICtrlSetData($g_h_StorageStatus, "Pause the run before checking storage.")
		Return
	EndIf
	If Not Story_Attach() Then
		GUICtrlSetData($g_h_StorageStatus, "Could not attach to the character.")
		Return
	EndIf
	Storage_Save()
	If $g_i_StorageSlots <= 0 Then
		GUICtrlSetData($g_h_StorageStatus, "Xunlai slots to use is 0, so there is no storage to check.")
		Return
	EndIf
	$g_b_StorageBusy = True
	$g_b_StorageManual = True
	Story_ShowMode()
	Local $l_b_Read = False
	If Not Map_GetInstanceInfo("IsLoading") And Item_GetBagPtr($GC_I_INVENTORY_STORAGE1) <> 0 Then
		$l_b_Read = True
	ElseIf Storage_CanLeave() Then
		Local $l_i_Back = Storage_BackFrom()
		Storage_Log("Going to Embark Beach to read Xunlai storage.")
		$l_b_Read = Storage_Open()
		If $l_b_Read Then Storage_ShowCounts()
		If $l_i_Back <> 0 And Map_GetMapID() = $MSN_MAP_EMBARK_BEACH And Not Storage_Travel($l_i_Back) Then _
				Out("[Storage] Could not go back to map " & $l_i_Back & ".")
		If $l_b_Read Then
			Storage_Log("Storage checked. Nothing was taken.")
			$g_b_StorageManual = False
			$g_b_StorageBusy = False
			Story_ShowMode()
			Return
		EndIf
	EndIf
	If $l_b_Read Then
		Storage_ShowCounts()
		Storage_Log("Storage checked. Nothing was taken.")
	Else
		Storage_Log("Xunlai storage could not be read. Stand in an outpost and try again.")
	EndIf
	$g_b_StorageManual = False
	$g_b_StorageBusy = False
	Story_ShowMode()
EndFunc
