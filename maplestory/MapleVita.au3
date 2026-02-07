#include <ImageSearch2015.au3>
#include <Misc.au3>
WinActivate("Mabinogi")
#include <AutoItConstants.au3>
Local $hDLL = DllOpen("user32.dll")

#RequireAdmin

HotKeySet("{ESC}", "Terminate")
HotKeySet("-", "Terminate")
HotKeySet("+{ESC}", "Terminate")
HotKeySet("{`}", "TogglePause")

global $y1 = 0, $x1 = 0
global $y2 = 0, $x2 = 0

Global $LoopMap
Global $LoopPickup = 1
Global $sign = 1
Global $g_bPaused = False

Func Terminate()
    Exit 0

EndFunc

Func TogglePause()
    $g_bPaused = Not $g_bPaused
    While $g_bPaused
        Sleep(100)
        ToolTip('Script is "Paused"', 0, 0)
    WEnd
    ToolTip("")
EndFunc   ;==>TogglePause

while(1)

$search = _ImageSearchArea("beammeup.png", 1, 215, 228, 1600, 1000, $x1, $y1, 100, 0) ;left top right bottom
If $search = 1 Then
Send("{b}")
sleep(1115)
Send("{y}")
sleep(1115)
Send("{y}")
sleep(1115)
Else

$search = _ImageSearchArea("space.png", 1, 466, 730, 944, 1030, $x1, $y1, 100, 0) ;left top right bottom
If $search = 1 Then
Send("{space}")

Else

   $search = _ImageSearchArea("Red.png", 1, 688, 723, 776, 837, $x1, $y1, 100, 0) ;left top right bottom
If $search = 1 Then
Send("{Up}")
EndIf
sleep(1)

$search = _ImageSearchArea("Blue.png", 1, 688, 723, 776, 837, $x1, $y1, 100, 0) ;left top right bottom
If $search = 1 Then
Send("{Right}")
EndIf
sleep(1)

$search = _ImageSearchArea("Green.png", 1, 688, 723, 776, 837, $x1, $y1, 100, 0) ;left top right bottom
If $search = 1 Then
Send("{Left}")
EndIf
sleep(1)

EndIf
EndIf

WEnd