#include <ImageSearch2015.au3>
#include <Misc.au3>
WinActivate("Impact")
#include <AutoItConstants.au3>
Local $hDLL = DllOpen("user32.dll")

#RequireAdmin

HotKeySet("{NUMPAD7}", "Terminate")
HotKeySet("{NUMPAD8}", "TogglePause")
DllCall("user32.dll", "bool", "SetProcessDPIAware")

Global $g_bPaused = False

global $y1 = 0, $x1 = 0
global $y2 = 0, $x2 = 0

Global $LoopMap
Global $LoopPickup = 1
Global $sign = 1
Global $secondq = 1

Global $leftatk   = 1656 - 100
Global $topatk    = 47 - 100
Global $rightatk  = 1656 + 100
Global $bottomatk = 47 + 100

Global $leftmonlabel   = 0
Global $topmonlabel    = 0
Global $rightmonlabel  = 74 + 200
Global $bottommonlabel = 34 + 200

Global $left   = 1000 - 800
Global $top    = 600 - 800
Global $right  = 1000 + 800
Global $bottom = 600 + 800

Global $coinColor = 0xF3C61F;
Global $prayerPotColor = 0x45D2A1;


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

$min = 1
$max = 3


Local $aCoord = PixelSearch($left, $top, $right, $bottom, $coinColor, 2)
If Not @error Then
    MouseClick("left", $aCoord[0], $aCoord[1])
EndIf

Sleep(Random($min, $max) * 1500)


;~ $search = _ImageSearchArea("attacking.png", 1, $leftatk, $topatk, $rightatk, $bottomatk, $x1, $y1, 80)

;~ if $search <> 1 Then

;~ $x2 = Random(0, @DesktopWidth)
;~ $y2 = Random(0, @DesktopHeight)

;~    MouseMove($x2, $y2)
;~ Sleep(Random($min, $max) * 200)
;~ $search = _ImageSearchArea("monster12.png", 1, $leftmonlabel, $topmonlabel, $rightmonlabel, $bottommonlabel, $x1, $y1, 80)

;~ If $search = 1 Then
;~ 	Sleep(Random($min, $max) * 200)
;~    MouseClick("left", $x1, $y1)
;~ EndIf

;~ Sleep(Random($min, $max) * 200)

;~ $x2 = Random(0, @DesktopWidth)
;~ $y2 = Random(0, @DesktopHeight)

;~    MouseMove($x2, $y2)
;~ Sleep(Random($min, $max) * 200)

;~    For $i = 5 To 1 Step -1

;~ $search = _ImageSearchArea("coins.png", 1, $leftmonlabel, $topmonlabel, $rightmonlabel, $bottommonlabel, $x1, $y1, 80)

;~ If $search = 1 Then
;~ 	Sleep(Random($min, $max) * 200)
;~    MouseClick("left", $x1, $y1)

;~    Sleep(Random($min, $max) * 1000)

;~ EndIf

;~    Sleep(Random($min, $max) * 100)

;~ Next

;~ EndIf

;~ Sleep(Random($min, $max) * 1000)

WEnd

