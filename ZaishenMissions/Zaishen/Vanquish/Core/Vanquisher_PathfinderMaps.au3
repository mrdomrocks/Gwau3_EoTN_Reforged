#include-once

; Pathfinder map data setup. GWPathfinder v1.1.0 loads <id>_<Name>_<Explorable|Outpost>.json.
; Release 2.0.3 has no maps.rar, so 2.0.1's maps.rar is unpacked into maps\ and renamed per maps-rename.txt.
; ~1.7 GB download, 14 GB on disk. Story mission maps that archive does not contain are then fetched from 2.0.3.

Global Const $VANQUISHER_PF_MIN_FILES = 400 ; a full unpack has about 480 map files; fewer and it didn't finish
Global Const $VANQUISHER_PF_DOWNLOAD_MB = 16500 ; free space needed to download and unpack (1.7 GB + 14 GB, and some over)
Global Const $VANQUISHER_PF_UNPACK_MB = 14500 ; free space needed to unpack a maps.rar already here
Global Const $VANQUISHER_PF_STORY_MB = 800 ; free space needed for the Eye of the North mission maps 2.0.1 lacks
Global Const $VANQUISHER_PF_STALL_MS = 600000 ; Wine unpack: no new map file for this long and it is given up
Global Const $VANQUISHER_PF_RAR_MIN = 104857600 ; a maps.rar smaller than 100 MB is a partial download
Global Const $VANQUISHER_PF_MAP_MIN = 10000 ; a mission map smaller than this is an error page or a stub
; 2.0.1 has no mesh for these story and repeat maps. 2.0.3 publishes each one complete, under the name the DLL loads.
; 660, 664, and 671 are omitted: the published files are truncated.
Global Const $VANQUISHER_PF_STORY_MAPS = "608_HeartoftheShiverpeaksLvl2_Explorable.json|609_HeartoftheShiverpeaksLvl3_Explorable.json|" & _
    "653_CurseoftheNornbear_Explorable.json|654_BloodWashesBlood_Explorable.json|" & _
    "655_AGateTooFarLvl1_Explorable.json|656_AGateTooFarLvl2_Explorable.json|657_AGateTooFarLvl3_Explorable.json|" & _
    "661_FindingtheBloodstoneLvl1_Explorable.json|662_FindingtheBloodstoneLvl2_Explorable.json|" & _
    "663_FindingtheBloodstoneLvl3_Explorable.json|666_WarbandofBrothersLvl1_Explorable.json|" & _
    "667_WarbandofBrothersLvl2_Explorable.json|668_WarbandofBrothersLvl3_Explorable.json|" & _
    "669_AssaulttheStronghold_Explorable.json"
Global $g_b_Vanquisher_PathfinderGaveUp = False ; set up failed once this session: don't download or unpack again till a restart

; True when the maps folder holds maps the DLL can load (setting it up first when it's not there yet)
Func _Vanquisher_PathfinderGetMaps($a_s_Dir)
    If $g_b_Vanquisher_PathfinderGaveUp Then Return False
    Local $l_s_Maps = $a_s_Dir & "\maps", $l_s_Rar = $a_s_Dir & "\maps.rar"
    Local $l_s_List = _Vanquisher_PathfinderRenameList($a_s_Dir)
    ; A leftover partial archive is downloaded again
    If FileExists($l_s_Rar) And FileGetSize($l_s_Rar) < $VANQUISHER_PF_RAR_MIN Then FileDelete($l_s_Rar)
    ; Finish naming a 2.0.1 maps folder (no-op when done)
    If FileExists($l_s_Maps) Then _Vanquisher_PathfinderRename($l_s_Maps, $l_s_List)
    If _Vanquisher_PathfinderMapCount($l_s_Maps, "*_Explorable.json") > 0 Then
        If FileExists($l_s_Rar) Then FileDelete($l_s_Rar) ; unpacked: the DLL reads the folder
        _Vanquisher_PathfinderStoryMaps($l_s_Maps)
        Return True
    EndIf

    If Not FileExists($l_s_Rar) Then
        If Not _Vanquisher_PathfinderHasSpace($a_s_Dir, $VANQUISHER_PF_DOWNLOAD_MB) Then Return _Vanquisher_PathfinderGiveUp("the Pathfinder maps need about " & _
            Round($VANQUISHER_PF_DOWNLOAD_MB / 1000) & " GB free on drive " & StringLeft($a_s_Dir, 2) & " (" & Round(DriveSpaceFree($a_s_Dir) / 1000) & " GB free)")
        If Not _Vanquisher_PathfinderDownload($a_s_Dir) Then Return False
    ElseIf Not _Vanquisher_PathfinderHasSpace($a_s_Dir, $VANQUISHER_PF_UNPACK_MB) Then
        Return _Vanquisher_PathfinderGiveUp("unpacking the Pathfinder maps needs about " & Round($VANQUISHER_PF_UNPACK_MB / 1000) & _
            " GB free on drive " & StringLeft($a_s_Dir, 2) & " (" & Round(DriveSpaceFree($a_s_Dir) / 1000) & " GB free)")
    EndIf

    If Not _Vanquisher_PathfinderUnpack($a_s_Dir) Then Return False
    _Vanquisher_PathfinderRename($l_s_Maps, $l_s_List)
    If _Vanquisher_PathfinderMapCount($l_s_Maps, "*_Explorable.json") = 0 Then Return _Vanquisher_PathfinderGiveUp( _
        "the Pathfinder maps unpacked, but none of them could be named for the plugin (maps-rename.txt is missing from the story folder)")
    FileDelete($l_s_Rar)
    CurrentAction("Pathfinder maps ready (" & _Vanquisher_PathfinderMapCount($l_s_Maps, "*.json") & " map files).")
    _Vanquisher_PathfinderStoryMaps($l_s_Maps)
    Return True
EndFunc

Func _Vanquisher_PathfinderGiveUp($a_s_Why)
    $g_b_Vanquisher_PathfinderGaveUp = True
    CurrentAction("No Pathfinder maps: " & $a_s_Why & ". Going on without them (recorded paths and the walked-path network only).")
    Return False
EndFunc

; DriveSpaceFree returns 0 when the free space cannot be read. That is not treated as a full disk.
Func _Vanquisher_PathfinderHasSpace($a_s_Dir, $a_i_NeedMB)
    Local $l_i_Free = DriveSpaceFree($a_s_Dir)
    If $l_i_Free <= 0 Then Return True
    Return $l_i_Free >= $a_i_NeedMB
EndFunc

; The plugin folder's rename list, copied from the story folder when the plugin does not have one.
Func _Vanquisher_PathfinderRenameList($a_s_Dir)
    Local $l_s_List = $a_s_Dir & "\maps-rename.txt"
    If FileExists($l_s_List) Then Return $l_s_List
    Local $l_s_Src = @ScriptDir & "\maps-rename.txt"
    If FileExists($l_s_Src) Then FileCopy($l_s_Src, $l_s_List)
    Return $l_s_List
EndFunc

; maps.rar from the newest release that has one; its tag goes in maps.version so the plugin's update check is satisfied.
Func _Vanquisher_PathfinderDownload($a_s_Dir)
    CurrentAction("Looking for the Pathfinder maps on GitHub...")
    Local $l_s_Json = BinaryToString(InetRead("https://api.github.com/repos/" & $g_sPathfinder_MapsRepo & "/releases?per_page=20", 1), 4)
    If $l_s_Json <> "" Then
        ; Releases come newest first; each one's tag, then its files
        Local $l_a_Releases = StringSplit($l_s_Json, '"tag_name"', 1)
        For $l_i = 2 To $l_a_Releases[0]
            Local $l_a_Tag = StringRegExp($l_a_Releases[$l_i], '^\s*:\s*"([^"]+)"', 1)
            If @error Then ContinueLoop
            Local $l_a_Url = StringRegExp($l_a_Releases[$l_i], '"browser_download_url"\s*:\s*"([^"]*/maps\.rar)"', 1)
            If @error Then ContinueLoop
            If _Vanquisher_PathfinderFetchMaps($a_s_Dir, $l_a_Tag[0], $l_a_Url[0]) Then Return True
            Return False
        Next
    EndIf
    ; Release 2.0.3 has no maps.rar. 2.0.1 is the newest archive the plugin can load.
    CurrentAction("GitHub release list had no maps.rar. Downloading the 2.0.1 archive.")
    Return _Vanquisher_PathfinderFetchMaps($a_s_Dir, "2.0.1", "https://github.com/GwAu3-Projects/GwPathfinder-Maps/releases/download/2.0.1/maps.rar")
EndFunc

Func _Vanquisher_PathfinderFetchMaps($a_s_Dir, $a_s_Tag, $a_s_Url)
    CurrentAction("Downloading the Pathfinder maps " & $a_s_Tag & " (one time, about 1.7 GB)...")
    If Not Pathfinder_DownloadMaps($a_s_Dir & "\maps.rar", $a_s_Url) Then
        FileDelete($a_s_Dir & "\maps.rar")
        Return _Vanquisher_PathfinderGiveUp("the download failed")
    EndIf
    Local $l_h_Ver = FileOpen($a_s_Dir & "\maps.version", 2)
    FileWrite($l_h_Ver, $a_s_Tag)
    FileClose($l_h_Ver)
    Return True
EndFunc

; Unpacks to a temp folder, moved in when complete. tar (Win10 1803+), else 7-Zip, else WinRAR.
; Under Wine none of those exist, so the host's bsdtar or unar is run through /bin/sh.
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
        If _Vanquisher_PathfinderRunUnpack('"' & $l_a_Tools[$l_i][0] & '" ' & $l_s_Args, $l_s_Tmp) And _Vanquisher_PathfinderMoveIn($a_s_Dir) Then Return True
    Next
    If Story_IsWine() And FileExists("Z:\bin\sh") Then
        $l_b_Tried = True
        DirRemove($l_s_Tmp, 1)
        DirCreate($l_s_Tmp)
        If _Vanquisher_PathfinderWineUnpack($a_s_Dir) And _Vanquisher_PathfinderMoveIn($a_s_Dir) Then Return True
    EndIf
    DirRemove($l_s_Tmp, 1)
    If Not $l_b_Tried Then Return _Vanquisher_PathfinderGiveUp("nothing on this PC can unpack maps.rar. Install 7-Zip (7-zip.org) and start again")
    If Story_IsWine() Then Return _Vanquisher_PathfinderGiveUp("maps.rar couldn't be unpacked. Install bsdtar (libarchive) or unar on the host and start again")
    Return _Vanquisher_PathfinderGiveUp("maps.rar couldn't be unpacked. If this is an older Windows 10, install 7-Zip (7-zip.org) and start again")
EndFunc

Func _Vanquisher_PathfinderMoveIn($a_s_Dir)
    Local $l_s_Tmp = $a_s_Dir & "\maps.unpacking"
    Local $l_s_Got = FileExists($l_s_Tmp & "\maps") ? $l_s_Tmp & "\maps" : $l_s_Tmp
    DirRemove($a_s_Dir & "\maps", 1)
    If Not DirMove($l_s_Got, $a_s_Dir & "\maps") Then Return False
    DirRemove($l_s_Tmp, 1)
    Return True
EndFunc

; Runs one unpacker, showing how far it's got. True when it left a full set of map files.
Func _Vanquisher_PathfinderRunUnpack($a_s_Cmd, $a_s_Into)
    Local $l_i_Pid = Run($a_s_Cmd, $a_s_Into, @SW_HIDE)
    If $l_i_Pid = 0 Then Return False
    Local $l_a_Gui = _Vanquisher_PathfinderUnpackGui()
    Local $l_h_Tick = TimerInit()
    While ProcessExists($l_i_Pid)
        If TimerDiff($l_h_Tick) > 3000 Then
            _Vanquisher_PathfinderUnpackProgress($l_a_Gui, _Vanquisher_PathfinderUnpackCount($a_s_Into))
            $l_h_Tick = TimerInit()
        EndIf
        Sleep(250)
    WEnd
    GUIDelete($l_a_Gui[0])
    Return _Vanquisher_PathfinderUnpackCount($a_s_Into) >= $VANQUISHER_PF_MIN_FILES
EndFunc

; Wine does not report a Linux process to ProcessExists, so the script leaves a marker file when it ends.
Func _Vanquisher_PathfinderWineUnpack($a_s_Dir)
    Local $l_s_Tmp = $a_s_Dir & "\maps.unpacking", $l_s_Script = $a_s_Dir & "\maps.unpack.sh", $l_s_Done = $a_s_Dir & "\maps.unpack.done"
    Local $l_s_URar = _Vanquisher_WineUnixPath($a_s_Dir & "\maps.rar"), $l_s_UTmp = _Vanquisher_WineUnixPath($l_s_Tmp)
    Local $l_s_UDone = _Vanquisher_WineUnixPath($l_s_Done)
    If $l_s_URar = "" Or $l_s_UTmp = "" Or $l_s_UDone = "" Or StringInStr($l_s_URar & $l_s_UTmp, "'") Then Return False
    FileDelete($l_s_Done)
    Local $l_h_Sh = FileOpen($l_s_Script, 2)
    If $l_h_Sh = -1 Then Return False
    FileWrite($l_h_Sh, "PATH=/usr/local/bin:/usr/bin:/bin" & @LF & _
        "if command -v bsdtar >/dev/null 2>&1; then bsdtar -xf '" & $l_s_URar & "' -C '" & $l_s_UTmp & "'" & @LF & _
        "elif command -v unar >/dev/null 2>&1; then unar -q -f -o '" & $l_s_UTmp & "' '" & $l_s_URar & "'" & @LF & _
        "else false; fi" & @LF & _
        "echo $? > '" & $l_s_UDone & "'" & @LF)
    FileClose($l_h_Sh)
    If Run('"Z:\bin\sh" "' & _Vanquisher_WineUnixPath($l_s_Script) & '"', $a_s_Dir, @SW_HIDE) = 0 Then
        FileDelete($l_s_Script)
        Return False
    EndIf
    Local $l_a_Gui = _Vanquisher_PathfinderUnpackGui()
    Local $l_h_Tick = TimerInit(), $l_h_Stall = TimerInit(), $l_i_Last = -1
    While Not FileExists($l_s_Done) And TimerDiff($l_h_Stall) < $VANQUISHER_PF_STALL_MS
        If TimerDiff($l_h_Tick) > 3000 Then
            Local $l_i_Count = _Vanquisher_PathfinderUnpackCount($l_s_Tmp)
            If $l_i_Count <> $l_i_Last Then $l_h_Stall = TimerInit()
            $l_i_Last = $l_i_Count
            _Vanquisher_PathfinderUnpackProgress($l_a_Gui, $l_i_Count)
            $l_h_Tick = TimerInit()
        EndIf
        Sleep(250)
    WEnd
    GUIDelete($l_a_Gui[0])
    Local $l_s_Exit = StringStripWS(FileRead($l_s_Done), 3)
    FileDelete($l_s_Done)
    FileDelete($l_s_Script)
    If $l_s_Exit <> "0" Then CurrentAction("Pathfinder unpack ended with exit code " & ($l_s_Exit = "" ? "(none, stalled)" : $l_s_Exit))
    Return $l_s_Exit = "0" And _Vanquisher_PathfinderUnpackCount($l_s_Tmp) >= $VANQUISHER_PF_MIN_FILES
EndFunc

; Unix path of a Wine DOS path, or "" outside Wine.
Func _Vanquisher_WineUnixPath($a_s_Path)
    Local $l_av = DllCall("kernel32.dll", "ptr:cdecl", "wine_get_unix_file_name", "wstr", $a_s_Path)
    If @error Or Not IsArray($l_av) Or $l_av[0] = 0 Then Return ""
    Local $l_s_Unix = DllStructGetData(DllStructCreate("char[4096]", $l_av[0]), 1)
    Local $l_av_Heap = DllCall("kernel32.dll", "handle", "GetProcessHeap")
    If Not @error Then DllCall("kernel32.dll", "bool", "HeapFree", "handle", $l_av_Heap[0], "dword", 0, "ptr", $l_av[0])
    Return BinaryToString(StringToBinary($l_s_Unix, 1), 4)
EndFunc

Func _Vanquisher_PathfinderUnpackGui()
    Local $l_a_Gui[2]
    $l_a_Gui[0] = GUICreate("Pathfinder - unpacking the maps", 450, 70)
    $l_a_Gui[1] = GUICtrlCreateLabel("Unpacking the Pathfinder maps (about 10 minutes, once)...", 20, 25, 410, 20)
    GUISetState(@SW_SHOW, $l_a_Gui[0])
    CurrentAction("Unpacking the Pathfinder maps (about 10 minutes, once)...")
    Return $l_a_Gui
EndFunc

Func _Vanquisher_PathfinderUnpackProgress($a_a_Gui, $a_i_Count)
    GUICtrlSetData($a_a_Gui[1], "Unpacking the Pathfinder maps (about 10 minutes, once): " & $a_i_Count & " of about 480 map files...")
EndFunc

Func _Vanquisher_PathfinderUnpackCount($a_s_Into)
    Return _Vanquisher_PathfinderMapCount(FileExists($a_s_Into & "\maps") ? $a_s_Into & "\maps" : $a_s_Into, "*.json")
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

; Downloads the story mission maps the 2.0.1 archive does not contain. A failed file is skipped; the rest still load.
Func _Vanquisher_PathfinderStoryMaps($a_s_Maps)
    Local $l_a_Names = StringSplit($VANQUISHER_PF_STORY_MAPS, "|", 2)
    Local $l_i_Need = 0
    For $l_i = 0 To UBound($l_a_Names) - 1
        If Not _Vanquisher_PathfinderMapPresent($a_s_Maps & "\" & $l_a_Names[$l_i]) Then $l_i_Need += 1
    Next
    If $l_i_Need = 0 Then Return
    Local $l_s_Plugin = StringRegExpReplace($a_s_Maps, "\\[^\\]+$", "")
    If Not _Vanquisher_PathfinderHasSpace($l_s_Plugin, $VANQUISHER_PF_STORY_MB) Then
        CurrentAction("Pathfinder story maps need about " & $VANQUISHER_PF_STORY_MB & " MB free. Those mission maps stay missing.")
        Return
    EndIf
    CurrentAction("Downloading " & $l_i_Need & " Pathfinder mission maps the 2.0.1 archive does not include...")
    Local $l_i_Got = 0
    For $l_i = 0 To UBound($l_a_Names) - 1
        Local $l_s_Dest = $a_s_Maps & "\" & $l_a_Names[$l_i]
        If _Vanquisher_PathfinderMapPresent($l_s_Dest) Then ContinueLoop
        If _Vanquisher_PathfinderFetchFile($l_s_Dest, "https://raw.githubusercontent.com/GwAu3-Projects/GwPathfinder-Maps/2.0.3/maps/" & $l_a_Names[$l_i], $l_a_Names[$l_i]) Then
            $l_i_Got += 1
        Else
            CurrentAction("Could not download Pathfinder map " & $l_a_Names[$l_i] & ".")
        EndIf
    Next
    CurrentAction("Pathfinder mission maps downloaded: " & $l_i_Got & " of " & $l_i_Need & ".")
EndFunc

Func _Vanquisher_PathfinderMapPresent($a_s_Path)
    If Not FileExists($a_s_Path) Then Return False
    Local $l_i_Size = FileGetSize($a_s_Path)
    If $l_i_Size < $VANQUISHER_PF_MAP_MIN Then Return False
    If StringLeft(FileRead($a_s_Path, 1), 1) <> "{" Then Return False
    ; A truncated download ends mid-number. A complete map file ends with the closing brace.
    Local $l_h_File = FileOpen($a_s_Path, 0)
    If $l_h_File = -1 Then Return False
    FileSetPos($l_h_File, $l_i_Size - 16, 0)
    Local $l_s_Tail = StringStripWS(FileRead($l_h_File, 16), 3)
    FileClose($l_h_File)
    Return StringRight($l_s_Tail, 1) = "}"
EndFunc

; One map file, with the same progress window style as the archive download.
Func _Vanquisher_PathfinderFetchFile($a_s_Dest, $a_s_Url, $a_s_Name)
    FileDelete($a_s_Dest)
    Local $l_h_Gui = GUICreate("Pathfinder - downloading a mission map", 450, 100)
    Local $l_h_Label = GUICtrlCreateLabel("Downloading " & $a_s_Name & "...", 20, 15, 410, 20)
    Local $l_h_Progress = GUICtrlCreateProgress(20, 45, 410, 25)
    GUISetState(@SW_SHOW, $l_h_Gui)
    Local $l_h_Download = InetGet($a_s_Url, $a_s_Dest, $INET_FORCERELOAD, $INET_DOWNLOADBACKGROUND)
    While Not InetGetInfo($l_h_Download, $INET_DOWNLOADCOMPLETE)
        Local $l_i_Read = InetGetInfo($l_h_Download, $INET_DOWNLOADREAD)
        Local $l_i_Total = InetGetInfo($l_h_Download, $INET_DOWNLOADSIZE)
        If $l_i_Total > 0 Then
            GUICtrlSetData($l_h_Progress, Int($l_i_Read / $l_i_Total * 100))
            GUICtrlSetData($l_h_Label, "Downloading " & $a_s_Name & "... " & Round($l_i_Read / 1048576) & " / " & Round($l_i_Total / 1048576) & " MB")
        Else
            GUICtrlSetData($l_h_Label, "Downloading " & $a_s_Name & "... " & Round($l_i_Read / 1048576) & " MB")
        EndIf
        Sleep(200)
    WEnd
    Local $l_b_Ok = InetGetInfo($l_h_Download, $INET_DOWNLOADSUCCESS)
    InetClose($l_h_Download)
    GUIDelete($l_h_Gui)
    If Not $l_b_Ok Or Not _Vanquisher_PathfinderMapPresent($a_s_Dest) Then
        FileDelete($a_s_Dest)
        Return False
    EndIf
    Return True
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
