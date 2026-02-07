#include <ImageSearch2015.au3>
#include <Misc.au3>
WinActivate("Mabinogi")
#include <AutoItConstants.au3>
Local $hDLL = DllOpen("user32.dll")

#RequireAdmin

HotKeySet("{/}", "Terminate")
HotKeySet("-", "Terminate")
HotKeySet("+{/}", "Terminate")
HotKeySet("{`}", "TogglePause")
Global $g_bPaused = False

global $y1 = 0, $x1 = 0
global $y2 = 0, $x2 = 0

Global $LoopMap
Global $LoopPickup = 1
Global $sign = 1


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

Sleep(Random($min, $max) * 1000)

Send("{I}")
Sleep(Random($min, $max) * 200)
MouseMove(@DesktopWidth / 2, @DesktopHeight / 2, 120)
Sleep(Random($min, $max) * 500)

$search = _ImageSearch("woolpouch2.png", 1, $x1, $y1, 70)
If $search = 1 Then
MouseMove(@DesktopWidth / 2, @DesktopHeight / 2, 120)
Sleep(Random($min, $max) * 500)
MouseClick("right", $x1, $y1)

EndIf

Sleep(Random($min, $max) * 200)

$search = _ImageSearch("woolpouch.png", 1, $x1, $y1, 70)
If $search = 1 Then
MouseMove(@DesktopWidth / 2, @DesktopHeight / 2, 120)
Sleep(Random($min, $max) * 500)
MouseClick("right", $x1, $y1)

EndIf

Sleep(Random($min, $max) * 200)
MouseMove(@DesktopWidth / 2, @DesktopHeight / 2, 120)

$search = _ImageSearch("divide.png", 1, $x1, $y1, 70)

If $search = 1 Then

Sleep(Random($min, $max) * 200)
MouseClick("left", $x1, $y1)

EndIf

   Sleep(Random($min, $max) * 200)
MouseMove(@DesktopWidth / 2, @DesktopHeight / 2, 120)

$search = _ImageSearch("max.png", 1, $x1, $y1, 70)

If $search = 1 Then


Sleep(Random($min, $max) * 200)
   MouseClick("left", $x1, $y1)

EndIf

   Sleep(Random($min, $max) * 200)
MouseMove(@DesktopWidth / 2, @DesktopHeight / 2, 120)

$search = _ImageSearch("ok.png", 1, $x1, $y1, 70)

If $search = 1 Then

Sleep(Random($min, $max) * 200)
   MouseClick("left", $x1, $y1)

   Sleep(Random($min, $max) * 200)

Send("{I}")

EndIf

   Sleep(Random($min, $max) * 200)
MouseMove(@DesktopWidth / 2, @DesktopHeight / 2, 120)

$search = _ImageSearch("listitem.png", 1, $x1, $y1, 70)

If $search = 1 Then

Sleep(Random($min, $max) * 200)
   MouseClick("left", $x1, $y1)
Sleep(Random($min, $max) * 500)
Send("{I}")

EndIf

      Sleep(Random($min, $max) * 200)
MouseMove(@DesktopWidth / 2, @DesktopHeight / 2, 120)

$search = _ImageSearch("woolslot.png", 1, $x1, $y1, 70)

If $search = 1 Then

Sleep(Random($min, $max) * 500)
   MouseClick("left", $x1, $y1)

EndIf

      Sleep(Random($min, $max) * 200)
MouseMove(@DesktopWidth / 2, @DesktopHeight / 2, 120)

$search = _ImageSearch("list.png", 1, $x1, $y1, 70)

If $search = 1 Then

Sleep(Random($min, $max) * 200)
 MouseClick("left", $x1, $y1)

EndIf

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