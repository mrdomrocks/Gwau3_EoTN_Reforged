#include-once

; Pathfinder map data setup. The DLL loads <id>_<Name>_<Explorable|Outpost>.json; release 2.0.3 has no maps.rar and
; truncated files, so 2.0.1's maps.rar is unpacked and renamed per maps-rename.txt. ~1.7 GB download, 14 GB on disk.

Global Const $VANQUISHER_PF_MIN_FILES = 400 ; a full unpack has about 480 map files; fewer and it didn't finish
Global Const $VANQUISHER_PF_DOWNLOAD_MB = 16500 ; free space needed to download and unpack (1.7 GB + 14 GB, and some over)
Global Const $VANQUISHER_PF_UNPACK_MB = 14500 ; free space needed to unpack a maps.rar already here
Global $g_b_Vanquisher_PathfinderGaveUp = False ; set up failed once this session: don't download or unpack again till a restart

; True when the maps folder holds maps the DLL can load (setting it up first when it's not there yet)
Func _Vanquisher_PathfinderGetMaps($a_s_Dir)
    If $g_b_Vanquisher_PathfinderGaveUp Then Return False
    Local $l_s_Maps = $a_s_Dir & "\maps", $l_s_Rar = $a_s_Dir & "\maps.rar"
    ; Finish naming a 2.0.1 maps folder (no-op when done)
    If FileExists($l_s_Maps) Then _Vanquisher_PathfinderRename($l_s_Maps, $a_s_Dir & "\maps-rename.txt")
    If _Vanquisher_PathfinderMapCount($l_s_Maps, "*_Explorable.json") > 0 Then
        If FileExists($l_s_Rar) Then FileDelete($l_s_Rar) ; unpacked: the DLL reads the folder
        Return True
    EndIf

    If Not FileExists($l_s_Rar) Then
        If DriveSpaceFree($a_s_Dir) < $VANQUISHER_PF_DOWNLOAD_MB Then Return _Vanquisher_PathfinderGiveUp("the Pathfinder maps need about " & _
            Round($VANQUISHER_PF_DOWNLOAD_MB / 1000) & " GB free on drive " & StringLeft($a_s_Dir, 2) & " (" & Round(DriveSpaceFree($a_s_Dir) / 1000) & " GB free)")
        If Not _Vanquisher_PathfinderDownload($a_s_Dir) Then Return False
    ElseIf DriveSpaceFree($a_s_Dir) < $VANQUISHER_PF_UNPACK_MB Then
        Return _Vanquisher_PathfinderGiveUp("unpacking the Pathfinder maps needs about " & Round($VANQUISHER_PF_UNPACK_MB / 1000) & _
            " GB free on drive " & StringLeft($a_s_Dir, 2) & " (" & Round(DriveSpaceFree($a_s_Dir) / 1000) & " GB free)")
    EndIf

    If Not _Vanquisher_PathfinderUnpack($a_s_Dir) Then Return False
    _Vanquisher_PathfinderRename($l_s_Maps, $a_s_Dir & "\maps-rename.txt")
    If _Vanquisher_PathfinderMapCount($l_s_Maps, "*_Explorable.json") = 0 Then Return _Vanquisher_PathfinderGiveUp( _
        "the Pathfinder maps unpacked, but none of them could be named for the plugin (is API\Plugins\Pathfinder\maps-rename.txt there?)")
    FileDelete($l_s_Rar)
    CurrentAction("Pathfinder maps ready (" & _Vanquisher_PathfinderMapCount($l_s_Maps, "*.json") & " map files).")
    Return True
EndFunc

Func _Vanquisher_PathfinderGiveUp($a_s_Why)
    $g_b_Vanquisher_PathfinderGaveUp = True
    CurrentAction("No Pathfinder maps: " & $a_s_Why & ". Going on without them (recorded paths and the walked-path network only).")
    Return False
EndFunc

; maps.rar from the newest release that has one; its tag goes in maps.version so the plugin's update check is satisfied.
Func _Vanquisher_PathfinderDownload($a_s_Dir)
    CurrentAction("Looking for the Pathfinder maps on GitHub...")
    Local $l_s_Json = BinaryToString(InetRead("https://api.github.com/repos/" & $g_sPathfinder_MapsRepo & "/releases?per_page=20", 1), 4)
    If $l_s_Json = "" Then Return _Vanquisher_PathfinderGiveUp("couldn't reach GitHub")
    ; Releases come newest first; each one's tag, then its files
    Local $l_a_Releases = StringSplit($l_s_Json, '"tag_name"', 1)
    For $l_i = 2 To $l_a_Releases[0]
        Local $l_a_Tag = StringRegExp($l_a_Releases[$l_i], '^\s*:\s*"([^"]+)"', 1)
        If @error Then ContinueLoop
        Local $l_a_Url = StringRegExp($l_a_Releases[$l_i], '"browser_download_url"\s*:\s*"([^"]*/maps\.rar)"', 1)
        If @error Then ContinueLoop
        CurrentAction("Downloading the Pathfinder maps " & $l_a_Tag[0] & " (one time, about 1.7 GB)...")
        If Not Pathfinder_DownloadMaps($a_s_Dir & "\maps.rar", $l_a_Url[0]) Then
            FileDelete($a_s_Dir & "\maps.rar")
            Return _Vanquisher_PathfinderGiveUp("the download failed")
        EndIf
        Local $l_h_Ver = FileOpen($a_s_Dir & "\maps.version", 2)
        FileWrite($l_h_Ver, $l_a_Tag[0])
        FileClose($l_h_Ver)
        Return True
    Next
    Return _Vanquisher_PathfinderGiveUp("no release of the maps repository has a maps.rar")
EndFunc

; Unpacks to a temp folder, moved in when complete. tar (Win10 1803+), else 7-Zip, else WinRAR.
Func _Vanquisher_PathfinderUnpack($a_s_Dir)
    Local $l_s_Rar = $a_s_Dir & "\maps.rar", $l_s_Tmp = $a_s_Dir & "\maps.unpacking"
    Local $l_s_Prog64 = EnvGet("ProgramW6432") = "" ? @ProgramFilesDir : EnvGet("ProgramW6432")
    Local $l_a_Tools[6][2] = [ _
        [@WindowsDir & "\Sysnative\tar.exe", '-xf "%r" -C "%d"'], _
        [@SystemDir & "\tar.exe", '-xf "%r" -C "%d"'], _
        [$l_s_Prog64 & "\7-Zip\7z.exe", 'x -y -o"%d" "%r"'], _
        [@ProgramFilesDir & "\7-Zip\7z.exe", 'x -y -o"%d" "%r"'], _
        [$l_s_Prog64 & "\WinRAR\UnRAR.exe", 'x -o+ -inul "%r" "%d\"'], _
        [@ProgramFilesDir & "\WinRAR\UnRAR.exe", 'x -o+ -inul "%r" "%d\"']]
    Local $l_b_Tried = False
    For $l_i = 0 To UBound($l_a_Tools) - 1
        If Not FileExists($l_a_Tools[$l_i][0]) Then ContinueLoop
        $l_b_Tried = True
        DirRemove($l_s_Tmp, 1)
        DirCreate($l_s_Tmp)
        Local $l_s_Args = StringReplace(StringReplace($l_a_Tools[$l_i][1], "%r", $l_s_Rar), "%d", $l_s_Tmp)
        If _Vanquisher_PathfinderRunUnpack('"' & $l_a_Tools[$l_i][0] & '" ' & $l_s_Args, $l_s_Tmp) Then
            Local $l_s_Got = FileExists($l_s_Tmp & "\maps") ? $l_s_Tmp & "\maps" : $l_s_Tmp
            DirRemove($a_s_Dir & "\maps", 1)
            If DirMove($l_s_Got, $a_s_Dir & "\maps") Then
                DirRemove($l_s_Tmp, 1)
                Return True
            EndIf
        EndIf
    Next
    DirRemove($l_s_Tmp, 1)
    If Not $l_b_Tried Then Return _Vanquisher_PathfinderGiveUp("nothing on this PC can unpack maps.rar. Install 7-Zip (7-zip.org) and start again")
    Return _Vanquisher_PathfinderGiveUp("maps.rar couldn't be unpacked. If this is an older Windows 10, install 7-Zip (7-zip.org) and start again")
EndFunc

; Runs one unpacker, showing how far it's got. True when it left a full set of map files.
Func _Vanquisher_PathfinderRunUnpack($a_s_Cmd, $a_s_Into)
    Local $l_i_Pid = Run($a_s_Cmd, $a_s_Into, @SW_HIDE)
    If $l_i_Pid = 0 Then Return False
    Local $l_h_Gui = GUICreate("Pathfinder - unpacking the maps", 450, 70)
    Local $l_h_Label = GUICtrlCreateLabel("Unpacking the Pathfinder maps (about 10 minutes, once)...", 20, 25, 410, 20)
    GUISetState(@SW_SHOW, $l_h_Gui)
    Local $l_h_Tick = TimerInit()
    While ProcessExists($l_i_Pid)
        If TimerDiff($l_h_Tick) > 3000 Then
            Local $l_s_Count = _Vanquisher_PathfinderMapCount(FileExists($a_s_Into & "\maps") ? $a_s_Into & "\maps" : $a_s_Into, "*.json")
            GUICtrlSetData($l_h_Label, "Unpacking the Pathfinder maps (about 10 minutes, once): " & $l_s_Count & " of about 480 map files...")
            $l_h_Tick = TimerInit()
        EndIf
        Sleep(250)
    WEnd
    GUIDelete($l_h_Gui)
    Return _Vanquisher_PathfinderMapCount(FileExists($a_s_Into & "\maps") ? $a_s_Into & "\maps" : $a_s_Into, "*.json") >= $VANQUISHER_PF_MIN_FILES
EndFunc

; Renames 2.0.1 files to the DLL's names; extra names (other instance type) are hard links.
Func _Vanquisher_PathfinderRename($a_s_Maps, $a_s_List)
    Local $l_a_Lines = FileReadToArray($a_s_List)
    If @error Then Return
    For $l_i = 0 To UBound($l_a_Lines) - 1
        Local $l_s_Line = StringStripWS($l_a_Lines[$l_i], 3)
        If $l_s_Line = "" Or StringLeft($l_s_Line, 1) = "#" Then ContinueLoop
        Local $l_a_F = StringSplit($l_s_Line, "|", 2)
        If UBound($l_a_F) < 2 Or Not FileExists($a_s_Maps & "\" & $l_a_F[0]) Then ContinueLoop
        Local $l_s_First = $a_s_Maps & "\" & $l_a_F[1]
        ; Never over a file already there (a 2.0.3 set carries some maps under both a long and a short name)
        If $l_a_F[0] <> $l_a_F[1] And Not FileExists($l_s_First) And Not FileMove($a_s_Maps & "\" & $l_a_F[0], $l_s_First) Then ContinueLoop
        If Not FileExists($l_s_First) Then ContinueLoop
        For $l_i_N = 2 To UBound($l_a_F) - 1
            Local $l_s_Also = $a_s_Maps & "\" & $l_a_F[$l_i_N]
            If FileExists($l_s_Also) Then ContinueLoop
            If Not FileCreateNTFSLink($l_s_First, $l_s_Also) Then FileCopy($l_s_First, $l_s_Also)
        Next
    Next
EndFunc

Func _Vanquisher_PathfinderMapCount($a_s_Dir, $a_s_Mask)
    Local $l_h_Find = FileFindFirstFile($a_s_Dir & "\" & $a_s_Mask)
    If $l_h_Find = -1 Then Return 0
    Local $l_i_Count = 0
    While True
        FileFindNextFile($l_h_Find)
        If @error Then ExitLoop
        $l_i_Count += 1
    WEnd
    FileClose($l_h_Find)
    Return $l_i_Count
EndFunc
