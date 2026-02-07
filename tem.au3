#include <ImageSearch2015.au3>
#include <Misc.au3>
WinActivate("Mabinogi")

While(1)

$x1=0
$y1=0

Send ("{ALTDOWN}")
Sleep (200)
$search2 = _ImageSearch("Boar.bmp", 1, $x1, $y1, 150)
If $search2 = 1 Then
MouseClick("left",$x1, $y1, 30)
EndIf
Sleep (100)
Send("{CTRLDOWN}")
Sleep (100)
MouseClick("left")
Sleep (4000)
Send("{CTRLUP}")

$search2 = _ImageSearch("Fomor.bmp", 1, $x1, $y1, 100)
If $search2 = 1 Then
Sleep(1000)
MouseClick("left",$x1, $y1, 30)
EndIf

$search2 = _ImageSearch("Fomori.bmp", 1, $x1, $y1, 100)
If $search2 = 1 Then
Sleep(1000)
MouseClick("left",$x1, $y1, 30)
EndIf

Send ("{ALTUP}")
Sleep(200)

WEnd