#include <GUIConstants.au3>
GUICreate("Mouse Coord test", 400, 200)

$btnOK = GUICtrlCreateButton("OK", 230, 165, 160)
$xPos = GUICtrlCreateInput ( 0, 10, 15, 40, 20); creation of control for X pos (once)
$yPos = GUICtrlCreateInput ( 0, 50, 15, 40, 20); creation of control for Y pos (once)

GUISetState()

while 1

    $msg = GUIGetMsg()

    If $msg = $GUI_EVENT_CLOSE OR $msg = $btnOK Then ExitLoop;for close the window

    $pos = MouseGetPos()
    GUICtrlSetData($xPos, $pos[0]); set the data(xPos) to this input
    GUICtrlSetData($yPos, $pos[1]); set the data(yPos) to this input
    sleep(10)
Wend
Exit