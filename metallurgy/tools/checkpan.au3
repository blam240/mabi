#include "_ImageSearch.au3"
#include "_ImageSearch_Debug.au3"
#include <Misc.au3>
#RequireAdmin
WinActivate("Mabinogi")

CheckPan()

Func CheckPan()

	Sleep(1000)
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