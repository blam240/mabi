#include <ImageSearch2015.au3>
#include <Misc.au3>
#include <AutoItConstants.au3>

HotKeySet("{/}", "Terminate")
HotKeySet("-", "Terminate")
HotKeySet("+{/}", "Terminate")
HotKeySet("{`}", "TogglePause")
Global $g_bPaused = False

Local $hDLL = DllOpen("user32.dll")
Global $Wait = False
Global $ChompCD = 0
Global $aTimes[5] = [1.1, 1, 1.12, 1.14, 1.15]

Func Terminate()
    Exit 0
EndFunc

WinActivate("Maplestory","")

Func TogglePause()
    $g_bPaused = Not $g_bPaused
    While $g_bPaused
        Sleep(100)
        ToolTip('Script is "Paused"', 0, 0)
    WEnd
    ToolTip("")
EndFunc   ;==>TogglePause

While (1)

If _IsPressed("A3", $hDLL) Then

Send("{RShift }")
Send("{del}")

EndIf

If _IsPressed("46", $hDLL) Or _IsPressed("41", $hDLL) Then

Send("{RShift 3}")
Send("{x}")

Sleep(5* $aTimes[Random(0, 4, 0)])
Send("{2}")
Sleep(5* $aTimes[Random(0, 4, 0)])
Send("{3}")
Sleep(5* $aTimes[Random(0, 4, 0)])
Send("{5}")
EndIf

WEnd