#include <ImageSearch2015.au3>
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

Global $Wait = False
Global $aTimes[5] = [1.1, 1, 1.12, 1.14, 1.15]
Global $Counter = False
AdlibRegister("Buff1", 100000)
AdlibRegister("Buff2", 100000)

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
   $Rand = Random(0, 4, 1)

If $Rand = 1 Then
	Sleep(Random($min, $max) * 10000)
EndIf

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

Func Terminate()
    Exit 0

EndFunc

while(1)

if ($Wait == False) Then

$min = 1
$max = 1.2
$Counter += 1
Send("{x down}")
Sleep(Random($min, $max) * 100)
MouseClick("left")
Sleep(Random($min, $max) * 100)
Send("{x up}")
Sleep(Random($min, $max) * 100)

Send("{ALTDOWN}")
Sleep(Random($min, $max) * 100)


if ($Counter == 15) Then
$Counter = 0
   For $i = 8 To 1 Step -1
$search = _ImageSearch("gem.png", 1, $x1, $y1, 110)

If $search = 1 Then

MouseClick("left", $x1, $y1)
Sleep(Random($min, $max) * 500)
EndIf

$search = _ImageSearch("nails.png", 1, $x1, $y1, 120)

If $search = 1 Then

MouseClick("left", $x1, $y1)
Sleep(Random($min, $max) * 500)
EndIf

Next

Send("{ALTUP}")

$search = _ImageSearch("claimnow.png", 1, $x1, $y1, 100)

If $search = 1 Then
MouseClick("left", $x1, $y1)
EndIf

MouseMove(@DesktopWidth / 1.8, @DesktopHeight / 1.8, 120)

EndIf

#CS $search = _ImageSearch("bluegem.png", 1, $x1, $y1, 100)
###
### If $search = 1 Then
### MouseClick("left", $x1, $y1)
### Sleep(Random($min, $max) * 200)
### Send("{ALTUP}")
###
### EndIf
 #CE

Sleep(Random($min, $max) * 100)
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