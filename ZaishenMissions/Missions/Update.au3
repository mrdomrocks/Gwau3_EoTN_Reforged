#include-once
#include <Crypt.au3>
; Auto-update (Update.ini in the ZaishenRunner folder, shared by the three bots). On a bot's launch, with "Update on
; start" on: the release manifest (latest.txt: the commit, then "sha256 size path" per file) is read from the update
; source; if its commit isn't this copy's, every file whose SHA-256 differs from the copy on disk is downloaded
; (objects/<sha256>, checked after download), files the last release had and this one doesn't are deleted, and the
; bot restarts. Everything is downloaded to a temp folder first: a failed download changes nothing, and the commit is
; only recorded once every file is in place. Settings, logs and stats aren't in a release, so they're never touched.
; Skipped for a git checkout (a .git folder), for a Watchdog restart (args), and while no source is set.

Global Const $UPDATE_SOURCE = "https://pub-60639db2aaba4099ae5c7aedb1250d37.r2.dev" ; the public bucket (Update.ini Source overrides)
Global $g_s_UpdateRoot = @ScriptDir & "\.."
Global $g_s_UpdateIni = $g_s_UpdateRoot & "\Update.ini"
Global $g_s_UpdateManifest = $g_s_UpdateRoot & "\Update.manifest" ; the last release's manifest, for deletions
Global $g_s_UpdateLog = $g_s_UpdateRoot & "\logs\update.log"
Global $g_b_UpdateComErr = False

Func Update_IsOn()
    Return IniRead($g_s_UpdateIni, "Update", "Auto", "1") <> "0"
EndFunc

Func Update_SetOn($a_b_On)
    IniWrite($g_s_UpdateIni, "Update", "Auto", $a_b_On ? "1" : "0")
EndFunc

Func Update_Source()
    Local $l_s_Source = StringStripWS(IniRead($g_s_UpdateIni, "Update", "Source", $UPDATE_SOURCE), 3)
    While StringRight($l_s_Source, 1) = "/"
        $l_s_Source = StringTrimRight($l_s_Source, 1)
    WEnd
    Return $l_s_Source
EndFunc

; The checkbox for a bot's Options tab
Func Update_GuiCheckbox($a_i_X, $a_i_Y, $a_i_W)
    Local $l_h_Chk = GUICtrlCreateCheckbox("Update to the latest version on start", $a_i_X, $a_i_Y, $a_i_W, 20)
    If Update_IsOn() Then GUICtrlSetState($l_h_Chk, 1) ; $GUI_CHECKED
    GUICtrlSetTip($l_h_Chk, "Shared by all three bots. Downloads the files that changed, then restarts the bot." & @CRLF & _
            "Your settings, teams, logs and stats are kept.")
    GUICtrlSetOnEvent($l_h_Chk, "Update_GuiOnChange")
    Return $l_h_Chk
EndFunc

Func Update_GuiOnChange()
    Update_SetOn(BitAND(GUICtrlRead(@GUI_CtrlId), 1) = 1)
EndFunc

; Call first thing on launch. Restarts the bot (and exits) after an update; returns otherwise.
Func Update_OnLaunch()
    If $CmdLine[0] > 0 Then Return ; a Watchdog restart or /attach: carry on the run as it is
    If Not Update_IsOn() Or Update_Source() = "" Then Return
    If FileExists($g_s_UpdateRoot & "\.git") Then Return ; a git checkout: updated with git
    Local $l_o_Err = ObjEvent("AutoIt.Error", "Update_OnComError")
    #forceref $l_o_Err
    ; One bot at a time (several started together); the others then find it done
    Local $l_a_Mutex = DllCall("kernel32.dll", "handle", "CreateMutexW", "ptr", 0, "bool", False, "wstr", "ZaishenRunnerUpdate")
    Local $l_h_Mutex = (@error Or Not IsArray($l_a_Mutex)) ? 0 : $l_a_Mutex[0]
    If $l_h_Mutex Then DllCall("kernel32.dll", "dword", "WaitForSingleObject", "handle", $l_h_Mutex, "dword", 180000)
    Local $l_b_Updated = Update_Run()
    If $l_h_Mutex Then
        DllCall("kernel32.dll", "bool", "ReleaseMutex", "handle", $l_h_Mutex)
        DllCall("kernel32.dll", "bool", "CloseHandle", "handle", $l_h_Mutex)
    EndIf
    SplashOff()
    If Not $l_b_Updated Then Return
    Run('"' & @AutoItExe & '" "' & @ScriptFullPath & '"', @ScriptDir)
    Exit
EndFunc

; True if files were updated
Func Update_Run()
    Local $l_s_Source = Update_Source()
    Local $l_s_Text = Update_Get($l_s_Source & "/latest.txt?v=" & Random(1, 999999999, 1))
    Local $l_a_Lines = StringSplit(StringStripCR($l_s_Text), @LF, 2)
    If UBound($l_a_Lines) < 3 Or $l_a_Lines[0] <> "ZaishenRunner 1" Or Not StringRegExp($l_a_Lines[1], "^commit [0-9a-f]{7,40}$") Then
        Update_Log("Couldn't read the latest release from " & $l_s_Source & "; starting as it is.")
        Return False
    EndIf
    Local $l_s_Commit = StringTrimLeft($l_a_Lines[1], 7)
    If IniRead($g_s_UpdateIni, "Update", "Commit", "") = $l_s_Commit Then Return False
    ; Parse: sha256 size path
    Local $l_i_N = UBound($l_a_Lines) - 2, $l_i_Count = 0
    Local $l_a_Hash[$l_i_N], $l_a_Size[$l_i_N], $l_a_Path[$l_i_N]
    For $l_i_Idx = 2 To UBound($l_a_Lines) - 1
        If $l_a_Lines[$l_i_Idx] = "" Then ContinueLoop
        Local $l_a_M = StringRegExp($l_a_Lines[$l_i_Idx], "^([0-9a-f]{64}) (\d+) (.+)$", 1)
        If @error Or Not Update_SafePath($l_a_M[2]) Then
            Update_Log("Bad line in the release manifest; starting as it is.")
            Return False
        EndIf
        $l_a_Hash[$l_i_Count] = $l_a_M[0]
        $l_a_Size[$l_i_Count] = Number($l_a_M[1])
        $l_a_Path[$l_i_Count] = $l_a_M[2]
        $l_i_Count += 1
    Next
    If $l_i_Count < 10 Then
        Update_Log("The release manifest lists only " & $l_i_Count & " files; starting as it is.")
        Return False
    EndIf
    ; What differs from the files on disk
    Local $l_s_Todo = "|"
    _Crypt_Startup()
    For $l_i_Idx = 0 To $l_i_Count - 1
        Local $l_s_File = $g_s_UpdateRoot & "\" & StringReplace($l_a_Path[$l_i_Idx], "/", "\")
        If FileExists($l_s_File) And FileGetSize($l_s_File) = $l_a_Size[$l_i_Idx] And Update_Sha256($l_s_File) = $l_a_Hash[$l_i_Idx] Then ContinueLoop
        $l_s_Todo &= $l_i_Idx & "|"
    Next
    Local $l_a_Todo[0]
    If $l_s_Todo <> "|" Then $l_a_Todo = StringSplit(StringTrimLeft(StringTrimRight($l_s_Todo, 1), 1), "|", 2)
    SplashTextOn("ZaishenRunner", "Updating to the latest version (" & UBound($l_a_Todo) & " files)...", 360, 60, -1, -1, 32)
    ; Downloaded and checked first
    Local $l_s_Tmp = @TempDir & "\ZaishenRunnerUpdate"
    Update_ClearTmp($l_s_Tmp)
    DirCreate($l_s_Tmp)
    For $l_s_Idx In $l_a_Todo
        Local $l_i_I = Int($l_s_Idx)
        Local $l_s_Got = $l_s_Tmp & "\" & $l_a_Hash[$l_i_I]
        If FileExists($l_s_Got) Then ContinueLoop ; same contents as another file
        If Not Update_Download($l_s_Source & "/objects/" & $l_a_Hash[$l_i_I], $l_s_Got) Or Update_Sha256($l_s_Got) <> $l_a_Hash[$l_i_I] Then
            _Crypt_Shutdown()
            Update_ClearTmp($l_s_Tmp)
            Update_Log("Couldn't download " & $l_a_Path[$l_i_I] & "; starting as it is.")
            Return False
        EndIf
    Next
    _Crypt_Shutdown()
    ; Into place. A file that can't be replaced (in use by another bot) leaves the commit unrecorded: the next start
    ; finishes it.
    Local $l_b_AllIn = True
    For $l_s_Idx In $l_a_Todo
        Local $l_i_J = Int($l_s_Idx)
        Local $l_s_Win = StringReplace($l_a_Path[$l_i_J], "/", "\")
        If Not FileCopy($l_s_Tmp & "\" & $l_a_Hash[$l_i_J], $g_s_UpdateRoot & "\" & $l_s_Win, 1 + 8) Then
            Update_Log("Couldn't replace " & $l_s_Win & " (in use by another bot?) — tried again on the next start.")
            $l_b_AllIn = False
        EndIf
    Next
    Update_ClearTmp($l_s_Tmp)
    ; Files the last release had and this one doesn't
    Local $l_s_Now = "|"
    For $l_i_Idx = 0 To $l_i_Count - 1
        $l_s_Now &= $l_a_Path[$l_i_Idx] & "|"
    Next
    Local $l_i_Deleted = 0
    If FileExists($g_s_UpdateManifest) Then
        Local $l_a_Old = StringSplit(StringStripCR(FileRead($g_s_UpdateManifest)), @LF, 2)
        For $l_s_Line In $l_a_Old
            Local $l_a_O = StringRegExp($l_s_Line, "^[0-9a-f]{64} \d+ (.+)$", 1)
            If @error Or Not Update_SafePath($l_a_O[0]) Or StringInStr($l_s_Now, "|" & $l_a_O[0] & "|", 1) Then ContinueLoop
            If FileDelete($g_s_UpdateRoot & "\" & StringReplace($l_a_O[0], "/", "\")) Then $l_i_Deleted += 1
        Next
    EndIf
    If Not $l_b_AllIn Then
        Update_Log("Partly updated; the rest on the next start.")
        Return False
    EndIf
    Local $l_h_Man = FileOpen($g_s_UpdateManifest, 2)
    If $l_h_Man <> -1 Then
        FileWrite($l_h_Man, StringStripCR($l_s_Text))
        FileClose($l_h_Man)
    EndIf
    IniWrite($g_s_UpdateIni, "Update", "Commit", $l_s_Commit)
    Update_Log("Updated to " & StringLeft($l_s_Commit, 7) & " (" & UBound($l_a_Todo) & " files" & ($l_i_Deleted > 0 ? ", " & $l_i_Deleted & " removed" : "") & ").")
    Return UBound($l_a_Todo) > 0 Or $l_i_Deleted > 0
EndFunc

; Empties and removes the temp folder (it's flat). A recursive DirRemove took ~1 s a file (scanning); this, ~0.
Func Update_ClearTmp($a_s_Dir)
    FileDelete($a_s_Dir & "\*")
    DirRemove($a_s_Dir)
EndFunc

; Lower-case hex SHA-256 of a file ("" on failure)
Func Update_Sha256($a_s_File)
    Local $l_d_Hash = _Crypt_HashFile($a_s_File, $CALG_SHA_256)
    If @error Then Return ""
    Return StringLower(StringTrimLeft(String($l_d_Hash), 2))
EndFunc

; A release path that stays inside the ZaishenRunner folder
Func Update_SafePath($a_s_Path)
    If $a_s_Path = "" Or StringInStr($a_s_Path, "..") Or StringInStr($a_s_Path, ":") Then Return False
    If StringLeft($a_s_Path, 1) = "/" Or StringLeft($a_s_Path, 1) = "\" Then Return False
    Return True
EndFunc

; GET as text ("" on any failure)
Func Update_Get($a_s_Url)
    Local $l_o_Http = Update_Request($a_s_Url)
    If Not IsObj($l_o_Http) Then Return ""
    Local $l_v_Body = $l_o_Http.ResponseBody
    If $g_b_UpdateComErr Then Return ""
    Return BinaryToString(Binary($l_v_Body), 4)
EndFunc

; GET to a file (folders made)
Func Update_Download($a_s_Url, $a_s_File)
    Local $l_o_Http = Update_Request($a_s_Url)
    If Not IsObj($l_o_Http) Then Return False
    Local $l_v_Body = $l_o_Http.ResponseBody
    If $g_b_UpdateComErr Then Return False
    Local $l_h_File = FileOpen($a_s_File, 2 + 8 + 16) ; write, make folders, binary
    If $l_h_File = -1 Then Return False
    Local $l_b_Ok = FileWrite($l_h_File, Binary($l_v_Body)) = 1
    FileClose($l_h_File)
    Return $l_b_Ok
EndFunc

; A finished 200 request, or 0
Func Update_Request($a_s_Url)
    $g_b_UpdateComErr = False
    Local $l_o_Http = ObjCreate("WinHttp.WinHttpRequest.5.1")
    If Not IsObj($l_o_Http) Then Return 0
    $l_o_Http.SetTimeouts(5000, 5000, 15000, 60000)
    $l_o_Http.Open("GET", $a_s_Url, False)
    $l_o_Http.SetRequestHeader("User-Agent", "ZaishenRunner-Updater")
    $l_o_Http.SetRequestHeader("Cache-Control", "no-cache")
    $l_o_Http.Send()
    If $g_b_UpdateComErr Then Return 0
    If $l_o_Http.Status <> 200 Then
        Update_Log("Got " & $l_o_Http.Status & " for " & $a_s_Url)
        Return 0
    EndIf
    Return $l_o_Http
EndFunc

Func Update_OnComError($a_o_Err)
    #forceref $a_o_Err
    $g_b_UpdateComErr = True
EndFunc

Func Update_Log($a_s_Text)
    Local $l_h_File = FileOpen($g_s_UpdateLog, 1 + 8)
    If $l_h_File = -1 Then Return
    FileWriteLine($l_h_File, @YEAR & "-" & @MON & "-" & @MDAY & " " & @HOUR & ":" & @MIN & ":" & @SEC & "  " & $a_s_Text)
    FileClose($l_h_File)
EndFunc
