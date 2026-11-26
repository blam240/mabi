#include <ImageSearch2015.au3>
#include <Misc.au3>

#include <AutoItConstants.au3>
Local $hDLL = DllOpen("user32.dll")

#RequireAdmin

HotKeySet("{ESC}", "Terminate")
HotKeySet("+{ESC}", "Terminate")
HotKeySet("{`}", "TogglePause")

global $y1 = 0, $x1 = 0
global $y2 = 0, $x2 = 0

Global $LoopMap
Global $LoopPickup = 1
Global $sign = 0

;AdlibRegister("Buff1", 13000)

WinActivate("Mabinogi")

$min = 1
$max = 1.2

Func Buff1()
   Global $sign = 1
   Send("{ESC}")
Sleep(Random($min, $max) * 1500)
Send("{1}")
Sleep(Random($min, $max) * 3500)
Send("{ESC}")
Sleep(Random($min, $max) * 1000)
Global $sign = 0
EndFunc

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

while(1)

if $sign == 0 Then
Send("{1}")
Sleep(Random($min, $max) * 1000)
Send("{2}")
Sleep(Random($min, $max) * 5000)
Send("{ESC}")
Sleep(Random($min, $max) * 1000)
Send("{1}")
Sleep(Random($min, $max) * 1000)
Send("{3}")
Sleep(Random($min, $max) * 5000)
Send("{ESC}")
Sleep(Random($min, $max) * 1000)
Send("{1}")
Sleep(Random($min, $max) * 1000)
Send("{5}")
Sleep(Random($min, $max) * 10000)
Send("{ESC}")
Sleep(Random($min, $max) * 1000)
EndIf

WEnd
