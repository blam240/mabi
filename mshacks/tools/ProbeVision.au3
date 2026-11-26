; =====================================================================================
;  ProbeVision.au3 - vision probe (no admin, sends no input)
;
;  Captures the live client once (the game must be the visible window) and reports:
;    * the minimap rect, the auto-detected rect, the player marker and mob dots
;    * the blue-blob player estimate
;    * for every template and a range of tolerances: hits and positions
;
;      AutoIt3.exe tools\ProbeVision.au3 [frame.png]
;
;  With no frame argument it captures %LOCALAPPDATA%\MSHack\captures\probe-frame.png
;  from the live client; with a frame it tests that file instead.
; =====================================================================================
#include "..\src\MSLib.au3"
#include <File.au3>

Func Main()
    MS_Init()

    If $CmdLine[0] >= 2 Then
        MotionProbe($CmdLine[1], $CmdLine[2])
        MS_Shutdown()
        Exit 0
    EndIf

    Local $sFrame = ""
    If $CmdLine[0] >= 1 Then
        $sFrame = $CmdLine[1]
        If MS_FindGame() Then MS_RefreshClientRect()
    Else
        If Not MS_FindGame() Then
            MS_Log("PROBE FAIL: game window not found")
            MS_Shutdown()
            Exit 1
        EndIf
        MS_RefreshClientRect()
        If Not FileExists($g_sCaptureDir) Then DirCreate($g_sCaptureDir)
        $sFrame = $g_sCaptureDir & "\probe-frame.png"
        If Not _ImageSearch_ScreenCapture_SaveImage($sFrame, $g_iWinX, $g_iWinY, _
                $g_iWinX + $g_iWinW, $g_iWinY + $g_iWinH, 0) Then
            MS_Log("PROBE FAIL: capture failed - is the game the visible window?")
            MS_Shutdown()
            Exit 1
        EndIf
    EndIf

    MS_Log("PROBE frame: " & $sFrame)
    MS_Log("PROBE client: " & $g_iWinW & "x" & $g_iWinH & " @" & $g_iWinX & "," & $g_iWinY)

    If $CmdLine[0] >= 1 Then
        ; Offline: run the same detector and scan on the saved frame.
        _GDIPlus_Startup()
        Local $hImg = _GDIPlus_ImageLoadFromFile($sFrame)
        If $hImg Then
            Local $iW = _GDIPlus_ImageGetWidth($hImg), $iH = _GDIPlus_ImageGetHeight($hImg)
            Local $hBmp = _GDIPlus_BitmapCreateHBITMAPFromBitmap($hImg)
            _GDIPlus_BitmapDispose($hImg)
            If $hBmp Then
                Local $hOld = MS_BmpBegin($hBmp)
                Local $pc = MS_PixelFromBmp(89, 122)
                Local $pc2 = MS_PixelFromBmp(57, 117)
                MS_Log(StringFormat("PROBE pixels: 89,122=%d,%d,%d  57,117=%d,%d,%d", _
                        MS_ColorR($pc), MS_ColorG($pc), MS_ColorB($pc), _
                        MS_ColorR($pc2), MS_ColorG($pc2), MS_ColorB($pc2)))
                Local $r = MS_FindMinimapBmp($iW, $iH)
                MS_Log(StringFormat("PROBE minimap detected: %d (err %d) -> %d,%d %dx%d", $r, @error, $g_iMmX, $g_iMmY, $g_iMmW, $g_iMmH))
                If $r Then
                    MS_ScanMinimapBmp(0, 0)
                    Local $s = StringFormat("PROBE minimap read: player %d,%d  mobs %d :", $g_iPlayerX, $g_iPlayerY, $g_iMobCount)
                    For $i = 0 To $g_iMobCount - 1
                        $s &= " (" & $g_aMobs[$i][0] & "," & $g_aMobs[$i][1] & ")"
                    Next
                    MS_Log($s)
                    Local $sp = "PROBE portals: " & $g_iPortalCount
                    For $i = 0 To $g_iPortalCount - 1
                        $sp &= " (" & $g_aPortals[$i][0] & "," & $g_aPortals[$i][1] & ")"
                    Next
                    MS_Log($sp)
                EndIf
                MS_Log("PROBE rope hint: " & MS_FindRopeXBmp($iW, 150, $iH - 160))
                MS_BmpEnd($hOld, $hBmp)
            EndIf
        EndIf
        _GDIPlus_Shutdown()
    ElseIf $g_iWinW > 0 Then
        MS_Log(StringFormat("PROBE minimap cfg: %d,%d %dx%d", $g_iMmX, $g_iMmY, $g_iMmW, $g_iMmH))
        MS_Log("PROBE minimap marker: " & MS_VerifyMinimap())
        Local $d = MS_AutoDetectMinimap()
        MS_Log(StringFormat("PROBE minimap detected: %d (err %d) -> %d,%d %dx%d", $d, @error, $g_iMmX, $g_iMmY, $g_iMmW, $g_iMmH))

        MS_ReadMinimap()
        Local $s = StringFormat("PROBE minimap read: player %d,%d  mobs %d :", $g_iPlayerX, $g_iPlayerY, $g_iMobCount)
        For $i = 0 To $g_iMobCount - 1
            $s &= " (" & $g_aMobs[$i][0] & "," & $g_aMobs[$i][1] & ")"
        Next
        MS_Log($s)

        Local $aBlob = MS_FindBlueBlob(Int($g_iWinH * 0.54), Int($g_iWinH * 0.86))
        If IsArray($aBlob) Then
            MS_Log(StringFormat("PROBE blue blob: %d,%d", $aBlob[0], $aBlob[1]))
        Else
            MS_Log("PROBE blue blob: not found")
        EndIf
    EndIf

    Local $aTpl[1], $n = 0
    Local $aCfg = StringSplit($g_sMobTemplates, "|", 2)
    For $i = 0 To UBound($aCfg) - 1
        If $aCfg[$i] = "" Then ContinueLoop
        ReDim $aTpl[$n + 1]
        $aTpl[$n] = MS_Path($aCfg[$i])
        $n += 1
    Next
    MS_Log("PROBE templates: " & $n)
    If $n > 0 Then
        Local $aTol[5] = [8, 16, 24, 32, 48]
        For $t = 0 To UBound($aTol) - 1
            For $i = 0 To $n - 1
                If Not FileExists($aTpl[$i]) Then ContinueLoop
                Local $hT = TimerInit()
                Local $a = _ImageSearch_InImage($sFrame, $aTpl[$i], $aTol[$t], 12)
                Local $sPos = ""
                If IsArray($a) And $a[0][0] > 0 Then
                    For $k = 1 To $a[0][0]
                        $sPos &= " (" & $a[$k][0] & "," & $a[$k][1] & ")"
                    Next
                EndIf
                MS_Log(StringFormat("PROBE tol=%2d %-22s n=%d %5dms%s", $aTol[$t], _
                        StringRegExpReplace($aTpl[$i], "^.*\\", ""), (IsArray($a) ? $a[0][0] : 0), _
                        Int(TimerDiff($hT)), $sPos))
            Next
        Next
    EndIf

    MS_Shutdown()
EndFunc

Main()

; Diffs two saved frames the same way the bot does while standing still.
Func MotionProbe($sA, $sB)
    If Not FileExists($sA) Or Not FileExists($sB) Then
        MS_Log("MOTION FAIL: frame missing")
        Return
    EndIf
    _GDIPlus_Startup()
    Local $hA = _GDIPlus_ImageLoadFromFile($sA)
    Local $hB = _GDIPlus_ImageLoadFromFile($sB)
    If Not $hA Or Not $hB Then
        MS_Log("MOTION FAIL: cannot load frames")
        _GDIPlus_Shutdown()
        Return
    EndIf
    Local $iW = _GDIPlus_ImageGetWidth($hA), $iH = _GDIPlus_ImageGetHeight($hA)
    Local $bA = _GDIPlus_BitmapCreateHBITMAPFromBitmap($hA)
    Local $bB = _GDIPlus_BitmapCreateHBITMAPFromBitmap($hB)
    _GDIPlus_BitmapDispose($hA)
    _GDIPlus_BitmapDispose($hB)
    If $bA And $bB Then
        MS_Log("MOTION frames: " & $iW & "x" & $iH)
        MS_Log(StringFormat("MOTION frame diff: %.2f%%", MS_FrameDiffPct($bA, $bB, $iW, $iH, 8)))
        Local $n = MS_MotionClusters($bA, $bB, $iW, $iH, 6, 12, -1, -1, -1, -1, 0, 0)
        MS_Log("MOTION clusters: " & $n)
        For $i = 0 To $n - 1
            MS_Log(StringFormat("MOTION #%d at %d,%d", $i + 1, $g_aMobScreen[$i][0], $g_aMobScreen[$i][1]))
        Next
        _WinAPI_DeleteObject($bA)
        _WinAPI_DeleteObject($bB)
    Else
        MS_Log("MOTION FAIL: HBITMAP conversion failed")
    EndIf
    _GDIPlus_Shutdown()
EndFunc
