#include-once
; Travel district choice (Travel.ini, shared by the three bots, read on every trip). A pick is a random district of
; the chosen region: Europe picks a language, Asia picks Korea, China or Japan.

Global $g_s_TravelIni = @ScriptDir & "\..\Travel.ini"
Global Const $TRAVEL_DEFAULT = "Europe + International"
Global Const $TRAVEL_CHOICES = "Europe + International|Europe|International|America|Asia|International + Asia|Any|Stay where I am"

Global Const $TRAVEL_REGION_INTERNATIONAL = -2, $TRAVEL_REGION_AMERICA = 0, $TRAVEL_REGION_KOREA = 1, _
        $TRAVEL_REGION_EUROPE = 2, $TRAVEL_REGION_CHINA = 3, $TRAVEL_REGION_JAPAN = 4
; English, French, German, Italian, Spanish, Polish, Russian
Global Const $TRAVEL_EUROPE_LANGUAGES[7] = [0, 2, 3, 4, 5, 9, 10]

Func Travel_Choices()
    Return $TRAVEL_CHOICES
EndFunc

Func Travel_GetRegion()
    Local $l_s_Region = IniRead($g_s_TravelIni, "Travel", "Region", $TRAVEL_DEFAULT)
    If Not StringInStr("|" & $TRAVEL_CHOICES & "|", "|" & $l_s_Region & "|") Then Return $TRAVEL_DEFAULT
    Return $l_s_Region
EndFunc

Func Travel_SetRegion($a_s_Region)
    If Not StringInStr("|" & $TRAVEL_CHOICES & "|", "|" & $a_s_Region & "|") Then Return False
    Return IniWrite($g_s_TravelIni, "Travel", "Region", $a_s_Region) = 1
EndFunc

; [region, language] rows for a region choice
Func Travel_Districts($a_s_Region = Travel_GetRegion())
    Local $l_s_List = ""
    Local $l_s_Europe = ""
    For $l_i = 0 To UBound($TRAVEL_EUROPE_LANGUAGES) - 1
        $l_s_Europe &= $TRAVEL_REGION_EUROPE & "," & $TRAVEL_EUROPE_LANGUAGES[$l_i] & ";"
    Next
    Local $l_s_Int = $TRAVEL_REGION_INTERNATIONAL & ",0;"
    Local $l_s_Asia = $TRAVEL_REGION_KOREA & ",0;" & $TRAVEL_REGION_CHINA & ",0;" & $TRAVEL_REGION_JAPAN & ",0;"
    Local $l_s_America = $TRAVEL_REGION_AMERICA & ",0;"
    Switch $a_s_Region
        Case "Europe"
            $l_s_List = $l_s_Europe
        Case "International"
            $l_s_List = $l_s_Int
        Case "America"
            $l_s_List = $l_s_America
        Case "Asia"
            $l_s_List = $l_s_Asia
        Case "International + Asia"
            $l_s_List = $l_s_Int & $l_s_Asia
        Case "Any"
            $l_s_List = $l_s_Europe & $l_s_Int & $l_s_America & $l_s_Asia
        Case "Stay where I am"
            $l_s_List = Map_GetCharacterInfo("Region") & "," & Map_GetCharacterInfo("Language") & ";"
        Case Else ; Europe + International
            $l_s_List = $l_s_Europe & $l_s_Int
    EndSwitch
    Local $l_as_Rows = StringSplit(StringTrimRight($l_s_List, 1), ";", 2)
    Local $l_ai_Out[UBound($l_as_Rows)][2]
    For $l_i = 0 To UBound($l_as_Rows) - 1
        Local $l_as_Pair = StringSplit($l_as_Rows[$l_i], ",", 2)
        $l_ai_Out[$l_i][0] = Number($l_as_Pair[0])
        $l_ai_Out[$l_i][1] = Number($l_as_Pair[1])
    Next
    Return $l_ai_Out
EndFunc

Func Travel_IsChosen($a_i_Region, $a_i_Language, ByRef $a_ai_Districts)
    For $l_i = 0 To UBound($a_ai_Districts) - 1
        If $a_ai_Districts[$l_i][0] = $a_i_Region And $a_ai_Districts[$l_i][1] = $a_i_Language Then Return True
    Next
    Return False
EndFunc

; Sends travel to a chosen-region district. Already there: $a_b_Switch picks another district (fresh instance),
; otherwise stays if the district is chosen. True if a travel was sent.
Func Travel_Move($a_i_MapID, $a_b_Switch = True)
    Local $l_ai_Districts = Travel_Districts()
    Local $l_i_Count = UBound($l_ai_Districts)
    Local $l_i_Region = Map_GetCharacterInfo("Region"), $l_i_Language = Map_GetCharacterInfo("Language")
    Local $l_b_There = Map_GetCharacterInfo("MapID") = $a_i_MapID And Map_GetInstanceInfo("IsOutpost")
    Local $l_b_Chosen = Travel_IsChosen($l_i_Region, $l_i_Language, $l_ai_Districts)
    If $l_b_There And $l_b_Chosen And (Not $a_b_Switch Or $l_i_Count = 1) Then Return False

    Local $l_i_Pick = Random(0, $l_i_Count - 1, 1)
    ; Already in the outpost: avoid the current district
    If $l_b_There And $l_i_Count > 1 And $l_ai_Districts[$l_i_Pick][0] = $l_i_Region And $l_ai_Districts[$l_i_Pick][1] = $l_i_Language Then
        $l_i_Pick = Mod($l_i_Pick + 1, $l_i_Count)
    EndIf
    Map_InitMapIsLoaded()
    Map_MoveMap($a_i_MapID, $l_ai_Districts[$l_i_Pick][0], 0, $l_ai_Districts[$l_i_Pick][1])
    Return True
EndFunc

; Map_TravelTo for the chosen region; stays if already there in a chosen district
Func Travel_To($a_i_MapID, $a_b_WaitToLoad = True)
    If Not Travel_Move($a_i_MapID, False) Then Return True
    If $a_b_WaitToLoad Then Return Map_WaitMapIsLoaded()
    Return True
EndFunc

; "Travel region" combo (OnEvent mode); saves on change
Func Travel_GuiCombo($a_i_X, $a_i_Y, $a_i_W)
    Local $l_h_Combo = GUICtrlCreateCombo("", $a_i_X, $a_i_Y, $a_i_W, 25, 0x0003) ; $CBS_DROPDOWNLIST
    GUICtrlSetData($l_h_Combo, $TRAVEL_CHOICES, Travel_GetRegion())
    GUICtrlSetTip($l_h_Combo, "Shared by all three bots." & @CRLF & _
            "Europe: a random language district. Asia: Korea, China or Japan.")
    GUICtrlSetOnEvent($l_h_Combo, "Travel_GuiOnChange")
    Return $l_h_Combo
EndFunc

Func Travel_GuiOnChange()
    Travel_SetRegion(GUICtrlRead(@GUI_CtrlId))
EndFunc
