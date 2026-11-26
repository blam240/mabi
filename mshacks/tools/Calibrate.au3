; =====================================================================================
;  Calibrate.au3 - live vision calibration for the MapleStory client
;
;  Start the game, be in-game (character visible), then run this and keep the game
;  window active. The tooltip follows the mouse and shows client coordinates.
;
;  Ctrl+Alt+3  auto-detect HP/MP/EXP gauges and save them to config\tutorial.ini
;  Ctrl+Alt+8  auto-detect the minimap panel and save it
;  Ctrl+Alt+4  mark the minimap TOP-LEFT corner (put the cursor there first)
;  Ctrl+Alt+5  mark the minimap BOTTOM-RIGHT corner
;  Ctrl+Alt+2  save a 160x48 template around the cursor  (buttons: OK, revive)
;  Ctrl+Alt+6  save a 24x24 template around the cursor   (small icons)
;  Ctrl+Alt+7  save a 64x64 MONSTER sprite around the cursor (registers it in
;              [Vision] MobTemplates; capture 2-3 different animation frames)
;  Ctrl+Alt+9  save the PLAYER core (hover your own character) - gives the bot the
;              character's real screen position instead of assuming the centre
;  Ctrl+Alt+1  save a full client screenshot to captures\
;  Ctrl+Alt+0  print the current HUD / minimap readings to logs\
;  Ctrl+Alt+Q  quit
; =====================================================================================
#RequireAdmin
#include <Misc.au3>
#include "..\src\MSLib.au3"
#include "..\src\MapData.au3"

Global $g_bDone = False
Global $g_iMarkX = -1, $g_iMarkY = -1
Global $g_sStatus = "ready"
Global $g_tVitals = TimerInit()

HotKeySet("^!q", "OnQuit")
HotKeySet("^!1", "OnShot")
HotKeySet("^!2", "OnTemplateBig")
HotKeySet("^!6", "OnTemplateSmall")
HotKeySet("^!3", "OnDetectHud")
HotKeySet("^!4", "OnMarkTopLeft")
HotKeySet("^!5", "OnMarkBottomRight")
HotKeySet("^!7", "OnMobTemplate")
HotKeySet("^!8", "OnAutoMinimap")
HotKeySet("^!9", "OnPlayerCore")
HotKeySet("^!0", "OnReadNow")

Func OnQuit()
    $g_bDone = True
EndFunc

Func OnShot()
    Local $sFile = $g_sCaptureDir & "\client-" & @YEAR & @MON & @MDAY & "-" & @HOUR & @MIN & @SEC & ".png"
    If _ImageSearch_ScreenCapture_SaveImage($sFile, $g_iWinX, $g_iWinY, $g_iWinX + $g_iWinW, $g_iWinY + $g_iWinH, 0) Then
        $g_sStatus = "screenshot: " & $sFile
        MS_Log($g_sStatus)
    Else
        $g_sStatus = "screenshot failed"
    EndIf
EndFunc

Func SaveTemplate($iW, $iH)
    Local $aM = MouseGetPos()
    Local $iCx = $aM[0] - $g_iWinX
    Local $iCy = $aM[1] - $g_iWinY
    Local $sName = InputBox("Template name", "File name (no extension)." & @CRLF & "Saved to templates\.", "ui_ok")
    If @error Or $sName = "" Then
        $g_sStatus = "template cancelled"
        Return
    EndIf
    $sName = StringRegExpReplace($sName, '[\\/:*?"<>|]', "_")
    If Not FileExists($g_sAppDir & "\templates") Then DirCreate($g_sAppDir & "\templates")
    Local $sFile = $g_sAppDir & "\templates\" & $sName & ".png"
    Local $x1 = $g_iWinX + $iCx - Int($iW / 2)
    Local $y1 = $g_iWinY + $iCy - Int($iH / 2)
    If _ImageSearch_ScreenCapture_SaveImage($sFile, $x1, $y1, $x1 + $iW, $y1 + $iH, 0) Then
        $g_sStatus = "template saved: " & $sFile
        MS_Log($g_sStatus)
    Else
        $g_sStatus = "template capture failed"
    EndIf
EndFunc

Func OnTemplateBig()
    SaveTemplate(160, 48)
EndFunc

Func OnTemplateSmall()
    SaveTemplate(24, 24)
EndFunc

; Capture a monster sprite (64x64 around the cursor) and register it in
; [Vision] MobTemplates so the bot can find monsters on the playfield.
Func OnMobTemplate()
    Local $aM = MouseGetPos()
    Local $iCx = $aM[0] - $g_iWinX
    Local $iCy = $aM[1] - $g_iWinY
    If $iCx < 0 Or $iCy < 0 Or $iCx > $g_iWinW Or $iCy > $g_iWinH Then
        $g_sStatus = "hover the game window over a monster first"
        Return
    EndIf

    Local $iW = 64, $iH = 64
    If Not FileExists($g_sAppDir & "\templates") Then DirCreate($g_sAppDir & "\templates")
    Local $sName = "mob_" & @HOUR & @MIN & @SEC
    Local $sRel = "templates\" & $sName & ".png"
    Local $sFile = $g_sAppDir & "\" & $sRel
    Local $x1 = $g_iWinX + $iCx - Int($iW / 2)
    Local $y1 = $g_iWinY + $iCy - Int($iH / 2)

    If Not _ImageSearch_ScreenCapture_SaveImage($sFile, $x1, $y1, $x1 + $iW, $y1 + $iH, 0) Then
        $g_sStatus = "mob template capture failed"
        Return
    EndIf

    Local $sCur = IniRead($g_sConfigPath, "Vision", "MobTemplates", "")

    ; The image search cannot ignore transparency, so a 64x64 square with grass
    ; and sky in it only matches at the exact spot it was taken from. Register
    ; the central 16x16 patch instead: hovering the monster puts its body there.
    Local $sCoreRel = "templates\" & $sName & "_core.png"
    Local $sCore = $g_sAppDir & "\" & $sCoreRel
    If Not CropCenter($sFile, $sCore, 16) Then $sCoreRel = $sRel

    If $sCur = "" Then
        IniWrite($g_sConfigPath, "Vision", "MobTemplates", $sCoreRel)
    ElseIf StringInStr($sCur, $sCoreRel) = 0 Then
        IniWrite($g_sConfigPath, "Vision", "MobTemplates", $sCur & "|" & $sCoreRel)
    EndIf

    $g_sStatus = "monster template saved: " & $sName & "_core (registered)"
    MS_Log($g_sStatus)
EndFunc

; Cuts the central $iSize x $iSize square out of a capture.
Func CropCenter($sIn, $sOut, $iSize)
    _GDIPlus_Startup()
    Local $h = _GDIPlus_ImageLoadFromFile($sIn)
    If Not $h Then
        _GDIPlus_Shutdown()
        Return False
    EndIf
    Local $iW = _GDIPlus_ImageGetWidth($h), $iH = _GDIPlus_ImageGetHeight($h)
    If $iW < $iSize Or $iH < $iSize Then
        _GDIPlus_BitmapDispose($h)
        _GDIPlus_Shutdown()
        Return False
    EndIf
    Local $c = _GDIPlus_BitmapCloneArea($h, Int(($iW - $iSize) / 2), Int(($iH - $iSize) / 2), $iSize, $iSize, $GDIP_PXF32ARGB)
    Local $bOk = False
    If $c Then
        $bOk = _GDIPlus_ImageSaveToFile($c, $sOut)
        _GDIPlus_BitmapDispose($c)
    EndIf
    _GDIPlus_BitmapDispose($h)
    _GDIPlus_Shutdown()
    Return $bOk
EndFunc

; Captures the player's own sprite so the bot knows where the character is on
; screen (the camera is not always centred - it clamps at map edges).
Func OnPlayerCore()
    Local $aM = MouseGetPos()
    Local $iCx = $aM[0] - $g_iWinX
    Local $iCy = $aM[1] - $g_iWinY
    If $iCx < 0 Or $iCy < 0 Or $iCx > $g_iWinW Or $iCy > $g_iWinH Then
        $g_sStatus = "hover the game window over your character first"
        Return
    EndIf

    Local $iW = 56, $iH = 56
    If Not FileExists($g_sAppDir & "\templates") Then DirCreate($g_sAppDir & "\templates")
    Local $sTmp = $g_sCaptureDir & "\player-tmp.png"
    Local $sOut = $g_sAppDir & "\templates\player_core.png"
    ; The character body sits directly above its name tag, so the crop is taken
    ; from above the cursor: hover the NAME, the body is captured.
    Local $x1 = $g_iWinX + $iCx - Int($iW / 2)
    Local $y1 = $g_iWinY + $iCy - $iH - 8

    If Not _ImageSearch_ScreenCapture_SaveImage($sTmp, $x1, $y1, $x1 + $iW, $y1 + $iH, 0) Then
        $g_sStatus = "player capture failed"
        Return
    EndIf
    FileDelete($sOut)
    If Not MD_MakeOpaqueCore($sTmp, $sOut) Then
        $g_sStatus = "could not find a solid part - hover exactly on your name tag"
        Return
    EndIf

    IniWrite($g_sConfigPath, "Vision", "PlayerCore", "templates\player_core.png")
    $g_sStatus = "player core saved - restart the bot (Start) to use it"
    MS_Log($g_sStatus)
EndFunc

Func OnDetectHud()
    If MS_RefreshClientRect() And MS_AutoDetectHud() Then
        MS_SaveHudConfig()
        $g_sStatus = StringFormat("HUD saved: HP %d..%d  MP %d..%d  EXP %d..%d  y=%d", _
                $g_iHpX1, $g_iHpX2, $g_iMpX1, $g_iMpX2, $g_iExpX1, $g_iExpX2, $g_iBarY)
        MS_Log($g_sStatus)
    Else
        $g_sStatus = "HUD auto-detect failed (be in-game, gauges visible)"
        MS_Log($g_sStatus)
    EndIf
EndFunc

Func OnMarkTopLeft()
    Local $aM = MouseGetPos()
    $g_iMarkX = $aM[0] - $g_iWinX
    $g_iMarkY = $aM[1] - $g_iWinY
    $g_sStatus = "minimap top-left marked at " & $g_iMarkX & "," & $g_iMarkY
    MS_Log($g_sStatus)
EndFunc

; Finds the minimap panel by its frame and saves the rect - no manual marking.
Func OnAutoMinimap()
    If Not MS_RefreshClientRect() Then
        $g_sStatus = "cannot read the client rectangle"
        Return
    EndIf
    If MS_RedetectMinimap() Then
        $g_sStatus = StringFormat("minimap auto-detected: %d,%d %dx%d", $g_iMmX, $g_iMmY, $g_iMmW, $g_iMmH)
        MS_Log($g_sStatus)
    Else
        $g_sStatus = "minimap auto-detect failed (error " & @error & ") - mark it with Ctrl+Alt+4/5"
        MS_Log($g_sStatus)
    EndIf
EndFunc

Func OnMarkBottomRight()
    If $g_iMarkX < 0 Then
        $g_sStatus = "mark the top-left corner first (Ctrl+Alt+4)"
        Return
    EndIf
    Local $aM = MouseGetPos()
    Local $iCx = $aM[0] - $g_iWinX
    Local $iCy = $aM[1] - $g_iWinY
    $g_iMmX = $g_iMarkX
    $g_iMmY = $g_iMarkY
    $g_iMmW = $iCx - $g_iMarkX
    $g_iMmH = $iCy - $g_iMarkY
    If $g_iMmW < 30 Or $g_iMmH < 20 Then
        $g_sStatus = "minimap too small - mark again"
        Return
    EndIf
    MS_SaveMinimapConfig()
    $g_sStatus = StringFormat("minimap saved: %d,%d %dx%d", $g_iMmX, $g_iMmY, $g_iMmW, $g_iMmH)
    MS_Log($g_sStatus)
EndFunc

Func OnReadNow()
    MS_RefreshClientRect()
    MS_ReadVitals()
    MS_ReadMinimap()
    $g_sStatus = StringFormat("READ  HP %s MP %s EXP %s | player %d,%d | mobs %d", _
            ($g_iHp < 0 ? "-" : $g_iHp), ($g_iMp < 0 ? "-" : $g_iMp), ($g_iExp < 0 ? "-" : $g_iExp), _
            $g_iPlayerX, $g_iPlayerY, $g_iMobCount)
    MS_Log($g_sStatus)
EndFunc

Func Main()
    MS_Init()
    If Not MS_FindGame() Then
        MsgBox(0, "Calibrate", "MapleStory is not running.")
        MS_Shutdown()
        Exit 1
    EndIf
    MS_Log("calibrate started")

    While Not $g_bDone
        If Not WinExists($g_hGame) Then ExitLoop
        MS_RefreshClientRect()

        ; Live gauge readings (previously only updated by Ctrl+Alt+0, so the
        ; tooltip showed -1 until you pressed it).
        If TimerDiff($g_tVitals) > 700 Then
            $g_tVitals = TimerInit()
            MS_ReadVitals()
        EndIf

        Local $aM = MouseGetPos()
        Local $iCx = $aM[0] - $g_iWinX
        Local $iCy = $aM[1] - $g_iWinY
        Local $c = MS_ScreenPixel($aM[0], $aM[1])
        Local $sCol = "n/a"
        If $c >= 0 Then $sCol = StringUpper(Hex($c, 6))

        Local $sMm = StringFormat("%d,%d %dx%d", $g_iMmX, $g_iMmY, $g_iMmW, $g_iMmH)
        Local $sTxt = "MSHack calibrate" & @CRLF & _
                "client " & $g_iWinW & "x" & $g_iWinH & " @ " & $g_iWinX & "," & $g_iWinY & @CRLF & _
                "cursor " & $iCx & "," & $iCy & "   color #" & $sCol & @CRLF & _
                "minimap " & $sMm & @CRLF & _
                "HP " & $g_iHp & "%  MP " & $g_iMp & "%  EXP " & $g_iExp & "%  mobs " & $g_iMobCount & @CRLF & _
                "---" & @CRLF & _
                "Ctrl+Alt+3  detect + save gauges" & @CRLF & _
                "Ctrl+Alt+8  auto-detect minimap" & @CRLF & _
                "Ctrl+Alt+4/5  mark minimap TL / BR (manual)" & @CRLF & _
                "Ctrl+Alt+2/6  save 160x48 / 24x24 template" & @CRLF & _
                "Ctrl+Alt+7  save MONSTER sprite (64x64)" & @CRLF & _
                "Ctrl+Alt+9  save PLAYER core (hover your NAME tag)" & @CRLF & _
                "Ctrl+Alt+1  screenshot   Ctrl+Alt+0  read now" & @CRLF & _
                "Ctrl+Alt+Q  quit" & @CRLF & _
                ">>> " & $g_sStatus

        ToolTip($sTxt, $g_iWinX + $g_iWinW + 10, $g_iWinY, "MSHack calibrate", 1, 3)
        Sleep(70)
    WEnd

    ToolTip("")
    MS_Log("calibrate stopped")
    MS_Shutdown()
EndFunc

Main()
