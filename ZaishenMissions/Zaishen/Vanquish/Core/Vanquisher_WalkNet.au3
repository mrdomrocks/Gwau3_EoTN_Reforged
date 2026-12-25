#include-once

; Walked-path network (Scripts\WalkNet\net): per-map nodes and links built from recorded runs. Proven ground, no
; Pathfinder map data needed where it reaches.

Global Const $VANQUISHER_WALKNET_DIR = @ScriptDir & "\..\WalkNet"
Global Const $VANQUISHER_WALKNET_START_SNAP = 450 ; the node we start from: no further than this from us
Global Const $VANQUISHER_WALKNET_START_FAR = 2500 ; none that close: back onto the network at the nearest node this close
Global Const $VANQUISHER_WALKNET_GOAL_SNAP = 600 ; the node we leave the network at: no further than this from the goal
Global Const $VANQUISHER_WALKNET_STRAIGHT = 120 ; nodes passed over when the way's thinned: no further than this off the line
Global Const $VANQUISHER_WALKNET_STEP = 1200 ; longest step on the thinned way
; The map loaded: its key ("<map>_<Type>"), node positions, links as each node's neighbours (CSR: from Start[i] to Start[i+1])
Global $g_s_Vanquisher_WalkNetKey = "", $g_i_Vanquisher_WalkNetNodes = 0
Global $g_a_Vanquisher_WalkNetX[1], $g_a_Vanquisher_WalkNetY[1], $g_a_Vanquisher_WalkNetStart[1], $g_a_Vanquisher_WalkNetAdj[1]

; ---- Recording: where this character walks, for the next build ----

Global Const $VANQUISHER_TRACK_MIN_STEP = 100 ; a point is written once we're this far from the last one
Global Const $VANQUISHER_TRACK_FLUSH = 30 ; points held before they're written out
Global $g_b_Vanquisher_TrackOn = False, $g_s_Vanquisher_TrackKey = "", $g_s_Vanquisher_TrackBuf = "", $g_i_Vanquisher_TrackBufN = 0
Global $g_f_Vanquisher_TrackX = 0, $g_f_Vanquisher_TrackY = 0, $g_h_Vanquisher_TrackT = 0, $g_b_Vanquisher_TrackPiece = False
Global $g_f_Vanquisher_TrackKeptX = 0, $g_f_Vanquisher_TrackKeptY = 0

; Called once attached: a sample each second from now on
; Only where the network is built (the builder is in the WalkNet folder): elsewhere nothing reads the tracks
Func _Vanquisher_WalkNetStartRecording()
    If $g_b_Vanquisher_TrackOn Then Return
    If Not FileExists($VANQUISHER_WALKNET_DIR & "\build_walknet.js") Then Return
    $g_b_Vanquisher_TrackOn = True
    AdlibRegister("_Vanquisher_WalkNetSample", 1000)
EndFunc

; Track sample; a piece ends at a load, death, Junundu (non-walkable ground) or a teleport-sized jump
Func _Vanquisher_WalkNetSample()
    If Map_GetInstanceInfo("IsLoading") Or Game_GetGameInfo("IsCinematic") Then Return _Vanquisher_WalkNetEndPiece()
    Local $l_i_Type = _Vanquisher_PathfinderInstance()
    If $l_i_Type < 0 Or GetIsDead(-2) Or _Vanquisher_IsInJunundu() Then Return _Vanquisher_WalkNetEndPiece()
    Local $l_s_Key = GetMapID() & "_" & ($l_i_Type = 0 ? "Outpost" : "Explorable")
    Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
    If $l_f_X = 0 And $l_f_Y = 0 Then Return _Vanquisher_WalkNetEndPiece()
    If $l_s_Key <> $g_s_Vanquisher_TrackKey Then
        _Vanquisher_WalkNetEndPiece()
        $g_s_Vanquisher_TrackKey = $l_s_Key
    ElseIf $g_b_Vanquisher_TrackPiece Then
        Local $l_f_Secs = TimerDiff($g_h_Vanquisher_TrackT) / 1000
        Local $l_f_Moved = ComputeDistance($l_f_X, $l_f_Y, $g_f_Vanquisher_TrackX, $g_f_Vanquisher_TrackY)
        If $l_f_Moved > ($l_f_Secs * 600 > 1000 ? $l_f_Secs * 600 : 1000) Then _Vanquisher_WalkNetEndPiece()
    EndIf
    $g_f_Vanquisher_TrackX = $l_f_X
    $g_f_Vanquisher_TrackY = $l_f_Y
    $g_h_Vanquisher_TrackT = TimerInit()
    If $g_b_Vanquisher_TrackPiece And ComputeDistance($l_f_X, $l_f_Y, $g_f_Vanquisher_TrackKeptX, $g_f_Vanquisher_TrackKeptY) < $VANQUISHER_TRACK_MIN_STEP Then Return
    If Not $g_b_Vanquisher_TrackPiece Then
        $g_s_Vanquisher_TrackBuf &= "S " & @YEAR & @MON & @MDAY & @HOUR & @MIN & @SEC & @CRLF
        $g_b_Vanquisher_TrackPiece = True
    EndIf
    $g_s_Vanquisher_TrackBuf &= Round($l_f_X) & " " & Round($l_f_Y) & " " & Agent_GetAgentInfo(-2, "Plane") & @CRLF
    $g_i_Vanquisher_TrackBufN += 1
    $g_f_Vanquisher_TrackKeptX = $l_f_X
    $g_f_Vanquisher_TrackKeptY = $l_f_Y
    If $g_i_Vanquisher_TrackBufN >= $VANQUISHER_TRACK_FLUSH Then _Vanquisher_WalkNetFlush()
EndFunc

Func _Vanquisher_WalkNetEndPiece()
    $g_b_Vanquisher_TrackPiece = False
    _Vanquisher_WalkNetFlush()
EndFunc

; Out to tracks\<map>_<Type>.<character>.trk: a file per character, so two bots never write into the same one
Func _Vanquisher_WalkNetFlush()
    If $g_s_Vanquisher_TrackBuf = "" Or $g_s_Vanquisher_TrackKey = "" Then Return
    Local $l_s_Char = StringRegExpReplace($g_s_Vanquisher_LogChar = "" ? "unknown" : $g_s_Vanquisher_LogChar, '[\\/:*?"<>|.]', "_")
    Local $l_s_File = $VANQUISHER_WALKNET_DIR & "\tracks\" & $g_s_Vanquisher_TrackKey & "." & $l_s_Char & ".trk"
    Local $l_h_File = FileOpen($l_s_File, 1 + 8) ; append, making the folder
    If $l_h_File <> -1 Then
        FileWrite($l_h_File, $g_s_Vanquisher_TrackBuf)
        FileClose($l_h_File)
    EndIf
    $g_s_Vanquisher_TrackBuf = ""
    $g_i_Vanquisher_TrackBufN = 0
    ; A piece that carries on into the next write starts its own there (written separately, it's still one walk)
    If $g_b_Vanquisher_TrackPiece Then
        $g_s_Vanquisher_TrackBuf = "S " & @YEAR & @MON & @MDAY & @HOUR & @MIN & @SEC & @CRLF & Round($g_f_Vanquisher_TrackKeptX) & " " & Round($g_f_Vanquisher_TrackKeptY) & " 0" & @CRLF
    EndIf
EndFunc

; ---- Finding a way ----

; Right after a load our position reads 0, 0 for a moment: paths from there are wrong. True once it's real.
Func _Vanquisher_WaitForPosition($a_i_MaxMs = 5000)
    Local $l_h_Timer = TimerInit()
    While Agent_GetAgentInfo(-2, "X") = 0 And Agent_GetAgentInfo(-2, "Y") = 0
        If TimerDiff($l_h_Timer) > $a_i_MaxMs Then Return False
        Sleep(250)
    WEnd
    Return True
EndFunc

; Path to (X, Y): WalkNet unless it's a long way round, then Pathfinder, then WalkNet's long way.
; $a_b_PathfinderFirst: Pathfinder before WalkNet.
; An array of [x, y] rows, or 0 with @error set when neither has one.
Func _Vanquisher_WalkPath($a_f_X, $a_f_Y, $a_b_Quiet = False, $a_b_PathfinderFirst = False)
    If Not _Vanquisher_WaitForPosition() Then Return SetError(1, 0, 0)
    Local $l_f_MyX = Agent_GetAgentInfo(-2, "X"), $l_f_MyY = Agent_GetAgentInfo(-2, "Y")
    If $a_b_PathfinderFirst And _Vanquisher_PathfinderReady() Then
        Local $l_a_First = _Vanquisher_FindWalkPath($a_f_X, $a_f_Y, -1, Default, Default, $a_b_Quiet)
        If Not @error And IsArray($l_a_First) And UBound($l_a_First) > 0 Then Return $l_a_First
    EndIf
    Local $l_a_Net = _Vanquisher_WalkNetFind(GetMapID(), _Vanquisher_PathfinderInstance(), $l_f_MyX, $l_f_MyY, $a_f_X, $a_f_Y)
    Local $l_f_Direct = ComputeDistance($l_f_MyX, $l_f_MyY, $a_f_X, $a_f_Y)
    If IsArray($l_a_Net) And ($a_b_PathfinderFirst Or _Vanquisher_PathLength($l_a_Net, $l_f_MyX, $l_f_MyY) <= 2.5 * $l_f_Direct + 2000) Then
        If Not $a_b_Quiet Then CurrentAction("Walked-path network has a way there (" & UBound($l_a_Net) & " points).")
        Return $l_a_Net
    EndIf
    If _Vanquisher_PathfinderReady() Then
        Local $l_a_Found = _Vanquisher_FindWalkPath($a_f_X, $a_f_Y, -1, Default, Default, $a_b_Quiet)
        If Not @error And IsArray($l_a_Found) And UBound($l_a_Found) > 0 Then Return $l_a_Found
    EndIf
    If IsArray($l_a_Net) Then
        If Not $a_b_Quiet Then CurrentAction("Walked-path network has a long way round there (" & UBound($l_a_Net) & " points) — taking it.")
        Return $l_a_Net
    EndIf
    Return SetError(1, 0, 0)
EndFunc

Func _Vanquisher_PathLength(Const ByRef $a_a_Path, $a_f_FromX, $a_f_FromY)
    Local $l_f_Len = ComputeDistance($a_f_FromX, $a_f_FromY, $a_a_Path[0][0], $a_a_Path[0][1])
    For $l_i_Idx = 1 To UBound($a_a_Path) - 1
        $l_f_Len += ComputeDistance($a_a_Path[$l_i_Idx - 1][0], $a_a_Path[$l_i_Idx - 1][1], $a_a_Path[$l_i_Idx][0], $a_a_Path[$l_i_Idx][1])
    Next
    Return $l_f_Len
EndFunc

; Shortest network path between the nodes nearest each end, then the goal; thinned to corners. 0 (@error) if none.
Func _Vanquisher_WalkNetFind($a_i_Map, $a_i_Type, $a_f_FromX, $a_f_FromY, $a_f_ToX, $a_f_ToY)
    If $a_i_Type <> 0 And $a_i_Type <> 1 Then Return SetError(1, 0, 0)
    If Not _Vanquisher_WalkNetLoad($a_i_Map & "_" & ($a_i_Type = 0 ? "Outpost" : "Explorable")) Then Return SetError(1, 0, 0)
    Local $l_i_From = _Vanquisher_WalkNetNearest($a_f_FromX, $a_f_FromY, $VANQUISHER_WALKNET_START_SNAP)
    ; Off the network (a hunt that chased foes off walked ground): walk back onto it at the nearest node
    Local $l_b_FarStart = False
    If $l_i_From < 0 Then
        $l_i_From = _Vanquisher_WalkNetNearest($a_f_FromX, $a_f_FromY, $VANQUISHER_WALKNET_START_FAR)
        $l_b_FarStart = True
    EndIf
    Local $l_i_To = _Vanquisher_WalkNetNearest($a_f_ToX, $a_f_ToY, $VANQUISHER_WALKNET_GOAL_SNAP)
    If $l_i_From < 0 Or $l_i_To < 0 Then Return SetError(2, 0, 0)
    Local $l_a_Nodes = _Vanquisher_WalkNetAStar($l_i_From, $l_i_To)
    If @error Then Return SetError(3, 0, 0)

    ; Thinned: from each kept node, on as far as the nodes between stay near the straight line
    Local $l_i_N = UBound($l_a_Nodes), $l_a_Keep[$l_i_N + 2][2], $l_i_K = 0, $l_i_Anchor = 0
    If $l_b_FarStart Then
        $l_a_Keep[0][0] = $g_a_Vanquisher_WalkNetX[$l_i_From]
        $l_a_Keep[0][1] = $g_a_Vanquisher_WalkNetY[$l_i_From]
        $l_i_K = 1
    EndIf
    While $l_i_Anchor < $l_i_N - 1
        Local $l_i_Far = $l_i_Anchor + 1
        For $l_i_Try = $l_i_Anchor + 2 To $l_i_N - 1
            If Not _Vanquisher_WalkNetStraight($l_a_Nodes, $l_i_Anchor, $l_i_Try) Then ExitLoop
            $l_i_Far = $l_i_Try
        Next
        $l_a_Keep[$l_i_K][0] = $g_a_Vanquisher_WalkNetX[$l_a_Nodes[$l_i_Far]]
        $l_a_Keep[$l_i_K][1] = $g_a_Vanquisher_WalkNetY[$l_a_Nodes[$l_i_Far]]
        $l_i_K += 1
        $l_i_Anchor = $l_i_Far
    WEnd
    If $l_i_K = 0 Then ; on and off at the same node
        $l_a_Keep[0][0] = $g_a_Vanquisher_WalkNetX[$l_i_To]
        $l_a_Keep[0][1] = $g_a_Vanquisher_WalkNetY[$l_i_To]
        $l_i_K = 1
    EndIf
    If ComputeDistance($l_a_Keep[$l_i_K - 1][0], $l_a_Keep[$l_i_K - 1][1], $a_f_ToX, $a_f_ToY) > 50 Then
        $l_a_Keep[$l_i_K][0] = $a_f_ToX
        $l_a_Keep[$l_i_K][1] = $a_f_ToY
        $l_i_K += 1
    EndIf
    ReDim $l_a_Keep[$l_i_K][2]
    Return $l_a_Keep
EndFunc

; Every node from A to B within $VANQUISHER_WALKNET_STRAIGHT of the line A-B, and A to B no longer than a step
Func _Vanquisher_WalkNetStraight(Const ByRef $a_a_Nodes, $a_i_A, $a_i_B)
    Local $l_f_AX = $g_a_Vanquisher_WalkNetX[$a_a_Nodes[$a_i_A]], $l_f_AY = $g_a_Vanquisher_WalkNetY[$a_a_Nodes[$a_i_A]]
    Local $l_f_BX = $g_a_Vanquisher_WalkNetX[$a_a_Nodes[$a_i_B]], $l_f_BY = $g_a_Vanquisher_WalkNetY[$a_a_Nodes[$a_i_B]]
    Local $l_f_Len = ComputeDistance($l_f_AX, $l_f_AY, $l_f_BX, $l_f_BY)
    If $l_f_Len > $VANQUISHER_WALKNET_STEP Then Return False
    If $l_f_Len < 1 Then Return True
    For $l_i_Mid = $a_i_A + 1 To $a_i_B - 1
        Local $l_f_PX = $g_a_Vanquisher_WalkNetX[$a_a_Nodes[$l_i_Mid]], $l_f_PY = $g_a_Vanquisher_WalkNetY[$a_a_Nodes[$l_i_Mid]]
        If Abs(($l_f_BX - $l_f_AX) * ($l_f_AY - $l_f_PY) - ($l_f_AX - $l_f_PX) * ($l_f_BY - $l_f_AY)) / $l_f_Len > $VANQUISHER_WALKNET_STRAIGHT Then Return False
    Next
    Return True
EndFunc

Func _Vanquisher_WalkNetNearest($a_f_X, $a_f_Y, $a_f_Within)
    Local $l_i_Best = -1, $l_f_Best = $a_f_Within
    For $l_i_Idx = 0 To $g_i_Vanquisher_WalkNetNodes - 1
        If Abs($g_a_Vanquisher_WalkNetX[$l_i_Idx] - $a_f_X) > $l_f_Best Or Abs($g_a_Vanquisher_WalkNetY[$l_i_Idx] - $a_f_Y) > $l_f_Best Then ContinueLoop
        Local $l_f_Dist = ComputeDistance($a_f_X, $a_f_Y, $g_a_Vanquisher_WalkNetX[$l_i_Idx], $g_a_Vanquisher_WalkNetY[$l_i_Idx])
        If $l_f_Dist < $l_f_Best Then
            $l_f_Best = $l_f_Dist
            $l_i_Best = $l_i_Idx
        EndIf
    Next
    Return $l_i_Best
EndFunc

; Shortest walked way from node A to node B (A*, a binary heap of open nodes). The nodes in order, or @error.
Func _Vanquisher_WalkNetAStar($a_i_From, $a_i_To)
    Local $l_i_N = $g_i_Vanquisher_WalkNetNodes
    Local $l_a_G[$l_i_N], $l_a_Came[$l_i_N], $l_a_Done[$l_i_N]
    For $l_i_Idx = 0 To $l_i_N - 1
        $l_a_G[$l_i_Idx] = 1e30
        $l_a_Came[$l_i_Idx] = -1
        $l_a_Done[$l_i_Idx] = False
    Next
    Local $l_f_TX = $g_a_Vanquisher_WalkNetX[$a_i_To], $l_f_TY = $g_a_Vanquisher_WalkNetY[$a_i_To]
    Local $l_a_HeapF[$l_i_N * 2 + 16], $l_a_HeapNode[$l_i_N * 2 + 16], $l_i_Heap = 0
    $l_a_G[$a_i_From] = 0
    _Vanquisher_HeapPush($l_a_HeapF, $l_a_HeapNode, $l_i_Heap, ComputeDistance($g_a_Vanquisher_WalkNetX[$a_i_From], $g_a_Vanquisher_WalkNetY[$a_i_From], $l_f_TX, $l_f_TY), $a_i_From)
    While $l_i_Heap > 0
        Local $l_i_Cur = _Vanquisher_HeapPop($l_a_HeapF, $l_a_HeapNode, $l_i_Heap)
        If $l_a_Done[$l_i_Cur] Then ContinueLoop
        $l_a_Done[$l_i_Cur] = True
        If $l_i_Cur = $a_i_To Then ExitLoop
        For $l_i_E = $g_a_Vanquisher_WalkNetStart[$l_i_Cur] To $g_a_Vanquisher_WalkNetStart[$l_i_Cur + 1] - 1
            Local $l_i_Next = $g_a_Vanquisher_WalkNetAdj[$l_i_E]
            If $l_a_Done[$l_i_Next] Then ContinueLoop
            Local $l_f_G = $l_a_G[$l_i_Cur] + ComputeDistance($g_a_Vanquisher_WalkNetX[$l_i_Cur], $g_a_Vanquisher_WalkNetY[$l_i_Cur], _
                    $g_a_Vanquisher_WalkNetX[$l_i_Next], $g_a_Vanquisher_WalkNetY[$l_i_Next])
            If $l_f_G >= $l_a_G[$l_i_Next] Then ContinueLoop
            $l_a_G[$l_i_Next] = $l_f_G
            $l_a_Came[$l_i_Next] = $l_i_Cur
            If $l_i_Heap >= UBound($l_a_HeapF) Then
                ReDim $l_a_HeapF[$l_i_Heap * 2]
                ReDim $l_a_HeapNode[$l_i_Heap * 2]
            EndIf
            _Vanquisher_HeapPush($l_a_HeapF, $l_a_HeapNode, $l_i_Heap, $l_f_G + ComputeDistance($g_a_Vanquisher_WalkNetX[$l_i_Next], $g_a_Vanquisher_WalkNetY[$l_i_Next], $l_f_TX, $l_f_TY), $l_i_Next)
        Next
    WEnd
    If Not $l_a_Done[$a_i_To] Then Return SetError(1, 0, 0)
    Local $l_i_Len = 1, $l_i_Walk = $a_i_To
    While $l_a_Came[$l_i_Walk] >= 0
        $l_i_Walk = $l_a_Came[$l_i_Walk]
        $l_i_Len += 1
    WEnd
    Local $l_a_Out[$l_i_Len]
    $l_i_Walk = $a_i_To
    For $l_i_Idx = $l_i_Len - 1 To 0 Step -1
        $l_a_Out[$l_i_Idx] = $l_i_Walk
        $l_i_Walk = $l_a_Came[$l_i_Walk]
    Next
    Return $l_a_Out
EndFunc

Func _Vanquisher_HeapPush(ByRef $a_a_F, ByRef $a_a_Node, ByRef $a_i_Size, $a_f_F, $a_i_Node)
    Local $l_i_At = $a_i_Size
    $a_i_Size += 1
    While $l_i_At > 0
        Local $l_i_Up = Int(($l_i_At - 1) / 2)
        If $a_a_F[$l_i_Up] <= $a_f_F Then ExitLoop
        $a_a_F[$l_i_At] = $a_a_F[$l_i_Up]
        $a_a_Node[$l_i_At] = $a_a_Node[$l_i_Up]
        $l_i_At = $l_i_Up
    WEnd
    $a_a_F[$l_i_At] = $a_f_F
    $a_a_Node[$l_i_At] = $a_i_Node
EndFunc

Func _Vanquisher_HeapPop(ByRef $a_a_F, ByRef $a_a_Node, ByRef $a_i_Size)
    Local $l_i_Top = $a_a_Node[0]
    $a_i_Size -= 1
    If $a_i_Size = 0 Then Return $l_i_Top
    Local $l_f_F = $a_a_F[$a_i_Size], $l_i_Node = $a_a_Node[$a_i_Size], $l_i_At = 0
    While True
        Local $l_i_Kid = $l_i_At * 2 + 1
        If $l_i_Kid >= $a_i_Size Then ExitLoop
        If $l_i_Kid + 1 < $a_i_Size And $a_a_F[$l_i_Kid + 1] < $a_a_F[$l_i_Kid] Then $l_i_Kid += 1
        If $a_a_F[$l_i_Kid] >= $l_f_F Then ExitLoop
        $a_a_F[$l_i_At] = $a_a_F[$l_i_Kid]
        $a_a_Node[$l_i_At] = $a_a_Node[$l_i_Kid]
        $l_i_At = $l_i_Kid
    WEnd
    $a_a_F[$l_i_At] = $l_f_F
    $a_a_Node[$l_i_At] = $l_i_Node
    Return $l_i_Top
EndFunc

; net\<key>.net into the globals (kept till another map's wanted). False with no network for the map.
Func _Vanquisher_WalkNetLoad($a_s_Key)
    If $a_s_Key = $g_s_Vanquisher_WalkNetKey Then Return $g_i_Vanquisher_WalkNetNodes > 0
    $g_s_Vanquisher_WalkNetKey = $a_s_Key
    $g_i_Vanquisher_WalkNetNodes = 0
    Local $l_a_Lines = FileReadToArray($VANQUISHER_WALKNET_DIR & "\net\" & $a_s_Key & ".net")
    If @error Or UBound($l_a_Lines) < 2 Then Return False
    Local $l_a_Head = StringSplit($l_a_Lines[0], " ", 2)
    If UBound($l_a_Head) < 5 Or $l_a_Head[0] <> "W" Then Return False
    Local $l_i_N = Number($l_a_Head[3]), $l_i_L = Number($l_a_Head[4])
    If UBound($l_a_Lines) < 1 + $l_i_N + $l_i_L Then Return False
    ReDim $g_a_Vanquisher_WalkNetX[$l_i_N]
    ReDim $g_a_Vanquisher_WalkNetY[$l_i_N]
    For $l_i_Idx = 0 To $l_i_N - 1
        Local $l_a_F = StringSplit($l_a_Lines[1 + $l_i_Idx], " ", 2)
        $g_a_Vanquisher_WalkNetX[$l_i_Idx] = Number($l_a_F[1])
        $g_a_Vanquisher_WalkNetY[$l_i_Idx] = Number($l_a_F[2])
    Next
    ; Links, both ways, as each node's run of neighbours
    Local $l_a_A[$l_i_L], $l_a_B[$l_i_L], $l_a_Deg[$l_i_N + 1]
    For $l_i_Idx = 0 To $l_i_N
        $l_a_Deg[$l_i_Idx] = 0
    Next
    For $l_i_Idx = 0 To $l_i_L - 1
        Local $l_a_E = StringSplit($l_a_Lines[1 + $l_i_N + $l_i_Idx], " ", 2)
        $l_a_A[$l_i_Idx] = Number($l_a_E[1])
        $l_a_B[$l_i_Idx] = Number($l_a_E[2])
        $l_a_Deg[$l_a_A[$l_i_Idx]] += 1
        $l_a_Deg[$l_a_B[$l_i_Idx]] += 1
    Next
    ReDim $g_a_Vanquisher_WalkNetStart[$l_i_N + 1]
    ReDim $g_a_Vanquisher_WalkNetAdj[$l_i_L * 2 + 1]
    Local $l_a_Fill[$l_i_N]
    $g_a_Vanquisher_WalkNetStart[0] = 0
    For $l_i_Idx = 0 To $l_i_N - 1
        $g_a_Vanquisher_WalkNetStart[$l_i_Idx + 1] = $g_a_Vanquisher_WalkNetStart[$l_i_Idx] + $l_a_Deg[$l_i_Idx]
        $l_a_Fill[$l_i_Idx] = $g_a_Vanquisher_WalkNetStart[$l_i_Idx]
    Next
    For $l_i_Idx = 0 To $l_i_L - 1
        $g_a_Vanquisher_WalkNetAdj[$l_a_Fill[$l_a_A[$l_i_Idx]]] = $l_a_B[$l_i_Idx]
        $l_a_Fill[$l_a_A[$l_i_Idx]] += 1
        $g_a_Vanquisher_WalkNetAdj[$l_a_Fill[$l_a_B[$l_i_Idx]]] = $l_a_A[$l_i_Idx]
        $l_a_Fill[$l_a_B[$l_i_Idx]] += 1
    Next
    $g_i_Vanquisher_WalkNetNodes = $l_i_N
    Return True
EndFunc

; ---- Zone connections: where walks crossed from one map into the next ----

; WalkNet\zones.txt (built from recorded runs): a line per crossing,
;   Z <from map> <from type> <to map> <to type> <exit x> <exit y> <arrive x> <arrive y> <times seen>
; The exit is an average of where the walks left the map, so it's near the portal, not on it.
Global Const $VANQUISHER_ZONES_FILE = $VANQUISHER_WALKNET_DIR & "\zones.txt"
Global Const $VANQUISHER_ZONES_PORTAL_MATCH = 2500 ; a recorded exit this close to the game's portal is that portal
Global $g_b_Vanquisher_ZonesLoaded = False
; Explorable to explorable crossings only: [from map, to map, exit x, exit y, arrive x, arrive y, times seen]
Global $g_a_Vanquisher_Zones[0][7]

; zones.txt into $g_a_Vanquisher_Zones, once. False when the file isn't there or has no explorable crossings.
Func _Vanquisher_ZonesLoad()
    If $g_b_Vanquisher_ZonesLoaded Then Return UBound($g_a_Vanquisher_Zones) > 0
    $g_b_Vanquisher_ZonesLoaded = True
    Local $l_a_Lines = FileReadToArray($VANQUISHER_ZONES_FILE)
    If @error Then Return False
    Local $l_a_Rows[UBound($l_a_Lines)][7], $l_i_N = 0
    For $l_i_Idx = 0 To UBound($l_a_Lines) - 1
        Local $l_s_Line = StringStripWS($l_a_Lines[$l_i_Idx], 3)
        If $l_s_Line = "" Or StringLeft($l_s_Line, 1) = "#" Then ContinueLoop
        Local $l_a_F = StringSplit(StringStripWS($l_s_Line, 4), " ", 2)
        If UBound($l_a_F) < 10 Or $l_a_F[0] <> "Z" Then ContinueLoop
        If $l_a_F[2] <> "Explorable" Or $l_a_F[4] <> "Explorable" Then ContinueLoop
        $l_a_Rows[$l_i_N][0] = Number($l_a_F[1])
        $l_a_Rows[$l_i_N][1] = Number($l_a_F[3])
        $l_a_Rows[$l_i_N][2] = Number($l_a_F[5])
        $l_a_Rows[$l_i_N][3] = Number($l_a_F[6])
        $l_a_Rows[$l_i_N][4] = Number($l_a_F[7])
        $l_a_Rows[$l_i_N][5] = Number($l_a_F[8])
        $l_a_Rows[$l_i_N][6] = Number($l_a_F[9])
        $l_i_N += 1
    Next
    ReDim $l_a_Rows[$l_i_N][7]
    $g_a_Vanquisher_Zones = $l_a_Rows
    Return $l_i_N > 0
EndFunc

; Recorded crossing $a_i_From -> $a_i_To that the portal table confirms (zones.txt can hold mission teleports).
; [portal x, y, exit x, y, arrive x, y, times seen, game portal x, y], or 0 (@error). Exit nearest the portal wins;
; an exit far from it is another way through, so the portal is set to the exit. [7], [8]: the game's portal, for retries.
Func _Vanquisher_ZoneConnection($a_i_From, $a_i_To)
    If $a_i_From = 0 Or $a_i_To = 0 Or $a_i_From = $a_i_To Then Return SetError(1, 0, 0)
    If Not _Vanquisher_ZonesLoad() Then Return SetError(1, 0, 0)
    Local $l_i_Best = -1
    For $l_i_Idx = 0 To UBound($g_a_Vanquisher_Zones) - 1
        If $g_a_Vanquisher_Zones[$l_i_Idx][0] = $a_i_From And $g_a_Vanquisher_Zones[$l_i_Idx][1] = $a_i_To Then
            $l_i_Best = $l_i_Idx
            ExitLoop
        EndIf
    Next
    If $l_i_Best < 0 Then Return SetError(2, 0, 0) ; looked up first: the portal table writes a warning for pairs it doesn't know
    Local $l_a_Portal = Map_GetExitPortalsCoords($a_i_From, $a_i_To)
    If Not IsArray($l_a_Portal) Then Return SetError(3, 0, 0)
    Local $l_f_Best = 1e12
    For $l_i_Idx = 0 To UBound($g_a_Vanquisher_Zones) - 1
        If $g_a_Vanquisher_Zones[$l_i_Idx][0] <> $a_i_From Or $g_a_Vanquisher_Zones[$l_i_Idx][1] <> $a_i_To Then ContinueLoop
        Local $l_f_Dist = ComputeDistance($g_a_Vanquisher_Zones[$l_i_Idx][2], $g_a_Vanquisher_Zones[$l_i_Idx][3], $l_a_Portal[0], $l_a_Portal[1])
        If $l_f_Dist < $l_f_Best Then
            $l_f_Best = $l_f_Dist
            $l_i_Best = $l_i_Idx
        EndIf
    Next
    Local $l_a_Out[9]
    $l_a_Out[7] = $l_a_Portal[0]
    $l_a_Out[8] = $l_a_Portal[1]
    For $l_i_Col = 2 To 6
        $l_a_Out[$l_i_Col] = $g_a_Vanquisher_Zones[$l_i_Best][$l_i_Col]
    Next
    If $l_f_Best <= $VANQUISHER_ZONES_PORTAL_MATCH Then
        $l_a_Out[0] = $l_a_Portal[0]
        $l_a_Out[1] = $l_a_Portal[1]
    Else
        $l_a_Out[0] = $l_a_Out[2]
        $l_a_Out[1] = $l_a_Out[3]
    EndIf
    Return $l_a_Out
EndFunc
