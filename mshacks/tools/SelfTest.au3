; =====================================================================================
;  SelfTest.au3 - verifies the vision layer against the live client
;
;  In-game (character visible, minimap open), run it and read logs\selftest.log:
;  it reports the client rect, the gauge readings, the player dot and every mob dot.
; =====================================================================================
#RequireAdmin
#include "..\src\MSLib.au3"

Func Main()
    MS_Init()
    If Not MS_FindGame() Then
        MS_Log("SELFTEST FAIL: game window not found")
        MS_Shutdown()
        Exit 1
    EndIf
    MS_RefreshClientRect()
    MS_Log(StringFormat("SELFTEST client: %dx%d @ %d,%d", $g_iWinW, $g_iWinH, $g_iWinX, $g_iWinY))

    Local $bHud = MS_VerifyHud()
    MS_Log("SELFTEST verify HUD: " & $bHud)
    If Not $bHud Then
        Local $r = MS_AutoDetectHud()
        MS_Log("SELFTEST auto-detect HUD: " & $r & "  err=" & @error)
        If $r Then MS_SaveHudConfig()
    EndIf

    Local $bMm = MS_VerifyMinimap()
    MS_Log(StringFormat("SELFTEST minimap cfg: %d,%d %dx%d  marker=%s", $g_iMmX, $g_iMmY, $g_iMmW, $g_iMmH, $bMm))
    If Not $bMm Then
        If MS_RedetectMinimap() Then
            MS_Log(StringFormat("SELFTEST minimap detected: %d,%d %dx%d  marker=True", $g_iMmX, $g_iMmY, $g_iMmW, $g_iMmH))
        Else
            MS_Log("SELFTEST minimap auto-detect failed: err=" & @error)
        EndIf
    EndIf
    MS_Log(StringFormat("SELFTEST gauges: HP %d..%d  MP %d..%d  EXP %d..%d  y=%d", _
            $g_iHpX1, $g_iHpX2, $g_iMpX1, $g_iMpX2, $g_iExpX1, $g_iExpX2, $g_iBarY))

    For $i = 1 To 4
        MS_ReadVitals()
        MS_ReadMinimap()
        Local $s = StringFormat("SELFTEST #%d  HP %s%%  MP %s%%  EXP %s%%  player %d,%d  mobs %d :", _
                $i, ($g_iHp < 0 ? "-" : $g_iHp), ($g_iMp < 0 ? "-" : $g_iMp), ($g_iExp < 0 ? "-" : $g_iExp), _
                $g_iPlayerX, $g_iPlayerY, $g_iMobCount)
        For $j = 0 To $g_iMobCount - 1
            $s &= " (" & $g_aMobs[$j][0] & "," & $g_aMobs[$j][1] & ")"
        Next
        MS_Log($s)
        Sleep(350)
    Next

    Local $aBlob = MS_FindBlueBlob(Int($g_iWinH * 0.54), Int($g_iWinH * 0.86))
    If IsArray($aBlob) Then
        MS_Log(StringFormat("SELFTEST player blob: %d,%d", $aBlob[0], $aBlob[1]))
    Else
        MS_Log("SELFTEST player blob: not found")
    EndIf
    Local $nScreen = MS_FindMobsOnScreen()
    MS_Log("SELFTEST screen monster hits: " & $nScreen)

    If Not FileExists($g_sCaptureDir) Then DirCreate($g_sCaptureDir)
    Local $sFrame = $g_sCaptureDir & "\frame-selftest.png"
    _ImageSearch_ScreenCapture_SaveImage($sFrame, $g_iWinX, $g_iWinY, $g_iWinX + $g_iWinW, $g_iWinY + $g_iWinH, 0)
    Local $sFile = $g_sCaptureDir & "\selftest-" & @HOUR & @MIN & @SEC & ".png"
    Local $b = _ImageSearch_ScreenCapture_SaveImage($sFile, $g_iWinX, $g_iWinY, $g_iWinX + $g_iWinW, $g_iWinY + $g_iWinH, 0)
    MS_Log("SELFTEST screenshot " & $b & " -> " & $sFile & "  (frame: " & $sFrame & ")")

    ToolTip("SELFTEST done - see logs\", $g_iWinX + 10, $g_iWinY + 10, "MSHack", 1, 3)
    Sleep(2500)
    ToolTip("")
    MS_Shutdown()
EndFunc

Main()
