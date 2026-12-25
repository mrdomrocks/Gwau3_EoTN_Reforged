#include-once

; Stand-ins for the MVR GUI functions the engine calls, routed through the host bot's Msn_ functions.

Global $TimerTotal = TimerInit() ; MVR's session timer (declared by its GUI)

; Bot log only: it shares the engine's log file, so an [ACTION] copy would duplicate every line
Func CurrentAction($TEXT)
    Msn_Log($TEXT)
EndFunc

; Named apart from the story completer's Start button handler.
Func Vanquish_StartBot()
    Return Msn_Attached()
EndFunc

Func UpdateVanquish()
EndFunc

Func WaitForLoad()
    InitMapLoad()
    Local $l_i_Deadlock = 0
    Sleep(100)
    Do
        Sleep(100)
        $l_i_Deadlock += 100
    Until (GetMapLoading() = 2 And Agent_GetAgentInfo(-2, "X") = 0 And Agent_GetAgentInfo(-2, "Y") = 0) Or $l_i_Deadlock > 1000
    $l_i_Deadlock = 0
    Do
        Sleep(100)
        $l_i_Deadlock += 200
    Until (GetMapLoading() <> 2 And Agent_GetAgentInfo(-2, "X") <> 0 And Agent_GetAgentInfo(-2, "Y") <> 0) Or $l_i_Deadlock > 3000
    Sleep(1000)
EndFunc

Func _Vanquisher_OnBotStopped()
    _Vanquisher_SetPaused(False)
EndFunc

Func _Vanquisher_SetPaused($a_b_Paused)
    $g_b_Vanquisher_Paused = $a_b_Paused
    Msn_SetPaused($a_b_Paused)
EndFunc

Func _Vanquisher_RoutePauseHeld()
    Msn_Log("Paused — you have control. Press Resume to carry on.")
EndFunc

Func _Vanquisher_RouteCaravanEnteredStep($a_i_Row)
EndFunc

Func _Vanquisher_RouteCaravanLeftStep($a_i_Row)
EndFunc

Func _Vanquisher_RouteCaravanPaused($a_s_Reason)
    Msn_Log("Caravan paused — " & $a_s_Reason)
    $boolrun = False
EndFunc

Func _Vanquisher_RouteOnWipe()
EndFunc

Func _Vanquisher_RouteOnZoneEnd($a_s_Status)
EndFunc

Func _Vanquisher_UpdateStatusBar()
EndFunc
