#include <ImageSearch2015.au3>
#include <Misc.au3>
WinActivate("Mabinogi")

Local $hDLL = DllOpen("user32.dll")

#RequireAdmin

Global $aTimes[5] = [1.1, 1, 1.12, 1.14, 1.15]

DllCall("user32.dll", "bool", "SetProcessDPIAware")
Global $g_bPaused = False
HotKeySet("{NUMPAD7}", "Terminate")
HotKeySet("{NUMPAD8}", "TogglePause")

AdlibRegister("stop", 12500000)

AdlibRegister("Buff1", 100000)
AdlibRegister("Buff2", 190000)

Func Buff1()
   $Wait = True
      Sleep(200* $aTimes[Random(0, 4, 0)])
   Send("{x up}")
   Sleep(200* $aTimes[Random(0, 4, 0)])
   Send("{ALTUP}")
Sleep(200* $aTimes[Random(0, 4, 0)])
Send("{f7}")
Sleep(4000* $aTimes[Random(0, 4, 0)])
Send("{esc}")
$Wait = False
EndFunc

Func Buff2()
   $Wait = True
Send("{=}")
Sleep(6000* $aTimes[Random(0, 4, 0)])
$Wait = False
EndFunc



Func stop()
   $Wait = True
       $g_bPaused = Not $g_bPaused
    While $g_bPaused
        Sleep(100)
        ToolTip('Script is "Paused"', 0, 0)
    WEnd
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

While(1)
$min = 0.5
$max = 1
$x1=0
$y1=0

MouseMove(@DesktopWidth / 2, @DesktopHeight / 2, 120)

Send ("{5}")
   Sleep(Random($min, $max) * 2000)
Send ("{6}")
   Sleep(Random($min, $max) * 2000)
   MouseClick("left")
Sleep(20000* $aTimes[Random(0, 4, 0)])
Sleep(200)

WEnd