#include <ImageSearch2015.au3>
#include <Misc.au3>
WinActivate("Mabinogi")

While(1)
$x1=0
$y1=0

$search2 = _ImageSearch("Fomori.bmp", 1, $x1, $y1, 100)
If $search2 = 1 Then
MouseClick("left",$x1, $y1, 30)
Sleep(2000)
EndIf


WEnd