#include <ImageSearch.au3>
#include <GUIConstants.au3>
#include <WindowsConstants.au3>
#include <EditConstants.au3>

HotKeySet("{ESC}", "Terminate")

WinActivate("Mabinogi")
WinActive("Mabinogi")

Global $x,$y
Global $xfeed = 1685, $yfeed = 125, $inputx,$inputy
;use mousepos for above, (1871,138) for knife, (1685,125) for sasha robe
Global $hungry		; Check hunger
Global $result
Global $i

$i = 0
$hungry = 0

Sleep(1000)

Do
	IsHungry()
Until $hungry = 1

While $hungry = 1
	TalkToEgo()

	Feed()
	Sleep(2000)
	BuyMoreFood()

	IsHungry()
	If $hungry = 0 Then
		Do
			IsHungry()
		Until $hungry = 1
	EndIf
WEnd

Func IsHungry()
    _ImageSearch("Ego.bmp",1,$x,$y,60)
    MouseMove($x,$y,1)
    Sleep(1000)
    $h = PixelSearch($x+100,$y+160,$x+400,$y+460,0xFF0000,15)
    If Not @error Then
        $hungry = 1
    Else
        $hungry = 0
        MouseMove($x,$y+100,1)
        Sleep(60000)
    EndIf
EndFunc

Func TalkToEgo()
	Send("{/}")
	Sleep(2000)
EndFunc

Func Feed()
	Local $tolerance = 60
	Local $array[5]
	$array[0] = "SpiritName.bmp"
	$array[1] = "Give.bmp"
	$array[2] = "Continue.bmp"
	$array[3] = "Feed.bmp"
	$array[4] = "Ok.bmp"
	$result = 0

	For $i = 0 To 1 Step 1
		Do
			$result = _ImageSearch($array[$i],1,$x,$y,$tolerance)
		Until $result = 1
		MouseMove($x,$y,50)
		Sleep(250)
		MouseClick("primary")
		MouseMove($x,$y-100)

		Next
		Sleep(250)
		MouseClick("primary")
				Sleep(1200)
		MouseClick("primary")
				Sleep(1200)
		MouseClick("primary")
						Sleep(600)
						MouseClick("primary")
				Sleep(600)
									MouseClick("primary")
													Sleep(500)
									MouseClick("primary")
						Sleep(250)
	 For $i = 3 To 4 Step 1
				Do
			$result = _ImageSearch($array[$i],1,$x,$y,$tolerance)
		Until $result = 1
		 		MouseMove($x,$y,50)
		Sleep(250)
		MouseClick("primary")
		MouseMove($x,$y-100)
		Next

	Sleep(2000)
	Send("{/}")
EndFunc

Func PopUp()
	GUICreate("Y-Feeder Beta", 328, 128, 202, 178)
	$inputx = GUICtrlCreateInput("", 184, 32, 25, 21, $ES_NUMBER)
	$inputy = GUICtrlCreateInput("", 184, 56, 25, 21, $ES_NUMBER)
	GUICtrlSetLimit(-1, 2)
	$Label1 = GUICtrlCreateLabel("X-coordinate", 120, 32, 64, 17)
	$Label2 = GUICtrlCreateLabel("Y-coordinate", 120, 56, 64, 17)
	$Label3 = GUICtrlCreateLabel("Select which box you want to buy from. The top left corner is (20,1) === bow underwear set in tir, (22,3) for  cooking knife in filia", 8, 8, 313, 17)
	$Button1 = GUICtrlCreateButton("Feed!", 128, 96, 75, 25, 0)
	GUISetState(@SW_SHOW)

	Do
		$msg = GUIGetMsg()

		If $msg = $button1 Then
			$xfeed = Number(GUICtrlRead($inputx))
			$yfeed = Number(GUICtrlRead($inputy))

			$msg = $GUI_EVENT_CLOSE
		EndIf
	Until $msg = $GUI_EVENT_CLOSE
	GUIDelete()

EndFunc

Func BuyMoreFood()
	Local $tolerance = 40
	Local $array[5]
	Local $count = 0
	$array[0] = "NPC"
	$array[1] = "Corner.bmp"
	$array[2] = "Shop.bmp"
	$array[3] = "Tab3.bmp" ; change this depending on where we are tab1 = tir | inn, tab2 = knife | filia, tab3 = sasha robe | filia
	$array[4] = "End.bmp"
	For $i=0 To 4 Step 1
		Do
			If $array[$i] = "NPC" Then
				Send("{CTRLDOWN}")
				Sleep(1000)
			Else
			$result = _ImageSearch($array[$i],1,$x,$y,$tolerance)
			$count = $count+1
			If $count = 100 Then
				Send("{w}")
				Exit 0
			EndIf
			EndIf
		Until $result = 1
		If $array[$i] = "Buy.bmp" Then
			Sleep(500)
			MouseClick("secondary",$x,$y,1)
		Else
			MouseClick("primary",$x,$y,1)
		EndIf
		If $array[$i] = "Tab3.bmp" Then
			MouseClick("primary",$x,$y,1)
			Sleep(1000)
			_ImageSearch("ShopCorner.bmp",0,$x,$y,$tolerance)
			Sleep(500)
			MouseMove($xfeed, $yfeed)
			Sleep(500)
			Send("{CTRLDOWN}")
			Sleep(1000)
			MouseClick("primary")
			Sleep(200)
			Send("{CTRLUP}")
			MouseMove($x,$y-20)
		EndIf
					If $array[$i] = "NPC" Then
				Send("{CTRLUP}")
			EndIf
			If $array[$i] = "Corner.bmp" Then
				Sleep(1000)
				MouseClick("primary", $x,$y,1)
			EndIf
			$count = 0
	Next
	Sleep(1000)
EndFunc

Func Terminate()
	Exit 0
EndFunc