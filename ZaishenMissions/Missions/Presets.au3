#include-once
#include <File.au3>
#include <FileConstants.au3>

; Named presets (MVR routes, Team tab teams): shareable .ini files with a [Preset] section, no character names.
;   Presets\<kind>\        built-in, read-only
;   Presets\Saved\<kind>\  saved locally (git-ignored)
; <kind> is "Routes" or "Teams".

Global $g_s_PresetDir = @ScriptDir & "\..\Presets"
Global Const $PRESET_BUILTIN = " (built-in)" ; list suffix
Global Const $PRESET_SECTION = "Preset"

; Preset names of a kind, "|" between: built-in (marked) then saved
Func Preset_Names($a_s_Kind)
    Local $l_s_List = ""
    Local $l_a_Built = Preset_FileNames($g_s_PresetDir & "\" & $a_s_Kind)
    For $l_s_Name In $l_a_Built
        $l_s_List &= ($l_s_List = "" ? "" : "|") & $l_s_Name & $PRESET_BUILTIN
    Next
    Local $l_a_Saved = Preset_FileNames(Preset_SavedDir($a_s_Kind))
    For $l_s_Name In $l_a_Saved
        $l_s_List &= ($l_s_List = "" ? "" : "|") & $l_s_Name
    Next
    Return $l_s_List
EndFunc

; .ini base names in a folder
Func Preset_FileNames($a_s_Dir)
    Local $l_a_Out[0]
    Local $l_a_Files = _FileListToArray($a_s_Dir, "*.ini", $FLTA_FILES)
    If @error Then Return $l_a_Out
    ReDim $l_a_Out[$l_a_Files[0]]
    For $l_i_Idx = 1 To $l_a_Files[0]
        $l_a_Out[$l_i_Idx - 1] = StringTrimRight($l_a_Files[$l_i_Idx], 4)
    Next
    Return $l_a_Out
EndFunc

Func Preset_SavedDir($a_s_Kind)
    Return $g_s_PresetDir & "\Saved\" & $a_s_Kind
EndFunc

Func Preset_IsBuiltIn($a_s_Name)
    Return StringRight($a_s_Name, StringLen($PRESET_BUILTIN)) = $PRESET_BUILTIN
EndFunc

; File for a listed preset name ("" if missing)
Func Preset_File($a_s_Kind, $a_s_Name)
    Local $l_s_File
    If Preset_IsBuiltIn($a_s_Name) Then
        $l_s_File = $g_s_PresetDir & "\" & $a_s_Kind & "\" & StringTrimRight($a_s_Name, StringLen($PRESET_BUILTIN)) & ".ini"
    Else
        $l_s_File = Preset_SavedDir($a_s_Kind) & "\" & $a_s_Name & ".ini"
    EndIf
    Return FileExists($l_s_File) ? $l_s_File : ""
EndFunc

Func Preset_Read($a_s_File, $a_s_Key, $a_s_Default = "")
    Return IniRead($a_s_File, $PRESET_SECTION, $a_s_Key, $a_s_Default)
EndFunc

; Prompts for a new preset name ($a_s_What: "route"/"team"); "" if cancelled. Confirms before replacing.
Func Preset_AskName($a_s_Kind, $a_s_What, $a_h_Gui, $a_s_Suggest = "")
    Local $l_s_Name = InputBox("Save " & $a_s_What & " preset", "Preset name:", $a_s_Suggest, "", 320, 140, Default, Default, 0, $a_h_Gui)
    If @error Then Return ""
    $l_s_Name = StringStripWS(StringRegExpReplace($l_s_Name, '[\\/:*?"<>|]', ""), 7)
    If $l_s_Name = "" Then Return ""
    If FileExists(Preset_SavedDir($a_s_Kind) & "\" & $l_s_Name & ".ini") Then
        If MsgBox(BitOR(4, 32, 256), "Save " & $a_s_What & " preset", "Replace the saved preset """ & $l_s_Name & """?", 0, $a_h_Gui) <> 6 Then Return ""
    EndIf
    Return $l_s_Name
EndFunc

; Empty saved-preset file, ready for Preset_Write
Func Preset_NewFile($a_s_Kind, $a_s_Name)
    Local $l_s_Dir = Preset_SavedDir($a_s_Kind)
    If Not FileExists($l_s_Dir) Then DirCreate($l_s_Dir)
    Local $l_s_File = $l_s_Dir & "\" & $a_s_Name & ".ini"
    FileDelete($l_s_File)
    IniWrite($l_s_File, $PRESET_SECTION, "Name", $a_s_Name)
    Return $l_s_File
EndFunc

Func Preset_Write($a_s_File, $a_s_Key, $a_s_Value)
    IniWrite($a_s_File, $PRESET_SECTION, $a_s_Key, $a_s_Value)
EndFunc

; Deletes a saved preset after confirming (not built-ins). True if deleted.
Func Preset_Delete($a_s_Kind, $a_s_Name, $a_h_Gui)
    If $a_s_Name = "" Then Return False
    If Preset_IsBuiltIn($a_s_Name) Then
        MsgBox(48, "Delete preset", "Built-in presets can't be deleted.", 0, $a_h_Gui)
        Return False
    EndIf
    Local $l_s_File = Preset_File($a_s_Kind, $a_s_Name)
    If $l_s_File = "" Then Return False
    If MsgBox(BitOR(4, 32, 256), "Delete preset", "Delete the preset """ & $a_s_Name & """?", 0, $a_h_Gui) <> 6 Then Return False
    Return FileDelete($l_s_File) = 1
EndFunc
