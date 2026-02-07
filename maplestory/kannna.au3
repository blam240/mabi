#include <ImageSearch2015.au3>
#include <Misc.au3>
#include <AutoItConstants.au3>

HotKeySet("{/}", "Terminate")
HotKeySet("-", "Terminate")
HotKeySet("+{/}", "Terminate")
HotKeySet("{`}", "TogglePause")
Global $g_bPaused = False
AdlibRegister("YourFunctionName", 10000)
$atking = False

Func Terminate()
    Exit 0
EndFunc

Func YourFunctionName()
    Sleep(500)
   $atking = True
      Send("{a}")
   Sleep(1000)
   $atking = False
EndFunc

Func TogglePause()
    $g_bPaused = Not $g_bPaused
    While $g_bPaused
        Sleep(100)
        ToolTip('Script is "Paused"', 0, 0)
    WEnd
    ToolTip("")
EndFunc   ;==>TogglePause

While (1)

if ($atking == False) Then
   Sleep(2000)
Send("{Left}")
Sleep(1000)
Send("{Alt}")
Sleep(2000)
Send("{Right}")
Sleep(2000)
EndIf

Sleep(100)


WEnd