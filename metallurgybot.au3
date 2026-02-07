#include <ImageSearch2015.au3>
#include <Misc.au3>
WinActivate("Mabinogi")
#RequireAdmin

HotKeySet("{ESC}", "Terminate")
HotKeySet("-", "checkForImage")

global $y1 = 0, $x1 = 0
global $y2 = 0, $x2 = 0

Global $LoopMap
Global $LoopPickup = 1
Global $sign = 1

while(1)
if $LoopPickup < 6 Then
$LoopPickup = $LoopPickup + 1
Send("{alt down}")

Sleep(300)

$search = _ImageSearch("site1.png", 1, $x1, $y1, 60)
If $search = 1 Then
Send("{alt up}")
Sleep(300)
Send("{f1}")
Sleep(3000)
MouseClick("left", $x1, $y1)
sleep(11000)
EndIf

Send("{alt down}")

$search2 = _ImageSearch("diamond.bmp", 1, $x2, $y2, 100)
If $search2 = 1 Then
MouseClick("left", $x2, $y2, 15)
Sleep(1000)
MouseClick("left", $x2, $y2, 15)
Sleep(1000)
MouseClick("left", $x2, $y2, 15)
Sleep(1000)
EndIf

$search2 = _ImageSearch("ore.bmp", 1, $x2, $y2, 100)
If $search2 = 1 Then
MouseClick("left", $x2, $y2, 15)
EndIf

Sleep(2500)

$search2 = _ImageSearch("ore.bmp", 1, $x2, $y2, 100)
If $search2 = 1 Then
MouseClick("left", $x2, $y2, 15)
Sleep(250)
$search2 = _ImageSearch("ore.bmp", 1, $x2, $y2, 100)
If $search2 = 1 Then
MouseClick("left", $x2, $y2, 15)
Sleep(250)
$search2 = _ImageSearch("ore.bmp", 1, $x2, $y2, 100)
If $search2 = 1 Then
MouseClick("left", $x2, $y2, 15)
EndIf
EndIf
EndIf
Sleep(1000)

MouseMove(@DesktopWidth/2, @DesktopHeight/2, 120)

sleep(200)

MouseDown("right")
$pos = MouseGetPos()
MouseMove($pos[0] + Random(-400,400), $pos[1], 120)

sleep(300)

MouseUp("right")
Sleep(100)
Send("{alt up}")
Sleep(100)
Send("{esc}")
Sleep(200)
Else
   CheckPan()
   Sleep(4500)
   Location()
EndIf

WEnd

Func CheckPan()

$x1=0
$y1=0

$x2=0
$y2=0

Send("{ALTUP}")
SLeep(200)
Send("{i}")

SLeep(500)

$search2 = _ImageSearch("deadpan.bmp", 1, $x1, $y1, 60)
If $search2 = 1 Then

$search1 = _ImageSearch("goodpan.bmp", 1, $x2, $y2, 60)
If $search1 = 1 Then

Sleep(500)
MouseClick("left", $x2,$y2)
Sleep(500)
MouseClick("left", $x1, $y1)
Sleep(500)
MouseClick("left", $x2,$y2)
Sleep(500)
EndIf

Else
   Send("{tab}")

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
$search2 = _ImageSearch("Location6.png", 1, $x1, $y1, 80)
If $search2 = 1 Then
MouseMove($x1, $y1, 10)
		sleep(300)
MouseClick("left", $x1, $y1)
	  Endif

Sleep(300)

	  ElseIf $LoopMap == 2 Then
$search2 = _ImageSearch("Location5.png", 1, $x1, $y1, 80)
If $search2 = 1 Then
MouseMove($x1, $y1, 10)
		sleep(300)
MouseClick("left", $x1, $y1)
	  Endif


Sleep(300)

	  ElseIf $LoopMap == 3 Then
$search2 = _ImageSearch("Location4.png", 1, $x1, $y1, 80)
If $search2 = 1 Then
MouseMove($x1, $y1, 10)
		sleep(300)
MouseClick("left", $x1, $y1)
	  Endif

Sleep(300)

	  ElseIf $LoopMap == 4 Then
$search2 = _ImageSearch("Location3.png", 1, $x1, $y1, 80)
If $search2 = 1 Then
MouseMove($x1, $y1, 10)
		sleep(300)
MouseClick("left", $x1, $y1)
	  Endif

Sleep(300)

	  ElseIf $LoopMap == 5 Then
$search2 = _ImageSearch("Location2.png", 1, $x1, $y1, 80)
If $search2 = 1 Then
MouseMove($x1, $y1, 10)
		sleep(300)
MouseClick("left", $x1, $y1)
	  Endif

Sleep(300)

	  ElseIf $LoopMap == 6 Then
		 $sign = -1
$search2 = _ImageSearch("Location1.png", 1, $x1, $y1, 80)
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

Func Terminate()
    Exit 0
EndFunc