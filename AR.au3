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

while(1)

$min = 1
$max = 1.2
$key = false

If _IsPressed("56", $hDLL) Then
$search = _ImageSearch("AR.png", 1, $x1, $y1, 100)

If $search = 1 Then
   Send("{tab}")
      Sleep(Random($min, $max) * 100)
Send("{CTRLDOWN}")
      Sleep(Random($min, $max) * 125)
   MouseClick("left")
      Sleep(Random($min, $max) * 300)
   MouseClick("right")
   Sleep(Random($min, $max) * 100)
      MouseClick("right")
   Sleep(Random($min, $max) * 100)
Send("{CTRLUP}")

EndIf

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