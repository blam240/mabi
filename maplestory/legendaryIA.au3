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

$search = _ImageSearchArea("legend.png", 1, 300, 410, 800, 700, $x1, $y1, 100, 0) ;left top right bottom
If $search = 1 Then

Else

$search = _ImageSearchArea("legenduse.png", 1, 200, 410, 1600, 1000, $x1, $y1, 100, 0) ;left top right bottom
If $search = 1 Then
   MouseClick("left", $x1, $y1)
   Sleep(5)
   EndIf
$search = _ImageSearchArea("legendok.png", 1, 200, 240, 1600, 1000, $x1, $y1, 100, 0) ;left top right bottom
If $search = 1 Then
   MouseClick("left", $x1, $y1)
   Sleep(5)
   Send("{Enter}")
   EndIf
EndIf

Sleep(200)

WEnd