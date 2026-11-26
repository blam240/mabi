; =====================================================================================
;  MSLib.au3 - MapleStory pixel-vision + input library
;  Works on the live client only: no process memory access, no DLL injection.
;
;  Coordinate system: every public function takes CLIENT coordinates
;  (0,0 = top-left of the game draw area). Screen coordinates are handled internally.
; =====================================================================================
#include-once
#include <Array.au3>
#include <Date.au3>
#include <File.au3>
#include <GDIPlus.au3>
#include <Process.au3>
#include <WinAPI.au3>
#include "..\lib\ImageSearchDLL_UDF.au3"

; -------------------------------------------------------------------------------------
; Globals
; -------------------------------------------------------------------------------------
Global $g_sAppDir = @ScriptDir
Global $g_sConfigPath = @ScriptDir & "\config\tutorial.ini"
Global $g_sLogDir = @ScriptDir & "\logs"
Global $g_sDataDir = "", $g_sCaptureDir = ""
Global $g_hLog = -1

Global $g_hGame = 0
Global $g_sGameTitle = "MapleStory"
Global $g_iWinX = 0, $g_iWinY = 0, $g_iWinW = 0, $g_iWinH = 0
Global $g_iLastRectW = 0, $g_iLastRectH = 0

Global $g_hGdi = -1, $g_hUser = -1
Global $g_hScreenDC = 0, $g_hMemDC = 0

; HUD layout (client px).
Global $g_iHpX1 = 503, $g_iHpX2 = 607
Global $g_iMpX1 = 611, $g_iMpX2 = 715
Global $g_iExpX1 = 724, $g_iExpX2 = 827
Global $g_iBarY = 757

; Minimap layout (client px).
Global $g_iMmX = 28, $g_iMmY = 80, $g_iMmW = 226, $g_iMmH = 82, $g_iMmStep = 3
Global $g_iMmBaseX = 28, $g_iMmBaseY = 80, $g_iMmBaseW = 226, $g_iMmBaseH = 82

; Latest vitals, 0..100, -1 = not readable yet.
Global $g_iHp = -1, $g_iMp = -1, $g_iExp = -1

; Latest minimap read.
Global $g_aMobs[64][2], $g_iMobCount = 0
Global $g_iPlayerX = -1, $g_iPlayerY = -1
Global $g_aPortals[8][2], $g_iPortalCount = 0
Global $g_iRopeY1 = -1, $g_iRopeY2 = -1

; Input keys (AutoIt Send syntax).
Global $g_sKeyAttack = "{CTRL}", $g_sKeyLeft = "{LEFT}", $g_sKeyRight = "{RIGHT}"
Global $g_sKeyJump = "{ALT}", $g_sKeyUp = "{UP}", $g_sKeyDown = "{DOWN}"
Global $g_sKeyPickup = "z", $g_sKeyInteract = "{SPACE}", $g_sKeyPotion = ""
Global $g_sKeyHeal = ""
Global $g_iHealEvery = 120000, $g_iHealJitter = 10000

; Tunables.
Global $g_iEngagePx = 9
Global $g_iBurstMin = 180, $g_iBurstMax = 650
Global $g_iAtkGapMin = 500, $g_iAtkGapMax = 720
Global $g_iAttackHold = 70
Global $g_iJumpChance = 15
Global $g_iHealBelow = 45
Global $g_iRetreatBelow = 28
Global $g_bShowHud = True
Global $g_bDryRun = False
Global $g_bGuiLog = False
Global $g_idGuiLog = 0
Global $g_sInputMode = "auto"   ; auto | background | focus
Global $g_bBackground = False   ; resolved at runtime

Global $g_sOkTemplate = "", $g_sReviveTemplate = "", $g_iTplEvery = 1500, $g_iTplTol = 25
Global $g_sMobTemplates = "", $g_iMobTol = 18
Global $g_aMobScreen[32][2], $g_iMobScreenCount = 0
Global $g_sPlayerCore = ""

Global $g_tLastFocusTry = 0
Global $g_bStopReq = False
Global $g_bForegroundWarned = False

; -------------------------------------------------------------------------------------
; Init / shutdown
; -------------------------------------------------------------------------------------
Func MS_Init($sConfig = "")
    Opt("SendKeyDelay", 25)
    Opt("SendKeyDownDelay", 20)
    Opt("MouseCoordMode", 1)

    ; Make this process DPI aware so AutoIt coordinates and pixel coordinates match
    ; (the ImageSearch DLL is DPI aware too).
    DllCall("user32.dll", "bool", "SetProcessDPIAware")

    ; The tools live in src\; the data lives one level up. Support both layouts.
    $g_sAppDir = @ScriptDir
    If Not FileExists($g_sAppDir & "\config\tutorial.ini") And FileExists($g_sAppDir & "\..\config\tutorial.ini") Then
        $g_sAppDir = @ScriptDir & "\.."
    EndIf
    $g_sConfigPath = $g_sAppDir & "\config\tutorial.ini"

    ; Runtime data lives outside the project folder: VS Code watches the
    ; workspace, and a log file written twice a second makes its file watcher
    ; (and renderer) work for no reason.
    $g_sDataDir = @LocalAppDataDir & "\MSHack"
    $g_sLogDir = $g_sDataDir & "\logs"
    $g_sCaptureDir = $g_sDataDir & "\captures"
    If Not FileExists($g_sDataDir) Then DirCreate($g_sDataDir)
    If Not FileExists($g_sLogDir) Then DirCreate($g_sLogDir)
    If Not FileExists($g_sCaptureDir) Then DirCreate($g_sCaptureDir)
    MS_PurgeOldCaptures(7)

    If $sConfig <> "" Then $g_sConfigPath = $sConfig
    MS_LoadConfig()

    $g_hLog = FileOpen($g_sLogDir & "\bot-" & @YEAR & @MON & @MDAY & "-" & @HOUR & @MIN & @SEC & ".log", 1)

    $g_hGdi = DllOpen("gdi32.dll")
    $g_hUser = DllOpen("user32.dll")
    $g_hScreenDC = DllCall($g_hUser, "handle", "GetDC", "hwnd", 0)[0]
    $g_hMemDC = DllCall($g_hGdi, "handle", "CreateCompatibleDC", "handle", $g_hScreenDC)[0]

    Local $sDll = $g_sAppDir & "\lib\ImageSearchDLL_" & (@AutoItX64 ? "x64" : "x86") & ".dll"
    If Not FileExists($sDll) Then $sDll = @ScriptDir & "\..\lib\ImageSearchDLL_" & (@AutoItX64 ? "x64" : "x86") & ".dll"
    If FileExists($sDll) Then _ImageSearch_SetDllPath($sDll)
    _ImageSearch_Startup()
    $g_bImageSearch_Debug = False

    MS_Log("=== MSLib init (AutoIt " & @AutoItVersion & (@AutoItX64 ? " x64" : " x86") & ") ===")
    MS_Log("app dir: " & $g_sAppDir & "  config: " & $g_sConfigPath)
EndFunc

; Deletes screenshots/logs older than $iDays so the data folder never grows forever.
Func MS_PurgeOldCaptures($iDays = 7)
    Local $aFiles = _FileListToArray($g_sCaptureDir, "*.png", 1)
    If Not @error Then
        Local $sToday = @YEAR & "/" & @MON & "/" & @MDAY
        For $i = 1 To $aFiles[0]
            Local $sFile = $g_sCaptureDir & "\" & $aFiles[$i]
            Local $t = FileGetTime($sFile, 0, 0)
            If IsArray($t) Then
                Local $sDate = $t[0] & "/" & $t[1] & "/" & $t[2]
                If _DateDiff("D", $sDate, $sToday) > $iDays Then FileDelete($sFile)
            EndIf
        Next
    EndIf
EndFunc

; Fingerprint of the minimap picture, stable while monsters/player move.
; Used to remember which map id belongs to which map without OCR.
Func MS_MinimapFingerprint()
    If $g_iMmW < 50 Or $g_iMmH < 20 Then Return ""
    Local $hBmp = MS_CaptureClient($g_iMmX, $g_iMmY, $g_iMmW, $g_iMmH)
    If @error Or Not $hBmp Then Return ""
    Local $hOld = MS_BmpBegin($hBmp)

    Local $s = ""
    For $gy = 0 To 5
        For $gx = 0 To 11
            Local $iX = Round(($g_iMmW - 1) * ($gx + 0.5) / 12)
            Local $iY = Round(($g_iMmH - 1) * ($gy + 0.5) / 6)
            Local $c = MS_PixelFromBmp($iX, $iY)
            Local $r = MS_ColorR($c), $g = MS_ColorG($c), $b = MS_ColorB($c)
            ; skip the moving player/monster dots
            If ($r > 150 And $g < 100) Then ContinueLoop
            If ($r > 190 And $g > 150 And $b < 120) Then ContinueLoop
            $s &= StringFormat("%X%X%X", BitShift($r, 5), BitShift($g, 5), BitShift($b, 5))
        Next
    Next
    MS_BmpEnd($hOld, $hBmp)

    Local $h = 2166136261
    For $i = 1 To StringLen($s)
        $h = BitXOR($h, Asc(StringMid($s, $i, 1)))
        $h = BitAND($h * 16777619, 0xFFFFFFFF)
    Next
    Return Hex($h, 8)
EndFunc

; Resolves a config-relative path against the app dir.
Func MS_Path($sPath)
    If $sPath = "" Then Return ""
    If StringRegExp($sPath, "^[A-Za-z]:\\|^\\\\") Then Return $sPath
    Return $g_sAppDir & "\" & $sPath
EndFunc

Func MS_Shutdown()
    MS_ReleaseAll()
    ToolTip("")
    If $g_hMemDC Then DllCall($g_hGdi, "bool", "DeleteDC", "handle", $g_hMemDC)
    If $g_hScreenDC Then DllCall($g_hUser, "int", "ReleaseDC", "hwnd", 0, "handle", $g_hScreenDC)
    If $g_hGdi <> -1 Then DllClose($g_hGdi)
    If $g_hUser <> -1 Then DllClose($g_hUser)
    $g_hGdi = -1
    $g_hUser = -1
    _ImageSearch_Shutdown()
    If $g_hLog <> -1 Then
        FileWriteLine($g_hLog, "=== shutdown ===")
        FileClose($g_hLog)
        $g_hLog = -1
    EndIf
EndFunc

; -------------------------------------------------------------------------------------
; Config
; -------------------------------------------------------------------------------------
Func MS_LoadConfig()
    $g_sGameTitle = IniRead($g_sConfigPath, "Game", "Exe", "MapleStory.exe")

    $g_sKeyAttack  = IniRead($g_sConfigPath, "Keys", "Attack", "{CTRL}")
    $g_sKeyLeft    = IniRead($g_sConfigPath, "Keys", "MoveLeft", "{LEFT}")
    $g_sKeyRight   = IniRead($g_sConfigPath, "Keys", "MoveRight", "{RIGHT}")
    $g_sKeyJump    = IniRead($g_sConfigPath, "Keys", "Jump", "{ALT}")
    $g_sKeyUp      = IniRead($g_sConfigPath, "Keys", "Up", "{UP}")
    $g_sKeyDown    = IniRead($g_sConfigPath, "Keys", "Down", "{DOWN}")
    $g_sKeyPickup  = IniRead($g_sConfigPath, "Keys", "Pickup", "z")
    $g_sKeyInteract= IniRead($g_sConfigPath, "Keys", "Interact", "{SPACE}")
    $g_sKeyPotion  = IniRead($g_sConfigPath, "Keys", "Potion", "")
    $g_sKeyHeal    = IniRead($g_sConfigPath, "Keys", "HealSkill", "")
    $g_iHealEvery  = Int(IniRead($g_sConfigPath, "Combat", "HealEveryMs", 120000))
    $g_iHealJitter = Int(IniRead($g_sConfigPath, "Combat", "HealJitterMs", 10000))

    $g_iEngagePx   = Int(IniRead($g_sConfigPath, "Combat", "EngagePixels", 9))
    $g_iBurstMin   = Int(IniRead($g_sConfigPath, "Combat", "BurstMinMs", 180))
    $g_iBurstMax   = Int(IniRead($g_sConfigPath, "Combat", "BurstMaxMs", 650))
    $g_iAtkGapMin  = Int(IniRead($g_sConfigPath, "Combat", "AttackGapMinMs", 500))
    $g_iAtkGapMax  = Int(IniRead($g_sConfigPath, "Combat", "AttackGapMaxMs", 720))
    $g_iAttackHold = Int(IniRead($g_sConfigPath, "Combat", "AttackHoldMs", 70))
    $g_iJumpChance = Int(IniRead($g_sConfigPath, "Combat", "JumpChance", 15))
    $g_iHealBelow  = Int(IniRead($g_sConfigPath, "Combat", "PotionBelowPercent", 45))
    $g_iRetreatBelow = Int(IniRead($g_sConfigPath, "Combat", "RetreatBelowPercent", 28))

    $g_iHpX1  = Int(IniRead($g_sConfigPath, "Hud", "HpX1", 503))
    $g_iHpX2  = Int(IniRead($g_sConfigPath, "Hud", "HpX2", 607))
    $g_iMpX1  = Int(IniRead($g_sConfigPath, "Hud", "MpX1", 611))
    $g_iMpX2  = Int(IniRead($g_sConfigPath, "Hud", "MpX2", 715))
    $g_iExpX1 = Int(IniRead($g_sConfigPath, "Hud", "ExpX1", 724))
    $g_iExpX2 = Int(IniRead($g_sConfigPath, "Hud", "ExpX2", 827))
    $g_iBarY  = Int(IniRead($g_sConfigPath, "Hud", "BarY", 757))

    $g_iMmX    = Int(IniRead($g_sConfigPath, "Minimap", "X", 28))
    $g_iMmY    = Int(IniRead($g_sConfigPath, "Minimap", "Y", 80))
    $g_iMmW    = Int(IniRead($g_sConfigPath, "Minimap", "W", 226))
    $g_iMmH    = Int(IniRead($g_sConfigPath, "Minimap", "H", 82))
    $g_iMmStep = Int(IniRead($g_sConfigPath, "Minimap", "Step", 3))
    If $g_iMmStep < 1 Then $g_iMmStep = 1
    $g_iMmBaseX = $g_iMmX
    $g_iMmBaseY = $g_iMmY
    $g_iMmBaseW = $g_iMmW
    $g_iMmBaseH = $g_iMmH

    $g_sOkTemplate = IniRead($g_sConfigPath, "Vision", "OkTemplate", "")
    $g_sReviveTemplate = IniRead($g_sConfigPath, "Vision", "ReviveTemplate", "")
    $g_iTplEvery = Int(IniRead($g_sConfigPath, "Vision", "CheckEveryMs", 1500))
    $g_iTplTol = Int(IniRead($g_sConfigPath, "Vision", "Tolerance", 25))
    $g_sMobTemplates = IniRead($g_sConfigPath, "Vision", "MobTemplates", "")
    $g_iMobTol = Int(IniRead($g_sConfigPath, "Vision", "MobTolerance", 18))
    $g_sPlayerCore = IniRead($g_sConfigPath, "Vision", "PlayerCore", "")
    $g_bShowHud = (IniRead($g_sConfigPath, "Ui", "Hud", 0) = 1)
    $g_bDryRun = (IniRead($g_sConfigPath, "Bot", "DryRun", 0) = 1)
    $g_sInputMode = StringLower(IniRead($g_sConfigPath, "Input", "Mode", "focus"))
    If $g_sInputMode = "background" Then $g_bBackground = True

    If $g_iBurstMax < $g_iBurstMin Then $g_iBurstMax = $g_iBurstMin + 200
EndFunc

Func MS_SaveHudConfig()
    IniWrite($g_sConfigPath, "Hud", "HpX1", $g_iHpX1)
    IniWrite($g_sConfigPath, "Hud", "HpX2", $g_iHpX2)
    IniWrite($g_sConfigPath, "Hud", "MpX1", $g_iMpX1)
    IniWrite($g_sConfigPath, "Hud", "MpX2", $g_iMpX2)
    IniWrite($g_sConfigPath, "Hud", "ExpX1", $g_iExpX1)
    IniWrite($g_sConfigPath, "Hud", "ExpX2", $g_iExpX2)
    IniWrite($g_sConfigPath, "Hud", "BarY", $g_iBarY)
EndFunc

Func MS_SaveMinimapConfig()
    ; Keep the file in 1366x768 coordinates: the UI scales with the window, and
    ; Start scales these back up for the live client size.
    MS_CommitMinimapRect()
    IniWrite($g_sConfigPath, "Minimap", "X", $g_iMmBaseX)
    IniWrite($g_sConfigPath, "Minimap", "Y", $g_iMmBaseY)
    IniWrite($g_sConfigPath, "Minimap", "W", $g_iMmBaseW)
    IniWrite($g_sConfigPath, "Minimap", "H", $g_iMmBaseH)
EndFunc

; Store the live (client) rect as the 1366x768 baseline. MS_ScaleMinimap()
; recomputes the live rect from this on every read, so writing only the file made
; a freshly detected panel snap back to the old rect - and MS_VerifyMinimap()
; then tested the old one.
Func MS_CommitMinimapRect()
    Local $f = 1.0
    If $g_iWinW > 0 And $g_iWinW <> 1366 Then $f = 1366.0 / $g_iWinW
    $g_iMmBaseX = Round($g_iMmX * $f)
    $g_iMmBaseY = Round($g_iMmY * $f)
    $g_iMmBaseW = Round($g_iMmW * $f)
    $g_iMmBaseH = Round($g_iMmH * $f)
EndFunc

; Detect the panel, prove it by finding the player dot, and only then save it.
; Returns True on success; on failure the previous rect is restored untouched.
Func MS_RedetectMinimap()
    Local $oX = $g_iMmBaseX, $oY = $g_iMmBaseY, $oW = $g_iMmBaseW, $oH = $g_iMmBaseH
    If Not MS_AutoDetectMinimap() Then Return SetError(1, 0, False)
    MS_CommitMinimapRect()
    If Not MS_VerifyMinimap() Then
        $g_iMmBaseX = $oX
        $g_iMmBaseY = $oY
        $g_iMmBaseW = $oW
        $g_iMmBaseH = $oH
        MS_ScaleMinimap()
        Return SetError(2, 0, False)
    EndIf
    MS_SaveMinimapConfig()
    Return True
EndFunc

; -------------------------------------------------------------------------------------
; Window / geometry
; -------------------------------------------------------------------------------------
Func MS_FindGame()
    Local $aList = WinList()
    Local $iFound = 0
    For $i = 1 To $aList[0][0]
        If $aList[$i][0] = "" Then ContinueLoop
        Local $hWnd = $aList[$i][1]
        Local $sClass = _WinAPI_GetClassName($hWnd)
        Local $sText = $aList[$i][0]
        Local $sProc = ""
        Local $iPid = WinGetProcess($hWnd)
        If $iPid > 0 Then $sProc = _ProcessGetName($iPid)
        If ($sClass = "MapleStoryClass") Or ($sProc = $g_sGameTitle) Then
            ; Prefer the real game window over helper windows.
            If $sClass = "MapleStoryClass" Then
                $g_hGame = $hWnd
                $iFound = 1
                ExitLoop
            ElseIf $g_hGame = 0 And $sText <> "" Then
                $g_hGame = $hWnd
            EndIf
        EndIf
    Next
    If $g_hGame = 0 Then Return SetError(1, 0, 0)
    MS_RefreshClientRect()
    MS_Log("window found: hwnd=0x" & Hex($g_hGame) & " client=" & $g_iWinW & "x" & $g_iWinH & " @ " & $g_iWinX & "," & $g_iWinY)
    Return $g_hGame
EndFunc

Func MS_RefreshClientRect()
    If $g_hGame = 0 Or Not WinExists($g_hGame) Then Return SetError(1, 0, 0)
    Local $tRect = DllStructCreate("long left;long top;long right;long bottom")
    Local $tPoint = DllStructCreate("long x;long y")
    If Not DllCall($g_hUser, "bool", "GetClientRect", "hwnd", $g_hGame, "ptr", DllStructGetPtr($tRect))[0] Then Return SetError(2, 0, 0)
    DllStructSetData($tPoint, "x", 0)
    DllStructSetData($tPoint, "y", 0)
    DllCall($g_hUser, "bool", "ClientToScreen", "hwnd", $g_hGame, "ptr", DllStructGetPtr($tPoint))
    Local $iX = DllStructGetData($tPoint, "x")
    Local $iY = DllStructGetData($tPoint, "y")
    Local $iW = DllStructGetData($tRect, "right") - DllStructGetData($tRect, "left")
    Local $iH = DllStructGetData($tRect, "bottom") - DllStructGetData($tRect, "top")
    ; Never overwrite good geometry with junk (minimized window, transition frames).
    If $iW < 200 Or $iH < 120 Then Return SetError(3, 0, 0)
    $g_iWinX = $iX
    $g_iWinY = $iY
    $g_iWinW = $iW
    $g_iWinH = $iH
    $g_iLastRectW = $g_iWinW
    $g_iLastRectH = $g_iWinH
    Return 1
EndFunc

; Brings the game to the foreground. WinActivate alone fails while another app
; owns the foreground lock, so use SwitchToThisWindow (the same call that worked
; when restoring the window earlier).
Func MS_ForceFocus()
    If $g_hGame = 0 Or Not WinExists($g_hGame) Then Return False
    If MS_IsGameFocused() Then Return True
    If BitAND(WinGetState($g_hGame), 16) Then DllCall($g_hUser, "bool", "ShowWindow", "hwnd", $g_hGame, "int", 9)
    DllCall($g_hUser, "none", "SwitchToThisWindow", "hwnd", $g_hGame, "bool", True)
    Sleep(250)
    If MS_IsGameFocused() Then Return True
    DllCall($g_hUser, "bool", "SetForegroundWindow", "hwnd", $g_hGame)
    Sleep(250)
    If MS_IsGameFocused() Then Return True

    ; AttachThreadInput: share the input queue with the current foreground thread,
    ; which makes SetForegroundWindow legal even though we do not own the lock.
    Local $hFg = DllCall($g_hUser, "hwnd", "GetForegroundWindow")[0]
    If $hFg <> 0 Then
        Local $iPid = 0
        Local $tFg = DllCall($g_hUser, "dword", "GetWindowThreadProcessId", "hwnd", $hFg, "dword*", $iPid)[0]
        Local $tMe = DllCall("kernel32.dll", "dword", "GetCurrentThreadId")[0]
        If $tFg <> 0 And $tMe <> 0 And $tFg <> $tMe Then
            DllCall($g_hUser, "bool", "AttachThreadInput", "dword", $tFg, "dword", $tMe, "bool", True)
            DllCall($g_hUser, "bool", "SetForegroundWindow", "hwnd", $g_hGame)
            DllCall($g_hUser, "bool", "BringWindowToTop", "hwnd", $g_hGame)
            DllCall($g_hUser, "hwnd", "SetFocus", "hwnd", $g_hGame)
            Sleep(180)
            DllCall($g_hUser, "bool", "AttachThreadInput", "dword", $tFg, "dword", $tMe, "bool", False)
        EndIf
    EndIf
    Sleep(250)
    If MS_IsGameFocused() Then Return True

    WinActivate($g_hGame)
    Sleep(250)
    Return MS_IsGameFocused()
EndFunc

; True when the client looks like MapleStory's death screen: the world is drawn in
; grayscale. Used to avoid "HP reads 0 while alive" false deaths.
Func MS_IsDeathScreen()
    Local $hBmp = MS_CaptureClient(0, 250, $g_iWinW, 200)
    If @error Or Not $hBmp Then Return False
    Local $hOld = MS_BmpBegin($hBmp)
    Local $iGray = 0, $n = 0
    For $y = 0 To 199 Step 20
        For $x = 0 To $g_iWinW - 1 Step 40
            Local $c = MS_PixelFromBmp($x, $y)
            If $c < 0 Then ContinueLoop
            Local $r = MS_ColorR($c), $g = MS_ColorG($c), $b = MS_ColorB($c)
            Local $mx = $r, $mn = $r
            If $g > $mx Then $mx = $g
            If $b > $mx Then $mx = $b
            If $g < $mn Then $mn = $g
            If $b < $mn Then $mn = $b
            $n += 1
            If ($mx - $mn) < 25 Then $iGray += 1
        Next
    Next
    MS_BmpEnd($hOld, $hBmp)
    If $n = 0 Then Return False
    Return ($iGray / $n > 0.85)
EndFunc

; True when the game client is visible and usable.
Func MS_IsGameReady()
    If $g_hGame = 0 Or Not WinExists($g_hGame) Then Return False
    If BitAND(WinGetState($g_hGame), 16) Then Return False ; minimized
    Return True
EndFunc

; Restores a minimized client. This is the only place the bot may bring the
; window up; it is called once at startup.
Func MS_RestoreGame()
    If $g_hGame = 0 Or Not WinExists($g_hGame) Then Return False
    If Not BitAND(WinGetState($g_hGame), 16) Then Return True
    DllCall($g_hUser, "bool", "ShowWindow", "hwnd", $g_hGame, "int", 9) ; SW_RESTORE
    Sleep(600)
    If BitAND(WinGetState($g_hGame), 16) Then
        DllCall($g_hUser, "none", "SwitchToThisWindow", "hwnd", $g_hGame, "bool", True)
        Sleep(600)
        DllCall($g_hUser, "bool", "ShowWindow", "hwnd", $g_hGame, "int", 5) ; SW_SHOW
        Sleep(400)
    EndIf
    Return (Not BitAND(WinGetState($g_hGame), 16))
EndFunc

Func MS_IsGameFocused()
    Return (WinActive($g_hGame) <> 0)
EndFunc

; Focus check only: this function NEVER activates a window. The bot must not take
; the foreground away from whatever the player is doing.
Func MS_EnsureForeground($bForce = False)
    If $g_hGame = 0 Or Not WinExists($g_hGame) Then Return False
    Return (WinActive($g_hGame) <> 0)
EndFunc

; -------------------------------------------------------------------------------------
; Input
; -------------------------------------------------------------------------------------
; Returns [vk, scancode, isExtended] for an AutoIt-style key string ("z", "{CTRL}", ...).
Func MS_KeyInfo($sKey)
    Local $s = StringUpper(StringRegExpReplace($sKey, "[{}]", ""))
    Local $a[3] = [0, 0, 0]
    Switch $s
        Case "LEFT"
            $a[0] = 0x25
            $a[1] = 0x4B
            $a[2] = 1
        Case "RIGHT"
            $a[0] = 0x27
            $a[1] = 0x4D
            $a[2] = 1
        Case "UP"
            $a[0] = 0x26
            $a[1] = 0x48
            $a[2] = 1
        Case "DOWN"
            $a[0] = 0x28
            $a[1] = 0x50
            $a[2] = 1
        Case "CTRL", "CONTROL"
            $a[0] = 0x11
            $a[1] = 0x1D
        Case "ALT"
            $a[0] = 0x12
            $a[1] = 0x38
        Case "SHIFT"
            $a[0] = 0x10
            $a[1] = 0x2A
        Case "SPACE"
            $a[0] = 0x20
            $a[1] = 0x39
        Case "ENTER"
            $a[0] = 0x0D
            $a[1] = 0x1C
        Case "TAB"
            $a[0] = 0x09
            $a[1] = 0x0F
        Case "ESC", "ESCAPE"
            $a[0] = 0x1B
            $a[1] = 0x01
        Case "INSERT"
            $a[0] = 0x2D
            $a[1] = 0x52
            $a[2] = 1
        Case "DELETE"
            $a[0] = 0x2E
            $a[1] = 0x53
            $a[2] = 1
        Case "HOME"
            $a[0] = 0x24
            $a[1] = 0x47
            $a[2] = 1
        Case "END"
            $a[0] = 0x23
            $a[1] = 0x4F
            $a[2] = 1
        Case "PGUP"
            $a[0] = 0x21
            $a[1] = 0x49
            $a[2] = 1
        Case "PGDN"
            $a[0] = 0x22
            $a[1] = 0x51
            $a[2] = 1
        Case Else
            Local $iCh = Asc($s)
            If $iCh = 0 Then Return $a
            $a[0] = $iCh
            $a[1] = DllCall("user32.dll", "uint", "MapVirtualKeyW", "uint", $iCh, "uint", 0)[0]
    EndSwitch
    Return $a
EndFunc

; Sends a key message straight to the game window (no focus needed).
Func MS_PostKey($sKey, $bDown)
    Local $a = MS_KeyInfo($sKey)
    If $a[0] = 0 Then Return False
    Local $iMsg = ($bDown ? 0x0100 : 0x0101) ; WM_KEYDOWN / WM_KEYUP
    If $a[0] = 0x12 Then $iMsg = ($bDown ? 0x0104 : 0x0105) ; Alt = WM_SYSKEY*
    Local $iParam = 1 + $a[1] * 65536
    If $a[2] Then $iParam += 0x01000000        ; extended key (arrows, ins/del/...)
    If Not $bDown Then $iParam += 0xC0000000   ; previous state + transition
    Return DllCall("user32.dll", "bool", "PostMessageW", "hwnd", $g_hGame, "uint", $iMsg, "ptr", $a[0], "lparam", $iParam)[0] <> 0
EndFunc

; Background left click inside the client area.
Func MS_PostClick($iX, $iY)
    Local $iPos = BitOR(BitAND($iX, 0xFFFF), BitShift(BitAND($iY, 0xFFFF), -16))
    DllCall("user32.dll", "bool", "PostMessageW", "hwnd", $g_hGame, "uint", 0x0200, "ptr", 0, "lparam", $iPos) ; WM_MOUSEMOVE
    Sleep(20)
    DllCall("user32.dll", "bool", "PostMessageW", "hwnd", $g_hGame, "uint", 0x0201, "ptr", 1, "lparam", $iPos) ; WM_LBUTTONDOWN
    Sleep(40)
    DllCall("user32.dll", "bool", "PostMessageW", "hwnd", $g_hGame, "uint", 0x0202, "ptr", 0, "lparam", $iPos) ; WM_LBUTTONUP
    Return True
EndFunc

; True when the game client is the window under its own center point
; (i.e. not covered by the editor/browser the player is working in).
Func MS_IsClientOnTop()
    If $g_hGame = 0 Then Return False
    If BitAND(WinGetState($g_hGame), 16) Then Return False
    Local $iX = $g_iWinX + Int($g_iWinW / 2)
    Local $iY = $g_iWinY + Int($g_iWinH / 3)
    Local $hHit = DllCall($g_hUser, "hwnd", "WindowFromPoint", "long", $iX, "long", $iY)[0]
    If $hHit = 0 Then Return False
    Local $hRoot = DllCall($g_hUser, "hwnd", "GetAncestor", "hwnd", $hHit, "uint", 2)[0]
    Return ($hRoot = $g_hGame)
EndFunc

; Hardware-style key event (works with DirectInput games; no Send syntax quirks).
Func MS_KeyEvent($sKey, $bDown)
    Local $a = MS_KeyInfo($sKey)
    If $a[0] = 0 Then Return False
    Local $iFlags = ($a[2] ? 0x0001 : 0)          ; KEYEVENTF_EXTENDEDKEY
    If Not $bDown Then $iFlags += 0x0002          ; KEYEVENTF_KEYUP
    DllCall("user32.dll", "none", "keybd_event", "byte", $a[0], "byte", $a[1], "dword", $iFlags, "ptr", 0)
    Return True
EndFunc

Func MS_Tap($sKey, $iAfter = 0)
    If $sKey = "" Then Return False
    If $g_bDryRun Then
        MS_Log("[dry] tap " & $sKey)
        If $iAfter > 0 Then Sleep(10)
        Return True
    EndIf
    If $g_bBackground Then
        If Not MS_IsGameReady() Then Return False
        MS_PostKey($sKey, True)
        Sleep(60)
        MS_PostKey($sKey, False)
    Else
        If Not MS_EnsureForeground() Then Return False
        MS_KeyEvent($sKey, True)
        Sleep(30)
        MS_KeyEvent($sKey, False)
    EndIf
    If $iAfter > 0 Then Sleep($iAfter)
    Return True
EndFunc

Func MS_Hold($sKey, $iMs)
    If $sKey = "" Then Return False
    If $g_bDryRun Then
        MS_Log("[dry] hold " & StringRegExpReplace($sKey, "[{}]", "") & " " & $iMs & "ms")
        Return True
    EndIf
    If $g_bBackground Then
        If Not MS_IsGameReady() Then Return False
        MS_PostKey($sKey, True)
        Sleep($iMs)
        MS_PostKey($sKey, False)
        Return True
    EndIf
    If Not MS_EnsureForeground() Then Return False
    MS_KeyEvent($sKey, True)
    Sleep($iMs)
    MS_KeyEvent($sKey, False)
    Return True
EndFunc

; Press and release the key separately (for combos like direction + Up on a rope).
Func MS_KeyDown($sKey)
    If $sKey = "" Then Return False
    If $g_bDryRun Then Return True
    If $g_bBackground Then Return MS_PostKey($sKey, True)
    If Not MS_EnsureForeground() Then Return False
    Return MS_KeyEvent($sKey, True)
EndFunc

Func MS_KeyUp($sKey)
    If $sKey = "" Then Return False
    If $g_bDryRun Then Return True
    If $g_bBackground Then Return MS_PostKey($sKey, False)
    If Not MS_EnsureForeground() Then Return False
    Return MS_KeyEvent($sKey, False)
EndFunc

Func MS_ReleaseAll()
    If $g_hGame = 0 Then Return
    If $g_bBackground Then
        If Not WinExists($g_hGame) Then Return
        MS_PostKey("{LEFT}", False)
        MS_PostKey("{RIGHT}", False)
        MS_PostKey("{UP}", False)
        MS_PostKey("{DOWN}", False)
        MS_PostKey("{ALT}", False)
        Return
    EndIf
    ; Focus mode: only release into the game window; sending key-ups to another
    ; app (VS Code, browser) would move carets / trigger shortcuts.
    If Not WinActive($g_hGame) Then Return
    Local $aKeys[5] = ["LEFT", "RIGHT", "UP", "DOWN", "ALT"]
    For $i = 0 To UBound($aKeys) - 1
        Send("{" & $aKeys[$i] & " up}")
    Next
EndFunc

; Verifies that posted key messages actually move the character.
; Returns True when the minimap player dot moved after a posted key.
Func MS_ProbeBackground()
    If Not MS_IsGameReady() Then Return False
    If Not MS_IsClientOnTop() Then
        MS_Log("probe: client is covered by another window")
        Return False
    EndIf
    MS_ReadMinimap()
    If $g_iPlayerX < 0 Then
        MS_Log("probe: minimap player dot not found")
        Return False
    EndIf

    Local $bOld = $g_bBackground
    $g_bBackground = True
    Local $iX0 = $g_iPlayerX
    Local $bMoved = False

    MS_Hold("{RIGHT}", 500)
    Sleep(400)
    MS_ReadMinimap()
    If $g_iPlayerX >= 0 And Abs($g_iPlayerX - $iX0) >= 2 Then
        $bMoved = True
    Else
        MS_Hold("{LEFT}", 500)
        Sleep(400)
        MS_ReadMinimap()
        If $g_iPlayerX >= 0 And Abs($g_iPlayerX - $iX0) >= 2 Then $bMoved = True
    EndIf

    $g_bBackground = $bOld
    MS_Log("probe: posted key moved character = " & $bMoved)
    Return $bMoved
EndFunc

Func MS_ClickClient($iX, $iY)
    If $g_bDryRun Then
        MS_Log("[dry] click " & $iX & "," & $iY)
        Return True
    EndIf
    ; Hard guards: valid geometry, point inside the client, game focused and visible.
    ; A wrong origin here would click into whatever window is on top of the game.
    If $g_iWinW < 200 Or $g_iWinH < 120 Then Return False
    If $iX < 0 Or $iY < 0 Or $iX >= $g_iWinW Or $iY >= $g_iWinH Then Return False
    If Not MS_IsGameReady() Then Return False
    If $g_bBackground Then
        Return MS_PostClick($iX, $iY)
    EndIf
    If Not MS_IsGameFocused() Then Return False
    MouseMove($g_iWinX + $iX, $g_iWinY + $iY, 0)
    Sleep(30)
    MouseClick("left")
    Return True
EndFunc

; -------------------------------------------------------------------------------------
; Screen capture + pixel helpers
; -------------------------------------------------------------------------------------
Func MS_CaptureClient($iX, $iY, $iW, $iH)
    If $iW < 1 Or $iH < 1 Then Return SetError(1, 0, 0)
    Local $hBmp = _ImageSearch_CaptureScreen($g_iWinX + $iX, $g_iWinY + $iY, $g_iWinX + $iX + $iW, $g_iWinY + $iY + $iH, 0)
    If @error Or Not $hBmp Then Return SetError(2, 0, 0)
    Return $hBmp
EndFunc

; Returns COLORREF or -1 when the pixel could not be read.
Func MS_PixelFromBmp($iX, $iY)
    Local $c = DllCall($g_hGdi, "dword", "GetPixel", "handle", $g_hMemDC, "int", $iX, "int", $iY)[0]
    If $c = 0xFFFFFFFF Or $c = 0xFFFFFFFE Then Return -1
    Return $c
EndFunc

; Reads one pixel straight off the screen (screen coordinates, DPI aware).
Func MS_ScreenPixel($iX, $iY)
    Local $c = DllCall($g_hGdi, "dword", "GetPixel", "handle", $g_hScreenDC, "int", $iX, "int", $iY)[0]
    If $c = 0xFFFFFFFF Or $c = 0xFFFFFFFE Then Return -1
    Return $c
EndFunc

Func MS_BmpBegin($hBmp)
    Return DllCall($g_hGdi, "handle", "SelectObject", "handle", $g_hMemDC, "handle", $hBmp)[0]
EndFunc

; Captures a client region, scales it and saves it as PNG (used for OCR).
Func MS_SaveScaledPng($iX, $iY, $iW, $iH, $iScale, $sFile)
    Local $hBmp = MS_CaptureClient($iX, $iY, $iW, $iH)
    If @error Or Not $hBmp Then Return False
    _GDIPlus_Startup()
    Local $hGdi = _GDIPlus_BitmapCreateFromHBITMAP($hBmp)
    _WinAPI_DeleteObject($hBmp)
    If Not $hGdi Then
        _GDIPlus_Shutdown()
        Return False
    EndIf
    Local $hNew = _GDIPlus_ImageResize($hGdi, $iW * $iScale, $iH * $iScale)
    Local $bOk = False
    If $hNew Then
        $bOk = _GDIPlus_ImageSaveToFile($hNew, $sFile)
        _GDIPlus_BitmapDispose($hNew)
    EndIf
    _GDIPlus_BitmapDispose($hGdi)
    _GDIPlus_Shutdown()
    Return $bOk
EndFunc

Func MS_BmpEnd($hOld, $hBmp)
    DllCall($g_hGdi, "handle", "SelectObject", "handle", $g_hMemDC, "handle", $hOld)
    _WinAPI_DeleteObject($hBmp)
EndFunc

Func MS_ColorR($c)
    Return BitAND($c, 0xFF)
EndFunc
Func MS_ColorG($c)
    Return BitAND(BitShift($c, 8), 0xFF)
EndFunc
Func MS_ColorB($c)
    Return BitAND(BitShift($c, 16), 0xFF)
EndFunc

; "Filled" test for HP/MP/EXP bar pixels: bright and saturated.
; Empty gauge area is either dark or neutral grey.
Func MS_IsBarPixel($c)
    If $c < 0 Then Return False
    Local $r = MS_ColorR($c), $g = MS_ColorG($c), $b = MS_ColorB($c)
    Local $iMax = $r, $iMin = $r
    If $g > $iMax Then $iMax = $g
    If $b > $iMax Then $iMax = $b
    If $g < $iMin Then $iMin = $g
    If $b < $iMin Then $iMin = $b
    Return ($iMax >= 115 And ($iMax - $iMin) >= 48)
EndFunc

; -------------------------------------------------------------------------------------
; Vitals (HP / MP / EXP gauges)
; -------------------------------------------------------------------------------------
; Reads the three gauges with a single 3px-tall capture of the HUD strip.
Func MS_ReadVitals()
    Local $iX1 = $g_iHpX1
    If $g_iMpX1 < $iX1 Then $iX1 = $g_iMpX1
    If $g_iExpX1 < $iX1 Then $iX1 = $g_iExpX1
    Local $iX2 = $g_iHpX2
    If $g_iMpX2 > $iX2 Then $iX2 = $g_iMpX2
    If $g_iExpX2 > $iX2 Then $iX2 = $g_iExpX2

    Local $iW = $iX2 - $iX1 + 1
    Local $iTop = $g_iBarY - 1
    Local $hBmp = MS_CaptureClient($iX1, $iTop, $iW, 3)
    If @error Or Not $hBmp Then Return SetError(1, 0, -1)
    Local $hOld = MS_BmpBegin($hBmp)
    Local $aRet = MS_ScanVitalsBmp($iX1, $iTop)
    MS_BmpEnd($hOld, $hBmp)

    $g_iHp = $aRet[0]
    $g_iMp = $aRet[1]
    $g_iExp = $aRet[2]
    Return $aRet
EndFunc

; Samples the gauges from the currently selected bitmap.
; $iOffX/$iOffY = client coordinate of the bitmap's top-left corner.
Func MS_ScanVitalsBmp($iOffX, $iOffY)
    Local $iRow = $g_iBarY - $iOffY
    Local $iHp = MS_BarFill($g_iHpX1 - $iOffX, $g_iHpX2 - $iOffX, $iRow)
    Local $iMp = MS_BarFill($g_iMpX1 - $iOffX, $g_iMpX2 - $iOffX, $iRow)
    Local $iExp = MS_BarFill($g_iExpX1 - $iOffX, $g_iExpX2 - $iOffX, $iRow)
    Local $aRet[3] = [$iHp, $iMp, $iExp]
    Return $aRet
EndFunc

; Rightmost filled sample -> percentage. Empty gauge = 0.
Func MS_BarFill($iX1, $iX2, $iY, $iSamples = 36)
    If $iX2 <= $iX1 Then Return -1
    For $i = $iSamples - 1 To 0 Step -1
        Local $iX = $iX1 + Round(($iX2 - $iX1) * $i / ($iSamples - 1))
        If MS_IsBarPixel(MS_PixelFromBmp($iX, $iY)) Then
            Return Round(($i + 1) * 100 / $iSamples)
        EndIf
    Next
    Return 0
EndFunc

; -------------------------------------------------------------------------------------
; Minimap: find the yellow player dot and red mob dots.
; Fills $g_aMobs / $g_iMobCount / $g_iPlayerX / $g_iPlayerY.
; -------------------------------------------------------------------------------------
; Scales the 1366x768 baseline minimap rect to the live client width. Called on
; every read, so the scan button (before Start) and the bot both use a correct rect.
Func MS_ScaleMinimap()
    If $g_iWinW <= 0 Then Return
    Local $f = 1.0
    If $g_iWinW <> 1366 Then $f = $g_iWinW / 1366.0
    $g_iMmX = Round($g_iMmBaseX * $f)
    $g_iMmY = Round($g_iMmBaseY * $f)
    $g_iMmW = Round($g_iMmBaseW * $f)
    $g_iMmH = Round($g_iMmBaseH * $f)
EndFunc

Func MS_ReadMinimap()
    MS_ScaleMinimap()
    $g_iMobCount = 0
    $g_iPlayerX = -1
    $g_iPlayerY = -1

    Local $hBmp = MS_CaptureClient($g_iMmX, $g_iMmY, $g_iMmW, $g_iMmH)
    If @error Or Not $hBmp Then Return SetError(1, 0, 0)
    Local $hOld = MS_BmpBegin($hBmp)
    MS_ScanMinimapBmp($g_iMmX, $g_iMmY)
    MS_BmpEnd($hOld, $hBmp)
    Return 1
EndFunc

; A minimap mob marker is a ~5x5 red square inside a dark 1px frame.
; Require both a lot of red and a ring of dark neutral pixels, so brown/red
; map artwork is not mistaken for a monster.
Func MS_IsMobDot($iX, $iY)
    Local $iRed = 0, $iDark = 0
    For $dy = -3 To 3
        For $dx = -3 To 3
            Local $c = MS_PixelFromBmp($iX + $dx, $iY + $dy)
            If $c < 0 Then ContinueLoop
            Local $r = MS_ColorR($c), $g = MS_ColorG($c), $b = MS_ColorB($c)
            ; Strict fire-engine red. Brown/orange map artwork (192,112,49) must
            ; not count: it produced phantom monsters on the right of the map.
            If ($r >= 200 And $g <= 75 And $b <= 75) Then
                $iRed += 1
            ElseIf MS_IsDarkNeutral($c) Then
                $iDark += 1
            EndIf
        Next
    Next
    Return ($iRed >= 8 And $iDark >= 4)
EndFunc

Func MS_IsDarkNeutral($c)
    If $c < 0 Then Return False
    Local $r = MS_ColorR($c), $g = MS_ColorG($c), $b = MS_ColorB($c)
    Local $mx = $r, $mn = $r
    If $g > $mx Then $mx = $g
    If $b > $mx Then $mx = $b
    If $g < $mn Then $mn = $g
    If $b < $mn Then $mn = $b
    Return ($mx >= 25 And $mx <= 95 And ($mx - $mn) <= 14)
EndFunc

; Scans the minimap from the currently selected bitmap.
; $iOffX/$iOffY = client coordinate of the bitmap's top-left corner.
Func MS_ScanMinimapBmp($iOffX = 0, $iOffY = 0)
    $g_iMobCount = 0
    $g_iPlayerX = -1
    $g_iPlayerY = -1
    $g_iPortalCount = 0

    Local $hBmp = 0
    Local $aRedX[48], $aRedY[48], $iRed = 0
    Local $aYelX[8], $aYelY[8], $iYel = 0
    Local $aBluX[24], $aBluY[24], $iBlu = 0
    Local $iStep = $g_iMmStep

    For $y = 0 To $g_iMmH - 1 Step $iStep
        For $x = 0 To $g_iMmW - 1 Step $iStep
            ; $iOffX/$iOffY = client position of the bitmap's top-left corner.
            Local $iPx = ($g_iMmX - $iOffX) + $x
            Local $iPy = ($g_iMmY - $iOffY) + $y
            Local $c = MS_PixelFromBmp($iPx, $iPy)
            If $c < 0 Then ContinueLoop
            Local $r = MS_ColorR($c), $g = MS_ColorG($c), $b = MS_ColorB($c)
            ; Monster dots are pure red with a dark frame. Anything orange or
            ; brown is map artwork (trees, berries) and is ignored here.
            Local $bWarm = ($r >= 200 And $g <= 75 And $b <= 75)
            If $bWarm Then
                If $iRed < 48 And MS_IsMobDot($iPx, $iPy) Then
                    $aRedX[$iRed] = $x
                    $aRedY[$iRed] = $y
                    $iRed += 1
                EndIf
            ElseIf $r > 200 And $g > 150 And $b < 140 And ($g - $b) > 60 Then
                ; Only a real marker (bright yellow centre, dark ring) counts as
                ; the player. Plain yellow map artwork passes the colour test but
                ; has no ring; accepting it made a truncated rect look "confirmed"
                ; and the panel was never re-detected.
                If $iYel < 8 And MS_IsPlayerDot($iPx, $iPy) Then
                    $aYelX[$iYel] = $x
                    $aYelY[$iYel] = $y
                    $iYel += 1
                EndIf
            ElseIf $b >= 215 And $g >= 160 And $r <= 120 And ($b - $g) <= 80 And ($g - $r) >= 40 Then
                ; Portal marker: bright cyan-blue ring.
                If $iBlu < 24 Then
                    $aBluX[$iBlu] = $x
                    $aBluY[$iBlu] = $y
                    $iBlu += 1
                EndIf
            EndIf
        Next
    Next

    ; Player dot = the densest cluster of yellow samples. Averaging *every* yellow
    ; pixel would put the player between the dot and any yellow map artwork.
    If $iYel > 1 Then
        Local $iBestK = -1, $iBestCnt = 0
        Local $aUsedY[8]
        For $i = 0 To $iYel - 1
            If $aUsedY[$i] Then ContinueLoop
            $aUsedY[$i] = 1
            Local $iCnt = 1, $iSx = $aYelX[$i], $iSy = $aYelY[$i]
            For $j = $i + 1 To $iYel - 1
                If $aUsedY[$j] Then ContinueLoop
                If Abs($aYelX[$j] - $aYelX[$i]) <= $iStep * 3 And Abs($aYelY[$j] - $aYelY[$i]) <= $iStep * 3 Then
                    $aUsedY[$j] = 1
                    $iCnt += 1
                    $iSx += $aYelX[$j]
                    $iSy += $aYelY[$j]
                EndIf
            Next
            If $iCnt > $iBestCnt Then
                $iBestCnt = $iCnt
                $iBestK = $i
            EndIf
            ; stash the centroid of this cluster back into the array
            $aYelX[$i] = $iSx
            $aYelY[$i] = $iSy
            $aUsedY[$i] = $iCnt
        Next
        If $iBestK >= 0 And $aUsedY[$iBestK] >= 2 Then
            $g_iPlayerX = Round($aYelX[$iBestK] / $aUsedY[$iBestK])
            $g_iPlayerY = Round($aYelY[$iBestK] / $aUsedY[$iBestK])
        EndIf
    ElseIf $iYel = 1 Then
        $g_iPlayerX = $aYelX[0]
        $g_iPlayerY = $aYelY[0]
    EndIf

    ; Mob dots = merge red samples that are close together.
    Local $aUsed[48]
    For $i = 0 To $iRed - 1
        If $aUsed[$i] Then ContinueLoop
        Local $iCnt = 1, $iSumX = $aRedX[$i], $iSumY = $aRedY[$i]
        $aUsed[$i] = 1
        For $j = $i + 1 To $iRed - 1
            If $aUsed[$j] Then ContinueLoop
            If Abs($aRedX[$j] - $aRedX[$i]) <= $iStep * 2 And Abs($aRedY[$j] - $aRedY[$i]) <= $iStep * 2 Then
                $aUsed[$j] = 1
                $iCnt += 1
                $iSumX += $aRedX[$j]
                $iSumY += $aRedY[$j]
            EndIf
        Next
        If $g_iMobCount < UBound($g_aMobs) Then
            $g_aMobs[$g_iMobCount][0] = Round($iSumX / $iCnt)
            $g_aMobs[$g_iMobCount][1] = Round($iSumY / $iCnt)
            $g_iMobCount += 1
        EndIf
    Next

    ; Portal markers = merge the cyan-blue samples. The bot uses these to stay
    ; away from portals during a hunt (a town portal can otherwise swallow it).
    Local $aUsedB[24]
    For $i = 0 To $iBlu - 1
        If $aUsedB[$i] Then ContinueLoop
        Local $iCntB = 1, $iSxB = $aBluX[$i], $iSyB = $aBluY[$i]
        $aUsedB[$i] = 1
        For $j = $i + 1 To $iBlu - 1
            If $aUsedB[$j] Then ContinueLoop
            If Abs($aBluX[$j] - $aBluX[$i]) <= $iStep * 3 And Abs($aBluY[$j] - $aBluY[$i]) <= $iStep * 3 Then
                $aUsedB[$j] = 1
                $iCntB += 1
                $iSxB += $aBluX[$j]
                $iSyB += $aBluY[$j]
            EndIf
        Next
        If $g_iPortalCount < UBound($g_aPortals) Then
            $g_aPortals[$g_iPortalCount][0] = Round($iSxB / $iCntB)
            $g_aPortals[$g_iPortalCount][1] = Round($iSyB / $iCntB)
            $g_iPortalCount += 1
        EndIf
    Next

    Return 1
EndFunc

; -------------------------------------------------------------------------------------
; HUD auto detection (used at startup / by the calibration tool)
; Finds the red HP gauge, the blue MP gauge right next to it, and the EXP gauge.
; -------------------------------------------------------------------------------------
Func MS_AutoDetectHud()
    If $g_iWinW < 200 Or $g_iWinH < 120 Then Return SetError(1, 0, 0)
    Local $iStripH = 80
    Local $iTop = $g_iWinH - $iStripH
    Local $hBmp = MS_CaptureClient(0, $iTop, $g_iWinW, $iStripH)
    If @error Or Not $hBmp Then Return SetError(2, 0, 0)
    Local $hOld = MS_BmpBegin($hBmp)

    Local $iHpX1 = -1, $iHpX2 = -1, $iHpY = -1
    Local $iCoarse = 3
    For $y = $iStripH - 6 To 8 Step -$iCoarse
        For $x = 4 To $g_iWinW - 6 Step $iCoarse
            Local $c = MS_PixelFromBmp($x, $y)
            If $c < 0 Then ContinueLoop
            If MS_ColorR($c) > 150 And MS_ColorG($c) < 80 And MS_ColorB($c) < 80 Then
                ; Expand this red run.
                Local $iL = $x, $iR = $x
                While $iL > 0 And MS_IsRed(MS_PixelFromBmp($iL - 1, $y))
                    $iL -= 1
                WEnd
                While $iR < $g_iWinW - 1 And MS_IsRed(MS_PixelFromBmp($iR + 1, $y))
                    $iR += 1
                WEnd
                If ($iR - $iL) >= 50 Then
                    ; Is there a blue gauge directly to the right? Then this is HP+MP.
                    Local $iBlueStart = -1
                    For $bx = $iR + 1 To MS_Min($iR + 40, $g_iWinW - 1)
                        If MS_IsBlue(MS_PixelFromBmp($bx, $y)) Then
                            $iBlueStart = $bx
                            ExitLoop
                        EndIf
                    Next
                    If $iBlueStart > 0 Then
                        Local $iBl = $iBlueStart, $iBr = $iBlueStart
                        While $iBr < $g_iWinW - 1 And MS_IsBlue(MS_PixelFromBmp($iBr + 1, $y))
                            $iBr += 1
                        WEnd
                        If ($iBr - $iBl) >= 50 Then
                            $iHpX1 = $iL
                            $iHpX2 = $iR
                            $iHpY = $iTop + $y
                            $g_iMpX1 = $iBl
                            $g_iMpX2 = $iBr
                            ; EXP gauge = next saturated run to the right of MP.
                            ; The filled part is coloured but the empty part is grey,
                            ; so the full width is always the HP bar width.
                            $g_iExpX1 = $g_iMpX2 + 9
                            $g_iExpX2 = $g_iExpX1 + ($iHpX2 - $iHpX1)
                            ExitLoop 2
                        EndIf
                    EndIf
                EndIf
            EndIf
        Next
    Next

    MS_BmpEnd($hOld, $hBmp)

    If $iHpX1 < 0 Then Return SetError(3, 0, 0)
    ; Reject nonsense geometry before it is written to the config.
    If ($iHpX2 - $iHpX1) < 60 Or ($iHpX2 - $iHpX1) > 300 Then Return SetError(4, 0, 0)
    If ($iBr - $iBl) < 60 Then Return SetError(5, 0, 0)
    ; Keep a 1px safety margin so the gauge border is not sampled.
    $g_iHpX1 = $iHpX1 + 1
    $g_iHpX2 = $iHpX2 - 1
    $g_iMpX1 += 1
    $g_iMpX2 -= 1
    $g_iExpX1 += 1
    $g_iExpX2 -= 1
    $g_iBarY = $iHpY + 1
    Return 1
EndFunc

Func MS_IsRed($c)
    If $c < 0 Then Return False
    Return (MS_ColorR($c) > 140 And MS_ColorG($c) < 90 And MS_ColorB($c) < 90)
EndFunc

Func MS_IsBlue($c)
    If $c < 0 Then Return False
    Return (MS_ColorB($c) > 140 And MS_ColorR($c) < 110)
EndFunc

; Returns True when the HUD gauges are where the config says they are.
Func MS_VerifyHud()
    If $g_iWinW <= 0 Then Return False
    If $g_iBarY >= $g_iWinH Then Return False
    If $g_iHpX2 <= $g_iHpX1 Or $g_iMpX2 <= $g_iMpX1 Or $g_iExpX2 <= $g_iExpX1 Then Return False
    ; All three gauges used to be the same width; this UI's EXP bar is wider than
    ; HP/MP, so only reject a wildly different rect.
    If Abs(($g_iExpX2 - $g_iExpX1) - ($g_iHpX2 - $g_iHpX1)) > 45 Then Return False
    Local $hBmp = MS_CaptureClient($g_iHpX1, $g_iBarY, $g_iHpX2 - $g_iHpX1 + 1, 1)
    If @error Or Not $hBmp Then Return False
    Local $hOld = MS_BmpBegin($hBmp)
    Local $iHit = 0
    For $i = 0 To 10
        Local $iX = Round(($g_iHpX2 - $g_iHpX1) * $i / 10)
        If MS_IsBarPixel(MS_PixelFromBmp($iX, 0)) Then $iHit += 1
    Next
    MS_BmpEnd($hOld, $hBmp)
    Return ($iHit >= 3)
EndFunc

; -------------------------------------------------------------------------------------
; Template helpers (optional UI buttons)
; -------------------------------------------------------------------------------------
Func MS_FindOnScreen($sFile, $iTol = -1)
    If $iTol < 0 Then $iTol = $g_iTplTol
    $sFile = MS_Path($sFile)
    If $sFile = "" Or Not FileExists($sFile) Then Return SetError(1, 0, 0)
    Local $a = _ImageSearch($sFile, $g_iWinX, $g_iWinY, $g_iWinX + $g_iWinW, $g_iWinY + $g_iWinH, 0, $iTol, 1)
    If Not IsArray($a) Then Return SetError(2, 0, 0)
    If $a[0][0] < 1 Then Return SetError(3, 0, 0)
    Local $aRet[2] = [$a[1][0] - $g_iWinX, $a[1][1] - $g_iWinY]
    Return $aRet
EndFunc

; -------------------------------------------------------------------------------------
; On-screen monster detection (fallback when the minimap shows no mob dots).
; Matches the templates captured with tools\Calibrate.au3 (Ctrl+Alt+7) inside the
; play area, ignoring the HUD / minimap / quest panel, and clusters the hits.
; Fills $g_aMobScreen / $g_iMobScreenCount with CLIENT coordinates.
; -------------------------------------------------------------------------------------
Func MS_FindMobsOnScreen()
    $g_iMobScreenCount = 0
    If $g_sMobTemplates = "" Then Return 0

    ; Keep clear of the minimap/quest panel (top) and the HUD/chat (bottom).
    ; The minimap is skipped explicitly: its miniature map art must never be
    ; mistaken for a monster once live templates are in use.
    Local $iL = 0, $iT = 140, $iR = $g_iWinW - 1, $iB = $g_iWinH - 95
    If $g_iMmY > 0 And $g_iMmH > 0 And $g_iMmY + $g_iMmH + 4 > $iT Then $iT = $g_iMmY + $g_iMmH + 4
    If ($iR - $iL) < 60 Or ($iB - $iT) < 60 Then Return 0

    Local $a = _ImageSearch($g_sMobTemplates, $g_iWinX + $iL, $g_iWinY + $iT, $g_iWinX + $iR, $g_iWinY + $iB, 0, $g_iMobTol, 24)
    If Not IsArray($a) Then Return 0
    Local $iN = $a[0][0]
    If $iN < 1 Then Return 0

    Local $aUsed[24]
    For $i = 1 To $iN
        If $aUsed[$i - 1] Then ContinueLoop
        $aUsed[$i - 1] = 1
        Local $iCx = $a[$i][0] - $g_iWinX, $iCy = $a[$i][1] - $g_iWinY
        Local $iCnt = 1, $iSumX = $iCx, $iSumY = $iCy
        For $j = $i + 1 To $iN
            If $aUsed[$j - 1] Then ContinueLoop
            If Abs(($a[$j][0] - $g_iWinX) - $iCx) < 34 And Abs(($a[$j][1] - $g_iWinY) - $iCy) < 34 Then
                $aUsed[$j - 1] = 1
                $iCnt += 1
                $iSumX += $a[$j][0] - $g_iWinX
                $iSumY += $a[$j][1] - $g_iWinY
            EndIf
        Next
        If $g_iMobScreenCount < UBound($g_aMobScreen) Then
            $g_aMobScreen[$g_iMobScreenCount][0] = Round($iSumX / $iCnt)
            $g_aMobScreen[$g_iMobScreenCount][1] = Round($iSumY / $iCnt)
            $g_iMobScreenCount += 1
        EndIf
    Next
    Return $g_iMobScreenCount
EndFunc

; Bright neutral blobs on the playfield: the white/cream bodies of this server's
; snail-type monsters. The motion sensor above needs movement, and a monster that
; sits still produces none; these bodies are the brightest neutral thing in the
; scene (tree trunks are greenish - 211,221,187 - while a body reads 247,246,230),
; so a colour blob finds what a frame diff cannot.
; Fills $g_aMobScreen / $g_iMobScreenCount with CLIENT coordinates.
Func MS_FindLightMobs($iTop, $iBottom, $iStep = 3, $iSkipX1 = -1, $iSkipY1 = -1, $iSkipX2 = -1, $iSkipY2 = -1)
    $g_iMobScreenCount = 0
    If $iTop < 0 Then $iTop = 0
    If $iBottom > $g_iWinH - 1 Then $iBottom = $g_iWinH - 1
    Local $iH = $iBottom - $iTop
    If $g_iWinW < 200 Or $iH < 40 Or $iStep < 1 Then Return 0

    Local $hBmp = MS_CaptureClient(0, $iTop, $g_iWinW, $iH)
    If @error Or Not $hBmp Then Return SetError(2, 0, 0)
    Local $hOld = MS_BmpBegin($hBmp)

    Local $iCols = Int(($g_iWinW - 1) / $iStep) + 1
    Local $iRows = Int(($iH - 1) / $iStep) + 1
    Local $aMask[$iCols * $iRows]
    For $cy = 0 To $iRows - 1
        For $cx = 0 To $iCols - 1
            Local $c = MS_PixelFromBmp($cx * $iStep, $cy * $iStep)
            If $c < 0 Then ContinueLoop
            Local $r = MS_ColorR($c), $g = MS_ColorG($c), $b = MS_ColorB($c)
            Local $mx = $r, $mn = $r
            If $g > $mx Then $mx = $g
            If $b > $mx Then $mx = $b
            If $g < $mn Then $mn = $g
            If $b < $mn Then $mn = $b
            If $r >= 232 And $g >= 232 And $b >= 195 And ($mx - $mn) <= 45 Then $aMask[$cy * $iCols + $cx] = 1
        Next
    Next

    Local $aUsed[$iCols * $iRows], $aStack[$iCols * $iRows]
    For $cy = 0 To $iRows - 1
        For $cx = 0 To $iCols - 1
            Local $i0 = $cy * $iCols + $cx
            If $aUsed[$i0] Or $aMask[$i0] <> 1 Then ContinueLoop
            Local $sp = 0
            $aStack[$sp] = $i0
            $sp += 1
            $aUsed[$i0] = 1
            Local $iCnt = 0, $iMinC = $cx, $iMaxC = $cx, $iMinR = $cy, $iMaxR = $cy, $iSumX = 0, $iSumY = 0
            While $sp > 0
                $sp -= 1
                Local $cur = $aStack[$sp]
                Local $cc = Mod($cur, $iCols), $cr = Int($cur / $iCols)
                $iCnt += 1
                $iSumX += $cc
                $iSumY += $cr
                If $cc < $iMinC Then $iMinC = $cc
                If $cc > $iMaxC Then $iMaxC = $cc
                If $cr < $iMinR Then $iMinR = $cr
                If $cr > $iMaxR Then $iMaxR = $cr
                Local $aNx[8] = [$cc - 1, $cc + 1, $cc, $cc, $cc - 1, $cc + 1, $cc - 1, $cc + 1]
                Local $aNy[8] = [$cr, $cr, $cr - 1, $cr + 1, $cr - 1, $cr - 1, $cr + 1, $cr + 1]
                For $k = 0 To 7
                    Local $tx = $aNx[$k], $ty = $aNy[$k]
                    If $tx < 0 Or $tx >= $iCols Or $ty < 0 Or $ty >= $iRows Then ContinueLoop
                    Local $ni = $ty * $iCols + $tx
                    If $aUsed[$ni] Or $aMask[$ni] <> 1 Then ContinueLoop
                    $aUsed[$ni] = 1
                    $aStack[$sp] = $ni
                    $sp += 1
                Next
            WEnd
            ; A monster body is a compact block. Terrain highlights are thin
            ; slivers, the portal beam is huge, name-tag glyphs are small.
            Local $iPxW = ($iMaxC - $iMinC + 1) * $iStep
            Local $iPxH = ($iMaxR - $iMinR + 1) * $iStep
            If $iCnt < 10 Or $iPxW < 14 Or $iPxW > 64 Or $iPxH < 10 Or $iPxH > 64 Then ContinueLoop
            Local $xC = Round(($iSumX / $iCnt + 0.5) * $iStep)
            Local $yC = $iTop + Round(($iSumY / $iCnt + 0.5) * $iStep)
            ; The character's own sprite and name tag must never be a target.
            If $iSkipX1 >= 0 And $xC >= $iSkipX1 And $xC <= $iSkipX2 And $yC >= $iSkipY1 And $yC <= $iSkipY2 Then ContinueLoop
            If $g_iMobScreenCount < UBound($g_aMobScreen) Then
                $g_aMobScreen[$g_iMobScreenCount][0] = $xC
                $g_aMobScreen[$g_iMobScreenCount][1] = $yC
                $g_iMobScreenCount += 1
            EndIf
        Next
    Next

    MS_BmpEnd($hOld, $hBmp)
    Return $g_iMobScreenCount
EndFunc

; -------------------------------------------------------------------------------------
; Minimap auto-detection (the panel frame is a light 1px border around the map)
; -------------------------------------------------------------------------------------
Func MS_IsWhitePx($c)
    If $c < 0 Then Return False
    Return (MS_ColorR($c) >= 205 And MS_ColorG($c) >= 205 And MS_ColorB($c) >= 205)
EndFunc

Func MS_AutoDetectMinimap()
    If $g_iWinW < 400 Or $g_iWinH < 300 Then Return SetError(1, 0, 0)
    Local $iW = MS_Min($g_iWinW, 460), $iH = MS_Min($g_iWinH, 260)
    Local $hBmp = MS_CaptureClient(0, 0, $iW, $iH)
    If @error Or Not $hBmp Then Return SetError(2, 0, 0)
    Local $hOld = MS_BmpBegin($hBmp)
    Local $r = MS_FindMinimapBmp($iW, $iH)
    MS_BmpEnd($hOld, $hBmp)
    Return $r
EndFunc

; Finds the minimap picture in the currently selected bitmap, whose top-left is
; client (0,0), and stores the rect in the globals.
; The minimap is a fixed-size panel in the top-left. The reliable anchor is the
; player's yellow dot: find it, then bracket the map picture with the light
; frame lines around it. (The old row-pair heuristic latched onto the title bar
; and once saved a 112x82 slice of a 245x72 panel.)
Func MS_FindMinimapBmp($iW, $iH)
    If $iW < 200 Or $iH < 120 Then Return SetError(1, 0, 0)

    Local $iMx = -1, $iMy = -1
    For $y = 24 To $iH - 6 Step 2
        For $x = 4 To $iW - 6 Step 2
            Local $c = MS_PixelFromBmp($x, $y)
            If $c < 0 Then ContinueLoop
            Local $r = MS_ColorR($c), $g = MS_ColorG($c), $b = MS_ColorB($c)
            If $r >= 230 And $g >= 180 And $b <= 150 And ($g - $b) >= 60 Then
                If MS_IsPlayerDot($x, $y) Then
                    $iMx = $x
                    $iMy = $y
                    ExitLoop 2
                EndIf
            EndIf
        Next
    Next
    If $iMx < 0 Then Return SetError(3, 0, 0)

    ; Frame lines: the map picture is bounded by near-white rows and columns.
    Local $x1 = MS_Max(0, $iMx - 140), $x2 = MS_Min($iW - 1, $iMx + 140)
    Local $iTop = -1, $iBot = -1, $iL = -1, $iR = -1
    For $y = $iMy - 5 To 1 Step -1
        If MS_LightRunRow($x1, $x2, $y) >= ($x2 - $x1) * 0.55 Then
            $iTop = $y
            ExitLoop
        EndIf
    Next
    For $y = $iMy + 5 To $iH - 1
        If MS_LightRunRow($x1, $x2, $y) >= ($x2 - $x1) * 0.55 Then
            $iBot = $y
            ExitLoop
        EndIf
    Next
    If $iTop < 0 Or $iBot < 0 Or ($iBot - $iTop) < 40 Then Return SetError(4, 0, 0)
    For $x = $iMx - 5 To 1 Step -1
        If MS_LightRunCol($x, $iTop, $iBot) >= ($iBot - $iTop) * 0.55 Then
            $iL = $x
            ExitLoop
        EndIf
    Next
    For $x = $iMx + 5 To $iW - 1
        If MS_LightRunCol($x, $iTop, $iBot) >= ($iBot - $iTop) * 0.55 Then
            $iR = $x
            ExitLoop
        EndIf
    Next
    If $iL < 0 Or $iR < 0 Or ($iR - $iL) < 120 Then Return SetError(5, 0, 0)

    ; Keep a 1px margin so the frame itself is not scanned for dots.
    $g_iMmX = $iL + 1
    $g_iMmY = $iTop + 1
    $g_iMmW = $iR - $iL - 1
    $g_iMmH = $iBot - $iTop - 1
    Return 1
EndFunc

Func MS_LightRunRow($x1, $x2, $y)
    Local $n = 0
    For $x = $x1 To $x2
        If MS_IsWhitePx(MS_PixelFromBmp($x, $y)) Then $n += 1
    Next
    Return $n
EndFunc

Func MS_LightRunCol($x, $y1, $y2)
    Local $n = 0
    For $y = $y1 To $y2
        If MS_IsWhitePx(MS_PixelFromBmp($x, $y)) Then $n += 1
    Next
    Return $n
EndFunc

; A player marker is a bright yellow dot inside a dark ring.
Func MS_IsPlayerDot($x, $y)
    ; The centre itself must be bright yellow. Yellow map artwork has no dark
    ; ring, and a dark ring elsewhere has no yellow centre.
    Local $c0 = MS_PixelFromBmp($x, $y)
    If $c0 < 0 Then Return False
    Local $r0 = MS_ColorR($c0), $g0 = MS_ColorG($c0), $b0 = MS_ColorB($c0)
    If Not ($r0 >= 230 And $g0 >= 180 And $b0 <= 150 And ($g0 - $b0) >= 60) Then Return False

    ; The UI scales with the window: the dot is ~5 px across at 1366 (ring at
    ; r=3) and ~8 px at 1920 (ring at r=5..6). Demanding yellow AND dark at the
    ; same radius never passed on the scaled dot, so auto-detect could not find
    ; the panel and a wrong saved rect stayed in use. Count the ring over several
    ; radii instead; the yellow centre is already checked above. The ring is a
    ; soft grey outline, lighter than a mob dot's frame, so use the wide neutral
    ; range (25..150) rather than MS_IsDarkNeutral's strict 25..95.
    Local $iDark = 0
    For $iR = 3 To 7
        For $a = 0 To 330 Step 30
            Local $c = MS_PixelFromBmp($x + Round($iR * Cos($a * 3.14159265 / 180)), $y + Round($iR * Sin($a * 3.14159265 / 180)))
            If $c < 0 Then ContinueLoop
            Local $r = MS_ColorR($c), $g = MS_ColorG($c), $b = MS_ColorB($c)
            If Abs($r - $g) <= 25 And Abs($g - $b) <= 25 And $r >= 25 And $r <= 150 Then $iDark += 1
        Next
    Next
    Return ($iDark >= 6)
EndFunc

; True when the configured rect yields the player's yellow dot.
Func MS_VerifyMinimap()
    If $g_iMmW < 50 Or $g_iMmH < 20 Then Return False
    MS_ReadMinimap()
    Return ($g_iPlayerX >= 0)
EndFunc

; Locates the player sprite on screen (a core template captured from the
; character). Returns [clientX, clientY] of the match centre, or -1.
Func MS_FindPlayerOnScreen()
    If $g_sPlayerCore = "" Then Return SetError(1, 0, -1)
    ; PlayerCore may be a pipe-separated list (both facings of the character).
    Local $aP = StringSplit($g_sPlayerCore, "|", 2), $sFiles = ""
    For $i = 0 To UBound($aP) - 1
        If $aP[$i] = "" Then ContinueLoop
        Local $sOne = MS_Path($aP[$i])
        If FileExists($sOne) Then $sFiles &= ($sFiles = "" ? "" : "|") & $sOne
    Next
    If $sFiles = "" Then Return SetError(2, 0, -1)

    Local $iL = $g_iWinX, $iT = $g_iWinY + 110
    Local $iR = $g_iWinX + $g_iWinW - 1, $iB = $g_iWinY + $g_iWinH - 95
    Local $a = _ImageSearch($sFiles, $iL, $iT, $iR, $iB, 0, 28, 1)
    If Not IsArray($a) Or $a[0][0] < 1 Then Return SetError(3, 0, -1)
    Local $r[2] = [$a[1][0] - $g_iWinX, $a[1][1] - $g_iWinY]
    ; The character is never in the top UI strip or under the HUD. A "core" that
    ; matches there was captured from a UI text (the scan can OCR the quest panel)
    ; and must not become the player position.
    If $r[1] < 150 Or $r[1] > $g_iWinH - 100 Then Return SetError(4, 0, -1)
    If $r[0] < 20 Or $r[0] > $g_iWinW - 20 Then Return SetError(5, 0, -1)
    Return $r
EndFunc

; Finds the biggest strong-blue cluster in a horizontal band - the character's
; hair is the most distinctive thing on screen on this map. Returns [x,y] or -1.
Func MS_FindBlueBlob($iTop, $iBottom, $iNearX = -1)
    If $iBottom <= $iTop Then Return SetError(1, 0, -1)
    Local $hBmp = MS_CaptureClient(0, $iTop, $g_iWinW, $iBottom - $iTop)
    If @error Or Not $hBmp Then Return SetError(2, 0, -1)
    Local $hOld = MS_BmpBegin($hBmp)

    ; Search around the last known position: the camera cannot teleport the
    ; character, so a blue cluster 500 px away is a decoy (water, a blue mob).
    ; Without history, use the middle of the view, where the camera keeps the
    ; character except at map edges.
    Local $xL, $xR
    If $iNearX >= 0 Then
        $xL = $iNearX - 220
        $xR = $iNearX + 220
    Else
        ; No usable history (or the camera is clamped at a map edge, where the
        ; character can sit anywhere in the view): scan the whole width. The old
        ; 15%..85% window never reached a character parked at x=1565 and locked
        ; onto a blue decoy instead.
        $xL = 4
        $xR = $g_iWinW - 5
    EndIf
    If $xL < 4 Then $xL = 4
    If $xR > $g_iWinW - 5 Then $xR = $g_iWinW - 5
    If $xR - $xL < 100 Then Return SetError(6, 0, -1)
    Local $iStep = 3, $iCell = 24
    Local $iCols = Int($g_iWinW / $iCell) + 1

    Local $aSumX[1024], $aSumY[1024], $aN[1024]
    Local $iH = $iBottom - $iTop
    For $y = 0 To $iH - 1 Step $iStep
        For $x = $xL To $xR - 1 Step $iStep
            Local $c = MS_PixelFromBmp($x, $y)
            If $c < 0 Then ContinueLoop
            Local $r = MS_ColorR($c), $g = MS_ColorG($c), $b = MS_ColorB($c)
            ; The character's hair: saturated blue, but *dark* blue. Bright sky
            ; (e.g. 73,152,250) also passes a plain blue test and wins the
            ; "densest blob" contest through gaps in the foliage - that put the
            ; player anchor ~190 px off the character. Cap green at 120 so sky
            ; and bright water are excluded while hair (0,70,111) still counts.
            If $b >= 80 And $b <= 210 And ($b - $r) >= 45 And ($b - $g) >= 20 And $r <= 120 And $g <= 120 Then
                Local $i = Int($y / $iCell) * $iCols + Int($x / $iCell)
                If $i < 1024 Then
                    $aSumX[$i] += $x
                    $aSumY[$i] += $y
                    $aN[$i] += 1
                EndIf
            EndIf
        Next
    Next

    ; Pick the densest cell, then average that cell with its neighbours so a
    ; two-cell-wide head is measured as one blob. When a previous position is
    ; known, prefer the blob near it: the camera clamps at map edges, and a blue
    ; snail or a blue roof would otherwise win the "largest blue thing" contest.
    Local $iBest = -1, $iBestScore = -1.0e9
    For $i = 0 To 1023
        If $aN[$i] < 4 Then ContinueLoop
        Local $fScore = $aN[$i]
        If $iNearX >= 0 Then
            Local $fCellX = (Mod($i, $iCols) + 0.5) * $iCell
            $fScore -= Abs($fCellX - $iNearX) * 0.35
        EndIf
        If $fScore > $iBestScore Then
            $iBestScore = $fScore
            $iBest = $i
        EndIf
    Next
    MS_BmpEnd($hOld, $hBmp)
    If $iBest < 0 Then Return SetError(3, 0, -1)

    Local $iCx = Mod($iBest, $iCols), $iCy = Int($iBest / $iCols)
    Local $iSx = 0, $iSy = 0, $iN = 0
    For $dy = -1 To 1
        For $dx = -1 To 1
            Local $i = ($iCy + $dy) * $iCols + ($iCx + $dx)
            If $i >= 0 And $i < 1024 And $aN[$i] > 0 Then
                $iSx += $aSumX[$i]
                $iSy += $aSumY[$i]
                $iN += $aN[$i]
            EndIf
        Next
    Next
    If $iN < 5 Then Return SetError(4, 0, -1)

    Local $aRet[2] = [Round($iSx / $iN), $iTop + Round($iSy / $iN) + 45]
    Return $aRet
EndFunc

; Detects a monster HP bar: a thin horizontal run of saturated red with no red
; directly above or below it. Damaged monsters keep this bar for a few seconds,
; which makes it a reliable "there is a monster here" lock.
Func MS_FindMobBar($iX1, $iY1, $iX2, $iY2)
    If $iX2 <= $iX1 Or $iY2 <= $iY1 Then Return SetError(1, 0, -1)
    If $iY2 >= $g_iWinH Then $iY2 = $g_iWinH - 1
    If $iY1 < 0 Then $iY1 = 0

    Local $hBmp = MS_CaptureClient($iX1, $iY1, $iX2 - $iX1, $iY2 - $iY1)
    If @error Or Not $hBmp Then Return SetError(2, 0, -1)
    Local $hOld = MS_BmpBegin($hBmp)

    Local $iW = $iX2 - $iX1, $iH = $iY2 - $iY1
    Local $iFoundX = -1, $iFoundY = -1

    For $y = 0 To $iH - 1 Step 2
        Local $iRun = 0
        For $x = 0 To $iW - 1 Step 2
            Local $c = MS_PixelFromBmp($x, $y)
            If $c < 0 Then ContinueLoop
            Local $r = MS_ColorR($c), $g = MS_ColorG($c), $b = MS_ColorB($c)
            If $r > 170 And $g < 75 And $b < 75 Then
                $iRun += 1
                If $iRun >= 7 And $iRun <= 32 Then
                    ; thin bar? nothing red above/below the middle of the run, and a
                    ; dark frame row on at least one side (terrain has neither)
                    Local $iMid = $x - (Int($iRun / 2) * 2)
                    Local $cUp = MS_PixelFromBmp($iMid, $y - 4)
                    Local $cDn = MS_PixelFromBmp($iMid, $y + 4)
                    Local $rU = ($cUp < 0 ? 0 : MS_ColorR($cUp)), $gU = ($cUp < 0 ? 0 : MS_ColorG($cUp)), $bU = ($cUp < 0 ? 0 : MS_ColorB($cUp))
                    Local $rD = ($cDn < 0 ? 0 : MS_ColorR($cDn)), $gD = ($cDn < 0 ? 0 : MS_ColorG($cDn)), $bD = ($cDn < 0 ? 0 : MS_ColorB($cDn))
                    Local $bUpRed = ($rU > 170 And $gU < 75 And $bU < 75)
                    Local $bDnRed = ($rD > 170 And $gD < 75 And $bD < 75)
                    Local $bUpDark = ($cUp >= 0 And $rU < 70 And $gU < 70 And $bU < 70)
                    Local $bDnDark = ($cDn >= 0 And $rD < 70 And $gD < 70 And $bD < 70)
                    If Not $bUpRed And Not $bDnRed And ($bUpDark Or $bDnDark) Then
                        $iFoundX = $iX1 + $iMid
                        $iFoundY = $iY1 + $y
                        ExitLoop 2
                    EndIf
                    $iRun = 0
                ElseIf $iRun > 32 Then
                    $iRun = 0
                EndIf
            Else
                $iRun = 0
            EndIf
        Next
    Next
    MS_BmpEnd($hOld, $hBmp)

    If $iFoundX < 0 Then Return SetError(3, 0, -1)
    Local $aRet[2] = [$iFoundX, $iFoundY]
    Return $aRet
EndFunc

; -------------------------------------------------------------------------------------
; Motion sensor: monsters idle-animate (bob, blink, crawl) while the background is
; static. Two captures a few hundred ms apart, with the camera held still, therefore
; isolate every animated creature on screen. The player's own box is skipped.
; Fills $g_aMobScreen / $g_iMobScreenCount (CLIENT coordinates) and returns the count.
; -------------------------------------------------------------------------------------
Func MS_FindMotionMobs($iX1, $iY1, $iX2, $iY2, $iStep = 6, $iCell = 12, _
        $iSkipX1 = -1, $iSkipY1 = -1, $iSkipX2 = -1, $iSkipY2 = -1, $iGapMs = 450)
    If $iX2 <= $iX1 Or $iY2 <= $iY1 Then Return SetError(1, 0, 0)
    If $iX1 < 0 Then $iX1 = 0
    If $iY1 < 0 Then $iY1 = 0
    If $iX2 >= $g_iWinW Then $iX2 = $g_iWinW - 1
    If $iY2 >= $g_iWinH Then $iY2 = $g_iWinH - 1
    Local $iW = $iX2 - $iX1, $iH = $iY2 - $iY1
    If $iW < 60 Or $iH < 40 Then Return SetError(2, 0, 0)
    If $iGapMs < 200 Then $iGapMs = 200

    ; 1) The camera must be still. Two frames 120 ms apart must be nearly
    ; identical; a walking/gliding camera changes the whole screen and would turn
    ; every tree into a monster. On failure the caller keeps its old target list.
    Local $hA = MS_CaptureClient($iX1, $iY1, $iW, $iH)
    If @error Or Not $hA Then Return SetError(3, 0, 0)
    If Not MS_SleepStop(120) Then Return SetError(7, 0, -1)
    Local $hA2 = MS_CaptureClient($iX1, $iY1, $iW, $iH)
    If @error Or Not $hA2 Then
        _WinAPI_DeleteObject($hA)
        Return SetError(4, 0, 0)
    EndIf
    Local $fMoving = MS_FrameDiffPct($hA, $hA2, $iW, $iH, 8)
    If $fMoving > 2.0 Then
        _WinAPI_DeleteObject($hA)
        _WinAPI_DeleteObject($hA2)
        Return SetError(5, 0, -1)
    EndIf

    ; 2) Diff against a frame one idle-animation step later. The scene must also be
    ; still across that whole gap: a camera that starts gliding *after* the first
    ; check used to produce 30 "creatures" across the sky.
    If Not MS_SleepStop($iGapMs - 120) Then
        _WinAPI_DeleteObject($hA)
        Return SetError(7, 0, -1)
    EndIf
    Local $hB = MS_CaptureClient($iX1, $iY1, $iW, $iH)
    _WinAPI_DeleteObject($hA)
    If @error Or Not $hB Then
        _WinAPI_DeleteObject($hA2)
        Return SetError(4, 0, 0)
    EndIf
    If MS_FrameDiffPct($hA2, $hB, $iW, $iH, 8) > 2.5 Then
        _WinAPI_DeleteObject($hA2)
        _WinAPI_DeleteObject($hB)
        Return SetError(6, 0, -1)
    EndIf
    $g_iMobScreenCount = 0
    Local $n = MS_MotionClusters($hA2, $hB, $iW, $iH, $iStep, $iCell, _
            $iSkipX1, $iSkipY1, $iSkipX2, $iSkipY2, $iX1, $iY1)
    _WinAPI_DeleteObject($hA2)
    _WinAPI_DeleteObject($hB)
    Return $n
EndFunc

; Percentage of sampled pixels that differ between two bitmaps (0..100).
; Used to decide whether the camera is standing still.
Func MS_FrameDiffPct($hA, $hB, $iW, $iH, $iStep = 8)
    If $hA = 0 Or $hB = 0 Or $iW < 8 Or $iH < 8 Then Return -1
    Local $iSxN = Int($iW / $iStep), $iSyN = Int($iH / $iStep)
    If $iSxN < 2 Or $iSyN < 2 Then Return -1
    Local $aA[$iSxN * $iSyN]

    Local $hOld = DllCall($g_hGdi, "handle", "SelectObject", "handle", $g_hMemDC, "handle", $hA)[0]
    Local $k = 0
    For $sy = 0 To $iSyN - 1
        For $sx = 0 To $iSxN - 1
            $aA[$k] = MS_PixelFromBmp($sx * $iStep, $sy * $iStep)
            $k += 1
        Next
    Next
    DllCall($g_hGdi, "handle", "SelectObject", "handle", $g_hMemDC, "handle", $hOld)

    Local $iChanged = 0
    $hOld = DllCall($g_hGdi, "handle", "SelectObject", "handle", $g_hMemDC, "handle", $hB)[0]
    $k = 0
    For $sy = 0 To $iSyN - 1
        For $sx = 0 To $iSxN - 1
            Local $c = MS_PixelFromBmp($sx * $iStep, $sy * $iStep)
            Local $a = $aA[$k]
            $k += 1
            If $c < 0 Or $a < 0 Then ContinueLoop
            Local $d = Abs(MS_ColorR($c) - MS_ColorR($a)) + Abs(MS_ColorG($c) - MS_ColorG($a)) + Abs(MS_ColorB($c) - MS_ColorB($a))
            If $d > 90 Then $iChanged += 1
        Next
    Next
    DllCall($g_hGdi, "handle", "SelectObject", "handle", $g_hMemDC, "handle", $hOld)

    Return ($iChanged * 100.0) / ($iSxN * $iSyN)
EndFunc

; Core diff + clustering. $hA/$hB are caller-owned and are never deleted here;
; the selected GDI object is swapped back afterwards.
Func MS_MotionClusters($hA, $hB, $iW, $iH, $iStep, $iCell, _
        $iSkipX1, $iSkipY1, $iSkipX2, $iSkipY2, $iOffX, $iOffY)
    If $hA = 0 Or $hB = 0 Or $iW < 40 Or $iH < 30 Then Return SetError(1, 0, 0)
    Local $iCols = Int($iW / $iCell) + 1
    Local $iRows = Int($iH / $iCell) + 1
    Local $iSxN = Int($iW / $iStep), $iSyN = Int($iH / $iStep)
    If $iSxN < 2 Or $iSyN < 2 Then Return SetError(2, 0, 0)
    Local $aA[$iSxN * $iSyN]

    Local $hOld = DllCall($g_hGdi, "handle", "SelectObject", "handle", $g_hMemDC, "handle", $hA)[0]
    Local $k = 0
    For $sy = 0 To $iSyN - 1
        For $sx = 0 To $iSxN - 1
            $aA[$k] = MS_PixelFromBmp($sx * $iStep, $sy * $iStep)
            $k += 1
        Next
    Next
    DllCall($g_hGdi, "handle", "SelectObject", "handle", $g_hMemDC, "handle", $hOld)

    Local $aCell[$iCols * $iRows]
    $hOld = DllCall($g_hGdi, "handle", "SelectObject", "handle", $g_hMemDC, "handle", $hB)[0]
    $k = 0
    For $sy = 0 To $iSyN - 1
        Local $py = $sy * $iStep
        For $sx = 0 To $iSxN - 1
            Local $px = $sx * $iStep
            Local $c = MS_PixelFromBmp($px, $py)
            Local $a = $aA[$k]
            $k += 1
            If $c < 0 Or $a < 0 Then ContinueLoop
            Local $d = Abs(MS_ColorR($c) - MS_ColorR($a)) + Abs(MS_ColorG($c) - MS_ColorG($a)) + Abs(MS_ColorB($c) - MS_ColorB($a))
            If $d > 90 Then
                Local $cx = $iOffX + $px, $cy = $iOffY + $py
                If $cx >= $iSkipX1 And $cx <= $iSkipX2 And $cy >= $iSkipY1 And $cy <= $iSkipY2 Then ContinueLoop
                $aCell[Int($py / $iCell) * $iCols + Int($px / $iCell)] += 1
            EndIf
        Next
    Next
    ; Keep $hB selected: the cluster loop checks each blob for a name tag below it.

    ; Cluster active cells (8-neighbourhood) and keep monster-sized blobs.
    Local $aUsed[$iCols * $iRows]
    Local $aStack[$iCols * $iRows]
    For $i = 0 To $iCols * $iRows - 1
        If $aUsed[$i] Or $aCell[$i] < 2 Then ContinueLoop
        Local $sp = 0
        $aStack[$sp] = $i
        $sp += 1
        $aUsed[$i] = 1
        Local $iSumX = 0, $iSumY = 0, $iN = 0
        Local $iMinC = Mod($i, $iCols), $iMaxC = $iMinC
        Local $iMinR = Int($i / $iCols), $iMaxR = $iMinR
        While $sp > 0
            $sp -= 1
            Local $cur = $aStack[$sp]
            Local $cc = Mod($cur, $iCols), $cr = Int($cur / $iCols)
            $iSumX += $cc
            $iSumY += $cr
            $iN += 1
            If $cc < $iMinC Then $iMinC = $cc
            If $cc > $iMaxC Then $iMaxC = $cc
            If $cr < $iMinR Then $iMinR = $cr
            If $cr > $iMaxR Then $iMaxR = $cr
            For $dy = -1 To 1
                For $dx = -1 To 1
                    Local $nc = $cc + $dx, $nr = $cr + $dy
                    If $nc < 0 Or $nc >= $iCols Or $nr < 0 Or $nr >= $iRows Then ContinueLoop
                    Local $ni = $nr * $iCols + $nc
                    If $aUsed[$ni] Or $aCell[$ni] < 2 Then ContinueLoop
                    $aUsed[$ni] = 1
                    $aStack[$sp] = $ni
                    $sp += 1
                Next
            Next
        WEnd
        Local $iPxW = ($iMaxC - $iMinC + 1) * $iCell
        Local $iPxH = ($iMaxR - $iMinR + 1) * $iCell
        ; A creature is roughly 18-120 px wide and 18-130 px tall. A one-cell
        ; flicker, a swaying tree or a whole-platform shadow is rejected.
        If $iN < 2 Or $iPxW < 18 Or $iPxW > 120 Or $iPxH < 18 Or $iPxH > 130 Then ContinueLoop
        ; Players and NPCs animate too, but they carry a white name tag with a
        ; dark outline under the sprite. Do not aim at those.
        Local $iTagCx = Round(($iSumX / $iN + 0.5) * $iCell)
        Local $iTagY = ($iMaxR + 1) * $iCell + 2
        If MS_HasNameTagBmp($iTagCx, $iTagY) Then ContinueLoop
        If $g_iMobScreenCount < UBound($g_aMobScreen) Then
            $g_aMobScreen[$g_iMobScreenCount][0] = Round($iOffX + ($iSumX / $iN + 0.5) * $iCell)
            $g_aMobScreen[$g_iMobScreenCount][1] = Round($iOffY + ($iSumY / $iN + 0.5) * $iCell)
            $g_iMobScreenCount += 1
        EndIf
    Next
    DllCall($g_hGdi, "handle", "SelectObject", "handle", $g_hMemDC, "handle", $hOld)
    Return $g_iMobScreenCount
EndFunc

; True when the band under a blob looks like a name tag: white glyphs with a
; dark outline. Bitmap coordinates (the caller has the capture selected).
Func MS_HasNameTagBmp($iCx, $iYTop)
    Local $iBright = 0, $iDark = 0
    For $y = $iYTop To $iYTop + 20
        For $x = $iCx - 50 To $iCx + 50 Step 2
            Local $c = MS_PixelFromBmp($x, $y)
            If $c < 0 Then ContinueLoop
            Local $r = MS_ColorR($c), $g = MS_ColorG($c), $b = MS_ColorB($c)
            If $r >= 205 And $g >= 205 And $b >= 205 Then
                $iBright += 1
            ElseIf $r <= 80 And $g <= 80 And $b <= 80 Then
                $iDark += 1
            EndIf
        Next
    Next
    Return ($iBright >= 12 And $iDark >= 8)
EndFunc
; -------------------------------------------------------------------------------------
; Rope / ladder hint: the climbables on this server are twisted pale-beige strands
; (a rope) or two such strands with wooden rungs (a ladder). Tree bark is darker,
; so a column with a long run of bright beige is a good hint. The bot still proves
; it by pressing Up; this only says where to walk first.
; -------------------------------------------------------------------------------------
Func MS_IsRopePx($c)
    If $c < 0 Then Return False
    Local $r = MS_ColorR($c), $g = MS_ColorG($c), $b = MS_ColorB($c)
    Return ($r >= 180 And $g >= 165 And $b >= 120 And ($r - $b) >= 25 And ($r - $b) <= 120)
EndFunc

; x of the strongest narrow beige strand in the currently selected bitmap.
; $iY1/$iY2 are bitmap rows; returns -1 when nothing qualifies.
; With $iFeetY >= 0 only a strand whose vertical extent can be grabbed from that
; client y is returned (the bottom platform is full of ropes that belong to the
; platform above), and the extent is stored in $g_iRopeY1/$g_iRopeY2.
Func MS_FindRopeXBmp($iW, $iY1, $iY2, $iStepX = 2, $iStepY = 5, $iNearX = -1, $iYOff = 0, $iFeetY = -1, $iSide = 0)
    $g_iRopeY1 = -1
    $g_iRopeY2 = -1
    If $iY2 - $iY1 < 120 Or $iW < 100 Then Return -1
    Local $iRows = Int(($iY2 - $iY1) / $iStepY)
    If $iRows < 20 Then Return -1
    Local $iNeed = Int($iRows * 0.25)
    If $iNeed < 8 Then $iNeed = 8

    Local $aX[4096], $aN[4096], $n = 0
    For $x = 2 To $iW - 3 Step $iStepX
        Local $cnt = 0
        For $y = $iY1 To $iY2 - 1 Step $iStepY
            If MS_IsRopePx(MS_PixelFromBmp($x, $y)) Then $cnt += 1
        Next
        If $cnt >= $iNeed Then
            $aX[$n] = $x
            $aN[$n] = $cnt
            $n += 1
            If $n >= 4096 Then ExitLoop
        EndIf
    Next

    ; Group adjacent columns (a strand is 2-6 px wide). Keep the best narrow group;
    ; when a player position is known, prefer the one nearest to it. When a feet y
    ; is given, an unreachable group is passed over and the next candidate tried.
    Local $iBest = -1, $iBestScore = -1.0e9
    Local $iBestS1 = -1, $iBestS2 = -1
    Local $i = 0
    While $i < $n
        Local $j = $i
        While $j + 1 < $n And $aX[$j + 1] - $aX[$j] <= 6
            $j += 1
        WEnd
        If $j - $i <= 3 Then      ; 1..4 sampled columns
            Local $iMax = 0
            For $k = $i To $j
                If $aN[$k] > $iMax Then $iMax = $aN[$k]
            Next
            Local $iCx = Round(($aX[$i] + $aX[$j]) / 2)
            Local $fScore = $iMax
            If $iNearX >= 0 Then $fScore -= Abs($iCx - $iNearX) * 0.25
            ; Stay on the side we are already walking toward: flipping between two
            ; equally good strands made the climb search pace between them.
            If $iSide <> 0 And (($iCx - $iNearX) * $iSide) < 0 Then $fScore -= 200
            If $fScore > $iBestScore Then
                Local $bOk = True, $iS1 = -1, $iS2 = -1
                If $iFeetY >= 0 Then
                    Local $iMinY = 99999, $iMaxY = -1
                    For $y = $iY1 To $iY2 - 1 Step 3
                        If MS_IsRopePx(MS_PixelFromBmp($iCx, $y)) Then
                            If $y < $iMinY Then $iMinY = $y
                            If $y > $iMaxY Then $iMaxY = $y
                        EndIf
                    Next
                    If $iMaxY < 0 Then
                        $bOk = False
                    Else
                        $iS1 = $iYOff + $iMinY
                        $iS2 = $iYOff + $iMaxY
                        If $iS1 > $iFeetY + 40 Or $iS2 < $iFeetY - 200 Then $bOk = False
                    EndIf
                EndIf
                If $bOk Then
                    $iBestScore = $fScore
                    $iBest = $iCx
                    $iBestS1 = $iS1
                    $iBestS2 = $iS2
                EndIf
            EndIf
        EndIf
        $i = $j + 1
    WEnd

    $g_iRopeY1 = $iBestS1
    $g_iRopeY2 = $iBestS2
    Return $iBest
EndFunc
; Same scan on a fresh capture of the play area.
Func MS_FindRopeX($iNearX = -1, $iFeetY = -1, $iSide = 0)
    Local $iY1 = 150, $iY2 = $g_iWinH - 160
    If $iY2 - $iY1 < 150 Then Return -1
    Local $h = MS_CaptureClient(0, $iY1, $g_iWinW, $iY2 - $iY1)
    If @error Or Not $h Then Return -1
    Local $hOld = MS_BmpBegin($h)
    Local $x = MS_FindRopeXBmp($g_iWinW, 0, $iY2 - $iY1, 2, 5, $iNearX, $iY1, $iFeetY, $iSide)
    MS_BmpEnd($hOld, $h)
    If $x >= 0 Then Return $x + 0
    Return -1
EndFunc

; -------------------------------------------------------------------------------------
; Misc
; -------------------------------------------------------------------------------------
Func MS_Log($sMsg)
    Local $sLine = "[" & @HOUR & ":" & @MIN & ":" & @SEC & "] " & $sMsg
    If $g_hLog <> -1 Then FileWriteLine($g_hLog, $sLine)
    If $g_bGuiLog And $g_idGuiLog <> 0 Then
        GUICtrlSetData($g_idGuiLog, $sLine & @CRLF, 1)
    EndIf
EndFunc

Func MS_HudShow($sText)
    If Not $g_bShowHud Then Return
    If $g_hGame = 0 Then Return

    ; Keep the HUD off the client: the bot captures pixels from the client and a
    ; tooltip drawn on top of it would corrupt the HSV/gauges/minimap readings.
    Local $iW = 300, $iH = 56
    Local $iScrW = @DesktopWidth, $iScrH = @DesktopHeight
    If $iScrW < 800 Then $iScrW = 1920
    If $iScrH < 600 Then $iScrH = 1080

    Local $iX = $g_iWinX + $g_iWinW + 8
    Local $iY = $g_iWinY + 4

    If MS_RectOverlaps($iX, $iY, $iW, $iH, $g_iWinX, $g_iWinY, $g_iWinW, $g_iWinH) Or $iX + $iW > $iScrW Then
        $iX = $g_iWinX - $iW - 8
    EndIf
    If MS_RectOverlaps($iX, $iY, $iW, $iH, $g_iWinX, $g_iWinY, $g_iWinW, $g_iWinH) Or $iX < 0 Then
        $iX = $iScrW - $iW - 8
        $iY = $iScrH - $iH - 8
    EndIf
    ; Fullscreen client: nowhere safe to draw without corrupting a capture.
    If MS_RectOverlaps($iX, $iY, $iW, $iH, $g_iWinX, $g_iWinY, $g_iWinW, $g_iWinH) Then Return

    ToolTip($sText, $iX, $iY, "MSHack", 1, 3)
EndFunc

Func MS_RectOverlaps($x1, $y1, $w1, $h1, $x2, $y2, $w2, $h2)
    Return ($x1 < $x2 + $w2 And $x1 + $w1 > $x2 And $y1 < $y2 + $h2 And $y1 + $h1 > $y2)
EndFunc

Func MS_SleepStop($iMs)
    ; Sleep in small chunks so Stop is honoured inside long actions.
    Local $t = TimerInit()
    While TimerDiff($t) < $iMs
        If $g_bStopReq Then Return False
        Sleep(30)
    WEnd
    Return True
EndFunc

Func MS_Rand($iMin, $iMax)
    If $iMax <= $iMin Then Return $iMin
    Return Random($iMin, $iMax, 1)
EndFunc

Func MS_Min($a, $b)
    If $a < $b Then Return $a
    Return $b
EndFunc

Func MS_Max($a, $b)
    If $a > $b Then Return $a
    Return $b
EndFunc

Func MS_SleepJitter($iMs, $iPercent = 25)
    Local $iJ = Round($iMs * $iPercent / 100)
    Sleep($iMs + MS_Rand(-$iJ, $iJ))
EndFunc
