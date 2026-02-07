#include "_ImageSearch.au3"
#include "_ImageSearch_Debug.au3"
#include <Misc.au3>
WinActivate("Mabinogi")
#RequireAdmin

global $y1 = 0, $x1 = 0
global $y2 = 0, $x2 = 0
global $y3 = 0, $x3 = 0
global $siteY = 0, $siteX = 0

Sleep(1000)
Location()


Func Location()
	  GoMap()
		$location = _ImageSearch("location1.png", 85)
		If $location[0] = 1 Then
			MouseMove($location[1], $location[2], 10)
		Endif
		$location = _ImageSearch("location2.png", 85)
		If $location[0] = 1 Then
			MouseMove($location[1], $location[2], 10)
		Endif
		$location = _ImageSearch("location3.png", 85)
		If $location[0] = 1 Then
			MouseMove($location[1], $location[2], 10)
		Endif
		$location = _ImageSearch("location4.png", 85)
		If $location[0] = 1 Then
			MouseMove($location[1], $location[2], 10)
		Endif
		$location = _ImageSearch("location5.png", 85)
		If $location[0] = 1 Then
			MouseMove($location[1], $location[2], 10)
		Endif
		$location = _ImageSearch("location6.png", 85)
		If $location[0] = 1 Then
			MouseMove($location[1], $location[2], 10)
		Endif
EndFunc   ;==>Location

Func GoMap()
	MouseMove(@DesktopWidth / 2, (@DesktopHeight / 2) + 75, 120)
	MouseMove(@DesktopWidth - 200, 120, 120)
EndFunc   ;==>GoMap
