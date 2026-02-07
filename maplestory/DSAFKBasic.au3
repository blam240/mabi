#include <ImageSearch2015.au3>
#include <Misc.au3>
#include <AutoItConstants.au3>

WinActivate("Maplestory","")

HotKeySet("{/}", "Terminate")
HotKeySet("-", "Terminate")
HotKeySet("+{/}", "Terminate")
HotKeySet("{`}", "TogglePause")
Global $g_bPaused = False

Local $hDLL = DllOpen("user32.dll")
Global $Wait = False
AdlibRegister("Buff1", 10000)
AdlibRegister("Buff2", 160000)

global $y1 = 0, $x1 = 0
global $y2 = 0, $x2 = 0

Func Buff1()
Sleep(200* $aTimes[Random(0, 4, 0)])
Send("{5}")
Sleep(500* $aTimes[Random(0, 4, 0)])
Send("{3}")
Sleep(500* $aTimes[Random(0, 4, 0)])
Send("{1}")
Sleep(500* $aTimes[Random(0, 4, 0)])
Send("{2}")
EndFunc

Func Buff2()
$Wait = True
Sleep(1000* $aTimes[Random(0, 4, 0)])
Send("{c}")
Sleep(5000* $aTimes[Random(0, 4, 0)])
Send("{y}")
Sleep(1000* $aTimes[Random(0, 4, 0)])
Send("{v}")
Sleep(500* $aTimes[Random(0, 4, 0)])
Send("{end}")
$Wait = False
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

Global $aTimes[5] = [1.1, 1, 1.12, 1.14, 1.15]

While (1)

;$search = _ImageSearchArea("DSHP.png", 1, 215, 228, 1600, 1000, $x1, $y1, 150, 0) ;left top right bottom
;If $search <> 1 Then
;Send("{z}")
;EndIf

if ($Wait == False) Then

Send("{g}")
Sleep(255 * $aTimes[Random(0, 4, 0)])

Send("{a}")
Sleep(255 * $aTimes[Random(0.5, 1, 0)])
Send("{a}")
Sleep(255 * $aTimes[Random(0.5, 1, 0)])
Send("{a}")
Sleep(255 * $aTimes[Random(0.5, 1, 0)])
Send("{a}")
Sleep(255 * $aTimes[Random(0.5, 1, 0)])
Send("{a}")
Sleep(255 * $aTimes[Random(0.5, 1, 0)])
Send("{a}")
Sleep(255 * $aTimes[Random(0.5, 1, 0)])
Send("{a}")
Sleep(255 * $aTimes[Random(0.5, 1, 0)])

;Send("{f}")
;Sleep(255 * $aTimes[Random(0.5, 1, 0)])
;Send("{f}")
;Sleep(255 * $aTimes[Random(0.5, 1, 0)])
;Send("{f}")
;Sleep(255 * $aTimes[Random(0.5, 1, 0)])
;Send("{f}")
;Sleep(255 * $aTimes[Random(0.5, 1, 0)])
;Send("{f}")
;Sleep(255 * $aTimes[Random(0.5, 1, 0)])
;Send("{f}")
;Sleep(255)
Send("{t}")
Sleep(300 * $aTimes[Random(0, 4, 0)])
Send("{r}")
Sleep(300 * $aTimes[Random(0, 4, 0)])

if (Random(0,5, 1) == 1) Then
Send("{left down}")
Sleep(500 * $aTimes[Random(0, 4, 0)] * 1.5)
ElseIf (Random(0,5, 1) == 1) Then
Send("{right down}")
Sleep(500 * $aTimes[Random(0, 4, 0)] * 1.5)
ElseIf (Random(0,5, 1) == 1) Then
Send("{right down}")
Sleep(300 * $aTimes[Random(0, 4, 0)] * 1.5)
Send("{space}")
ElseIf (Random(0,5, 1) == 1) Then
Send("{left down}")
Sleep(300 * $aTimes[Random(0, 4, 0)] * 1.5)
Send("{space}")
ElseIf (Random(0,5, 1) == 1) Then
Send("{down down}")
Sleep(300 * $aTimes[Random(0, 4, 0)] * 1.5)
Send("{space}")
EndIf
Send("{down up}")
Send("{left up}")
Send("{right up}")
Sleep(300 * $aTimes[Random(0, 4, 0)])
EndIf

WEnd