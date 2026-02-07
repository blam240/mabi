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
Global $aTimes[5] = [1.1, 1, 1.12, 1.14, 1.15]


WinActivate("Mabinogi")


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

Sleep(500)
Send("{5}")
Sleep(2000* $aTimes[Random(0, 4, 0)])
Send("{ESC}")
Sleep(500)
If Random(0, 1, 1) Then
Send("{4}")
  Sleep(5000* $aTimes[Random(0, 4, 0)])
Else
   Send("{1}")
  Sleep(5000* $aTimes[Random(0, 4, 0)])
EndIf

 Send("{ESC}")

WEnd

;~ while(1)

;~ Sleep(500)
;~ Send("{5}")
;~ Sleep(2000* $aTimes[Random(0, 4, 0)])
;~ Send("{ESC}")
;~ Sleep(500)
;~ If Random(0, 1, 1) Then
;~ Send("{4}")
;~   Sleep(5000* $aTimes[Random(0, 4, 0)])
;~ Else
;~    Send("{1}")
;~   Sleep(5000* $aTimes[Random(0, 4, 0)])
;~ EndIf

;~  Send("{ESC}")

;~ WEnd
