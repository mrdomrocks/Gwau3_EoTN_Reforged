#include-once
#include <Crypt.au3>

; On launch, this copy is brought up to GitHub main. The commit is read from the repository, and any file whose
; contents differ is downloaded and checked. Settings, teams, repeats, consumables, progress and logs stay as they are.
; The script then restarts so the new files are the ones that run. If GitHub cannot be reached, the copy on disk starts.
; A git checkout is left alone.

Global Const $STORY_UPDATE_REPO = "mrdomrocks/Gwau3_EoTN_Reforged"
Global Const $STORY_UPDATE_BRANCH = "main"
Global $g_s_StoryUpdateNote = ""
Global $g_b_StoryUpdateComErr = False

; Call before the window is built. Restarts the script after an update.
Func Story_UpdateOnLaunch()
	If FileExists(@ScriptDir & "\.git") Then Return
	Local $l_o_Err = ObjEvent("AutoIt.Error", "Story_UpdateOnComError")
	#forceref $l_o_Err
	SplashTextOn("Eye of the North Story Runner", "Checking GitHub for updates...", 360, 60, -1, -1, 32)
	Local $l_b_Updated = Story_UpdateRun()
	SplashOff()
	If Not $l_b_Updated Then Return
	Story_UpdateRestart()
EndFunc

; True when files were replaced and the script should restart.
Func Story_UpdateRun()
	Local $l_s_CommitJson = Story_UpdateGet("https://api.github.com/repos/" & $STORY_UPDATE_REPO & "/commits/" & $STORY_UPDATE_BRANCH)
	Local $l_a_Commit = StringRegExp($l_s_CommitJson, '"sha"\s*:\s*"([0-9a-f]{40})"', 1)
	If @error Then
		$g_s_StoryUpdateNote = "GitHub could not be reached. Starting the copy already in this folder."
		Return False
	EndIf
	Local $l_s_Commit = $l_a_Commit[0]
	If Story_UpdateRead(@ScriptDir & "\Update.commit") = $l_s_Commit Then Return False

	Local $l_s_Tree = Story_UpdateGet("https://api.github.com/repos/" & $STORY_UPDATE_REPO & "/git/trees/" & $l_s_Commit & "?recursive=1")
	If $l_s_Tree = "" Or StringInStr($l_s_Tree, '"truncated":true') Or StringInStr($l_s_Tree, '"truncated": true') Then
		$g_s_StoryUpdateNote = "The GitHub file list could not be read. Starting the copy already in this folder."
		Return False
	EndIf

	Local $l_a_Obj = StringRegExp($l_s_Tree, '\{[^{}]*"type"\s*:\s*"blob"[^{}]*\}', 3)
	If @error Or UBound($l_a_Obj) < 10 Then
		$g_s_StoryUpdateNote = "The GitHub file list was incomplete. Starting the copy already in this folder."
		Return False
	EndIf

	Local $l_i_Count = UBound($l_a_Obj)
	Local $l_a_Path[$l_i_Count], $l_a_Sha[$l_i_Count]
	Local $l_i_Kept = 0
	For $l_i_Idx = 0 To $l_i_Count - 1
		Local $l_a_PathMatch = StringRegExp($l_a_Obj[$l_i_Idx], '"path"\s*:\s*"([^"]+)"', 1)
		Local $l_a_ShaMatch = StringRegExp($l_a_Obj[$l_i_Idx], '"sha"\s*:\s*"([0-9a-f]{40})"', 1)
		If Not IsArray($l_a_PathMatch) Or Not IsArray($l_a_ShaMatch) Then ContinueLoop
		If Not Story_UpdateSafePath($l_a_PathMatch[0]) Or Story_UpdateKeepLocal($l_a_PathMatch[0]) Then ContinueLoop
		$l_a_Path[$l_i_Kept] = $l_a_PathMatch[0]
		$l_a_Sha[$l_i_Kept] = $l_a_ShaMatch[0]
		$l_i_Kept += 1
	Next
	If $l_i_Kept < 10 Then
		$g_s_StoryUpdateNote = "The GitHub file list was incomplete. Starting the copy already in this folder."
		Return False
	EndIf

	_Crypt_Startup()
	Local $l_s_Todo = ""
	For $l_i_Idx = 0 To $l_i_Kept - 1
		Local $l_s_File = @ScriptDir & "\" & StringReplace($l_a_Path[$l_i_Idx], "/", "\")
		If FileExists($l_s_File) And Story_UpdateBlobSha($l_s_File) = $l_a_Sha[$l_i_Idx] Then ContinueLoop
		$l_s_Todo &= $l_i_Idx & "|"
	Next

	Local $l_i_Changed = 0
	If $l_s_Todo <> "" Then
		Local $l_a_Todo = StringSplit(StringTrimRight($l_s_Todo, 1), "|", 2)
		SplashTextOn("Eye of the North Story Runner", "Updating from GitHub (" & UBound($l_a_Todo) & " files)...", 360, 60, -1, -1, 32)
		Local $l_s_Tmp = @TempDir & "\EotNStoryUpdate"
		Story_UpdateClearTmp($l_s_Tmp)
		DirCreate($l_s_Tmp)
		For $l_s_Idx In $l_a_Todo
			Local $l_i_I = Int($l_s_Idx)
			Local $l_s_Got = $l_s_Tmp & "\" & $l_a_Sha[$l_i_I]
			If Not FileExists($l_s_Got) Then
				If Not Story_UpdateDownload(Story_UpdateRawUrl($l_s_Commit, $l_a_Path[$l_i_I]), $l_s_Got) Or Story_UpdateBlobSha($l_s_Got) <> $l_a_Sha[$l_i_I] Then
					_Crypt_Shutdown()
					Story_UpdateClearTmp($l_s_Tmp)
					$g_s_StoryUpdateNote = "The update from GitHub did not finish. Starting the copy already in this folder."
					Return False
				EndIf
			EndIf
		Next
		For $l_s_Idx In $l_a_Todo
			Local $l_i_J = Int($l_s_Idx)
			Local $l_s_Dest = @ScriptDir & "\" & StringReplace($l_a_Path[$l_i_J], "/", "\")
			If Not FileCopy($l_s_Tmp & "\" & $l_a_Sha[$l_i_J], $l_s_Dest, 1 + 8) Then
				_Crypt_Shutdown()
				Story_UpdateClearTmp($l_s_Tmp)
				$g_s_StoryUpdateNote = "A file could not be replaced during the GitHub update. Starting the copy already in this folder."
				Return False
			EndIf
			$l_i_Changed += 1
		Next
		Story_UpdateClearTmp($l_s_Tmp)
	EndIf
	_Crypt_Shutdown()

	Story_UpdateRemoveOld($l_a_Path, $l_i_Kept)
	Story_UpdateWrite(@ScriptDir & "\Update.files", Story_UpdateManifest($l_a_Path, $l_i_Kept))
	If Not Story_UpdateWrite(@ScriptDir & "\Update.commit", $l_s_Commit) Then
		$g_s_StoryUpdateNote = "The GitHub update was downloaded, but this folder could not record it."
		Return False
	EndIf
	If $l_i_Changed = 0 Then
		$g_s_StoryUpdateNote = "This folder already matches GitHub main (" & StringLeft($l_s_Commit, 7) & ")."
		Return False
	EndIf
	Return True
EndFunc

Func Story_UpdateRestart()
	Local $l_s_Cmd = '"' & @AutoItExe & '" "' & @ScriptFullPath & '"'
	Local $l_i_Arg
	For $l_i_Arg = 1 To $CmdLine[0]
		$l_s_Cmd &= ' "' & $CmdLine[$l_i_Arg] & '"'
	Next
	Run($l_s_Cmd, @ScriptDir)
	Exit
EndFunc

; Files GitHub no longer has, if the last update recorded them. Settings and progress are never removed.
Func Story_UpdateRemoveOld(ByRef $a_a_Path, $a_i_Count)
	Local $l_s_Old = Story_UpdateRead(@ScriptDir & "\Update.files")
	If $l_s_Old = "" Then Return
	Local $l_s_Now = "|"
	For $l_i_Idx = 0 To $a_i_Count - 1
		$l_s_Now &= $a_a_Path[$l_i_Idx] & "|"
	Next
	Local $l_a_Old = StringSplit(StringReplace($l_s_Old, @CR, ""), @LF, 2)
	For $l_s_Path In $l_a_Old
		$l_s_Path = StringStripWS($l_s_Path, 3)
		If $l_s_Path = "" Or Not Story_UpdateSafePath($l_s_Path) Or Story_UpdateKeepLocal($l_s_Path) Then ContinueLoop
		If StringInStr($l_s_Now, "|" & $l_s_Path & "|", 1) Then ContinueLoop
		FileDelete(@ScriptDir & "\" & StringReplace($l_s_Path, "/", "\"))
	Next
EndFunc

Func Story_UpdateManifest(ByRef $a_a_Path, $a_i_Count)
	Local $l_s_Text = ""
	For $l_i_Idx = 0 To $a_i_Count - 1
		$l_s_Text &= $a_a_Path[$l_i_Idx] & @LF
	Next
	Return $l_s_Text
EndFunc

Func Story_UpdateKeepLocal($a_s_Path)
	Local $l_s_Path = StringReplace($a_s_Path, "\", "/")
	If $l_s_Path = "Settings.ini" Or $l_s_Path = "Teams.ini" Or $l_s_Path = "Repeats.ini" Then Return True
	If $l_s_Path = "Consumables.ini" Or $l_s_Path = "Travel.ini" Then Return True
	If $l_s_Path = "Update.commit" Or $l_s_Path = "Update.files" Then Return True
	If StringLeft($l_s_Path, 9) = "Progress/" Or StringLeft($l_s_Path, 5) = "logs/" Then Return True
	If StringLeft($l_s_Path, 14) = "Presets/Saved/" Then Return True
	Return False
EndFunc

Func Story_UpdateSafePath($a_s_Path)
	If $a_s_Path = "" Or StringInStr($a_s_Path, "..") Or StringInStr($a_s_Path, ":") Then Return False
	If StringLeft($a_s_Path, 1) = "/" Or StringLeft($a_s_Path, 1) = "\" Then Return False
	Return True
EndFunc

Func Story_UpdateRawUrl($a_s_Commit, $a_s_Path)
	Return "https://raw.githubusercontent.com/" & $STORY_UPDATE_REPO & "/" & $a_s_Commit & "/" & StringReplace($a_s_Path, " ", "%20")
EndFunc

; Git blob id of a file, the same id GitHub lists for it. Empty if the file cannot be read.
Func Story_UpdateBlobSha($a_s_File)
	Local $l_h_File = FileOpen($a_s_File, 16)
	If $l_h_File = -1 Then Return ""
	Local $l_b_Body = FileRead($l_h_File)
	FileClose($l_h_File)
	If Not IsBinary($l_b_Body) Then $l_b_Body = Binary($l_b_Body)
	Local $l_b_All = StringToBinary("blob " & BinaryLen($l_b_Body), 4) & Binary("0x00") & $l_b_Body
	Local $l_b_Hash = _Crypt_HashData($l_b_All, $CALG_SHA1)
	If @error Then Return ""
	Return StringLower(StringTrimLeft(String($l_b_Hash), 2))
EndFunc

Func Story_UpdateGet($a_s_Url)
	Local $l_b_Body = Story_UpdateRequest($a_s_Url)
	If Not IsBinary($l_b_Body) Then Return ""
	Return BinaryToString($l_b_Body, 4)
EndFunc

Func Story_UpdateDownload($a_s_Url, $a_s_File)
	Local $l_b_Body = Story_UpdateRequest($a_s_Url)
	If Not IsBinary($l_b_Body) Then Return False
	Local $l_h_File = FileOpen($a_s_File, 2 + 8 + 16)
	If $l_h_File = -1 Then Return False
	Local $l_b_Ok = FileWrite($l_h_File, $l_b_Body) = 1
	FileClose($l_h_File)
	Return $l_b_Ok
EndFunc

; Response body, or 0. WinHttp is tried first so the GitHub request can send a User-Agent.
Func Story_UpdateRequest($a_s_Url)
	$g_b_StoryUpdateComErr = False
	Local $l_o_Http = ObjCreate("WinHttp.WinHttpRequest.5.1")
	If IsObj($l_o_Http) Then
		$l_o_Http.SetTimeouts(5000, 5000, 15000, 60000)
		$l_o_Http.Open("GET", $a_s_Url, False)
		$l_o_Http.SetRequestHeader("User-Agent", "Gwau3-EoTN-Reforged")
		$l_o_Http.SetRequestHeader("Cache-Control", "no-cache")
		$l_o_Http.Send()
		If Not $g_b_StoryUpdateComErr And $l_o_Http.Status = 200 Then Return Binary($l_o_Http.ResponseBody)
	EndIf
	Local $l_b_Inet = InetRead($a_s_Url, 1)
	If @error Or Not IsBinary($l_b_Inet) Or BinaryLen($l_b_Inet) = 0 Then Return 0
	Return $l_b_Inet
EndFunc

Func Story_UpdateOnComError($a_o_Err)
	#forceref $a_o_Err
	$g_b_StoryUpdateComErr = True
EndFunc

Func Story_UpdateRead($a_s_File)
	If Not FileExists($a_s_File) Then Return ""
	Return StringStripWS(FileRead($a_s_File), 3)
EndFunc

Func Story_UpdateWrite($a_s_File, $a_s_Text)
	Local $l_h_File = FileOpen($a_s_File, 2 + 8)
	If $l_h_File = -1 Then Return False
	FileWrite($l_h_File, $a_s_Text)
	FileClose($l_h_File)
	Return True
EndFunc

Func Story_UpdateClearTmp($a_s_Dir)
	FileDelete($a_s_Dir & "\*")
	DirRemove($a_s_Dir)
EndFunc
