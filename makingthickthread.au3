#include <ImageSearch2015.au3>
#include <Misc.au3>
WinActivate("Mabinogi")
#include <AutoItConstants.au3>
Local $hDLL = DllOpen("user32.dll")

#RequireAdmin
Global $g_bPaused = False
HotKeySet("{/}", "Terminate")
HotKeySet("-", "Terminate")
HotKeySet("+{/}", "Terminate")
HotKeySet("{`}", "TogglePause")


global $y1 = 0, $x1 = 0
global $y2 = 0, $x2 = 0

Global $LoopMap
Global $LoopPickup = 1
Global $sign = 1

Func TogglePause()
    $g_bPaused = Not $g_bPaused
    While $g_bPaused
        Sleep(100)
        ToolTip('Script is "Paused"', 0, 0)
    WEnd
    ToolTip("")
EndFunc   ;==>TogglePause

While(1)
Send("{alt down}")
$search = _ImageSearch("spinningwheel.png", 1, $x1, $y1, 100)

If $search = 1 Then

sleep(2000)
MouseClick("left", $x1, $y1)
sleep(1000)
Send("{alt up}")
sleep(2000)

$search = _ImageSearch("thinthread.png", 1, $x1, $y1, 125)
If $search = 1 Then
   MouseClick("left", $x1, $y1)
   sleep(2000)

   $search = _ImageSearch("autoreg.png", 1, $x1, $y1, 125)
	  If $search = 1 Then
		 MouseClick("left", $x1, $y1)
		 sleep(2000)
		 $search = _ImageSearch("start.png", 1, $x1, $y1, 80)
			If $search = 1 Then
			   MouseClick("left", $x1, $y1)
			   sleep(2000)
EndIf
   EndIf

EndIf

EndIf

Sleep(100)

Send("{alt down}")
$search = _ImageSearch("spinningwheel2.png", 1, $x1, $y1, 80)

If $search = 1 Then

sleep(2000)
MouseClick("left", $x1, $y1)
sleep(1000)
Send("{alt up}")
sleep(2000)

$search = _ImageSearch("thinthread.png", 1, $x1, $y1, 125)
If $search = 1 Then
   MouseClick("left", $x1, $y1)
   sleep(2000)

   $search = _ImageSearch("autoreg.png", 1, $x1, $y1, 125)
	  If $search = 1 Then
		 MouseClick("left", $x1, $y1)
		 sleep(2000)
		 $search = _ImageSearch("start.png", 1, $x1, $y1, 80)
			If $search = 1 Then
			   MouseClick("left", $x1, $y1)
			   sleep(2000)
EndIf
   EndIf

EndIf

EndIf

Sleep(100)

WEnd
