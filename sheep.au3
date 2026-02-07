#include <ImageSearch2015.au3>
#include <Misc.au3>
WinActivate("Mabinogi")
#include <AutoItConstants.au3>
Local $hDLL = DllOpen("user32.dll")

#RequireAdmin
Global $g_bPaused = False
HotKeySet("{/}", "Terminate")
HotKeySet("-", "Terminate")
HotKeySet("+{/}", "Terminate")
HotKeySet("{`}", "TogglePause")

global $y1 = 0, $x1 = 0
global $y2 = 0, $x2 = 0

Global $LoopMap
Global $LoopPickup = 1
Global $sign = 1
Global $Wait = False
Global $aTimes[5] = [1.1, 1, 1.12, 1.14, 1.15]
Global $Counter = 0;

AdlibRegister("Buff1", 150000)
AdlibRegister("stop", 12500000)

Func stop()
   $Wait = True
       $g_bPaused = Not $g_bPaused
    While $g_bPaused
        Sleep(100)
        ToolTip('Script is "Paused"', 0, 0)
    WEnd
EndFunc

Func Buff1()
   $Wait = True
      Sleep(200* $aTimes[Random(0, 4, 0)])

   Send("{ALTUP}")
Sleep(200* $aTimes[Random(0, 4, 0)])
Send("{-}")
Sleep(7000* $aTimes[Random(0, 4, 0)])
Send("{esc}")
Sleep(1000* $aTimes[Random(0, 4, 0)])
Send("{f9}")
$Wait = False
EndFunc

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
$max = 1.5
$Counter += 1

if $Counter > Random(1,4) Then
$Counter = 0
Send("{space}")
Sleep(200)
MouseMove(@DesktopWidth/1.5, @DesktopHeight/3, 120)
sleep(200)

MouseDown("right")
$pos = MouseGetPos()
MouseMove($pos[0] + Random(-500,500), $pos[1], 120)

sleep(300)

MouseUp("right")

Sleep(200)
EndIf

$LoopPickup = $LoopPickup + 1

Send("{alt down}")

sleep(500)

$search = _ImageSearch("Sheep.png", 1, $x1, $y1, 100)
If $search = 1 Then
MouseClick("left", $x1, $y1)
	  Sleep(Random($min, $max) * 6000)
EndIf

$search = _ImageSearch("Wool.png", 1, $x1, $y1, 100)
If $search = 1 Then
MouseClick("left", $x1, $y1)
	  Sleep(Random($min, $max) * 500)
   For $i = 20 To 1 Step -1
   $search = _ImageSearch("Wool.png", 1, $x1, $y1, 125)
   If $search = 1 Then
	  MouseClick("left", $x1, $y1)
	  Sleep(Random($min, $max) * 500)
   EndIf
   Next

EndIf

Send("{alt up}")

Sleep(1000)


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

$search2 = _ImageSearch("brokenknife.png", 1, $x1, $y1, 65)
If $search2 = 1 Then

$search1 = _ImageSearch("goodknife.png", 1, $x2, $y2, 65)
$search3 = _ImageSearch("goodknife2.png", 1, $x2, $y2, 65)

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