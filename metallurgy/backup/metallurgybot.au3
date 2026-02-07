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

		$search = _ImageSearch("site1.png", 1, $x1, $y1, 70)
		If $search = 1 Then
			Send("{alt up}")
			Sleep(300)
			Send("{f1}")
			Sleep(3000)
			MouseClick("left", $x1, $y1)
			sleep(15000)
		EndIf

		Send("{alt down}")

		$search2 = _ImageSearch("ore.bmp", 1, $x2, $y2, 100)
		If $search2 = 1 Then
			MouseClick("left", $x2, $y2, 15)
		EndIf

		Sleep(1000)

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

		$search2 = _ImageSearch("jasper.png", 1, $x2, $y2, 100)
		If $search2 = 1 Then
			MouseClick("left", $x2, $y2, 15)
			Sleep(250)
		EndIf

		$search2 = _ImageSearch("sapphire.png", 1, $x2, $y2, 100)
		If $search2 = 1 Then
			MouseClick("left", $x2, $y2, 15)
			Sleep(250)
		EndIf

		$search2 = _ImageSearch("aquamarine.png", 1, $x2, $y2, 100)
		If $search2 = 1 Then
			MouseClick("left", $x2, $y2, 15)
			Sleep(250)
		EndIf

		$search2 = _ImageSearch("ruby.png", 1, $x2, $y2, 100)
		If $search2 = 1 Then
			MouseClick("left", $x2, $y2, 15)
			Sleep(250)
		EndIf

		$search2 = _ImageSearch("diamond.png", 1, $x2, $y2, 100)
		If $search2 = 1 Then
			MouseClick("left", $x2, $y2, 15)
			Sleep(250)
		EndIf

		Sleep(1000)

		MouseMove(@DesktopWidth / 2, (@DesktopHeight / 2) + 75, 120)

		sleep(200)

		MouseDown("right")
		$pos = MouseGetPos()
		MouseMove($pos[0] + Random(-400, 400), $pos[1], 120)

		sleep(500)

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

	Sleep(1000)

	$x1 = 0
	$y1 = 0

	$x2 = 0
	$y2 = 0

	Send("{ALTUP}")

	Sleep(200)

	$search2 = _ImageSearch("invopen.png", 1, $x1, $y1, 70)
	If $search2 = 0 Then
		Send("{i}")
	EndIf

	Sleep(500)

	$search2 = _ImageSearch("deadpan.png", 1, $x1, $y1, 70)
	If $search2 = 1 Then
		$search1 = _ImageSearch("goodpan.png", 1, $x2, $y2, 70)
		If $search1 = 1 Then
			Sleep(500)
			MouseClick("left", $x2, $y2)
			Sleep(500)
			MouseClick("left", $x1, $y1)
			Sleep(500)
			MouseClick("left", $x2, $y2)
			Sleep(500)
		EndIf
	Else
		Send("{tab}")
		Sleep(500)
		$search2 = _ImageSearch("deadpan.png", 1, $x1, $y1, 70)
		If $search2 = 1 Then
			$search1 = _ImageSearch("goodpan.png", 1, $x2, $y2, 70)
			If $search1 = 1 Then
				Sleep(500)
				MouseClick("left", $x2, $y2)
				Sleep(500)
				MouseClick("left", $x1, $y1)
				Sleep(500)
				MouseClick("left", $x2, $y2)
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
		$search2 = _ImageSearch("Location1.png", 1, $x1, $y1, 85)
		If $search2 = 1 Then
			MouseMove($x1, $y1, 10)
			sleep(300)
			MouseClick("left", $x1, $y1)
		Endif

		Sleep(300)

	ElseIf $LoopMap == 2 Then
		GoMap()
		$search2 = _ImageSearch("Location2.png", 1, $x1, $y1, 85)
		If $search2 = 1 Then
			MouseMove($x1, $y1, 10)
			sleep(300)
			MouseClick("left", $x1, $y1)
		Endif


		Sleep(300)

	ElseIf $LoopMap == 3 Then
		GoMap()
		$search2 = _ImageSearch("Location3.png", 1, $x1, $y1, 85)
		If $search2 = 1 Then
			MouseMove($x1, $y1, 10)
			sleep(300)
			MouseClick("left", $x1, $y1)
		Endif

		Sleep(300)

	ElseIf $LoopMap == 4 Then
		GoMap()
		$search2 = _ImageSearch("Location4.png", 1, $x1, $y1, 85)
		If $search2 = 1 Then
			MouseMove($x1, $y1, 10)
			sleep(300)
			MouseClick("left", $x1, $y1)
		Endif

		Sleep(300)

	ElseIf $LoopMap == 5 Then
		GoMap()
		$search2 = _ImageSearch("Location5.png", 1, $x1, $y1, 85)
		If $search2 = 1 Then
			MouseMove($x1, $y1, 10)
			sleep(300)
			MouseClick("left", $x1, $y1)
		Endif

		Sleep(300)

	ElseIf $LoopMap == 6 Then
		GoMap()
		$sign = -1
		$search2 = _ImageSearch("Location6.png", 1, $x1, $y1, 85)
		If $search2 = 1 Then
			MouseMove($x1, $y1, 10)
			sleep(300)
			MouseClick("left", $x1, $y1)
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
