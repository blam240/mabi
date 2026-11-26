#include <ImageSearch2015.au3>
#include <Misc.au3>
WinActivate("Mabinogi")
#include <AutoItConstants.au3>
Local $hDLL = DllOpen("user32.dll")

#RequireAdmin

HotKeySet("{NUMPAD7}", "Terminate")
HotKeySet("{NUMPAD8}", "TogglePause")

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

$min = 1
$max = 1.2
;f
If _IsPressed("31", $hDLL) And Not _IsPressed("10", $hDLL) Then
	   Send("{1}")
Sleep(Random($min, $max) * 50)
   Send("{-}")
   Sleep(Random($min, $max) * 50)
   Send("{5}")
EndIf
If _IsPressed("32", $hDLL) And Not _IsPressed("10", $hDLL) Then
	   Send("{2}")
Sleep(Random($min, $max) * 50)
   Send("{0}")
   Sleep(Random($min, $max) * 50)
   Send("{5}")
EndIf
If _IsPressed("33", $hDLL) And Not _IsPressed("10", $hDLL) Then
	   Send("{3}")
Sleep(Random($min, $max) * 50)
   Send("{9}")
EndIf

;~ If _IsPressed("54", $hDLL) And _IsPressed("10", $hDLL) Then
;~ Sleep(Random($min, $max) * 50)
;~    Send("{f11}")
;~ EndIf

;~ If _IsPressed("56", $hDLL) Then
;~ Sleep(Random($min, $max) * 50)
;~    Send("{f9}")
;~ EndIf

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