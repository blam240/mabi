#include <ImageSearch2015.au3>
#include <Misc.au3>
WinActivate("Mabinogi")
#include <AutoItConstants.au3>
Local $hDLL = DllOpen("user32.dll")

#RequireAdmin

HotKeySet("{NUMPAD7}", "Terminate")
HotKeySet("{`}", "TogglePause")

Local $iPID = ShellExecute('C:\Users\Vung\Documents\scriptsauto\metallurgy\tab.au3')

Global $g_bPaused = False

global $y1 = 0, $x1 = 0
global $y2 = 0, $x2 = 0

Global $LoopMap
Global $LoopPickup = 1
Global $sign = 1
Global $secondq = 1

Func TogglePause()
    $g_bPaused = Not $g_bPaused
    While $g_bPaused
        Sleep(100)
        ToolTip('Script is "Paused"', 0, 0)
    WEnd
    ToolTip("")
EndFunc   ;==>TogglePause

Func Terminate()
   ProcessClose($iPID)
    Exit 0

EndFunc

Global $Count = 0
Global $spell = 0

while(1)
   $min = 1
$max = 1.1

   If _IsPressed("6D", $hDLL) Then
$spell = 1
EndIf

   If _IsPressed("6B", $hDLL) Then
$spell = 2
EndIf

If _IsPressed("67", $hDLL) Then
Terminate()
EndIf

   If _IsPressed("63", $hDLL) Then
       $g_bPaused = Not $g_bPaused
	  While $g_bPaused
		         Sleep(100)
	           ToolTip('Script is "Paused"', 0, 0)
			      If _IsPressed("66", $hDLL) Then
					 $g_bPaused = Not $g_bPaused
					 EndIf
				  WEnd
				  					 		  ToolTip("")
   EndIf


;~ 	  If _IsPressed("46", $hDLL) AND $g_bPaused = false Then
;~ 			Send("{2}")
;~ 			$Count += 1
;~ 			If $Count = 2 Then
;~ 			   $Count = 0
;~ 			   Sleep(Random($min, $max) * 300)
;~ 				  		 Send("{esc}")
;~ 					  EndIf
;~ 					  If $Count = 1 Then
;~ 					  			   Sleep(Random($min, $max) * 2000)
;~ 								   EndIf
;~ 		EndIf

	  If _IsPressed("34", $hDLL) AND $g_bPaused = false Then
		 		 Sleep(Random($min, $max) * 1000)
				  		 Send("{esc 3}")
				 		 		 Sleep(Random($min, $max) * 750)
		 		 		 Send("{5}")
		EndIf

If _IsPressed("56", $hDLL)  AND $g_bPaused = false Then
	  		 Sleep(Random($min, $max) * 300)
		 		 Send("{0}")

	  EndIf

	  If _IsPressed("46", $hDLL) AND $g_bPaused = false AND $spell = 1 Then
;~ $secondq += 1

	 Sleep(Random($min, $max) * 300)
	 $g_bPaused = true
		 		 Send("{2}")

;~ 		 If $secondq >= 3 Then
;~ 		 $secondq = 0
;~  		 Send("{TAB}")
;~ 	  EndIf

;~ 		 Sleep(Random($min, $max) * 750)
;~ 		 		 Send("{q}")
;~ 				    For $i = 2 To 1 Step -1


;~ 					    		send ("{tab}")
								  		 Sleep(Random($min, $max) * 1250)
;~ 										 										 	  		 Send("{tab}")
													 Sleep(Random($min, $max) * 200)
						 	  		 Send("{2}")
										 	  		 Sleep(Random($min, $max) * 300)


															   		 Send("{esc}")

$g_bPaused = false




;~ 				 Next
EndIf

	  If _IsPressed("46", $hDLL) AND $g_bPaused = false AND $spell = 2 Then
;~ $secondq += 1
	 Sleep(Random($min, $max) * 200)
	 $g_bPaused = true
		 		 Send("{1}")
		 Sleep(Random($min, $max) * 1250)
;~ 		 If $secondq >= 3 Then
;~ 		 $secondq = 0
;~  		 Send("{TAB}")
;~ 	  EndIf

;~ 		 Sleep(Random($min, $max) * 750)
;~ 		 		 Send("{q}")
;~ 				    For $i = 2 To 1 Step -1
;~ 					    		send ("{tab}")
;~ 				 		 Sleep(Random($min, $max) * 1100)

;~ 		 		 	  		 Send("{1}")
;~ 				 	 Sleep(Random($min, $max) * 250)
;~ 	 		 Send("{LCTRL down}")

;~ 								 	 		 Sleep(Random($min, $max) * 100)
 	 Send("{tab}")
	 Sleep(Random($min, $max) * 200)

											 	 Send("{1}")

																			 												  		 Sleep(Random($min, $max) * 300)
															 		  		 Send("{esc}")

$g_bPaused = false


;~ 											MouseClick("left")

											  	  		 Send("{esc}")
;~ 											   Sleep(Random($min, $max) * 300)
;~ 											   	 Send("{LCTRL up}")

;~ 			send ("{ctrlup}")

;~ 				 Next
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