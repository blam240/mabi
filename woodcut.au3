#include <ImageSearch2015.au3>
#include <Misc.au3>
WinActivate("Mabinogi")
#include <AutoItConstants.au3>
Local $hDLL = DllOpen("user32.dll")

#RequireAdmin

HotKeySet("{ESC}", "Terminate")
HotKeySet("-", "Terminate")
HotKeySet("+{ESC}", "Terminate")

global $y1 = 0, $x1 = 0
global $y2 = 0, $x2 = 0

Global $LoopMap
Global $LoopPickup = 1
Global $sign = 1

MsgBox($MB_SYSTEMMODAL, "penis", "have camera top down/ zoomed out/ trees near silab/ have autocombat on/ interface color - electric grey", 30)

Func Terminate()
    Exit 0

EndFunc

while(1)

if $LoopPickup < 2 Then

$LoopPickup = $LoopPickup + 1

Send("{alt down}")

sleep(1000)

$search = _ImageSearch("tree.bmp", 1, $x1, $y1, 75)
If $search = 1 Then
MouseClick("left", $x1, $y1)
EndIf
sleep(12500)

MouseMove(@DesktopWidth/3, @DesktopHeight/3, 120)

sleep(750)

WinActivate("Mabinogi")
MouseDown("right")
$pos = MouseGetPos()
MouseMove($pos[0] + Random(-400,400), $pos[1], 120)

sleep(500)

MouseUp("right")

Sleep(500)

$search = _ImageSearch("firewood.png", 1, $x1, $y1, 140)
If $search = 1 Then
MouseClick("left", $x1, $y1)
sleep(1000)
$search = _ImageSearch("firewood.png", 1, $x1, $y1, 140)
If $search = 1 Then
MouseClick("left", $x1, $y1)
sleep(1000)
$search = _ImageSearch("firewood.png", 1, $x1, $y1, 140)
If $search = 1 Then
MouseClick("left", $x1, $y1)
sleep(1000)
EndIf
EndIf
EndIf
sleep(1500)

Send("{alt up}")

Sleep(1000)

Else
CheckAxe()
   Sleep(4500)
Send("{tab}")
Sleep(200)
EndIf

WEnd




Func CheckAxe()

$x1=0
$y1=0

$x2=0
$y2=0

$LoopPickup = 0
Send("{ALTUP}")
Sleep(200)
Send("{i}")

SLeep(500)

$search2 = _ImageSearch("brokenaxe.png", 1, $x1, $y1, 65)
If $search2 = 1 Then

$search1 = _ImageSearch("newaxe.png", 1, $x2, $y2, 65)
$search3 = _ImageSearch("newaxe2.png", 1, $x2, $y2, 65)

If $search1 = 1 Or $search3 = 1 Then

Sleep(500)
MouseClick("left", $x2,$y2)
Sleep(500)
MouseClick("left", $x1, $y1)
Sleep(500)
MouseClick("left", $x2,$y2)
Sleep(500)
EndIf
EndIf
Sleep(200)
Send("{i}")
Sleep(200)
Send("{esc}")

EndFunc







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