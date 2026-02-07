 #include "ImageSearch2015.au3"
;#include "ImageSearchDLL_UDF.au3"
#include <Misc.au3>
WinActivate("Mabinogi")
#include <AutoItConstants.au3>
Local $hDLL = DllOpen("user32.dll")

#RequireAdmin
DllCall("user32.dll", "bool", "SetProcessDPIAware")

HotKeySet("{NUMPAD7}", "Terminate")
HotKeySet("{NUMPAD8}", "TogglePause")
Global $g_bPaused = False

global $y1 = 0, $x1 = 0
global $y2 = 0, $x2 = 0

Global $LoopMap
Global $LoopPickup = 1
Global $sign = 1
Global $winx = 0
Global $winy = 0

AdlibRegister("stop", 12500000)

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

while(1)

$min = 0.5
$max = 1
$magic = 0


Sleep(Random($min, $max) * 1000)

Sleep(Random($min, $max) * 200)
MouseMove(@DesktopWidth / 2, @DesktopHeight / 2, 120)

$search = _ImageSearch("handicraft.png", 1, $x1, $y1, 80)

If $search = 1 Then
	Sleep(Random($min, $max) * 200)
   MouseClick("left", $x1, $y1)
EndIf

   Sleep(Random($min, $max) * 1500)
MouseMove(@DesktopWidth / 2, @DesktopHeight / 2, 120)

$search = _ImageSearch("searchterm.png", 1, $x1, $y1, 60)

If $search = 1 Then


Sleep(Random($min, $max) * 200)
   MouseClick("left", $x1, $y1)
Sleep(Random($min, $max) * 200)
Send("{M}")
Sleep(Random($min, $max) * 200)
Send("{a}")
Sleep(Random($min, $max) * 200)
Send("{g}")
Sleep(Random($min, $max) * 200)
Send("{i}")
EndIf

   Sleep(Random($min, $max) * 200)


					   MouseMove(@DesktopWidth / 2, @DesktopHeight / 2, 120)
$search = _ImageSearch("mpowder2.png", 1, $x1, $y1, 60)

If $search = 1 Then
$magic = Random(0, 2, 1)
Sleep(Random($min, $max) * 200)
If $magic = 1 Then
   MouseClick("left", $x1, $y1 - 10)
   Else
      MouseClick("left", $x1, $y1+28)
EndIf
   Sleep(Random($min, $max) * 200)

EndIf

   Sleep(Random($min, $max) * 200)
MouseMove(@DesktopWidth / 2, @DesktopHeight / 2, 120)

$search = _ImageSearch("autoreg.png", 1, $x1, $y1, 60)

If $search = 1 Then
$winx = $x1
$winy = $y1
Sleep(Random($min, $max) * 200)
   MouseClick("left", $x1, $y1)
Sleep(Random($min, $max) * 500)
EndIf

      Sleep(Random($min, $max) * 200)
MouseMove(@DesktopWidth / 2, @DesktopHeight / 2, 120)

$search = _ImageSearch("start.png", 1, $x1, $y1, 60)

If $search = 1 Then

   MouseClick("left", $x1, $y1)
Sleep(Random($min, $max) * 125000)
;~ MouseClick("left", $winx, $winy)
Sleep(Random($min, $max) * 125000)
Else
   $search = _ImageSearch("cancel.png", 1, $x1, $y1, 60)

   If $search = 1 Then

Sleep(Random($min, $max) * 500)
   MouseClick("left", $x1, $y1)

   EndIf

EndIf

      Sleep(Random($min, $max) * 1000)
Send("{ESC}")
      Sleep(Random($min, $max) * 1000)

Send("{SPACE}")

WEnd

Func Location()

	sleep(300)

   $LoopMap = $LoopMap + $sign

	  If $LoopMap == 1 Then
		 $sign = 1;
$search2 = _ImageSearch("Location1.png", 1, $x1, $y1, 60)
If $search2 = 1 Then
MouseMove($x1, $y1, 10)
		sleep(300)
MouseClick("left", $x1, $y1)
	  Endif

Sleep(300)

	  ElseIf $LoopMap == 2 Then
$search2 = _ImageSearch("Location2.png", 1, $x1, $y1, 60)
If $search2 = 1 Then
MouseMove($x1, $y1, 10)
		sleep(300)
MouseClick("left", $x1, $y1)
	  Endif


Sleep(300)

	  ElseIf $LoopMap == 3 Then
$search2 = _ImageSearch("Location3.png", 1, $x1, $y1, 60)
If $search2 = 1 Then
MouseMove($x1, $y1, 10)
		sleep(300)
MouseClick("left", $x1, $y1)
	  Endif

EndIf

Sleep(300)

		Sleep(11000)
   $LoopPickup = 1

EndFunc