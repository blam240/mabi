#include "_ImageSearch.au3"
#include "_ImageSearch_Debug.au3"
#include <Misc.au3>
#RequireAdmin
WinActivate("Mabinogi")


HotKeySet("{ESC}", "Terminate")
HotKeySet("-", "checkForImage")

global $y1 = 0, $x1 = 0
global $y2 = 0, $x2 = 0
global $y3 = 0, $x3 = 0
global $siteY = 0, $siteX = 0

Global $LoopMap = 7
Global $LoopPickup = 0
Global $sign = -1
Global $siteFound = 0
Global $skillCount = 0

while(1)

	Send("{alt up}")

	$LoopPickup += 1
	if $LoopPickup == 6 Then
		CheckPan()
		Sleep(1500)
		Location()
	 EndIf
   SpinCamera()

   Sleep(50)
   Send("{alt down}")
   Sleep(150)

   $siteFound = _ImageSearch("oresite.png", 70)
	while($siteFound[0] = 1)
		If $siteFound[0] = 1 Then
		   If $siteFound[2] < 58 Then
			  $siteFound[2] = 70
			  EndIf
			Send("{alt up}")
			Sleep(300)
			Send("{f1}")
			Sleep(3000)
			MouseClick("left", $siteFound[1], $siteFound[2])
			sleep(12000)
		EndIf
		Send("{alt down}")
		$oreFound = _ImageSearch("ore.bmp", 100)
		$orecount = 0
		while($oreFound[0] = 1)
			$orecount += 1
			IF $orecount >= 5 Then
				ExitLoop 1
			EndIf
			MouseClick("left", $oreFound[1], $oreFound[2], 15)
			Sleep(500)
			$oreFound = _ImageSearch("ore.bmp", 100)
		WEnd

		$gemFound = _ImageSearch("jasper.png", 100)
		If $gemFound[0] = 1 Then
			MouseClick("left", $gemFound[1], $gemFound[2], 15)
			Sleep(250)
		EndIf

		$gemFound = _ImageSearch("sapphire.png", 100)
		If $gemFound[0] = 1 Then
			MouseClick("left", $gemFound[1], $gemFound[2], 15)
			Sleep(250)
		EndIf

		$gemFound = _ImageSearch("aquamarine.png", 100)
		If $gemFound[0] = 1 Then
			MouseClick("left", $gemFound[1], $gemFound[2], 15)
			Sleep(250)
		EndIf

		$gemFound = _ImageSearch("ruby.png", 100)
		If $gemFound[0] = 1 Then
			MouseClick("left", $gemFound[1], $gemFound[2], 15)
			Sleep(250)
		EndIf

		$gemFound = _ImageSearch("diamond.png", 100)
		If $gemFound[0] = 1 Then
			MouseClick("left", $gemFound[1], $gemFound[2], 15)
			Sleep(250)
		EndIf

		Send("{alt up}")
		Sleep(50)
		Send("{esc}")

		$skillCount += 1
		If $skillCount = 5 Then
		   CheckPan()
		   $skillCount = 0
		EndIf
		Sleep(50)
		SpinCamera()
		Sleep(200)
		Send("{alt down}")
		$siteFound = _ImageSearch("oresite.png", 70)
		$LoopPickup = 0
	WEnd

WEnd

Func SpinCamera()
   Send("{alt up}")
   MouseMove(@DesktopWidth / 2, (@DesktopHeight / 2) + 75, 120)
   sleep(200)
   MouseDown("right")
   $pos = MouseGetPos()
   MouseMove($pos[0] + Random(-400, 400), $pos[1], 120)
   sleep(500)
   MouseUp("right")
EndFunc


Func CheckPan()

	Sleep(1000)

	$x1 = 0
	$y1 = 0

	$x2 = 0
	$y2 = 0

	Send("{ALTUP}")

	Sleep(200)

	$invStatus = _ImageSearch("invopen.png", 70)
	If $invStatus[0] = 0 Then
		Send("{i}")
	EndIf

	Sleep(500)

	$deadPan = _ImageSearch("deadpan.png", 70)
	If $deadPan[0] = 1 Then
		$goodPan = _ImageSearch("goodpan.png", 70)
		If $goodPan[0] = 1 Then
			Sleep(500)
			MouseClick("left", $goodPan[1], $goodPan[2])
			Sleep(500)
			MouseClick("left", $deadPan[1], $deadPan[2])
			Sleep(500)
			MouseClick("left", $goodPan[1], $goodPan[2])
			Sleep(500)
		EndIf
	Else
		Send("{tab}")
		Sleep(500)
		$deadPan = _ImageSearch("deadpan.png", 70)
		If $deadPan[0] = 1 Then
			$goodPan = _ImageSearch("goodpan.png", 70)
			If $goodPan[0] = 1 Then
				Sleep(500)
				MouseClick("left", $goodPan[1], $goodPan[2])
				Sleep(500)
				MouseClick("left", $deadPan[1], $deadPan[2])
				Sleep(500)
				MouseClick("left", $goodPan[1], $goodPan[2])
				Sleep(500)
			EndIf
		EndIf
	EndIf

	Sleep(200)
	Send("{i}")
	Sleep(200)
	Send("{esc}")


EndFunc   ;==>CheckPan

Func Location()

	sleep(300)

	$LoopMap = $LoopMap + $sign

	If $LoopMap == 1 Then
		GoMap()
		$sign = 1 ;
		$location = _ImageSearch("location1.png", 85)
		If $location[0] = 1 Then
			MouseMove($location[1], $location[2], 10)
			sleep(300)
			MouseClick("left", $location[1], $location[2])
		Endif

		Sleep(300)

	ElseIf $LoopMap == 2 Then
		GoMap()
		$location = _ImageSearch("location2.png", 85)
		If $location[0] = 1 Then
			MouseMove($location[1], $location[2], 10)
			sleep(300)
			MouseClick("left", $location[1], $location[2])
		Endif


		Sleep(300)

	ElseIf $LoopMap == 3 Then
		GoMap()
		$location = _ImageSearch("location3.png", 85)
		If $location[0] = 1 Then
			MouseMove($location[1], $location[2], 10)
			sleep(300)
			MouseClick("left", $location[1], $location[2])
		Endif

		Sleep(300)

	ElseIf $LoopMap == 4 Then
		GoMap()
		$location = _ImageSearch("location4.png", 85)
		If $location[0] = 1 Then
			MouseMove($location[1], $location[2], 10)
			sleep(300)
			MouseClick("left", $location[1], $location[2])
		Endif

		Sleep(300)

	ElseIf $LoopMap == 5 Then
		GoMap()
		$location = _ImageSearch("location5.png", 85)
		If $location[0] = 1 Then
			MouseMove($location[1], $location[2], 10)
			sleep(300)
			MouseClick("left", $location[1], $location[2])
		Endif

		Sleep(300)

	ElseIf $LoopMap == 6 Then
		GoMap()
		$sign = -1
		$location = _ImageSearch("location6.png", 85)
		If $location[0] = 1 Then
			MouseMove($location[1], $location[2], 10)
			sleep(300)
			MouseClick("left", $location[1], $location[2])
		Endif

	EndIf

	Sleep(300)

	Sleep(18000)
	$LoopPickup = 1

EndFunc   ;==>Location

Func GoMap()
	MouseMove(@DesktopWidth / 2, (@DesktopHeight / 2) + 75, 120)
	MouseMove(@DesktopWidth - 200, 120, 120)
EndFunc   ;==>GoMap

Func Terminate()
	Exit 0
EndFunc   ;==>Terminate
