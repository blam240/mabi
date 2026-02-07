#include <ImageSearch2015.au3>
#include <AutoItConstants.au3>
#include <Misc.au3>
WinActivate("Genshin Impact")

HotKeySet("{/}", "Terminate")
HotKeySet("-", "Terminate")
HotKeySet("+{/}", "Terminate")
HotKeySet("{`}", "TogglePause")
Global $g_bPaused = False

global $y1 = 0, $x1 = 0
global $y2 = 0, $x2 = 0
Global $aTimes[5] = [1.1, 1, 1.12, 1.14, 1.15]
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

Func Terminate()
    Exit 0

EndFunc

While(1)

If _IsPressed(01) Then

For $i = 5 To 1 Step -1
   If _IsPressed(10) Then ExitLoop

   Sleep(250* $aTimes[Random(0, 2, 0)])
   MouseClick($MOUSE_CLICK_LEFT)
Next
EndIf

If _IsPressed(02) Then
MouseClick("{right}")
Sleep(200)
EndIf

WEnd