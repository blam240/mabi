#include <ImageSearch2015.au3>
#include <Misc.au3>
#include <AutoItConstants.au3>
#RequireAdmin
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

AdlibRegister("Buff1", 60000)
;~ AdlibRegister("Buff2", 30000)
AdlibRegister("Buff3", 500000)

Func Buff1()

$Wait = True
   Sleep(200)
   Send("{Right down}")
   Sleep(3600)
   Send("{Right Up}")
   Sleep(200)
   Send("{Left down}")
   Sleep(2400)
   Send("{Left Up}")
   Sleep(200)
   Send("{Right down}")
   Sleep(2400)
   Send("{Right Up}")
   Sleep(200)
   Send("{Left down}")
   Sleep(1000)
   Send("{Left Up}")
$Wait = False

EndFunc

Func Buff2()
   If $Wait = False Then
$Wait = True
   Sleep(1000)
   Send("{t}")

   Sleep(2500)

$Wait = False
EndIf
EndFunc

Func Buff3()
   If $Wait = False Then
$Wait = True
   Sleep(1000)
   Send("{y}")

   Sleep(2500)

$Wait = False
EndIf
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

   If $Wait = False Then

   Send("{a}")
   Sleep(350)

   EndIf

WEnd