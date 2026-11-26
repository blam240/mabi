; =====================================================================================
;  TutorialBot.au3 - Maple Island / tutorial-island leveler (GUI edition)
;
;  GUI: Start / Pause / Stop, live HP/MP/EXP, mobs, level-ups, event log.
;  Hotkeys: Ctrl+Alt+P pause/resume, Ctrl+Alt+Q stop.
;
;  Behaviour:
;    * reads the HP/MP/EXP gauges and the minimap (yellow = you, red = mobs)
;    * hunts the nearest mob, loots, advances NPC dialogs
;    * HP <= SafeBelowPercent -> walks to the emptiest spot on the minimap and rests
;    * drinks the configured potion when low, revives after death
;    * never activates or steals focus; pauses while the game is not the active window
;
;  Run elevated (the game client runs elevated; otherwise it ignores the input).
; =====================================================================================
#RequireAdmin
#include <GUIConstantsEx.au3>
#include <WindowsConstants.au3>
#include <EditConstants.au3>
#include <Misc.au3>
#include "MSLib.au3"
#include "MapData.au3"

; -------------------------------------------------------------------------------------
; State
; -------------------------------------------------------------------------------------
Global Const $ST_STOPPED = 0
Global Const $ST_RUNNING = 1
Global $g_iState = $ST_STOPPED
Global $g_bPaused = False
Global $g_bAutoHold = False
Global $g_sHint = "idle"

Global $g_bDead = False
Global $g_bSafeMode = False
Global $g_sAction = "", $g_tActionLog = TimerInit()

Global $g_tStart = TimerInit()
Global $g_tLastVitals = TimerInit()
Global $g_tLastMinimap = TimerInit()
Global $g_tLastHud = TimerInit()
Global $g_tLastPickup = TimerInit()
Global $g_tLastTalk = TimerInit()
Global $g_tLastIdle = TimerInit()
Global $g_tLastTpl = TimerInit()
Global $g_tLastRect = TimerInit()
Global $g_tExpGain = TimerInit()
Global $g_tPlayerMove = TimerInit()
Global $g_tMoveCmd = TimerInit()
Global $g_tRevive = TimerInit()
Global $g_tSafeSince = TimerInit()
Global $g_tPotion = TimerInit()
Global $g_tGui = TimerInit()
Global $g_tStatusLog = TimerInit()
Global $g_tLastScreenMob = TimerInit()
Global $g_tStats = TimerInit()
Global $g_tDebugDump = TimerInit()
Global $g_tPatrolOnly = 0
Global $g_tLastEvidence = 0
Global $g_iPatrolSteps = 0
Global $g_iSafeNode = -1
Global $g_tLastHeal = TimerInit()
Global $g_bOnRope = False
Global $g_bAutoFocus = True
Global $g_iReviveX = 88, $g_iReviveY = 75   ; death dialog button, % of client
Global $g_iMemX = -1, $g_iMemY = -1, $g_tMem = 0, $g_iLastMemY = -1
Global $g_iMemExp = -1, $g_tMemExp = 0
Global $g_iMemMinX = -1, $g_iMemMaxX = -1
Global $g_iMemRopeX = -1, $g_iMemRopeTries = 0
Global $g_tAutoFocus = 0
Global $g_iHbDir = 1
Global $g_tMoveKey = 0
Global $g_iRestHp = -1
Global $g_tRestStart = TimerInit()
Global $g_tFleeStart = 0
Global $g_iHpPrev = -1
Global $g_iHpGlitch = 0
Global $g_iPatrolOnlySet = 0

Global $g_iLastExp = -1
Global $g_iLastPlayerX = -1
Global $g_iLevelUps = 0
Global $g_iZeroHpCount = 0
Global $g_iZeroHpNoGrey = 0
Global $g_iExpDropCount = 0
Global $g_iVitalsFail = 0
Global $g_iPrevHp = -1
Global $g_tTookDamage = TimerInit()
Global $g_iLastScreenDir = 0
Global $g_tLastScreenSeen = TimerInit()
Global $g_tScreenMobs = 0
Global $g_iScreenPatience = 0
Global $g_iMotionGap = 450
Global $g_tClimbSearch = 0
Global $g_iClimbY0 = -1
Global $g_iClimbX0 = -1
Global $g_iClimbDir = 0
Global $g_tRopeHint = 0
Global $g_iRopeX = -1
Global $g_sMapFp = ""
Global $g_sMapFpPending = ""
Global $g_iMapPendX = -1
Global $g_iMapPendY = -1
Global $g_tMapFp = 0
Global $g_bReturnMap = False
Global $g_iReturnX = -1
Global $g_iReturnY = -1
Global $g_tReturnTry = 0
Global $g_tReturnUp = 0
Global $g_tReturnCool = 0
Global $g_tNoTarget = TimerInit()
Global $g_tLastAttack = 0
Global $g_tHop = 0
Global $g_iGrabTries = 0
Global $g_iSkipRopeX = -1
Global $g_tSkipRope = 0
Global $g_bCrossPortal = False
Global $g_bMapCamOk = False
Global $g_iMmLost = 0, $g_tMmDetect = 0
Global $g_aSpawnSeenT[64]
Global $g_iFeetAnchor = -1, $g_iAnchorMiniY = -1
Global $g_aLadderX[16], $g_aLadderY[16], $g_iLadderCount = 0
Global $g_tLadderKey = 0
Global $g_iFleeDir = 0
Global $g_tFleeDir = 0
Global $g_iScreenExp = -1
Global $g_tSafeLook = 0
Global $g_iLookCount = 0
Global $g_iLookEvery = 3000
Global $g_iLookLast = -1
Global $g_iLookWhy = -1   ; diagnostics: why the last look was skipped
Global $g_aBadX[6] = [-1, -1, -1, -1, -1, -1]
Global $g_aBadT[6]
Global $g_iPatrolDir = 1
Global $g_iStuckCount = 0

Global $g_bSafeSpot = True
Global $g_iSafeBelow = 30
Global $g_iSafeResume = 45
Global $g_iSafeDist = 12
Global $g_iCritical = 10
Global $g_bAutoRestore = False
Global $g_tRestore = TimerInit()

; map data / pathing
Global $g_iCfgMapId = 0
Global $g_bCfgMapSprites = True
Global $g_bCfgUseGraph = True
Global $g_aPath[512], $g_iPathLen = 0, $g_iPathIdx = 0
Global $g_iPathGoal = -1
Global $g_bPlayerExact = False
Global $g_bPlayerBlob = False
Global $g_iPlayerSrc = 0
Global $g_tBlobGood = 0
Global $g_iBlobX = 0, $g_iBlobY = 0
Global $g_tPlayerBlob = TimerInit()

; navigation
Global $g_iMaxChase = 55
Global $g_iBlockDir = 0
Global $g_tBlock = TimerInit()
Global $g_iLastPlayerY = -1
Global $g_iMoveDir = 0

; -------------------------------------------------------------------------------------
; GUI
; -------------------------------------------------------------------------------------
Global $g_hGui = 0
Global $g_idStatus, $g_idDetail, $g_idStats, $g_idLog
Global $g_idBtnStart, $g_idBtnPause, $g_idBtnStop, $g_idBtnCalib, $g_idBtnMap, $g_idBtnLogs
Global $g_idName, $g_idBtnScan
Global $g_iCalibPid = 0, $g_bPausedByCalib = False

HotKeySet("^!q", "OnStopKey")
HotKeySet("^!p", "OnPauseKey")
HotKeySet("^!l", "OnLadderBookmark")

; -------------------------------------------------------------------------------------
; Ladder bookmarks: stand at a ladder/rope base, press Ctrl+Alt+L once. The bot then
; walks to that minimap spot and presses Up, which is far more reliable than
; recognising the ladder's pixels from arbitrary camera positions.
; -------------------------------------------------------------------------------------
Func OnLadderBookmark()
    AddLadderBookmark()
EndFunc

Func AddLadderBookmark()
    If $g_hGame = 0 Then
        MS_Log("ladder: game window not found")
        Return
    EndIf
    If $g_iWinW <= 0 Then MS_RefreshClientRect()
    MS_ReadMinimap()
    If $g_iPlayerX < 0 Or $g_iPlayerY < 0 Then
        MS_Log("ladder: no player dot - open the minimap first")
        Return
    EndIf
    Local $sFp = $g_sMapFp
    If $sFp = "" Then $sFp = MS_MinimapFingerprint()
    Local $s = ""
    If IniRead($g_sConfigPath, "Ladders", "Fp", "") = $sFp Then $s = IniRead($g_sConfigPath, "Ladders", "Spots", "")
    Local $sNew = $g_iPlayerX & "," & $g_iPlayerY
    If StringInStr($s, $sNew) = 0 Then
        $s = $s & ($s = "" ? "" : "|") & $sNew
        IniWrite($g_sConfigPath, "Ladders", "Fp", $sFp)
        IniWrite($g_sConfigPath, "Ladders", "Spots", $s)
    EndIf
    LoadLadderBookmarks()
    MS_Log("ladder bookmark saved at " & $g_iPlayerX & "," & $g_iPlayerY)
EndFunc

Func LoadLadderBookmarks()
    $g_iLadderCount = 0
    Local $sFp = $g_sMapFp
    If $sFp = "" Then $sFp = MS_MinimapFingerprint()
    If $sFp = "" Then Return
    If IniRead($g_sConfigPath, "Ladders", "Fp", "") <> $sFp Then Return
    Local $s = IniRead($g_sConfigPath, "Ladders", "Spots", "")
    If $s = "" Then Return
    Local $a = StringSplit($s, "|", 2)
    For $i = 0 To UBound($a) - 1
        Local $p = StringSplit($a[$i], ",", 2)
        If UBound($p) < 2 Then ContinueLoop
        If $g_iLadderCount >= UBound($g_aLadderX) Then ExitLoop
        $g_aLadderX[$g_iLadderCount] = Int($p[0])
        $g_aLadderY[$g_iLadderCount] = Int($p[1])
        $g_iLadderCount += 1
    Next
    If $g_iLadderCount > 0 Then MS_Log("ladder bookmarks: " & $g_iLadderCount & " for this map")
EndFunc

; Walks to the nearest bookmarked ladder on the current row and holds Up there.
Func LadderBookmarkStep()
    If $g_iLadderCount = 0 Or $g_iPlayerX < 0 Or $g_iPlayerY < 0 Then Return False
    Local $iBest = -1, $iBestD = 1.0e9
    For $i = 0 To $g_iLadderCount - 1
        If Abs($g_aLadderY[$i] - $g_iPlayerY) > 4 Then ContinueLoop
        Local $d = Abs($g_aLadderX[$i] - $g_iPlayerX)
        If $d < $iBestD Then
            $iBestD = $d
            $iBest = $i
        EndIf
    Next
    If $iBest < 0 Then Return False

    Local $dx = $g_aLadderX[$iBest] - $g_iPlayerX
    If Abs($dx) <= 1 Then
        Local $iY0 = $g_iPlayerY
        LogAct("ladder-up", StringFormat("x=%d hp=%d", $g_aLadderX[$iBest], $g_iHp))
        MS_ReleaseAll()
        MS_Tap($g_sKeyUp, 400)
        Sleep(160)
        MS_ReadMinimap()
        If $g_iPlayerY >= 0 And $iY0 >= 0 And $g_iPlayerY < $iY0 - 1 Then ClimbRope()
        $g_tMoveCmd = TimerInit()
        Return True
    EndIf

    Local $iDir = ($dx < 0 ? -1 : 1)
    LogAct("ladder-walk", StringFormat("dx=%d", $dx))
    $g_tMoveKey = TimerInit()
    $g_iMoveDir = $iDir
    MS_Hold(($iDir < 0 ? $g_sKeyLeft : $g_sKeyRight), MS_Rand(220, 380))
    $g_tMoveCmd = TimerInit()
    Return True
EndFunc


; -------------------------------------------------------------------------------------
Func Main()
    MS_Init()
    LoadExtraConfig()
    CreateGui()

    MS_Log("GUI ready - press Start (game must be running)")
    While True
        Local $msg = GUIGetMsg()
        Switch $msg
            Case $GUI_EVENT_CLOSE
                ExitLoop
            Case $g_idBtnStart
                StartBot()
            Case $g_idBtnPause
                TogglePause()
            Case $g_idBtnStop
                StopBot()
            Case $g_idBtnCalib
                LaunchCalibrate()
            Case $g_idBtnMap
                FetchMapData()
            Case $g_idBtnScan
                ScanForPlayer()
            Case $g_idBtnLogs
                If FileExists($g_sLogDir) Then ShellExecute($g_sLogDir)
        EndSwitch

        ; Resume by itself when the calibration tool is closed.
        If $g_iCalibPid > 0 And Not ProcessExists($g_iCalibPid) Then
            $g_iCalibPid = 0
            If $g_bPausedByCalib And $g_iState = $ST_RUNNING Then
                $g_bPausedByCalib = False
                TogglePause()
            EndIf
        EndIf

        If $g_iState = $ST_RUNNING And Not $g_bPaused Then
            BotTick()
        EndIf

        If TimerDiff($g_tGui) > 250 Then
            $g_tGui = TimerInit()
            UpdateGui()
        EndIf
        Sleep(15)
    WEnd

    StopBot()
    MS_Log("window closed - exit")
    MS_Shutdown()
    Exit 0
EndFunc

Func LoadExtraConfig()
    $g_bSafeSpot = (IniRead($g_sConfigPath, "Combat", "SafeSpot", 1) = 1)
    $g_iSafeBelow = Int(IniRead($g_sConfigPath, "Combat", "SafeBelowPercent", 30))
    $g_iSafeResume = Int(IniRead($g_sConfigPath, "Combat", "SafeResumePercent", 45))
    $g_iSafeDist = Int(IniRead($g_sConfigPath, "Combat", "SafeDistancePx", 12))
    $g_iCritical = Int(IniRead($g_sConfigPath, "Combat", "CriticalPercent", 10))
    $g_iMaxChase = Int(IniRead($g_sConfigPath, "Combat", "MaxChasePx", 55))
    $g_bAutoRestore = (IniRead($g_sConfigPath, "Bot", "AutoRestore", 0) = 1)
    $g_bAutoFocus = (IniRead($g_sConfigPath, "Bot", "AutoFocus", 1) = 1)
    $g_iReviveX = Int(IniRead($g_sConfigPath, "Bot", "ReviveX", 88))
    $g_iReviveY = Int(IniRead($g_sConfigPath, "Bot", "ReviveY", 75))
    $g_bCrossPortal = (IniRead($g_sConfigPath, "Bot", "CrossPortal", 0) = 1)
    $g_iCfgMapId = Int(IniRead($g_sConfigPath, "Map", "Id", 0))
    $g_bCfgMapSprites = (IniRead($g_sConfigPath, "Map", "Sprites", 1) = 1)
    $g_bCfgUseGraph = (IniRead($g_sConfigPath, "Map", "UseGraph", 1) = 1)

    $g_iLookEvery = Int(IniRead($g_sConfigPath, "Vision", "LookEveryMs", 3000))
    $g_iMotionGap = Int(IniRead($g_sConfigPath, "Vision", "MotionGapMs", 450))
    If $g_iLookEvery < 1200 Then $g_iLookEvery = 1200
    If $g_iMotionGap < 200 Then $g_iMotionGap = 200

    ; Live monster patches saved by Calibrate (Ctrl+Alt+7) sit in templates\.
    ; Only the *_core.png files are templates: the plain 64x64 captures are
    ; previews that include the terrain and can never match anywhere else.
    If $g_sMobTemplates = "" Then
        Local $aTpl = _FileListToArray(MS_Path("templates"), "mob_*_core.png", 1)
        If Not @error Then
            For $i = 1 To $aTpl[0]
                $g_sMobTemplates &= ($g_sMobTemplates = "" ? "" : "|") & "templates\" & $aTpl[$i]
            Next
        EndIf
    EndIf
EndFunc

Func CreateGui()
    $g_hGui = GUICreate("MSHack - Tutorial Island Leveler", 520, 380, -1, -1, BitOR($WS_CAPTION, $WS_SYSMENU, $WS_MINIMIZEBOX))
    GUISetFont(9, 400, 0, "Segoe UI")

    GUICtrlCreateLabel("STATE", 16, 14, 50, 18)
    GUICtrlSetColor(-1, 0x777777)
    $g_idStatus = GUICtrlCreateLabel("STOPPED", 70, 12, 430, 22)
    GUICtrlSetFont($g_idStatus, 11, 700, 0, "Segoe UI")

    $g_idDetail = GUICtrlCreateLabel("Press Start. The game window becomes the active window.", 16, 38, 488, 18)
    GUICtrlSetColor($g_idDetail, 0x555555)

    $g_idStats = GUICtrlCreateLabel("", 16, 60, 488, 40)
    GUICtrlSetFont($g_idStats, 9, 400, 0, "Consolas")

    $g_idBtnStart = GUICtrlCreateButton("Start", 12, 108, 70, 34)
    $g_idBtnPause = GUICtrlCreateButton("Pause", 88, 108, 70, 34)
    $g_idBtnStop = GUICtrlCreateButton("Stop", 164, 108, 70, 34)
    $g_idBtnCalib = GUICtrlCreateButton("Calibrate", 240, 108, 86, 34)
    $g_idBtnMap = GUICtrlCreateButton("Map", 332, 108, 56, 34)
    $g_idBtnLogs = GUICtrlCreateButton("Logs", 394, 108, 66, 34)
    GUICtrlSetState($g_idBtnPause, $GUI_DISABLE)
    GUICtrlSetState($g_idBtnStop, $GUI_DISABLE)

    GUICtrlCreateLabel("Player", 16, 152, 44, 20)
    $g_idName = GUICtrlCreateInput(IniRead($g_sConfigPath, "Vision", "PlayerName", ""), 64, 150, 150, 24)
    $g_idBtnScan = GUICtrlCreateButton("Scan player", 224, 149, 110, 26)

    GUICtrlCreateLabel("EVENTS", 16, 182, 80, 18)
    GUICtrlSetColor(-1, 0x777777)
    $g_idLog = GUICtrlCreateEdit("", 16, 202, 488, 162, BitOR($ES_READONLY, $ES_MULTILINE, $ES_AUTOVSCROLL, $WS_VSCROLL))
    GUICtrlSetFont($g_idLog, 8, 400, 0, "Consolas")
    GUICtrlSetBkColor($g_idLog, 0x101010)
    GUICtrlSetColor($g_idLog, 0xC8C8C8)

    GUISetState(@SW_SHOW, $g_hGui)

    ; Route MS_Log() lines into the GUI log pane.
    $g_bGuiLog = True
    $g_idGuiLog = $g_idLog
EndFunc

Func UpdateGui()
    If $g_iState = $ST_STOPPED Then
        GUICtrlSetData($g_idStatus, "STOPPED")
        GUICtrlSetColor($g_idStatus, 0x707070)
        GUICtrlSetData($g_idDetail, "Press Start. Keep the MapleStory window active.")
    ElseIf $g_bPaused Then
        GUICtrlSetData($g_idStatus, "PAUSED")
        GUICtrlSetColor($g_idStatus, 0xD08000)
        GUICtrlSetData($g_idDetail, "Ctrl+Alt+P to resume.")
    Else
        Local $s = "RUNNING - " & $g_sHint
        GUICtrlSetData($g_idStatus, $s)
        If $g_sHint = "MINIMIZED" Or $g_sHint = "NO GAME" Then
            GUICtrlSetColor($g_idStatus, 0xC02020)
        ElseIf $g_sHint = "NOT FOCUSED" Or $g_sHint = "SAFE SPOT" Or $g_sHint = "DEAD" Then
            GUICtrlSetColor($g_idStatus, 0xD08000)
        Else
            GUICtrlSetColor($g_idStatus, 0x1E8E3E)
        EndIf
        GUICtrlSetData($g_idDetail, "Ctrl+Alt+P pause   Ctrl+Alt+Q stop")
    EndIf

    Local $iEl = Int(TimerDiff($g_tStart) / 1000)
    If $g_iState = $ST_STOPPED Then $iEl = 0
    GUICtrlSetData($g_idStats, StringFormat("HP %4s%%  MP %4s%%  EXP %4s%%   minimap dots %d / on screen %d" & @CRLF & _
            "level-ups %d   uptime %02d:%02d:%02d   input %s", _
            ($g_iHp < 0 ? "-" : $g_iHp), ($g_iMp < 0 ? "-" : $g_iMp), ($g_iExp < 0 ? "-" : $g_iExp), _
            $g_iMobCount, $g_iMobScreenCount, $g_iLevelUps, Int($iEl / 3600), Int(Mod($iEl, 3600) / 60), Mod($iEl, 60), _
            ($g_bBackground ? "background" : "focus")))

    GUICtrlSetState($g_idBtnStart, ($g_iState = $ST_STOPPED ? $GUI_ENABLE : $GUI_DISABLE))
    GUICtrlSetState($g_idBtnPause, ($g_iState = $ST_RUNNING ? $GUI_ENABLE : $GUI_DISABLE))
    GUICtrlSetState($g_idBtnStop, ($g_iState = $ST_RUNNING ? $GUI_ENABLE : $GUI_DISABLE))
    GUICtrlSetData($g_idBtnPause, ($g_bPaused ? "Resume" : "Pause"))
EndFunc

; -------------------------------------------------------------------------------------
; Start / stop
; -------------------------------------------------------------------------------------
Func StartBot()
    If $g_iState = $ST_RUNNING Then Return

    ; Pick up templates / tuning captured since the program started.
    MS_LoadConfig()
    LoadExtraConfig()

    If Not MS_FindGame() Then
        MS_Log("MapleStory is not running (MapleStory.exe)")
        MsgBox(0, "MSHack", "MapleStory is not running." & @CRLF & @CRLF & "Start the game, log in, then press Start.")
        Return
    EndIf

    ; Take the game window (Start is an explicit request to play).
    If BitAND(WinGetState($g_hGame), 16) Then
        MS_RestoreGame()
        Sleep(900)
    EndIf
    If Not MS_IsGameFocused() Then
        MS_ForceFocus()
        Local $tFocus = TimerInit()
        While Not MS_IsGameFocused() And TimerDiff($tFocus) < 3000
            Sleep(120)
        Wend
    EndIf
    If MS_IsGameFocused() Then
        MS_Log("game window focused")
    Else
        MS_Log("WARN: could not focus the game window")
    EndIf
    If Not MS_RefreshClientRect() Then
        MS_Log("cannot read the client rectangle")
        Return
    EndIf

    ; The UI scales with the window (1920x1080 is 1.405x of the calibrated
    ; 1366x768). The config keeps the 1366 geometry, so scale the minimap rect
    ; here - otherwise the yellow player dot falls outside it and the bot reads
    ; mobs 0 all run.
    If $g_iWinW > 0 And $g_iWinW <> 1366 Then
        Local $fUi = $g_iWinW / 1366.0
        $g_iMmX = Round($g_iMmX * $fUi)
        $g_iMmY = Round($g_iMmY * $fUi)
        $g_iMmW = Round($g_iMmW * $fUi)
        $g_iMmH = Round($g_iMmH * $fUi)
        MS_Log(StringFormat("UI scale %.2f -> minimap %d,%d %dx%d", $fUi, $g_iMmX, $g_iMmY, $g_iMmW, $g_iMmH))
    EndIf

    ; The gauges were measured on a 1920-wide client. The window can be resized
    ; (it is 1536x864 right now), so scale the config baseline to the live size.
    If $g_iWinW > 0 And $g_iWinW <> 1920 Then
        Local $fHud = $g_iWinW / 1920.0
        $g_iHpX1 = Round(IniRead($g_sConfigPath, "Hud", "HpX1", $g_iHpX1) * $fHud)
        $g_iHpX2 = Round(IniRead($g_sConfigPath, "Hud", "HpX2", $g_iHpX2) * $fHud)
        $g_iMpX1 = Round(IniRead($g_sConfigPath, "Hud", "MpX1", $g_iMpX1) * $fHud)
        $g_iMpX2 = Round(IniRead($g_sConfigPath, "Hud", "MpX2", $g_iMpX2) * $fHud)
        $g_iExpX1 = Round(IniRead($g_sConfigPath, "Hud", "ExpX1", $g_iExpX1) * $fHud)
        $g_iExpX2 = Round(IniRead($g_sConfigPath, "Hud", "ExpX2", $g_iExpX2) * $fHud)
        $g_iBarY = Round(IniRead($g_sConfigPath, "Hud", "BarY", $g_iBarY) * $fHud)
        MS_Log(StringFormat("HUD scaled x%.3f for %dx%d", $fHud, $g_iWinW, $g_iWinH))
    EndIf

    If Not MS_VerifyHud() Then
        If IniRead($g_sConfigPath, "Hud", "AutoDetect", 0) = 1 Then
            MS_Log("gauge coordinates do not match - auto-detecting")
            If MS_AutoDetectHud() Then
                MS_SaveHudConfig()
                MS_Log(StringFormat("HUD: HP %d..%d  MP %d..%d  EXP %d..%d  y=%d", _
                        $g_iHpX1, $g_iHpX2, $g_iMpX1, $g_iMpX2, $g_iExpX1, $g_iExpX2, $g_iBarY))
            Else
                MS_Log("WARN: gauge auto-detect failed - are you in-game?")
            EndIf
        Else
            ; The rects are measured for this client. A failed verification at
            ; Start is usually a frame where the HUD is not drawn yet; re-detecting
            ; then installs the menu buttons as gauges (EXP stuck at 97).
            MS_Log("WARN: gauge verification failed - keeping configured rects (Hud AutoDetect=0)")
        EndIf
    EndIf

    ; Minimap: the yellow player dot is the only thing that proves the rect is
    ; right. If it is not there, re-detect the panel (the client may have been
    ; resized) and save it; a wrong rect hides the mob dots and breaks everything.
    If Not MS_VerifyMinimap() Then
        MS_Log("WARN: no player marker at the minimap rect (" & $g_iMmX & "," & $g_iMmY & " " & $g_iMmW & "x" & $g_iMmH & ") - auto-detecting")
        If MS_RedetectMinimap() Then
            MS_Log(StringFormat("minimap re-detected: %d,%d %dx%d", $g_iMmX, $g_iMmY, $g_iMmW, $g_iMmH))
        ElseIf @error = 2 Then
            MS_Log("WARN: auto-detected minimap has no player dot - mark it with Calibrate Ctrl+Alt+8")
        Else
            MS_Log("WARN: minimap auto-detect failed (error " & @error & ") - mark it with Calibrate Ctrl+Alt+8")
        EndIf
    Else
        MS_Log(StringFormat("minimap confirmed: %d,%d %dx%d", $g_iMmX, $g_iMmY, $g_iMmW, $g_iMmH))
    EndIf

    ; Map graph + monster sprites. Remember the choice per minimap picture, but
    ; only when map data is wanted at all: a remembered id must not switch the
    ; graph back on after the config says Id=0/UseGraph=0.
    If $g_iCfgMapId <= 0 And ($g_bCfgUseGraph Or $g_bCfgMapSprites) Then
        Local $fp = MS_MinimapFingerprint()
        If $fp <> "" Then
            Local $iKnown = Int(IniRead($g_sConfigPath, "Maps", $fp, 0))
            If $iKnown > 0 Then
                $g_iCfgMapId = $iKnown
                MS_Log("map: remembered id " & $iKnown & " for this minimap")
            EndIf
        EndIf
    EndIf

    LoadMapData()

    ; The map's world bounds also give the character's screen position from the
    ; minimap dot. Validate them even when the A* graph is off: the camera math
    ; only helps if this map's bounds really describe the visible map.
    $g_bMapCamOk = False
    If $g_iMapW > 0 And $g_iPlayerX >= 0 Then
        $g_bMapCamOk = MapValidate()
        MS_Log("map camera: " & ($g_bMapCamOk ? "bounds match the minimap" : "bounds do NOT match - using screen position"))
    EndIf

    If $g_bGraphOk Then
        If MapValidate() Then
            MS_Log("map graph matches the minimap - A* pathing enabled")
        Else
            MS_Log("WARN: map graph does not match the visible map - pathing off")
            MS_Log("      press Map and pick this map from the list (it is remembered)")
            $g_bGraphOk = False
        EndIf
    EndIf

    EnsureGuiClearOfClient()

    $g_bStopReq = False
    $g_iState = $ST_RUNNING
    $g_bPaused = False
    $g_bDead = False
    $g_bSafeMode = False
    $g_tClimbSearch = 0
    $g_iFleeDir = 0
    $g_iClimbY0 = -1
    $g_iClimbX0 = -1
    $g_iClimbDir = 0
    $g_tRopeHint = 0
    $g_sMapFp = ""
    $g_sMapFpPending = ""
    $g_iMapPendX = -1
    $g_iMapPendY = -1
    $g_bReturnMap = False
    $g_iReturnX = -1
    $g_tReturnUp = 0
    $g_tReturnCool = 0
    $g_tNoTarget = TimerInit()
    $g_tHop = 0
    $g_iRopeX = -1
    $g_iGrabTries = 0
    $g_iLadderCount = 0
    $g_bAutoHold = False
    $g_sHint = "HUNT"
    $g_tStart = TimerInit()
    $g_tLastVitals = TimerInit()
    $g_tLastMinimap = TimerInit()
    $g_tLastPickup = TimerInit()
    $g_tLastTalk = TimerInit()
    $g_tLastIdle = TimerInit()
    $g_tExpGain = TimerInit()
    $g_tPlayerMove = TimerInit()
    $g_iLastExp = -1
    $g_iLevelUps = 0
    $g_iZeroHpCount = 0

    MS_Log(StringFormat("started: client %dx%d @ %d,%d  attack=%s potion=%s", _
            $g_iWinW, $g_iWinH, $g_iWinX, $g_iWinY, $g_sKeyAttack, ($g_sKeyPotion = "" ? "<none>" : $g_sKeyPotion)))
    ; Bounds calibration disabled: this map is narrower than the viewport, so the
    ; camera never clamps and there is nothing to measure. It only cost a fall per
    ; Start. The exact memory position is still used for the fall guard.
EndFunc

Func StopBot()
    If $g_iState = $ST_STOPPED Then Return
    $g_bStopReq = True
    $g_iState = $ST_STOPPED
    $g_bPaused = False
    $g_bSafeMode = False
    $g_tClimbSearch = 0
    MS_ReleaseAll()
    MS_Log("stopped")
EndFunc

Func TogglePause()
    If $g_iState <> $ST_RUNNING Then Return
    $g_bPaused = Not $g_bPaused
    If $g_bPaused Then
        MS_ReleaseAll()
        MS_Log("paused")
    Else
        $g_tLastVitals = TimerInit()
        $g_tLastMinimap = TimerInit()
        MS_Log("resumed")
    EndIf
EndFunc

Func OnStopKey()
    StopBot()
EndFunc

Func OnPauseKey()
    TogglePause()
EndFunc

; -------------------------------------------------------------------------------------
; Map data: foothold/rope graph + monster sprites from maplestory.io.
; -------------------------------------------------------------------------------------
Func LoadMapData()
    $g_bGraphOk = False
    $g_iPathLen = 0
    If $g_iCfgMapId <= 0 Then
        MS_Log("map: no id set - heuristic movement only")
        Return
    EndIf

    MD_Init($g_sDataDir)
    Local $n = MD_Load($g_iCfgMapId)
    If $n < 2 Then
        MS_Log("map " & $g_iCfgMapId & ": load failed (error " & @error & ")")
        Return
    EndIf
    MS_Log(StringFormat("map %d: %d nodes, %d ropes, %d monster types", $g_iCfgMapId, $n, $g_iRopeCount, $g_iMobIdCount))

    If $g_bCfgMapSprites Then
        Local $s = MD_FetchSprites($g_sDataDir, 4)
        If $s <> "" Then
            ; Keep any templates captured from this client (Ctrl+Alt+7): they are
            ; pixel-identical to what is on screen, unlike the downloaded art.
            If $g_sMobTemplates <> "" Then
                $g_sMobTemplates = $s & "|" & $g_sMobTemplates
            Else
                $g_sMobTemplates = $s
            EndIf
            MS_Log("map sprites ready: " & StringReplace($s, "|", ", "))
        Else
            MS_Log("map sprites: none downloaded")
        EndIf
    EndIf

    ; One-time diagnostic: number of templates the sprite search will use.
    Local $aT = StringSplit($g_sMobTemplates, "|", 2)
    MS_Log("sprite detector: " & ($g_sMobTemplates = "" ? 0 : UBound($aT)) & " templates, tolerance " & $g_iMobTol)

    If $g_bCfgUseGraph Then
        $g_bGraphOk = ($g_iNodeCount >= 2)
    Else
        $g_bGraphOk = False
    EndIf
EndFunc

; Does the loaded graph match what is on the minimap right now?
Func MapValidate()
    If Not $g_bGraphOk Then Return False
    MS_ReadMinimap()
    ; Validate against the exact player position when memory is live: the dot is
    ; unreliable here, and a false position makes the graph look mismatched.
    MemReadPlayer()
    MemApplyMinimap()
    If $g_iPlayerX < 0 Then Return False
    Local $w = MD_WorldFromMini($g_iPlayerX, $g_iPlayerY, $g_iMmW, $g_iMmH)
    Local $iN = MD_NearestNode($w[0], $w[1])
    If $iN < 0 Then Return False
    Return (Abs($g_aNodeY[$iN] - $w[1]) < 140)
EndFunc

; Finds the player by name (OCR of the name tag) and stores the body above it as
; the player core, so tracking works for any character appearance.
Func LevDist($a, $b)
    Local $la = StringLen($a), $lb = StringLen($b)
    If $la = 0 Then Return $lb
    If $lb = 0 Then Return $la
    Local $prev[$lb + 1], $cur[$lb + 1]
    For $j = 0 To $lb
        $prev[$j] = $j
    Next
    For $i = 1 To $la
        $cur[0] = $i
        For $j = 1 To $lb
            Local $cost = (StringMid($a, $i, 1) = StringMid($b, $j, 1) ? 0 : 1)
            Local $v1 = $prev[$j] + 1
            Local $v2 = $cur[$j - 1] + 1
            Local $v3 = $prev[$j - 1] + $cost
            Local $v = $v1
            If $v2 < $v Then $v = $v2
            If $v3 < $v Then $v = $v3
            $cur[$j] = $v
        Next
        For $j = 0 To $lb
            $prev[$j] = $cur[$j]
        Next
    Next
    Return $prev[$lb]
EndFunc

Func ScanForPlayer()
    Local $sName = GUICtrlRead($g_idName)
    MS_Log("scan: button pressed, name='" & $sName & "'")
    If $sName = "" Then
        MS_Log("scan: type your character name first")
        Return
    EndIf
    IniWrite($g_sConfigPath, "Vision", "PlayerName", $sName)

    ; The scan may be used before Start, so resolve the game window here (the
    ; handle changes whenever the client restarts).
    If Not MS_FindGame() Then
        MS_Log("scan: MapleStory window not found - is the game running?")
        Return
    EndIf
    MS_RefreshClientRect()
    MS_Log("scan: game window 0x" & Hex($g_hGame) & " client " & $g_iWinW & "x" & $g_iWinH & " @ " & $g_iWinX & "," & $g_iWinY)

    ; Take the game window first: the scan reads the live client and the game only
    ; renders/accepts input while it is the active window.
    If BitAND(WinGetState($g_hGame), 16) Then MS_RestoreGame()
    Sleep(250)
    If Not MS_IsGameFocused() Then
        MS_ForceFocus()
        Local $tFocus = TimerInit()
        While Not MS_IsGameFocused() And TimerDiff($tFocus) < 3000
            Sleep(120)
        WEnd
    EndIf
    If MS_IsGameFocused() Then
        MS_Log("scan: game window focused")
    Else
        MS_Log("scan: WARN could not focus the game window")
    EndIf
    Sleep(350)

    If Not MS_IsGameReady() Then
        MS_Log("scan: game window is minimized/not visible")
        Return
    EndIf
    If Not MS_RefreshClientRect() Then
        MS_Log("scan: cannot read the client rectangle")
        Return
    EndIf

    ; Capture the whole play area: a region centred on the estimated player misses
    ; the name tag (and the character usually stands near the bottom of the view).
    Local $aPos = PlayerScreenPos()
    Local $iX = 0, $iY = 100
    Local $iW = $g_iWinW, $iH = $g_iWinH - $iY - 82
    Local $iScale = 2
    Local $sImg = $g_sCaptureDir & "\scan.png"
    Local $sTxt = $g_sCaptureDir & "\scan.txt"
    FileDelete($sTxt)
    If Not MS_SaveScaledPng($iX, $iY, $iW, $iH, $iScale, $sImg) Then
        MS_Log("scan: capture failed")
        Return
    EndIf
    MS_Log("scan: started for '" & $sName & "' (capturing " & $iW & "x" & $iH & ")")

    Run('powershell -NoProfile -ExecutionPolicy Bypass -File "' & $g_sAppDir & '\tools\Ocr.ps1" -Path "' & $sImg & '" -Out "' & $sTxt & '"', "", @SW_HIDE)
    Local $t = TimerInit()
    While (Not FileExists($sTxt) Or FileGetSize($sTxt) = 0) And TimerDiff($t) < 15000
        Sleep(150)
    WEnd
    If Not FileExists($sTxt) Then
        MS_Log("scan: OCR timeout - no result")
        Return
    EndIf
    Sleep(200)

    Local $sWant = StringLower(StringRegExpReplace($sName, "[^A-Za-z0-9]", ""))
    Local $aFile = FileReadToArray($sTxt)
    If @error Then
        MS_Log("scan: OCR produced nothing")
        Return
    EndIf

    ; OCR returns look-alike words and misreads letters; several candidates can
    ; match 'Pilgamesh' loosely. Keep them all, then take the first one that has
    ; the blue character above it instead of abandoning the scan on the first
    ; (usually wrong) candidate.
    Local $aCx[32], $aCy[32], $aCd[32], $nC = 0
    For $i = 0 To UBound($aFile) - 1
        Local $p = StringSplit($aFile[$i], @TAB, 2)
        If UBound($p) < 5 Then ContinueLoop
        Local $sWord = StringLower(StringRegExpReplace($p[0], "[^A-Za-z0-9]", ""))
        If $sWord = "" Then ContinueLoop
        If StringInStr($sWord, $sWant) = 0 And StringInStr($sWant, $sWord) = 0 Then
            ; OCR misreads a letter here and there ('Pyilgamesh'); allow a small edit distance.
            If LevDist($sWord, $sWant) > 2 Then ContinueLoop
        EndIf
        Local $iCx = $iX + Round((Int($p[1]) + Int($p[3]) / 2) / $iScale)
        Local $iCy = $iY + Round(Int($p[2]) / $iScale)
        ; The quest panel and minimap sit in the top strip; their text is not the
        ; character's name tag (that mistake saved a UI core once).
        If $iCy < 230 Or $iCy > $g_iWinH - 110 Then ContinueLoop
        If $nC < UBound($aCx) Then
            $aCx[$nC] = $iCx
            $aCy[$nC] = $iCy
            $aCd[$nC] = Abs($iCx - $aPos[0]) + Abs($iCy - $aPos[1])
            $nC += 1
        EndIf
    Next

    If $nC = 0 Then
        MS_Log("scan: '" & $sName & "' not found in OCR result (try Ctrl+Alt+9 on the name)")
        Return
    EndIf

    ; Nearest first: the tag is normally right under the estimated player.
    For $i = 1 To $nC - 1
        Local $vx = $aCx[$i], $vy = $aCy[$i], $vd = $aCd[$i], $j = $i - 1
        While $j >= 0 And $aCd[$j] > $vd
            $aCx[$j + 1] = $aCx[$j]
            $aCy[$j + 1] = $aCy[$j]
            $aCd[$j + 1] = $aCd[$j]
            $j -= 1
        WEnd
        $aCx[$j + 1] = $vx
        $aCy[$j + 1] = $vy
        $aCd[$j + 1] = $vd
    Next

    Local $iBestX = -1, $iBestY = -1
    For $i = 0 To $nC - 1
        If ScanHairAt($aCx[$i], $aCy[$i]) Then
            $iBestX = $aCx[$i]
            $iBestY = $aCy[$i]
            ExitLoop
        EndIf
    Next
    If $iBestX < 0 Then
        ; Windows OCR is unreliable on this client (small white tag over a busy
        ; background): it often returns nothing or a look-alike elsewhere. The
        ; runtime tracks the character by its blue hair, so use the same anchor
        ; here - a scan must not fail just because the tag was not read.
        Local $aBlob = MS_FindBlueBlob(Int($g_iWinH * 0.50), Int($g_iWinH * 0.88))
        If Not IsArray($aBlob) Then
            MS_Log("scan: no name tag and no blue character found - use Ctrl+Alt+9")
            Return
        EndIf
        $iBestX = $aBlob[0]
        $iBestY = $aBlob[1] + 35
        MS_Log(StringFormat("scan: no valid tag - using the blue character at %d,%d", $iBestX, $aBlob[1]))
    Else
        MS_Log(StringFormat("scan: name tag at %d,%d - capturing the body above it", $iBestX, $iBestY))
    EndIf
    $g_iFeetAnchor = $iBestY - 8
    MS_ReadMinimap()
    If $g_iPlayerY >= 0 Then $g_iAnchorMiniY = $g_iPlayerY

    ; The tag is just under the character: anchor the hair search here so the very
    ; first look after Start cannot pick a blue decoy across the map.
    $g_iBlobX = $iBestX
    $g_iBlobY = $iBestY - 35
    $g_bPlayerBlob = True
    $g_iPlayerSrc = 1
    $g_tBlobGood = TimerInit()
    $g_tPlayerBlob = TimerInit()

    Local $sRaw = $g_sCaptureDir & "\player-auto.png"
    Local $sCore = $g_sAppDir & "\templates\player_core.png"
    FileDelete($sCore)
    If Not _ImageSearch_ScreenCapture_SaveImage($sRaw, $g_iWinX + $iBestX - 28, $g_iWinY + $iBestY - 70, _
            $g_iWinX + $iBestX + 28, $g_iWinY + $iBestY - 10, 0) Then
        MS_Log("scan: body capture failed")
        Return
    EndIf
    If MD_MakeOpaqueCore($sRaw, $sCore) Then
        ; The character's idle sprite mirrors when it turns around, and a core
        ; captured in one facing stops matching in the other. Register both.
        Local $sCoreF = $g_sAppDir & "\templates\player_core_f.png"
        FileDelete($sCoreF)
        If MD_MirrorSprite($sCore, $sCoreF) Then
            IniWrite($g_sConfigPath, "Vision", "PlayerCore", "templates\player_core.png|templates\player_core_f.png")
            MS_Log("scan: player core saved (both facings) - restart Start to use it")
        Else
            IniWrite($g_sConfigPath, "Vision", "PlayerCore", "templates\player_core.png")
            MS_Log("scan: player core saved - restart Start to use it")
        EndIf
    Else
        MS_Log("scan: could not find a solid part above the tag - use Ctrl+Alt+9")
    EndIf
EndFunc

; True when the box just above a name tag holds the character's blue hair. Used
; to throw away OCR look-alikes (another player's tag, a UI word) instead of
; saving a core of the wrong thing.
Func ScanHairAt($iX, $iY)
    Local $iL = $iX - 30, $iT = $iY - 75
    If $iL < 0 Then $iL = 0
    If $iT < 0 Then $iT = 0
    Local $hChk = MS_CaptureClient($iL, $iT, 60, 65)
    If @error Or Not $hChk Then Return False
    Local $hOldC = MS_BmpBegin($hChk)
    Local $iBlue = 0
    For $yy = 0 To 64 Step 3
        For $xx = 0 To 59 Step 3
            Local $c = MS_PixelFromBmp($xx, $yy)
            If $c < 0 Then ContinueLoop
            Local $r = MS_ColorR($c), $g = MS_ColorG($c), $b = MS_ColorB($c)
            ; Same dark-blue rule as the runtime hair anchor: bright sky is blue
            ; too and must not make a false tag look like the character.
            If $b >= 80 And $b <= 210 And ($b - $r) >= 45 And ($b - $g) >= 20 And $r <= 120 And $g <= 120 Then $iBlue += 1
        Next
    Next
    MS_BmpEnd($hOldC, $hChk)
    Return ($iBlue >= 5)
EndFunc

Func FetchMapData()
    Local $a = MD_IslandMaps()
    If UBound($a) < 1 Then
        MS_Log("map: map list unavailable (check network / maplist.tsv)")
        Return
    EndIf

    Local $hGui = GUICreate("Select your map", 500, 460, -1, -1, BitOR($WS_CAPTION, $WS_SYSMENU), $WS_EX_TOOLWINDOW)
    GUISetFont(9, 400, 0, "Segoe UI")
    GUICtrlCreateLabel("Pick the map you are standing on. The choice is remembered for this minimap picture.", 14, 12, 470, 18)
    Local $idList = GUICtrlCreateList("", 14, 36, 472, 366)
    For $i = 0 To UBound($a) - 1
        GUICtrlSetData($idList, $a[$i][0] & "   [" & $a[$i][1] & "]   " & $a[$i][2])
    Next
    Local $idOk = GUICtrlCreateButton("Load", 260, 414, 100, 30)
    Local $idCancel = GUICtrlCreateButton("Cancel", 376, 414, 100, 30)
    GUISetState(@SW_SHOW, $hGui)

    Local $sSel = ""
    While True
        Local $m = GUIGetMsg()
        Switch $m
            Case $GUI_EVENT_CLOSE, $idCancel
                ExitLoop
            Case $idOk
                $sSel = GUICtrlRead($idList)
                ExitLoop
        EndSwitch
    WEnd
    GUIDelete($hGui)
    If $sSel = "" Then Return

    Local $aId = StringRegExp($sSel, "(\d+)\s*$", 1)
    If UBound($aId) <> 1 Then Return
    Local $iId = Int($aId[0])
    If $iId <= 0 Then Return

    $g_iCfgMapId = $iId
    IniWrite($g_sConfigPath, "Map", "Id", $iId)
    Local $fp = MS_MinimapFingerprint()
    If $fp <> "" Then IniWrite($g_sConfigPath, "Maps", $fp, $iId)

    MS_Log("map: selected " & $sSel)
    LoadMapData()
    If $g_bGraphOk Then
        If MapValidate() Then
            MS_Log("map graph matches the minimap - pathing enabled")
        Else
            MS_Log("WARN: graph does not match the visible map - check the selection")
            $g_bGraphOk = False
        EndIf
    EndIf
EndFunc

; Opens tools\Calibrate.au3 (compiled to dist\mshacks-calibrate.exe) and pauses the
; bot while it is open, so hotkeys and pixels are not fought over.
Func LaunchCalibrate()
    If $g_iCalibPid > 0 And ProcessExists($g_iCalibPid) Then
        MS_Log("calibration tool is already running")
        Return
    EndIf

    Local $iPid = 0
    Local $sExe = $g_sAppDir & "\dist\mshacks-calibrate.exe"
    If FileExists($sExe) Then
        $iPid = Run('"' & $sExe & '"', $g_sAppDir)
    Else
        Local $sAuto = "C:\Program Files (x86)\AutoIt3\AutoIt3.exe"
        If Not FileExists($sAuto) Then
            MS_Log("calibration tool not built - run build.cmd first")
            MsgBox(0, "MSHack", "Calibration tool not found." & @CRLF & @CRLF & "Run build.cmd to compile it.")
            Return
        EndIf
        $iPid = Run('"' & $sAuto & '" "' & $g_sAppDir & '\tools\Calibrate.au3"', $g_sAppDir)
    EndIf

    If @error Or $iPid = 0 Then
        MS_Log("could not start the calibration tool")
        Return
    EndIf

    $g_iCalibPid = $iPid
    If $g_iState = $ST_RUNNING And Not $g_bPaused Then
        TogglePause()
        $g_bPausedByCalib = True
    EndIf
    MS_Log("calibration tool started (pid " & $iPid & ") - hover a monster and press Ctrl+Alt+7")
EndFunc

; Keeps the GUI window off the game client, otherwise it would be captured
; by the pixel scanner.
Func EnsureGuiClearOfClient()
    If $g_hGui = 0 Or $g_hGame = 0 Then Return
    Local $aGui = WinGetPos($g_hGui)
    If Not IsArray($aGui) Then Return
    If Not MS_RectOverlaps($aGui[0], $aGui[1], $aGui[2], $aGui[3], $g_iWinX, $g_iWinY, $g_iWinW, $g_iWinH) Then Return

    Local $iScrW = @DesktopWidth, $iScrH = @DesktopHeight
    Local $iX = $g_iWinX + $g_iWinW + 8
    Local $iY = $g_iWinY
    If $iX + $aGui[2] > $iScrW Then
        $iX = $g_iWinX - $aGui[2] - 8
    EndIf
    If $iX < 0 Then
        $iX = 4
        $iY = 4
    EndIf
    WinMove($g_hGui, "", $iX, $iY)
    MS_Log("moved the bot window off the game client")
EndFunc

; -------------------------------------------------------------------------------------
; One bot iteration
; -------------------------------------------------------------------------------------
Func BotTick()
    If Not WinExists($g_hGame) Then
        MS_Log("game window closed - stopping")
        StopBot()
        $g_sHint = "NO GAME"
        Return
    EndIf

    If Not MS_IsGameReady() Then
        If $g_bAutoRestore Then
            $g_sHint = "RESTORING"
            If TimerDiff($g_tRestore) > 4000 Then
                $g_tRestore = TimerInit()
                MS_Log("minimized - restoring the window (AutoRestore=1)")
                MS_RestoreGame()
                Sleep(700)
            EndIf
            Return
        EndIf
        $g_sHint = "MINIMIZED"
        If Not $g_bAutoHold Then
            $g_bAutoHold = True
            MS_ReleaseAll()
            MS_Log("game minimized - waiting (restore it to continue)")
        EndIf
        Return
    EndIf

    If Not $g_bBackground And Not MS_IsGameFocused() Then
        ; Focus mode: the client only reads input while it is the active window.
        ; AutoFocus takes the window back so the bot keeps playing; without it the
        ; bot waits until you click the game.
        If $g_bAutoFocus Then
            $g_sHint = "REFOCUSING"
            If TimerDiff($g_tAutoFocus) > 1200 Then
                $g_tAutoFocus = TimerInit()
                MS_ForceFocus()
                Sleep(180)
                If MS_IsGameFocused() Then
                    MS_Log("refocused the game window")
                    $g_tLastVitals = TimerInit()
                    $g_tLastMinimap = TimerInit()
                EndIf
            EndIf
            If MS_IsGameFocused() Then
                $g_bAutoHold = False
            Else
                Return
            EndIf
        Else
            $g_sHint = "NOT FOCUSED"
            If Not $g_bAutoHold Then
                $g_bAutoHold = True
                MS_ReleaseAll()
                MS_Log("game not focused - waiting (click the game to continue)")
            EndIf
            Return
        EndIf
    EndIf

    If $g_bBackground And Not MS_IsClientOnTop() Then
        $g_sHint = "COVERED"
        If Not $g_bAutoHold Then
            $g_bAutoHold = True
            MS_ReleaseAll()
            MS_Log("game window is covered - waiting")
        EndIf
        Return
    EndIf

    If $g_bAutoHold Then
        $g_bAutoHold = False
        MS_Log("game available again - resuming")
        $g_tLastVitals = TimerInit()
        $g_tLastMinimap = TimerInit()
        $g_tLastRect = TimerInit()
    EndIf

    If TimerDiff($g_tLastRect) > 1500 Then
        $g_tLastRect = TimerInit()
        Local $iOldW = $g_iWinW, $iOldH = $g_iWinH
        If MS_RefreshClientRect() Then
            If $g_iWinW <> $iOldW Or $g_iWinH <> $iOldH Then
                MS_Log(StringFormat("client resized %dx%d -> %dx%d", $iOldW, $iOldH, $g_iWinW, $g_iWinH))
                If Not MS_VerifyHud() Then
                    If MS_AutoDetectHud() Then MS_SaveHudConfig()
                EndIf
            EndIf
        EndIf
    EndIf

    If TimerDiff($g_tLastVitals) > 340 Then
        $g_tLastVitals = TimerInit()
        Local $aV = MS_ReadVitals()
        If Not IsArray($aV) Then
            $g_iVitalsFail += 1
            If $g_iVitalsFail >= 3 Then
                $g_iVitalsFail = 0
                If IniRead($g_sConfigPath, "Hud", "AutoDetect", 0) = 1 Then
                    MS_Log("gauges unreadable - re-detecting the HUD")
                    If MS_AutoDetectHud() Then MS_SaveHudConfig()
                Else
                    MS_Log("WARN: gauges unreadable - keeping configured rects (AutoDetect=0)")
                EndIf
            EndIf
        Else
            $g_iVitalsFail = 0
            HandleVitals()
        EndIf
    EndIf

    If TimerDiff($g_tLastMinimap) > 300 Then
        $g_tLastMinimap = TimerInit()
        MS_ReadMinimap()
        ; Exact world position from the memory watcher (mem\player.txt). Used for
        ; walking to map spawn points; the pixel/minimap path stays as fallback.
        MemReadPlayer()
        ; The yellow dot on this map locks onto static art (it barely moves while
        ; the world position changes by hundreds of px). With the exact memory
        ; position and the map's world bounds, the minimap coordinate is computed
        ; directly. Only applied while the world position is inside the map, so a
        ; portal to another map falls back to the dot instead of producing junk.
        MemApplyMinimap()
        ; Exact EXP counter: an increase means a monster (or quest) died.
        MemReadExp()
        ; Self-heal: a rect that hides the player dot also hides every mob dot.
        ; A resize or a map whose picture has a different shape leaves the saved
        ; rect wrong, so re-detect the panel once the dot has been missing for a
        ; couple of seconds (throttled; a transient miss is ignored).
        If $g_iPlayerX >= 0 Then
            $g_iMmLost = 0
        Else
            $g_iMmLost += 1
            If $g_iMmLost >= 8 And TimerDiff($g_tMmDetect) > 15000 Then
                $g_tMmDetect = TimerInit()
                ; MS_RedetectMinimap proves the new rect with the player dot and
                ; restores the old one when the detection was a false frame.
                If MS_RedetectMinimap() Then
                    MS_Log(StringFormat("minimap lost - re-detected: %d,%d %dx%d", $g_iMmX, $g_iMmY, $g_iMmW, $g_iMmH))
                    $g_iMmLost = 0
                EndIf
            EndIf
        EndIf
        TrackMovement()
    EndIf

    ; A portal changes the minimap picture. Remember where it happened so the bot
    ; can walk back through it (after healing, or right away if it is not hurt).
    If TimerDiff($g_tMapFp) > 800 Then
        $g_tMapFp = TimerInit()
        Local $fp = MS_MinimapFingerprint()
        If $fp <> "" Then
            If $g_sMapFp = "" Then
                $g_sMapFp = $fp
                LoadLadderBookmarks()
            ElseIf $fp = $g_sMapFp Then
                $g_sMapFpPending = ""
            ElseIf $fp = $g_sMapFpPending Then
                ; Confirmed twice: another player's dot crossing a sample point
                ; changes the hash for one check, a real map change stays.
                $g_sMapFp = $fp
                $g_sMapFpPending = ""
                If $g_bCrossPortal And (TimerDiff($g_tHop) < 15000 Or TimerDiff($g_tLastAttack) < 4000) Then
                    ; Deliberate crossing during a platform search: do not walk
                    ; straight back. Keep hopping on the new map.
                    MS_Log("map: crossed a portal while looking for a rope")
                    $g_tRopeHint = 0
                    $g_iRopeX = -1
                    $g_iSkipRopeX = -1
                    $g_iGrabTries = 0
                    $g_tHop = TimerInit()
                ElseIf $g_bReturnMap Then
                    $g_bReturnMap = False
                    MS_Log("map: back on the previous map")
                    $g_tHop = 0
                    ; Step off the portal so the next patrol does not re-enter it.
                    $g_tMoveKey = TimerInit()
                    $g_iMoveDir = $g_iPatrolDir
                    MS_Hold(($g_iPatrolDir < 0 ? $g_sKeyLeft : $g_sKeyRight), MS_Rand(450, 700))
                    $g_tMoveCmd = TimerInit()
                ElseIf TimerDiff($g_tReturnCool) < 60000 Then
                    MS_Log("map: changed - returns on cooldown, hunting here")
                    $g_tHop = 0
                Else
                    $g_bReturnMap = True
                    $g_iReturnX = ($g_iMapPendX >= 0 ? $g_iMapPendX : $g_iPlayerX)
                    $g_iReturnY = ($g_iMapPendY >= 0 ? $g_iMapPendY : $g_iPlayerY)
                    $g_tReturnTry = TimerInit()
                    MS_Log(StringFormat("map: changed (portal) - return point %d,%d", $g_iReturnX, $g_iReturnY))
                    $g_tHop = 0
                EndIf
                ; Rest-spot memory is per map.
                LoadLadderBookmarks()
                $g_tRopeHint = 0
                $g_iRopeX = -1
                For $i = 0 To UBound($g_aBadX) - 1
                    $g_aBadX[$i] = -1
                Next
            Else
                $g_sMapFpPending = $fp
                $g_iMapPendX = $g_iPlayerX
                $g_iMapPendY = $g_iPlayerY
            EndIf
        EndIf
    EndIf

    ; The motion sensor is what finds monsters before they touch you. It needs a
    ; still camera, so it only runs every few seconds (and never in the safe spot,
    ; where SafeSpotSensor owns the schedule).
    MaybeLook()

    ; Optional template fallback when the sensor is quiet and templates exist.
    If $g_sMobTemplates <> "" And TimerDiff($g_tScreenMobs) > 1500 And TimerDiff($g_tLastScreenMob) > 700 Then
        $g_tLastScreenMob = TimerInit()
        If MS_FindMobsOnScreen() > 0 Then $g_tScreenMobs = TimerInit()
    EndIf

    If TimerDiff($g_tLastTpl) > $g_iTplEvery Then
        $g_tLastTpl = TimerInit()
        CheckUiTemplates()
    EndIf

    If $g_sHint <> "DEAD" Then $g_sHint = ($g_bSafeMode ? "SAFE SPOT" : "HUNT")

    ; Heal skill: use it when actually hurt, not on a blind 2-minute timer. (If
    ; this key is a potion hotkey rather than a skill, low HP is the right moment
    ; either way.)
    If $g_sKeyHeal <> "" And $g_iHp >= 0 And $g_iHp < $g_iSafeResume _
            And TimerDiff($g_tLastHeal) > $g_iHealEvery + MS_Rand(-$g_iHealJitter, $g_iHealJitter) Then
        $g_tLastHeal = TimerInit()
        MS_Log("heal skill (" & $g_sKeyHeal & ") at " & $g_iHp & "%")
        MS_Tap($g_sKeyHeal, 200)
    EndIf

    If Not ReturnTick() Then CombatTick()
    Housekeeping()

    ; Diagnostic: if nothing at all is detected for a while, dump the minimap
    ; once so the picture can be inspected.
    If TimerDiff($g_tDebugDump) > 20000 And $g_iMobCount = 0 And $g_iMobScreenCount = 0 And Not $g_bSafeMode Then
        $g_tDebugDump = TimerInit()
        MS_SaveScaledPng($g_iMmX, $g_iMmY, $g_iMmW, $g_iMmH, 4, $g_sCaptureDir & "\minimap-debug.png")
        MS_SaveScaledPng(0, 0, $g_iWinW, $g_iWinH, 1, $g_sCaptureDir & "\frame-debug.png")
        MS_Log("debug: nothing detected - saved minimap-debug.png and frame-debug.png")
    EndIf

    If TimerDiff($g_tStats) > 30000 Then
        $g_tStats = TimerInit()
        MS_Log(StringFormat("stats hp=%s mp=%s exp=%s mobs=%d screen=%d lvl+%d action=%s uptime=%dm mem=%d,%d mex=%d", _
                ($g_iHp < 0 ? "?" : $g_iHp), ($g_iMp < 0 ? "?" : $g_iMp), ($g_iExp < 0 ? "?" : $g_iExp), _
                $g_iMobCount, $g_iMobScreenCount, $g_iLevelUps, $g_sAction, Int(TimerDiff($g_tStart) / 60000), _
                $g_iMemX, $g_iMemY, $g_iMemExp))
    EndIf
EndFunc

; -------------------------------------------------------------------------------------
; Vitals / potions / safe spot trigger
; -------------------------------------------------------------------------------------
Func HandleVitals()
    If $g_iHp < 0 Then Return

    ; The gauge reads 0 for a nearly empty bar; one spurious 0 used to flip the bot
    ; between flee and rest every tick. Reuse the last healthy value instead.
    If $g_iHp = 0 And $g_iHpPrev > 5 Then
        $g_iHp = $g_iHpPrev
        $g_iHpGlitch += 1
        If Mod($g_iHpGlitch, 20) = 1 Then MS_Log("HP gauge read 0 - using last value " & $g_iHp & "%")
    Else
        $g_iHpPrev = $g_iHp
    EndIf

    If $g_iHp <= 0 Then
        ; Both gauges empty = the capture is not the game HUD; ignore.
        If $g_iMp <= 0 Then
            $g_iZeroHpCount = 0
            Return
        EndIf
        $g_iZeroHpCount += 1
        If $g_iZeroHpCount < 2 Then Return
        ; Confirm with a fresh read: one bad gauge read used to trigger the revive
        ; routine, which stands still and lets the monsters finish the character.
        Sleep(300)
        MS_ReadVitals()
        If $g_iHp > 0 Then
            $g_iZeroHpCount = 0
            MS_Log("HP read glitch (" & $g_iHp & "%) - ignoring, not dead")
            Return
        EndIf
        ; This client's death overlay is not grayscale, so "not grayscale" alone
        ; cannot mean "alive": a persistent 0 across several checks is a death.
        If Not MS_IsDeathScreen() Then
            $g_iZeroHpNoGrey += 1
            If $g_iZeroHpNoGrey < 5 Then
                MS_Log("HP 0% (screen not grayscale) - check " & $g_iZeroHpNoGrey & "/5")
                If $g_iHpPrev > 5 Then $g_iHp = $g_iHpPrev
                $g_bSafeMode = True
                $g_tSafeSince = TimerInit()
                Return
            EndIf
            MS_Log("HP 0% for " & $g_iZeroHpNoGrey & " checks - assuming dead, reviving")
            $g_iZeroHpNoGrey = 0
            Revive()
            Return
        EndIf
        $g_iZeroHpNoGrey = 0
        Revive()
        Return
    Else
        $g_iZeroHpCount = 0
        $g_iZeroHpNoGrey = 0
    EndIf

    If $g_bDead Then
        $g_bDead = False
        MS_Log("HP back - revived")
    EndIf

    ; Taking damage means a monster is in contact even if we cannot see it.
    If $g_iPrevHp >= 0 And $g_iHp < $g_iPrevHp - 1 Then
        ; Consecutive hits mean the last jump landed somewhere unsafe: try the
        ; other side next time instead of hopping into the same mob pack again.
        If TimerDiff($g_tTookDamage) < 3000 And $g_iFleeDir <> 0 Then
            $g_iFleeDir = -$g_iFleeDir
            $g_tFleeDir = TimerInit()
        EndIf
        $g_tTookDamage = TimerInit()
        $g_tFleeStart = TimerInit()
        If $g_bSafeMode Then MarkBadRest($g_iPlayerX)
    EndIf
    $g_iPrevHp = $g_iHp

    ; EXP tracking (a sudden drop = level up).
    If $g_iExp >= 0 Then
        If $g_iLastExp >= 0 And $g_iExp < $g_iLastExp - 12 Then
            ; A single bad sample (bar hidden/redrawn) also reads 0 and used to
            ; fake a level-up. Require the drop to persist across two reads.
            $g_iExpDropCount += 1
            If $g_iExpDropCount >= 2 Then
                $g_iLevelUps += 1
                MS_Log(StringFormat("LEVEL UP (EXP %d%% -> %d%%)  total %d", $g_iLastExp, $g_iExp, $g_iLevelUps))
                $g_iExpDropCount = 0
            EndIf
        Else
            $g_iExpDropCount = 0
        EndIf
        If $g_iLastExp < 0 Or $g_iExp > $g_iLastExp Then $g_tExpGain = TimerInit()
        $g_iLastExp = $g_iExp
    EndIf

    ; Potion whenever low.
    If $g_iHp < $g_iHealBelow And $g_sKeyPotion <> "" Then
        If TimerDiff($g_tPotion) > 2200 Then
            $g_tPotion = TimerInit()
            MS_Log("HP " & $g_iHp & "% - potion (" & $g_sKeyPotion & ")")
            MS_Tap($g_sKeyPotion, 200)
            MS_Tap($g_sKeyPotion, 300)
        EndIf
    EndIf

    ; Critical HP: tap the heal key every few seconds regardless of its normal
    ; interval. A client-side cooldown simply ignores the extra presses.
    If $g_sKeyHeal <> "" And $g_iHp > 0 And $g_iHp <= $g_iCritical _
            And TimerDiff($g_tLastHeal) > 3000 Then
        $g_tLastHeal = TimerInit()
        MS_Log("critical HP " & $g_iHp & "% - " & $g_sKeyHeal)
        MS_Tap($g_sKeyHeal, 200)
    EndIf

    ; Safe spot: HP in [Critical..SafeBelow] or lower.
    If $g_bSafeSpot Then
        If $g_iHp <= $g_iSafeBelow Then
            If Not $g_bSafeMode Then
                $g_bSafeMode = True
                $g_tSafeSince = TimerInit()
                $g_tFleeStart = TimerInit()
                $g_tClimbSearch = TimerInit()
                $g_iClimbY0 = -1
                $g_iClimbX0 = -1
                $g_iClimbDir = 0
                $g_tRopeHint = 0
                MS_Log("HP " & $g_iHp & "% - looking for a mob-free spot")
                If $g_sKeyPotion = "" Then
                    MS_Log("WARN: no potion key is set - nothing restores HP quickly; add [Keys] Potion")
                EndIf
            EndIf
        ElseIf $g_bSafeMode And $g_iHp >= $g_iSafeResume Then
            $g_bSafeMode = False
            $g_iSafeNode = -1
            $g_bOnRope = False
            $g_tClimbSearch = 0
            $g_iFleeDir = 0
            MS_Log("HP " & $g_iHp & "% - recovered, hunting again")
        EndIf
    EndIf
EndFunc

; -------------------------------------------------------------------------------------
; Combat
; -------------------------------------------------------------------------------------
Func CombatTick()
    If $g_bDead Then Return

    If $g_bSafeMode Then
        SafeSpotTick()
        Return
    EndIf

    ; Standing on a portal: step off before doing anything else. A touch portal
    ; changes maps on contact, and an Up press for a rope would too.
    If Not $g_bReturnMap And $g_iPlayerX >= 0 And PortalNear($g_iPlayerX, $g_iPlayerY, 4) Then
        Local $dxp = NearestPortalDx()
        Local $iAway = ($dxp > 0 ? -1 : 1)
        LogAct("portal-away", StringFormat("hp=%d dx=%d", $g_iHp, $dxp))
        $g_tMoveKey = TimerInit()
        $g_iMoveDir = $iAway
        $g_iMobScreenCount = 0          ; drop any target that sits across the portal
        $g_tScreenMobs = 0
        MS_Hold(($iAway < 0 ? $g_sKeyLeft : $g_sKeyRight), MS_Rand(450, 700))
        $g_tMoveCmd = TimerInit()
        Return
    EndIf

    If TimerDiff($g_tPatrolOnly) < 8000 Then
        LogAct("patrol-only", StringFormat("hp=%d mobs=%d", $g_iHp, $g_iMobCount))
        PatrolStep()
        Return
    EndIf

    ; 1) A creature right next to us on the same row: swing now. This is the only
    ;    screen-driven action while a minimap dot exists - far screen clusters are
    ;    what used to drag the bot across the map and into portals.
    If $g_iMobScreenCount > 0 And TimerDiff($g_tScreenMobs) < 3400 Then
        If $g_iMobCount = 0 Then
            If ScreenMobTick(Int($g_iWinW * 0.45)) Then Return
        Else
            If ScreenMobTick(95) Then Return
        EndIf
    EndIf

    Local $iDir = 0, $iDist = 9999.0, $iDx = 0, $iDy = 0, $bHaveTarget = False, $iBestIdx = -1
    If $g_iMobCount > 0 Then
        Local $iPx = $g_iPlayerX
        Local $iPy = $g_iPlayerY
        If $iPx < 0 Then $iPx = Int($g_iMmW / 2)
        If $iPy < 0 Then $iPy = Int($g_iMmH / 2)

        ; Prefer mobs on our own row: chasing a dot on another platform is what
        ; used to push the character into walls all the time.
        Local $iBestSame = 1.0e9, $iBestAny = 1.0e9
        Local $iSameDir = 0, $iSameDx = 0, $iSameDy = 0, $iSameDist = 0, $iSameIdx = -1
        Local $iAnyDir = 0, $iAnyDx = 0, $iAnyDy = 0, $iAnyDist = 0, $iAnyIdx = -1
        Local $bSame = False, $bAny = False
        For $i = 0 To $g_iMobCount - 1
            Local $dx = $g_aMobs[$i][0] - $iPx
            Local $dy = $g_aMobs[$i][1] - $iPy
            Local $d = Sqrt($dx * $dx + $dy * $dy)
            If $d > $g_iMaxChase Then ContinueLoop
            ; A dot on the far side of a portal is not reachable: walking to it
            ; crosses the portal and changes maps.
            If PortalBetween($iPx, $g_aMobs[$i][0], $iPy) Then ContinueLoop
            Local $iD = ($dx < 0 ? -1 : 1)
            Local $iPen = (IsDirBlocked($iD) ? 30 : 0)
            If Abs($dy) <= 3 Then
                If $d + $iPen < $iBestSame Then
                    $iBestSame = $d + $iPen
                    $iSameDir = $iD
                    $iSameDx = $dx
                    $iSameDy = $dy
                    $iSameDist = $d
                    $iSameIdx = $i
                    $bSame = True
                EndIf
            Else
                If $d + $iPen + 18 < $iBestAny Then
                    $iBestAny = $d + $iPen + 18
                    $iAnyDir = $iD
                    $iAnyDx = $dx
                    $iAnyDy = $dy
                    $iAnyDist = $d
                    $iAnyIdx = $i
                    $bAny = True
                EndIf
            EndIf
        Next

        If $bSame Then
            $iDir = $iSameDir
            $iDx = $iSameDx
            $iDy = $iSameDy
            $iDist = $iSameDist
            $iBestIdx = $iSameIdx
            $bHaveTarget = True
        ElseIf $bAny And $g_iMobCount = 1 And (($g_bGraphOk And Abs($iAnyDy) <= 60) Or Abs($iAnyDy) <= 4) Then
            ; A single mob on another row: chase it when it is close enough or when
            ; the map graph can route there. The stuck handler gives up after a
            ; few failed attempts and farms the current platform for a while.
            $iDir = $iAnyDir
            $iDx = $iAnyDx
            $iDy = $iAnyDy
            $iDist = $iAnyDist
            $iBestIdx = $iAnyIdx
            $bHaveTarget = True
        EndIf
    EndIf

    If Not $bHaveTarget Then
        ; Contact damage is the most reliable signal we have on maps without
        ; minimap dots. Swing BOTH ways: the monster that just hit us can be on
        ; either side, and a one-sided swing misses half the time.
        If TimerDiff($g_tTookDamage) < 3000 Then
            $g_iHbDir = -$g_iHbDir
            LogAct("hit-back", StringFormat("hp=%d dir=%d both", $g_iHp, $g_iHbDir))
            $g_tLastEvidence = TimerInit()
            $g_tNoTarget = TimerInit()
            ; Sustained attacks, not taps: holding the key produces several swing
            ; animations back-to-back (a held 3 s burst killed a snail in testing,
            ; while tap-and-wait swings missed in between). Both sides cover the
            ; attacker's position.
            MS_Tap($g_sKeyLeft, 40)
            MS_Hold($g_sKeyAttack, MS_Rand(900, 1300))
            MS_Tap($g_sKeyRight, 40)
            MS_Hold($g_sKeyAttack, MS_Rand(900, 1300))
            Return
        EndIf
        ; A creature the sensor can see on our row is better than pacing: a
        ; minimap dot that exists but sits on another row leaves us with no
        ; target, and the monsters in front are ignored otherwise.
        If $g_iMobScreenCount > 0 And TimerDiff($g_tScreenMobs) < 3400 Then
            If ScreenMobTick(Int($g_iWinW * 0.45)) Then Return
        EndIf
        ; Approximate hunt list from the map: walk to the nearest spawn point on
        ; this platform, wait there, then move to the next one.
        ; The WZ map data (spawn/rope x) does not line up with this custom map's
        ; world x, so those steps walked to empty ground and off platform edges.
        ; Memory is used for the exact position and the fall/stuck guard instead.
        If False Then
            If MemSpawnStep() Then Return
        EndIf
        If False Then
            If MemRopeStep() Then Return
        EndIf
        If $g_bMapCamOk And $g_iSpawnCount > 0 Then
            If SpawnStep() Then Return
        EndIf
        ; Rope from the map database (world x/base y) - no pixel search.
        If $g_bMapCamOk Then
            If MapRopeStep() Then Return
        EndIf
        ; A bookmarked ladder wins: walk to the recorded minimap x and hold Up.
        If $g_iLadderCount > 0 Then
            If LadderBookmarkStep() Then Return
        EndIf
        ; This platform is cleared: go up. A rope strand is all that is needed -
        ; upper platforms often show no dot until something is on them.
        If TimerDiff($g_tHop) < 40000 And $g_iRopeX >= 0 Then
            LogAct("platform-hop", StringFormat("mobs=%d y=%d", $g_iMobCount, $g_iPlayerY))
            ClimbSearchStep()
            Return
        EndIf
        ; Give the current platform a real chance before leaving it: patrol with
        ; the blind grind for ~22 s, then look for a rope. Retrying a climb every
        ; 9 s kept the bot on ropes for most of a dotless map's run and it never
        ; stood next to the ground monsters.
        If TimerDiff($g_tNoTarget) > 22000 Then
            $g_tNoTarget = TimerInit()
            $g_tHop = TimerInit()
            $g_tRopeHint = 0
            If $g_iPlayerSrc >= 2 Then RefreshRopeHint()
            If $g_iRopeX >= 0 Then
                LogAct("platform-hop", StringFormat("mobs=%d y=%d", $g_iMobCount, $g_iPlayerY))
                ClimbSearchStep()
            Else
                MS_Log("platform-hop: no rope in view - patrolling")
            EndIf
            Return
        EndIf
        PatrolStep()
        Return
    EndIf

    $g_tNoTarget = TimerInit()
    $g_tHop = 0

    Local $sInfo = ActInfo($iDist, $iDx, $iDy, $iBestIdx)

    ; In range either because the dot is close, or because we are on top of the
    ; monster horizontally (its dot can sit a few pixels off on slopes/platforms).
    Local $bInRange = False
    If $iDist <= $g_iEngagePx And Abs($iDy) <= 3 Then $bInRange = True
    If Abs($iDx) <= 4 And Abs($iDy) <= 4 Then $bInRange = True

    If $bInRange Then
        LogAct("attack", $sInfo)
        ; The dot only gives a coarse position (one minimap pixel is metres on a
        ; wide map), so take a short step into weapon reach before swinging.
        MS_Tap($iDir < 0 ? $g_sKeyLeft : $g_sKeyRight, 40)
        $g_tMoveKey = TimerInit()
        $g_iMoveDir = $iDir
        MS_Hold(($iDir < 0 ? $g_sKeyLeft : $g_sKeyRight), MS_Rand(70, 130))
        $g_tMoveCmd = TimerInit()
        $g_tLastAttack = TimerInit()
        Attack(MS_Rand(2, 3))
        Return
    EndIf

    ; Real pathing over the map's foothold/rope graph.
    If $g_bGraphOk And $iBestIdx >= 0 Then
        If GraphStep($g_aMobs[$iBestIdx][0], $g_aMobs[$iBestIdx][1]) Then
            LogAct("path", $sInfo)
            If MS_Rand(1, 100) <= 60 Then Attack(1)
            Return
        EndIf
    EndIf

    ; Close but not yet in range: short step, then swing - never a full burst into
    ; the monster.
    If $iDist <= 12 And Not IsDirBlocked($iDir) Then
        LogAct("close", $sInfo)
        $g_tMoveKey = TimerInit()
        $g_iMoveDir = $iDir
        MS_Hold(($iDir < 0 ? $g_sKeyLeft : $g_sKeyRight), MS_Rand(110, 200))
        $g_tMoveCmd = TimerInit()
        Attack(1)
        Return
    EndIf

    If IsDirBlocked($iDir) Then
        If $iDist <= 16 Then
            ; Mob is close but that side is a wall: swing at it from here.
            LogAct("attack-wall", $sInfo)
            MS_Tap($iDir < 0 ? $g_sKeyLeft : $g_sKeyRight, 45)
            Attack(1)
        Else
            PatrolStep()
        EndIf
    Else
        LogAct("walk", $sInfo)
        MoveToward($iDir, $iDy)
        Attack(1)
    EndIf
EndFunc

; -------------------------------------------------------------------------------------
; Action logging: one line when the behaviour changes, and a heartbeat every 3 s.
; -------------------------------------------------------------------------------------
Func LogAct($sAct, $sInfo)
    If $sAct <> $g_sAction Or TimerDiff($g_tActionLog) > 3000 Then
        $g_sAction = $sAct
        $g_tActionLog = TimerInit()
        MS_Log("act=" & $sAct & "  " & $sInfo)
    EndIf
EndFunc

Func ActInfo($iDist, $iDx, $iDy, $iMobIdx)
    Local $s = StringFormat("dist=%.1f dx=%d dy=%d player=%d,%d", $iDist, $iDx, $iDy, $g_iPlayerX, $g_iPlayerY)
    If $iMobIdx >= 0 And $iMobIdx < $g_iMobCount Then
        $s &= " mob=" & $g_aMobs[$iMobIdx][0] & "," & $g_aMobs[$iMobIdx][1]
    EndIf
    $s &= " hp=" & $g_iHp & " exp=" & $g_iExp & " mobs=" & $g_iMobCount
    If $g_bGraphOk Then $s &= " path=" & $g_iPathIdx & "/" & $g_iPathLen & " goal=" & $g_iPathGoal
    Return $s
EndFunc

; Follow the A* path toward a monster. Returns False when no path could be built.
Func GraphStep($iMobMiniX, $iMobMiniY)
    If Not $g_bGraphOk Or $g_iPlayerX < 0 Then Return False
    Local $mw = MD_WorldFromMini($iMobMiniX, $iMobMiniY, $g_iMmW, $g_iMmH)
    Local $iTo = MD_NearestNode($mw[0], $mw[1])
    Return GraphGotoNode($iTo)
EndFunc

; Walk the A* path to a specific graph node.
Func GraphGotoNode($iTo)
    If Not $g_bGraphOk Or $iTo < 0 Or $g_iPlayerX < 0 Then Return False

    Local $pw = MD_WorldFromMini($g_iPlayerX, $g_iPlayerY, $g_iMmW, $g_iMmH)
    Local $iFrom = MD_NearestNode($pw[0], $pw[1])
    If $iFrom < 0 Then Return False

    If $g_iPathLen = 0 Or $g_iPathIdx >= $g_iPathLen Or $g_iPathGoal <> $iTo Then
        Local $a = MD_Path($iFrom, $iTo)
        If Not IsArray($a) Then
            $g_iPathLen = 0
            $g_iPathGoal = -1
            Return False
        EndIf
        $g_iPathLen = UBound($a)
        $g_iPathIdx = 0
        For $i = 0 To $g_iPathLen - 1
            $g_aPath[$i] = $a[$i]
        Next
        $g_iPathGoal = $iTo
    EndIf

    Local $wx = MD_MiniFromWorld($g_aNodeX[$g_aPath[$g_iPathIdx]], $g_aNodeY[$g_aPath[$g_iPathIdx]], $g_iMmW, $g_iMmH)
    Local $dx = $wx[0] - $g_iPlayerX
    Local $dy = $wx[1] - $g_iPlayerY

    If Abs($dx) < 3 And Abs($dy) < 3 Then
        $g_iPathIdx += 1
        Return True
    EndIf

    ; Rope / drop when the waypoint is straight up or down.
    If Abs($dx) < 4 And Abs($dy) > 4 Then
        If $dy < 0 Then
            MS_Tap($g_sKeyUp, 100)
            MS_Hold($g_sKeyUp, 300)
        Else
            MS_Hold(($dx < 0 ? $g_sKeyLeft : $g_sKeyRight), 220)
        EndIf
        $g_tMoveCmd = TimerInit()
        Return True
    EndIf

    MoveToward(($dx < 0 ? -1 : 1), 0)
    Return True
EndFunc

; Minimap x of the nearest rope/ladder end (used for rope healing).
Func NearestRopeMiniX()
    If $g_iRopeCount = 0 Or $g_iPlayerX < 0 Then Return -1
    Local $pw = MD_WorldFromMini($g_iPlayerX, $g_iPlayerY, $g_iMmW, $g_iMmH)
    If Not IsArray($pw) Then Return -1
    Local $iBest = -1, $iBestD = 1.0e9
    For $r = 0 To $g_iRopeCount - 1
        Local $d = Abs($g_aRopeX[$r] - $pw[0])
        If $d < $iBestD Then
            $iBestD = $d
            $iBest = $r
        EndIf
    Next
    If $iBest < 0 Or $iBestD > 900 Then Return -1
    Local $m = MD_MiniFromWorld($g_aRopeX[$iBest], $g_aRopeY2[$iBest], $g_iMmW, $g_iMmH)
    If Not IsArray($m) Then Return -1
    Return Round($m[0])
EndFunc

; Nearest graph node on a different platform (used when the minimap shows no
; monsters and we just need somewhere safe to stand and regenerate).
Func BestRetreatNode()
    If Not $g_bGraphOk Or $g_iPlayerX < 0 Then Return -1
    Local $pw = MD_WorldFromMini($g_iPlayerX, $g_iPlayerY, $g_iMmW, $g_iMmH)
    If Not IsArray($pw) Then Return -1
    Local $iBest = -1, $iBestScore = -1.0e9
    For $i = 0 To $g_iNodeCount - 1
        Local $dy = Abs($g_aNodeY[$i] - $pw[1])
        Local $dx = $g_aNodeX[$i] - $pw[0]
        Local $score = 0
        ; Same platform first: monsters chase along it, so move to the far side.
        If $dy < 55 Then $score += 300
        ; Away from the side a monster was last seen on.
        If $g_iLastScreenDir <> 0 Then
            If (($dx > 0 And $g_iLastScreenDir < 0) Or ($dx < 0 And $g_iLastScreenDir > 0)) Then $score += 200
        EndIf
        ; Prefer a spot some distance away, but not across the whole map.
        $score += MS_Min(Abs($dx), 500) * 0.5
        If $score > $iBestScore Then
            $iBestScore = $score
            $iBest = $i
        EndIf
    Next
    Return $iBest
EndFunc

; Safest reachable node: far from every mob, on another platform if possible.
Func BestSafeNode()
    If Not $g_bGraphOk Or $g_iMobCount = 0 Or $g_iPlayerX < 0 Then Return -1
    Local $pw = MD_WorldFromMini($g_iPlayerX, $g_iPlayerY, $g_iMmW, $g_iMmH)
    If Not IsArray($pw) Then Return -1

    Local $iBest = -1, $iBestScore = -1.0e9
    For $i = 0 To $g_iNodeCount - 1
        Local $iMin = 1.0e9
        For $m = 0 To $g_iMobCount - 1
            Local $mw = MD_WorldFromMini($g_aMobs[$m][0], $g_aMobs[$m][1], $g_iMmW, $g_iMmH)
            Local $dx = $g_aNodeX[$i] - $mw[0]
            Local $dy = $g_aNodeY[$i] - $mw[1]
            Local $d = Sqrt($dx * $dx + $dy * $dy)
            If $d < $iMin Then $iMin = $d
        Next
        Local $score = $iMin
        If Abs($g_aNodeY[$i] - $pw[1]) > 120 Then $score += 250 ; another platform
        $score -= Abs($g_aNodeX[$i] - $pw[0]) * 0.15           ; stay nearby
        If $score > $iBestScore Then
            $iBestScore = $score
            $iBest = $i
        EndIf
    Next
    Return $iBest
EndFunc

; Walk toward the target; climb when it is above, drop when it is below.
Func MoveToward($iDir, $iDy)
    If $iDir = 0 Then Return
    ; Never step into a portal while chasing (the return walk is allowed to).
    If Not $g_bReturnMap And $g_iPlayerX >= 0 And PortalNear($g_iPlayerX + $iDir * 8, $g_iPlayerY, 5) Then Return
    $g_tMoveCmd = TimerInit()
    $g_tMoveKey = TimerInit()
    $g_iMoveDir = $iDir
    Local $sKey = ($iDir < 0 ? $g_sKeyLeft : $g_sKeyRight)

    If $iDy < -6 Then
        ; Target above: walk into the rope while tapping Up (grabs it).
        MS_KeyDown($sKey)
        Sleep(110)
        MS_Tap($g_sKeyUp, 130)
        Sleep(110)
        MS_Tap($g_sKeyUp, 240)
        MS_KeyUp($sKey)
        ; If we are gaining height, keep climbing.
        If $g_iLastPlayerY >= 0 And $g_iPlayerY >= 0 And $g_iPlayerY < $g_iLastPlayerY - 1 Then
            MS_Hold($g_sKeyUp, MS_Rand(400, 700))
        EndIf
        $g_tMoveCmd = TimerInit()
        Return
    EndIf

    If $iDy > 8 Then
        ; Target below: walk off the ledge, hop if we are stopped by it.
        MS_Hold($sKey, MS_Rand(300, 450))
        If $g_iLastPlayerY >= 0 And $g_iPlayerY >= 0 And Abs($g_iPlayerY - $g_iLastPlayerY) < 1 Then
            MS_Tap($g_sKeyJump, 140)
            MS_Hold($sKey, MS_Rand(200, 320))
        EndIf
        $g_tMoveCmd = TimerInit()
        Return
    EndIf

    MS_Hold($sKey, MS_Rand($g_iBurstMin, $g_iBurstMax))
    If MS_Rand(1, 100) <= $g_iJumpChance Then MS_Tap($g_sKeyJump, 110)
    ; The client keeps gliding for a moment after the key is released; the look
    ; uses this timestamp to wait for a still camera.
    $g_tMoveCmd = TimerInit()
EndFunc

Func IsDirBlocked($iDir)
    Return ($g_iBlockDir = $iDir And TimerDiff($g_tBlock) < 5000)
EndFunc

; Attack a monster that was found on the playfield. Position priority:
;   1. the captured player core (exact, when it matches),
;   2. the camera model: away from the map edges the client keeps the character
;      centred; the minimap dot says whether we are away from the edges,
;   3. the hair blob, anchored to the last known position (used at the edges,
;      where the camera clamps and the character is off-centre).
Func PlayerScreenPos()
    $g_bPlayerExact = False
    Local $aP = MS_FindPlayerOnScreen()
    If IsArray($aP) Then
        $g_bPlayerExact = True
        $g_bPlayerBlob = False
        $g_iPlayerSrc = 3
        $g_iBlobX = $aP[0]
        $g_iBlobY = Int($g_iWinH * 0.75)
        $aP[1] = $g_iBlobY
        $g_tPlayerBlob = TimerInit()
        $g_tBlobGood = TimerInit()
        If $g_iFeetAnchor > 0 And $g_iAnchorMiniY >= 0 And $g_iPlayerY >= 0 And Abs($g_iPlayerY - $g_iAnchorMiniY) <= 3 And Abs($aP[1] - $g_iFeetAnchor) > 40 Then $aP[1] = $g_iFeetAnchor
        Return $aP
    EndIf

    ; Map-based camera (best): the minimap dot plus the map's world bounds gives
    ; the character's screen position at any resolution, without pixel hunting.
    ; When the map is narrower than the view it is centred; otherwise the camera
    ; follows and clamps at the map edges. Vertically the client keeps the feet at
    ; ~75 % of the view unless clamped.
    If $g_bMapCamOk And $g_iMapW > 0 And $g_iPlayerX >= 0 And $g_iPlayerY >= 0 Then
        Local $w = MD_WorldFromMini($g_iPlayerX, $g_iPlayerY, $g_iMmW, $g_iMmH)
        If IsArray($w) Then
            Local $sx
            If $g_iMapW <= $g_iWinW Then
                $sx = Round(($g_iWinW - $g_iMapW) / 2 + ($w[0] - $g_iMapX0))
            Else
                Local $camL = $w[0] - $g_iWinW / 2
                If $camL < $g_iMapX0 Then $camL = $g_iMapX0
                If $camL > $g_iMapX0 + $g_iMapW - $g_iWinW Then $camL = $g_iMapX0 + $g_iMapW - $g_iWinW
                $sx = Round($w[0] - $camL)
            EndIf
            Local $camT = $w[1] - $g_iWinH * 0.75
            If $camT < $g_iMapY0 Then $camT = $g_iMapY0
            If $camT > $g_iMapY0 + $g_iMapH - $g_iWinH Then $camT = $g_iMapY0 + $g_iMapH - $g_iWinH
            Local $sy = Round($w[1] - $camT)
            If $sx >= 0 And $sx <= $g_iWinW And $sy >= 60 And $sy <= $g_iWinH Then
                $g_iPlayerSrc = 2
                $g_bPlayerBlob = False
                $g_iBlobX = $sx
                $g_iBlobY = $sy
                $g_tBlobGood = TimerInit()
                Local $rM[2] = [$sx, $sy]
                Return $rM
            EndIf
        EndIf
    EndIf

    ; Camera model, decided per axis: the minimap dot is exact, and away from the
    ; map edges the camera keeps the character at a fixed point in the view. At the
    ; bottom of the map only the vertical axis clamps - forcing the whole position
    ; to the hair blob there is what made the rope direction oscillate.
    Local $bCentredX = ($g_iPlayerX >= Int($g_iMmW * 0.29) And $g_iPlayerX <= Int($g_iMmW * 0.71))
    Local $bCentredY = ($g_iPlayerY >= Int($g_iMmH * 0.26) And $g_iPlayerY <= Int($g_iMmH * 0.74))
    Local $iCx = Int($g_iWinW / 2), $iCy = Int($g_iWinH * 0.75)
    If $g_iPlayerX >= 0 And $g_iPlayerY >= 0 And $bCentredX And $bCentredY Then
        $g_iPlayerSrc = 2
        $g_bPlayerBlob = False
        $g_iBlobX = $iCx
        $g_iBlobY = $iCy
        $g_tBlobGood = TimerInit()
        Local $rC[2] = [$iCx, $iCy]
        Return $rC
    EndIf

    ; Near an edge (or no minimap dot): the hair blob, searched only near the last
    ; known position on the axes that are not camera-locked.
    If TimerDiff($g_tPlayerBlob) > 900 Then
        ; Off-centre means the camera is clamped at a map edge: the character is
        ; not near $iCx, and the last X may itself be a decoy, so scan the whole
        ; width instead of a window around it. Centred: only the Y is missing,
        ; and the blob is read at the fixed centre X.
        Local $iNearX = $iCx
        If Not $bCentredX Then $iNearX = -1
        $g_tPlayerBlob = TimerInit()
        Local $aBlob = MS_FindBlueBlob(Int($g_iWinH * 0.54), Int($g_iWinH * 0.86), $iNearX)
        If IsArray($aBlob) Then
            If $bCentredX Then
                $g_iBlobX = $iCx
            Else
                $g_iBlobX = $aBlob[0]
            EndIf
            $g_iBlobY = $iCy
            If $g_iFeetAnchor > 0 And $g_iAnchorMiniY >= 0 And $g_iPlayerY >= 0 And Abs($g_iPlayerY - $g_iAnchorMiniY) <= 3 And Abs($g_iBlobY - $g_iFeetAnchor) > 40 Then $g_iBlobY = $g_iFeetAnchor
            $g_bPlayerBlob = True
            $g_iPlayerSrc = 2
            $g_tBlobGood = TimerInit()
        Else
            $g_bPlayerBlob = False
            If $g_tBlobGood > 0 And TimerDiff($g_tBlobGood) < 2500 Then
                $g_iPlayerSrc = 1
            Else
                $g_iPlayerSrc = 0
            EndIf
            If $bCentredX Then $g_iBlobX = $iCx
            If $bCentredY Then $g_iBlobY = $iCy
        EndIf
    EndIf

    If $g_bPlayerBlob Or $g_iPlayerSrc = 1 Then
        Local $r2[2] = [$g_iBlobX, $g_iBlobY]
        Return $r2
    EndIf

    Local $r[2] = [$iCx, $iCy]
    Return $r
EndFunc

; Runs the motion sensor at most every ~3 s of bot time, in or out of combat.
Func MaybeLook()
    If $g_bSafeMode Then Return
    ; Do not interrupt a fight with a 1 s "look" - that pause between swings is
    ; what made an engaged bot look like it hits once and stops.
    If TimerDiff($g_tLastAttack) < 1400 Then Return
    If TimerDiff($g_tScreenMobs) < $g_iLookEvery Then Return
    ; A frame diff is only meaningful with a still camera. Wait until the walking
    ; burst has ended; the sensor itself double-checks the frames.
    If TimerDiff($g_tMoveCmd) < 350 Then Return
    If TimerDiff($g_tLastScreenMob) < 700 Then Return
    $g_tLastScreenMob = TimerInit()
    LookForMobs()
EndFunc

; Stand still and listen for animated creatures. The camera must not move and the
; player's own sprite is excluded; monsters idle-animate, the terrain does not.
; Results go into $g_aMobScreen / $g_iMobScreenCount (client coordinates).
Func LookForMobs()
    If Not MS_IsGameReady() Then Return 0

    ; Let the camera come to rest after a walking burst, otherwise everything
    ; "moves" and the whole screen lights up.
    Local $iWait = 650 - TimerDiff($g_tMoveCmd)
    If $iWait > 0 Then Sleep($iWait)

    Local $aP = PlayerScreenPos()
    ; The skip box is placed on that position. If it came from the centre
    ; fallback while the camera was clamped, the character's own sprite is
    ; outside the box and gets counted as a creature.
    If $g_iPlayerSrc < 2 Then
        If $g_iLookWhy <> 1 Then
            $g_iLookWhy = 1
            MS_Log("look: skipped - no player position (src=" & $g_iPlayerSrc & ")")
        EndIf
        Return -1
    EndIf
    ; Look at the character's own level, not the whole screen: the background has
    ; animated bands (clouds, water) that a full-screen diff reports as creatures.
    Local $iTop = $aP[1] - 120, $iBot = $aP[1] + 90
    If $iTop < 140 Then $iTop = 140
    If $iBot > $g_iWinH - 130 Then $iBot = $g_iWinH - 130
    If $iBot - $iTop < 120 Then
        $iTop = 140
        $iBot = $g_iWinH - 130
    EndIf
    Local $n = MS_FindMotionMobs(0, $iTop, $g_iWinW, $iBot, 6, 12, _
            $aP[0] - 48, $aP[1] - 95, $aP[0] + 48, $aP[1] + 18, $g_iMotionGap)
    If $n < 0 Then
        ; The camera was still gliding between the two samples. Keep the previous
        ; target list instead of replacing it with a screenful of moving scenery.
        If $g_iLookWhy <> 2 Then
            $g_iLookWhy = 2
            MS_Log("look: skipped - camera still moving between frames")
        EndIf
        Return -1
    EndIf
    $g_iLookWhy = 0
    ; Nothing moved: a monster that sits still is invisible to a frame diff, but
    ; its bright white body is the most neutral-bright thing on the playfield.
    If $n = 0 Then
        Local $nLight = MS_FindLightMobs($iTop, $iBot, 3, _
                $aP[0] - 48, $aP[1] - 95, $aP[0] + 48, $aP[1] + 18)
        If $nLight > 0 Then $n = $nLight
    EndIf
    $g_tScreenMobs = TimerInit()
    $g_iLookCount += 1

    ; A screen with more "creatures" than a Maple Island platform can hold is a
    ; moving background, not a spawn. Never aim at that.
    If $n > 10 Then
        $g_iMobScreenCount = 0
        If $g_iLookLast <> -1 Then
            $g_iLookLast = -1
            MS_Log("look: " & $n & " clusters - moving screen, ignored")
        EndIf
        Return 0
    EndIf

    If $n <> $g_iLookLast Then
        $g_iLookLast = $n
        If $n = 0 Then
            MS_Log("look: clear (no animated creature on screen)")
        Else
            Local $s = ""
            For $i = 0 To $n - 1
                $s &= " (" & $g_aMobScreen[$i][0] & "," & $g_aMobScreen[$i][1] & ")"
            Next
            MS_Log("look: " & $n & " creature(s):" & $s)
        EndIf
    EndIf
    Return $n
EndFunc

; Closest animated creature that is on the player's level, in client pixels.
; Returns the x of the creature, or -999 when nothing qualifies.
Func NearestScreenMobX($iMaxDx = 300, $iMaxDy = 100)
    If $g_iMobScreenCount = 0 Then Return -999
    Local $aP = PlayerScreenPos()
    Local $iBest = 1.0e9, $iX = -999
    For $i = 0 To $g_iMobScreenCount - 1
        Local $dx = $g_aMobScreen[$i][0] - $aP[0]
        Local $dy = ($g_aMobScreen[$i][1] + 10) - $aP[1]
        If Abs($dx) > $iMaxDx Or Abs($dy) > $iMaxDy Then ContinueLoop
        If Abs($dx) < $iBest Then
            $iBest = Abs($dx)
            $iX = $g_aMobScreen[$i][0]
        EndIf
    Next
    Return $iX
EndFunc

; Looks for a creature on the player's level and walks away from it. Throttled:
; returns True only when it actually moved. This is what makes "is this platform
; safe?" a measurement instead of a guess.
Func SafeSpotSensor()
    If TimerDiff($g_tSafeLook) < 3000 Then Return False
    $g_tSafeLook = TimerInit()

    If LookForMobs() < 0 Then Return False
    Local $iX = NearestScreenMobX(280, 60)
    If $iX = -999 Then Return False

    Local $aP = PlayerScreenPos()
    Local $dx = $iX - $aP[0]
    If Abs($dx) <= 12 Then
        ; It is already on top of us; backing off one step will not help. Swing.
        LogAct("corner-fight", StringFormat("hp=%d dx=%d", $g_iHp, $dx))
        Local $iDirC = ($dx <> 0 ? ($dx < 0 ? -1 : 1) : $g_iLastScreenDir)
        If $iDirC = 0 Then $iDirC = 1
        MS_Tap(($iDirC < 0 ? $g_sKeyLeft : $g_sKeyRight), 40)
        Attack(2)
        Return True
    EndIf

    Local $iDir = ($dx < 0 ? 1 : -1)
    LogAct("safe-flee", StringFormat("hp=%d dx=%d", $g_iHp, $dx))
    FleeStep($iDir, MS_Rand(380, 620))
    Return True
EndFunc

Func MapRopeStep()
    If Not $g_bMapCamOk Or $g_iRopeCount = 0 Or $g_iPlayerX < 0 Or $g_iPlayerY < 0 Then Return False
    Local $pw = MD_WorldFromMini($g_iPlayerX, $g_iPlayerY, $g_iMmW, $g_iMmH)
    If Not IsArray($pw) Then Return False
    Local $iBest = -1, $iBestD = 1.0e9, $iBestX = -1
    For $r = 0 To $g_iRopeCount - 1
        If $g_aRopeY2[$r] > $pw[1] + 20 Or $g_aRopeY2[$r] < $pw[1] - 140 Then ContinueLoop
        Local $m = MD_MiniFromWorld($g_aRopeX[$r], $g_aRopeY2[$r], $g_iMmW, $g_iMmH)
        If Not IsArray($m) Then ContinueLoop
        If Abs($m[1] - $g_iPlayerY) > 9 Then ContinueLoop
        Local $d = Abs($m[0] - $g_iPlayerX)
        If $d < $iBestD Then
            $iBestD = $d
            $iBest = $r
            $iBestX = $m[0]
        EndIf
    Next
    If $iBest < 0 Then Return False

    Local $dx = $iBestX - $g_iPlayerX
    If Abs($dx) <= 1 Then
        Local $iY0 = $g_iPlayerY
        LogAct("map-rope", StringFormat("hp=%d x=%d", $g_iHp, $iBestX))
        MS_ReleaseAll()
        MS_Tap($g_sKeyUp, 400)
        If Not MS_SleepStop(160) Then Return True
        MS_ReadMinimap()
        If $g_iPlayerY >= 0 And $iY0 >= 0 And $g_iPlayerY < $iY0 - 1 Then ClimbRope()
        $g_tMoveCmd = TimerInit()
        Return True
    EndIf

    Local $iDir = SafeDir(($dx < 0 ? -1 : 1))
    LogAct("map-rope-walk", StringFormat("dx=%d", $dx))
    $g_tMoveKey = TimerInit()
    $g_iMoveDir = $iDir
    MS_Hold(($iDir < 0 ? $g_sKeyLeft : $g_sKeyRight), MS_Rand(240, 380))
    $g_tMoveCmd = TimerInit()
    Return True
EndFunc

; Measure the map's world X bounds by walking to both edges, then save them.
; Those bounds convert the exact memory position into the minimap space, which
; replaces the unreliable yellow-dot reading for SafeDir / portals / the camera.
; Guards: a large X jump (portal) or a Y change (fall) aborts without saving.
Func MemCalibrateBounds()
    Local $sFile = $g_sDataDir & "\mem\bounds.ini"
    $g_iMemMinX = Int(IniRead($sFile, "bounds", "minX", -1))
    $g_iMemMaxX = Int(IniRead($sFile, "bounds", "maxX", -1))
    If $g_iMemMinX >= 0 And $g_iMemMaxX > $g_iMemMinX + 400 Then
        MS_Log(StringFormat("mem: world x bounds %d..%d", $g_iMemMinX, $g_iMemMaxX))
        Return
    EndIf
    MemReadPlayer()
    If Not MemActive() Then
        MS_Log("mem: no live position - skipping bounds calibration")
        Return
    EndIf
    ; Camera-clamp calibration: while walking, the client keeps the character at
    ; the horizontal centre until the camera hits the map edge; from then on the
    ; character drifts across the screen. At that moment
    ;   mapRight = worldX - screenX + clientWidth
    ;   mapLeft  = worldX - screenX
    ; so no walking to the portal at the very edge is needed.
    Local $iCx = Int($g_iWinW / 2)
    Local $iY0 = $g_iMemY
    Local $iLeft = -1, $iRight = -1
    MS_Log("mem: calibrating world x bounds (camera clamp)")

    Local $lastX = $g_iMemX
    Local $aP
    For $i = 1 To 40
        If $g_bStopReq Then Return
        MS_Hold($g_sKeyRight, 260)
        Sleep(140)
        If Not MemReadPlayer() Then Return
        If Abs($g_iMemY - $iY0) > 60 Then
            MS_Log("mem: calibration aborted (fell off the platform)")
            Return
        EndIf
        $aP = PlayerScreenPos()
        If $aP[0] > $iCx + 50 And $g_iMemX > $lastX + 8 Then
            $iRight = $g_iMemX - $aP[0] + $g_iWinW
            ExitLoop
        EndIf
        $lastX = $g_iMemX
    Next

    $lastX = $g_iMemX
    For $i = 1 To 60
        If $g_bStopReq Then Return
        MS_Hold($g_sKeyLeft, 260)
        Sleep(140)
        If Not MemReadPlayer() Then Return
        If Abs($g_iMemY - $iY0) > 60 Then
            MS_Log("mem: calibration aborted (fell off the platform)")
            Return
        EndIf
        $aP = PlayerScreenPos()
        If $aP[0] < $iCx - 50 And $g_iMemX < $lastX - 8 Then
            $iLeft = $g_iMemX - $aP[0]
            ExitLoop
        EndIf
        $lastX = $g_iMemX
    Next

    If $iLeft < 0 Or $iRight < 0 Then
        MS_Log(StringFormat("mem: calibration incomplete (left=%d right=%d) - not saved", $iLeft, $iRight))
        Return
    EndIf
    If $iRight - $iLeft < 400 Then
        MS_Log(StringFormat("mem: bounds look wrong (%d..%d) - not saved", $iLeft, $iRight))
        Return
    EndIf
    $g_iMemMinX = $iLeft
    $g_iMemMaxX = $iRight
    IniWrite($sFile, "bounds", "minX", $iLeft)
    IniWrite($sFile, "bounds", "maxX", $iRight)
    MS_Log(StringFormat("mem: world x bounds %d..%d saved (camera clamp)", $iLeft, $iRight))
EndFunc

Func MemActive()
    ; 5 s window: the watcher rewrites the file every 100 ms and a reader can
    ; catch it mid-write, so a single failed read must not disable memory mode.
    Return ($g_iMemX >= 0 And TimerDiff($g_tMem) < 5000)
EndFunc

; Replace the (unreliable) yellow-dot minimap position with one computed from the
; exact world position and the map's world bounds. Also used by MapValidate so
; the map graph can be checked against a truthful player position.
Func MemApplyMinimap()
    If Not MemActive() Then Return False
    If $g_iMapW <= 0 Or $g_iMapH <= 0 Then Return False
    If $g_iMemX < $g_iMapX0 - 100 Or $g_iMemX > $g_iMapX0 + $g_iMapW + 100 Then Return False
    If $g_iMemY < $g_iMapY0 - 100 Or $g_iMemY > $g_iMapY0 + $g_iMapH + 100 Then Return False
    $g_iPlayerX = Round(($g_iMemX - $g_iMapX0) / $g_iMapW * ($g_iMmW - 1))
    $g_iPlayerY = Round(($g_iMemY - $g_iMapY0) / $g_iMapH * ($g_iMmH - 1))
    If $g_iPlayerX < 0 Then $g_iPlayerX = 0
    If $g_iPlayerX > $g_iMmW - 1 Then $g_iPlayerX = $g_iMmW - 1
    If $g_iPlayerY < 0 Then $g_iPlayerY = 0
    If $g_iPlayerY > $g_iMmH - 1 Then $g_iPlayerY = $g_iMmH - 1
    Return True
EndFunc

; Exact EXP counter (16-bit, written by MemoryProbe watchshort). An increase is
; proof that a monster died, so the swing budget resets and the target is dropped.
Func MemReadExp()
    Local $sFile = $g_sDataDir & "\mem\exp.txt"
    If Not FileExists($sFile) Then Return False
    Local $aT = FileGetTime($sFile, 0, 1)
    If IsArray($aT) Then
        Local $sFT = $aT[0] & "/" & $aT[1] & "/" & $aT[2] & " " & $aT[3] & ":" & $aT[4] & ":" & $aT[5]
        If _DateDiff("s", $sFT, _NowCalc()) > 5 Then Return False
    EndIf
    Local $s = StringStripWS(FileRead($sFile), 3)
    If $s = "" Then Return False
    Local $v = Int($s)
    If $v <= 0 Then Return False
    If $g_iMemExp >= 0 And $v > $g_iMemExp Then
        $g_iScreenPatience = 0
        $g_tLastEvidence = TimerInit()
        $g_tNoTarget = TimerInit()
        MS_Log("mem: EXP " & $g_iMemExp & " -> " & $v & " (kill)")
    EndIf
    $g_iMemExp = $v
    $g_tMemExp = TimerInit()
    Return True
EndFunc

; Reads the exact world position written by MemoryProbe's watcher. Returns False
; when the file is missing or stale (the game is closed / the watcher stopped).
Func MemReadPlayer()
    Local $sFile = $g_sDataDir & "\mem\player.txt"
    If Not FileExists($sFile) Then
        MS_Log("mem: player.txt missing at " & $sFile)
        Return False
    EndIf
    Local $aT = FileGetTime($sFile, 0, 1)
    If IsArray($aT) Then
        Local $sFT = $aT[0] & "/" & $aT[1] & "/" & $aT[2] & " " & $aT[3] & ":" & $aT[4] & ":" & $aT[5]
        If _DateDiff("s", $sFT, _NowCalc()) > 5 Then
            ; Keep the last known value; MemActive's 5 s window handles age.
            Return False
        EndIf
    EndIf
    Local $s = StringStripWS(FileRead($sFile), 3)
    Local $a = StringSplit($s, " ", 2)
    If UBound($a) < 2 Then
        MS_Log("mem: player.txt unreadable: [" & $s & "]")
        Return False
    EndIf
    Local $x = Int($a[0]), $y = Int($a[1])
    If $x < -20000 Or $y < -20000 Then Return False
    ; Exact fall guard: a large downward jump in world Y while a move key is held
    ; means the character just walked off a platform edge. Remember that side.
    If $g_iLastMemY >= 0 And $y - $g_iLastMemY > 60 And TimerDiff($g_tMoveKey) < 1500 Then
        BlockDir($g_iMoveDir)
        MS_Log("mem: fell " & ($y - $g_iLastMemY) & " px while walking - blocking that edge")
    EndIf
    $g_iLastMemY = $y
    $g_iMemX = $x
    $g_iMemY = $y
    $g_tMem = TimerInit()
    Return True
EndFunc

; Walk to the nearest map spawn point on the character's own row, in world pixels.
; The map data and the engine share the same world coordinates (the ground row is
; y=395 on both), so this works even though the minimap transform does not.
Func MemSpawnStep()
    Local $iBest = -1, $iBestD = 1.0e9
    For $i = 0 To $g_iSpawnCount - 1
        If Abs($g_aSpawnY[$i] - $g_iMemY) > 40 Then ContinueLoop
        If $g_aSpawnSeenT[$i] > 0 And TimerDiff($g_aSpawnSeenT[$i]) < 40000 Then ContinueLoop
        Local $d = Abs($g_aSpawnX[$i] - $g_iMemX)
        If $d < $iBestD Then
            $iBestD = $d
            $iBest = $i
        EndIf
    Next
    If $iBest < 0 Then Return False
    Local $iDx = $g_aSpawnX[$iBest] - $g_iMemX
    If Abs($iDx) <= 45 Then
        ; Standing on the spawn: swing both ways (the monster can be on either
        ; side after the walk), then mark it visited so the next tick moves on.
        LogAct("mem-spawn", StringFormat("x=%d mem=%d,%d dx=%d", $g_aSpawnX[$iBest], $g_iMemX, $g_iMemY, $iDx))
        $g_aSpawnSeenT[$iBest] = TimerInit()
        MS_ReleaseAll()
        $g_tMoveCmd = TimerInit()
        AttackBoth(2)
        Return True
    EndIf
    Local $iDir = ($iDx < 0 ? -1 : 1)
    ; Never walk through a portal or off the map edge while chasing a spawn.
    $iDir = SafeDir($iDir, $g_bCrossPortal)
    Local $iMs = Int(Abs($iDx) * 4)          ; ~250 px/s
    If $iMs < 120 Then $iMs = 120
    If $iMs > 650 Then $iMs = 650
    LogAct("mem-walk", StringFormat("target=%d mem=%d,%d dx=%d ms=%d", $g_aSpawnX[$iBest], $g_iMemX, $g_iMemY, $iDx, $iMs))
    $g_tMoveKey = TimerInit()
    $g_iMoveDir = $iDir
    MS_Hold(($iDir < 0 ? $g_sKeyLeft : $g_sKeyRight), $iMs)
    $g_tMoveCmd = TimerInit()
    Return True
EndFunc

; Walk to a map rope whose world span covers the character's row, then press Up.
; Gives platforms without spawn points a way up using exact coordinates.
Func MemRopeStep()
    If $g_iRopeCount = 0 Then Return False
    Local $iBest = -1, $iBestD = 1.0e9
    For $i = 0 To $g_iRopeCount - 1
        If $g_iSkipRopeX >= 0 And Abs($g_aRopeX[$i] - $g_iSkipRopeX) <= 60 And TimerDiff($g_tSkipRope) < 12000 Then ContinueLoop
        Local $yA = $g_aRopeY1[$i], $yB = $g_aRopeY2[$i]
        If $yA > $yB Then
            Local $t = $yA
            $yA = $yB
            $yB = $t
        EndIf
        ; The strand has to overlap our feet row (allow a jump-reach gap).
        If $g_iMemY > $yB + 60 Or $g_iMemY < $yA - 140 Then ContinueLoop
        Local $d = Abs($g_aRopeX[$i] - $g_iMemX)
        If $d < $iBestD Then
            $iBestD = $d
            $iBest = $i
        EndIf
    Next
    If $iBest < 0 Then Return False

    Local $iDx = $g_aRopeX[$iBest] - $g_iMemX
    If Abs($iDx) > 28 Then
        Local $iDir = ($iDx < 0 ? -1 : 1)
        ; Same portal/edge guard as the spawn walk.
        $iDir = SafeDir($iDir, $g_bCrossPortal)
        Local $iMs = Int(Abs($iDx) * 4)
        If $iMs < 120 Then $iMs = 120
        If $iMs > 600 Then $iMs = 600
        LogAct("mem-rope-walk", StringFormat("rope=%d mem=%d,%d dx=%d", $g_aRopeX[$iBest], $g_iMemX, $g_iMemY, $iDx))
        $g_tMoveKey = TimerInit()
        $g_iMoveDir = $iDir
        MS_Hold(($iDir < 0 ? $g_sKeyLeft : $g_sKeyRight), $iMs)
        $g_tMoveCmd = TimerInit()
        Return True
    EndIf

    ; At the strand. Give up on it after three Up presses without the row changing.
    If $g_iMemRopeX <> $g_aRopeX[$iBest] Then
        $g_iMemRopeX = $g_aRopeX[$iBest]
        $g_iMemRopeTries = 0
    EndIf
    $g_iMemRopeTries += 1
    If $g_iMemRopeTries > 3 Then
        LogAct("mem-rope-unreachable", StringFormat("x=%d mem=%d,%d", $g_aRopeX[$iBest], $g_iMemX, $g_iMemY))
        $g_iSkipRopeX = $g_aRopeX[$iBest]
        $g_tSkipRope = TimerInit()
        $g_iMemRopeX = -1
        $g_iMemRopeTries = 0
        Return False
    EndIf
    LogAct("mem-rope", StringFormat("x=%d mem=%d,%d y=%d..%d", $g_aRopeX[$iBest], $g_iMemX, $g_iMemY, $g_aRopeY1[$iBest], $g_aRopeY2[$iBest]))
    MS_ReleaseAll()
    $g_tMoveKey = TimerInit()
    If $g_iMemY > $g_aRopeY2[$iBest] - 30 Then
        ; Strand base hangs above the feet: jump into it.
        MS_KeyDown($g_sKeyUp)
        MS_Tap($g_sKeyJump, 120)
        Sleep(250)
        MS_Hold($g_sKeyUp, 350)
        MS_KeyUp($g_sKeyUp)
    Else
        MS_Tap($g_sKeyUp, 500)
    EndIf
    $g_tMoveCmd = TimerInit()
    Return True
EndFunc

Func SpawnStep()
    If $g_iSpawnCount = 0 Or $g_iPlayerX < 0 Or $g_iPlayerY < 0 Then Return False
    Local $iBest = -1, $iBestD = 1.0e9
    For $i = 0 To $g_iSpawnCount - 1
        If $g_aSpawnSeenT[$i] > 0 And TimerDiff($g_aSpawnSeenT[$i]) < 40000 Then ContinueLoop
        Local $m = MD_MiniFromWorld($g_aSpawnX[$i], $g_aSpawnY[$i], $g_iMmW, $g_iMmH)
        If Not IsArray($m) Then ContinueLoop
        If Abs($m[1] - $g_iPlayerY) > 6 Then ContinueLoop
        Local $d = Abs($m[0] - $g_iPlayerX)
        If $d < $iBestD Then
            $iBestD = $d
            $iBest = $i
        EndIf
    Next
    If $iBest < 0 Then Return False
    Local $m2 = MD_MiniFromWorld($g_aSpawnX[$iBest], $g_aSpawnY[$iBest], $g_iMmW, $g_iMmH)
    Local $dx = $m2[0] - $g_iPlayerX
    If Abs($dx) <= 2 Then
        $g_aSpawnSeenT[$iBest] = TimerInit()
        LogAct("spawn-wait", StringFormat("hp=%d x=%d", $g_iHp, $m2[0]))
        MS_ReleaseAll()
        MS_SleepStop(700)
        $g_tMoveCmd = TimerInit()
        Return True
    EndIf
    Local $iDir = SafeDir(($dx < 0 ? -1 : 1))
    LogAct("spawn-walk", StringFormat("dx=%d hp=%d", $dx, $g_iHp))
    $g_tMoveKey = TimerInit()
    $g_iMoveDir = $iDir
    MS_SleepStop(MS_Rand(40, 80))
    MS_Hold(($iDir < 0 ? $g_sKeyLeft : $g_sKeyRight), MS_Rand(250, 400))
    $g_tMoveCmd = TimerInit()
    Return True
EndFunc

; Reverses a walk direction that would step into a portal or off the map edge.
Func SafeDir($iDir, $bIgnorePortal = False)
    If $g_iPlayerX < 0 Or $iDir = 0 Then Return $iDir
    If Not $bIgnorePortal And PortalNear($g_iPlayerX + $iDir * 22, $g_iPlayerY, 8) Then Return -$iDir
    Local $iRoom = ($iDir > 0 ? ($g_iMmW - 3 - $g_iPlayerX) : ($g_iPlayerX - 3))
    If $iRoom < 25 Then Return -$iDir
    Return $iDir
EndFunc

; Finds the rope/ladder strand nearest the character, skipping one that was
; already found unusable from this spot (its base is on another platform).
Func RefreshRopeHint()
    $g_tRopeHint = TimerInit()
    Local $aPNear = PlayerScreenPos()
    Local $iRx = MS_FindRopeX($aPNear[0], $aPNear[1], $g_iClimbDir)
    If $iRx < 0 Then
        $g_iRopeX = -1
        Return -1
    EndIf
    If $g_iSkipRopeX >= 0 And Abs($iRx - $g_iSkipRopeX) <= 60 And TimerDiff($g_tSkipRope) < 6000 Then
        $g_iRopeX = -1
        Return -1
    EndIf
    ; Keep a strand whose end is up to a jump height above the feet: those ropes
    ; hang in mid-air and are grabbed with Up+Jump (the branch below does exactly
    ; that). The old 30 px limit threw them away, so every rope on this map was
    ; reported "above this level" and the character never left the bottom
    ; platform. 200 px matches MS_FindRopeXBmp and the reach test in
    ; ClimbSearchStep, so a strand that is offered is actually usable.
    If $g_iRopeY2 >= 0 And ($g_iRopeY1 > $aPNear[1] + 40 Or $g_iRopeY2 < $aPNear[1] - 200) Then
        $g_iSkipRopeX = $iRx
        $g_tSkipRope = TimerInit()
        $g_iRopeX = -1
        MS_Log(StringFormat("climb: strand at %d is above this level (y=%d..%d feet=%d)", $iRx, $g_iRopeY1, $g_iRopeY2, $aPNear[1]))
        Return -1
    EndIf
    $g_iRopeX = $iRx
    MS_Log(StringFormat("climb: rope strand at %d (y=%d..%d)", $iRx, $g_iRopeY1, $g_iRopeY2))
    Return $iRx
EndFunc

; Walks toward the nearest bright rope strand and presses Up only when it is
; close. Used only at critical HP in the safe spot. Pressing Up blindly along the
; platform also walks the character into portals - that is how it changed maps.
Func ClimbSearchStep()
    If $g_iClimbY0 >= 0 And $g_iPlayerY >= 0 And $g_iPlayerY < $g_iClimbY0 - 1 Then
        $g_iGrabTries = 0
        LogAct("climb", StringFormat("hp=%d y=%d", $g_iHp, $g_iPlayerY))
        $g_iClimbY0 = $g_iPlayerY
        ClimbRope()
        Return
    EndIf

    ; Refresh the strand position often while approaching: the camera drifts as
    ; the character walks, and a stale X means the Up press happens off the rope.
    If TimerDiff($g_tRopeHint) > 1200 Then RefreshRopeHint()

    Local $aP = PlayerScreenPos()
    Local $iDir = $g_iClimbDir
    If $g_iRopeX >= 0 Then
        Local $iDxR = $g_iRopeX - $aP[0]
        If Abs($iDxR) <= 14 Then
            ; Does the strand actually reach our level? A rope that hangs entirely
            ; above this platform cannot be grabbed with Up - walk past it.
            Local $bReaches = ($g_iRopeY2 < 0 Or ($g_iRopeY1 <= $aP[1] + 40 And $g_iRopeY2 >= $aP[1] - 200))
            If Not $bReaches Then
                LogAct("rope-above", StringFormat("x=%d y=%d..%d feet=%d", $g_iRopeX, $g_iRopeY1, $g_iRopeY2, $aP[1]))
                $g_iSkipRopeX = $g_iRopeX
                $g_tSkipRope = TimerInit()
                $g_iRopeX = -1
                $g_tMoveKey = TimerInit()
                Local $iW = SafeDir(($iDxR < 0 ? -1 : 1))
                $g_iMoveDir = $iW
                MS_Hold(($iW < 0 ? $g_sKeyLeft : $g_sKeyRight), MS_Rand(500, 800))
                $g_tMoveCmd = TimerInit()
                Return
            EndIf
            ; At the strand (the only place that presses Up): nudge onto it, let
            ; the character stop, then grab and climb a little so the next step
            ; can see the height change. If Up does nothing twice, this strand's
            ; base is above us (it belongs to another platform): move on.
            $g_iGrabTries += 1
            If $g_iGrabTries > 3 Then
                LogAct("rope-unreachable", StringFormat("x=%d", $g_iRopeX))
                $g_iGrabTries = 0
                $g_iSkipRopeX = $g_iRopeX
                $g_tSkipRope = TimerInit()
                $g_iRopeX = -1
                $g_tMoveKey = TimerInit()
                Local $iW = SafeDir(($iDxR < 0 ? -1 : 1))
                $g_iMoveDir = $iW
                MS_Hold(($iW < 0 ? $g_sKeyLeft : $g_sKeyRight), MS_Rand(500, 800))
                $g_tMoveCmd = TimerInit()
                Return
            EndIf
            If Abs($iDxR) > 6 Then
                MS_Tap(($iDxR < 0 ? $g_sKeyLeft : $g_sKeyRight), 30)
                Sleep(160)
            EndIf
            MS_ReleaseAll()
            LogAct("rope-grab", StringFormat("hp=%d x=%d", $g_iHp, $g_iRopeX))
            $g_tMoveKey = TimerInit()
            If $g_iRopeY2 >= 0 And $g_iRopeY2 < $aP[1] - 30 Then
                ; The strand's base is a jump above the platform: hold Up and jump
                ; into it (ladders hanging just over the ledge).
                MS_KeyDown($g_sKeyUp)
                MS_Tap($g_sKeyJump, 120)
                Sleep(250)
                MS_Hold($g_sKeyUp, 350)
                MS_KeyUp($g_sKeyUp)
            Else
                ; Stand still and hold Up - exactly the sequence that works from
                ; the stuck handler. Pressing Up while a direction is held does
                ; not grab in this client. Hold long and repeat once: a short tap
                ; was being swallowed by the client's input polling.
                MS_KeyDown($g_sKeyUp)
                Sleep(650)
                MS_KeyUp($g_sKeyUp)
                Sleep(120)
                MS_Tap($g_sKeyUp, 400)
            EndIf
            $g_tMoveCmd = TimerInit()
            Return
        EndIf
        $iDir = ($iDxR < 0 ? -1 : 1)
    EndIf

    ; Blocked by a wall/ledge: go the other way and forget the strand on this side.
    If $g_iClimbX0 >= 0 And $g_iPlayerX >= 0 And Abs($g_iPlayerX - $g_iClimbX0) < 1 Then
        $iDir = -$iDir
        $g_iRopeX = -1
        $g_tRopeHint = 0
    EndIf
    If $iDir = 0 Then $iDir = FleeDirection()
    $iDir = SafeDir($iDir, ($g_bCrossPortal And TimerDiff($g_tHop) < 15000))
    $g_iClimbDir = $iDir

    $g_iClimbY0 = $g_iPlayerY
    $g_iClimbX0 = $g_iPlayerX
    $g_tMoveKey = TimerInit()
    $g_iMoveDir = $iDir
    MS_Hold(($iDir < 0 ? $g_sKeyLeft : $g_sKeyRight), MS_Rand(260, 420))
    $g_tMoveCmd = TimerInit()
    LogAct("climb-search", StringFormat("hp=%d dir=%d", $g_iHp, $iDir))
EndFunc

; A resting spot where we got hit is not safe: remember it for a minute.
Func MarkBadRest($iX)
    If $iX < 0 Then Return
    Local $iSlot = 0, $iOld = -1
    For $i = 0 To UBound($g_aBadX) - 1
        If $g_aBadX[$i] < 0 Then
            $iSlot = $i
            ExitLoop
        EndIf
        Local $iAge = TimerDiff($g_aBadT[$i])
        If $iAge > $iOld Then
            $iOld = $iAge
            $iSlot = $i
        EndIf
    Next
    $g_aBadX[$iSlot] = $iX
    $g_aBadT[$iSlot] = TimerInit()
EndFunc

Func IsBadRest($iX)
    If $iX < 0 Then Return False
    For $i = 0 To UBound($g_aBadX) - 1
        If $g_aBadX[$i] >= 0 And Abs($g_aBadX[$i] - $iX) <= 12 And TimerDiff($g_aBadT[$i]) < 60000 Then Return True
    Next
    Return False
EndFunc

Func ScreenMobTick($iMaxDx = 420)
    If $g_iMobScreenCount = 0 Then Return
    Local $aPos = PlayerScreenPos()
    Local $iPx = $aPos[0], $iPy = $aPos[1]

    Local $iBest = 1.0e9, $iBx = 0, $iBy = 0
    For $i = 0 To $g_iMobScreenCount - 1
        Local $dx = $g_aMobScreen[$i][0] - $iPx
        Local $dy = ($g_aMobScreen[$i][1] + 10) - $iPy
        ; Prefer the same row: a creature on another platform cannot be reached
        ; by walking and would just pull the character into the wall.
        Local $d = Abs($dx) + Abs($dy) * 2
        If $d < $iBest Then
            $iBest = $d
            $iBx = $g_aMobScreen[$i][0]
            $iBy = $g_aMobScreen[$i][1]
        EndIf
    Next

    Local $dx = $iBx - $iPx
    Local $dy = ($iBy + 10) - $iPy
    Local $iDir = ($dx < 0 ? -1 : 1)

    $g_iLastScreenDir = $iDir
    $g_tLastScreenSeen = TimerInit()
    $g_tLastEvidence = TimerInit()

    LogAct("seen-mob", StringFormat("dx=%d dy=%d hp=%d screen=%d player=%d,%d src=%s mem=%d,%d", $dx, $dy, $g_iHp, $g_iMobScreenCount, $iPx, $iPy, ($g_bPlayerExact ? "core" : ($g_bPlayerBlob ? "hair" : "center")), $g_iMemX, $g_iMemY))

    ; A creature within ~50 px of the feet is on our row. The motion blob marks
    ; its animated part (eyes/antennae), not its feet, so a 30-45 px offset is
    ; normal; the values that separated the cases on this map were 37 (same
    ; grass) vs 95 (platform above). Anything further is another platform and
    ; walking at it just pins the character to a wall.
    Local $iRange = ($g_iPlayerSrc >= 2 ? $iMaxDx : 120)
    If Abs($dx) > $iRange Or $dy < -50 Or $dy > 50 Then Return False
    ; Do not step toward a portal on the way to the creature.
    If Not $g_bReturnMap And Not $g_bCrossPortal And $g_iPlayerX >= 0 And PortalNear($g_iPlayerX + $iDir * 8, $g_iPlayerY, 5) Then Return False

    ; EXP moving means the thing we are hitting is a monster after all.
    If $g_iExp <> $g_iScreenExp Then
        $g_iScreenExp = $g_iExp
        $g_iScreenPatience = 0
    EndIf

    $g_tNoTarget = TimerInit()
    $g_tHop = 0
    If Abs($dx) <= 70 Then
        ; Patience counts *swings*, not steps. It used to count every approach
        ; step, so a snail 300 px away ended the chase after six ticks - about a
        ; second - before a single hit landed.
        $g_iScreenPatience += 1
        If $g_iScreenPatience > 3 Then
            MS_Log("screen target did not die in 3 swings - ignoring it")
            $g_iMobScreenCount = 0
            $g_tScreenMobs = 0
            $g_iScreenPatience = 0
            $g_tPatrolOnly = TimerInit()
            Return False
        EndIf
        ; Within weapon reach: face it and swing. Two or three swings per visit:
        ; one swing then a re-look is what looked like "hits once and walks away".
        LogAct("hit-screen", StringFormat("dx=%d dy=%d hp=%d screen=%d", $dx, $dy, $g_iHp, $g_iMobScreenCount))
        MS_Tap($iDir < 0 ? $g_sKeyLeft : $g_sKeyRight, 45)
        $g_tLastAttack = TimerInit()
        ; Held key = several swings in a row; discrete taps left the monster alive
        ; between the 520-720 ms gaps.
        MS_Hold($g_sKeyAttack, MS_Rand(900, 1400))
    ElseIf Abs($dx) <= 220 Then
        ; One step, then two swings (a single swing often misses a moving mob).
        $g_tMoveKey = TimerInit()
        $g_iMoveDir = $iDir
        MS_Hold(($iDir < 0 ? $g_sKeyLeft : $g_sKeyRight), MS_Rand(180, 300))
        $g_tMoveCmd = TimerInit()
        Attack(2)
    Else
        ; Far away: walk a longer burst in its direction. The old 220-380 ms hop
        ; advanced ~30 px per tick, which never closed a 300-450 px gap. Do not
        ; swing at air - only close the distance.
        $g_tMoveKey = TimerInit()
        $g_iMoveDir = $iDir
        MS_Hold(($iDir < 0 ? $g_sKeyLeft : $g_sKeyRight), MS_Rand(320, 560))
        $g_tMoveCmd = TimerInit()
    EndIf
    Return True
EndFunc

Func BlockDir($iDir)
    $g_iBlockDir = $iDir
    $g_tBlock = TimerInit()
EndFunc

; Walk to the part of the minimap that is farthest from every red dot, then rest.
; A map change means the bot walked through a portal. Walk back to the spot where
; that happened and press Up. Healing first is deliberate: the safe spot is still
; the priority. Returns True when it is busy returning (CombatTick is skipped).
Func ReturnTick()
    If Not $g_bReturnMap Then Return False
    If $g_bSafeMode Then Return False          ; heal first
    If $g_iReturnX < 0 Or $g_iPlayerX < 0 Then
        $g_bReturnMap = False
        Return False
    EndIf
    If TimerDiff($g_tReturnTry) > 12000 Then
        $g_bReturnMap = False
        $g_tReturnCool = TimerInit()
        MS_Log("return: giving up - portal not found, returns paused 60 s")
        ; Leave the portal area so a touch portal cannot swallow the bot again.
        $g_tMoveKey = TimerInit()
        $g_iMoveDir = -$g_iPatrolDir
        MS_Hold(($g_iMoveDir < 0 ? $g_sKeyLeft : $g_sKeyRight), MS_Rand(500, 800))
        $g_tMoveCmd = TimerInit()
        Return False
    EndIf

    Local $dx = $g_iReturnX - $g_iPlayerX
    Local $dy = $g_iReturnY - $g_iPlayerY
    If Abs($dx) <= 3 Then
        ; Up once every couple of seconds. Spamming it at a town full of portals
        ; is what bounced the bot between maps.
        If TimerDiff($g_tReturnUp) > 2500 Then
            $g_tReturnUp = TimerInit()
            LogAct("return-map", StringFormat("at portal x=%d hp=%d", $g_iReturnX, $g_iHp))
            MS_Tap($g_sKeyUp, 300)
            MS_Tap($g_sKeyUp, 300)
        EndIf
        $g_tMoveCmd = TimerInit()
        Return True
    EndIf

    LogAct("return-map", StringFormat("dx=%d dy=%d", $dx, $dy))
    MoveToward(($dx < 0 ? -1 : 1), $dy)
    Return True
EndFunc

Func SafeSpotTick()
    If Not MS_IsGameReady() Then Return

    ; Rope first when hurt: hanging is out of reach of ground monsters.
    If $g_iHp < 50 Then
        Local $iRopeX0 = NearestRopeMiniX()
        If $iRopeX0 >= 0 Then
            Local $iPx0 = ($g_iPlayerX < 0 ? Int($g_iMmW / 2) : $g_iPlayerX)
            Local $iDx0 = $iRopeX0 - $iPx0
            If Abs($iDx0) > 4 Then
                LogAct("rope-first", StringFormat("hp=%d rope=%d dx=%d", $g_iHp, $iRopeX0, $iDx0))
                $g_tMoveKey = TimerInit()
                $g_iMoveDir = ($iDx0 < 0 ? -1 : 1)
                MS_Hold(($iDx0 < 0 ? $g_sKeyLeft : $g_sKeyRight), MS_Rand(220, 380))
                $g_tMoveCmd = TimerInit()
                Return
            EndIf
            If Not $g_bOnRope Then
                $g_bOnRope = True
                LogAct("rope-climb", StringFormat("hp=%d rope=%d", $g_iHp, $iRopeX0))
                MS_Tap($g_sKeyJump, 160)
                MS_Tap($g_sKeyUp, 120)
                ClimbRope()
            EndIf
            RestAtSpot(99)
            Return
        EndIf
    EndIf

    ; Being hit while retreating overrides everything: run the other way, do not
    ; stand and rest while something is chewing on us. One reactive jump per hit:
    ; a longer window made it land on the empty platform and then hop straight off.
    If TimerDiff($g_tTookDamage) < 800 Then
        Local $iFleeDir = StickyFleeDir()
        LogAct("flee", StringFormat("hp=%d dir=%d", $g_iHp, $iFleeDir))
        FleeStep($iFleeDir)
        Return
    EndIf

    ; At critical HP: keep moving while something is still hitting us. Standing
    ; here to "regenerate" is how the character died - regeneration continues while
    ; moving on this server, and the monster does not need us to stand still.
    If $g_iHp > 0 And $g_iHp <= 10 Then
        If TimerDiff($g_tTookDamage) < 1200 Then
            Local $iFleeLow = StickyFleeDir()
            LogAct("flee-low", StringFormat("hp=%d dir=%d", $g_iHp, $iFleeLow))
            FleeStep($iFleeLow, MS_Rand(450, 750))
            Return
        EndIf
        ; Out of danger window: stand still so HP regenerates.
        RestAtSpot(99)
        Return
    EndIf

    ; Look before resting: a creature bobbing on this platform means this is not
    ; a resting place, even if the minimap shows no dot for it. The look is
    ; throttled so the bot still spends most of its time regenerating.
    If SafeSpotSensor() Then Return

    ; Platform is clear: at critical HP walk to the nearest rope and climb to the
    ; next platform (only while nothing has hit us for 3 s).
    If $g_iHp > 10 And $g_iHp <= 25 And TimerDiff($g_tSafeSince) > 6000 And TimerDiff($g_tTookDamage) > 3000 Then
        If TimerDiff($g_tClimbSearch) < 15000 Then
            ClimbSearchStep()
            Return
        EndIf
    EndIf

    ; A portal under the character is not a resting place either.
    If $g_iPlayerX >= 0 And PortalNear($g_iPlayerX, $g_iPlayerY, 4) Then
        Local $dxp = NearestPortalDx()
        Local $iAway = ($dxp > 0 ? -1 : 1)
        LogAct("portal-away", StringFormat("hp=%d dx=%d", $g_iHp, $dxp))
        $g_tMoveKey = TimerInit()
        $g_iMoveDir = $iAway
        MS_Hold(($iAway < 0 ? $g_sKeyLeft : $g_sKeyRight), MS_Rand(220, 380))
        $g_tMoveCmd = TimerInit()
        Return
    EndIf

    ; A spot where we were hit a moment ago is not safe either; move along.
    If IsBadRest($g_iPlayerX) Then
        Local $iDirBad = RetreatDirection()
        LogAct("safe-bad", StringFormat("hp=%d x=%d", $g_iHp, $g_iPlayerX))
        $g_tMoveKey = TimerInit()
        $g_iMoveDir = ($iDirBad < 0 ? -1 : 1)
        MS_Hold(($iDirBad < 0 ? $g_sKeyLeft : $g_sKeyRight), MS_Rand(300, 520))
        $g_tMoveCmd = TimerInit()
        Return
    EndIf

    ; With map data we can pick a node that is far from every mob and, when
    ; possible, on a different platform, then walk the A* path there.
    If $g_bGraphOk Then
        Local $iNearest = NearestMobDistance(($g_iPlayerX < 0 ? Int($g_iMmW / 2) : $g_iPlayerX), _
                ($g_iPlayerY < 0 ? Int($g_iMmH / 2) : $g_iPlayerY))

        ; No monster dots on this client: climb a rope and heal while hanging (ground
        ; mobs cannot reach you), otherwise retreat to another platform.
        If $g_iMobCount = 0 Then
            Local $iRopeMiniX = NearestRopeMiniX()
            If $iRopeMiniX >= 0 Then
                Local $iPxNow = ($g_iPlayerX < 0 ? Int($g_iMmW / 2) : $g_iPlayerX)
                Local $iDxR = $iRopeMiniX - $iPxNow
                If Abs($iDxR) > 4 Then
                    $g_bOnRope = False
                    LogAct("rope-approach", StringFormat("hp=%d rope=%d dx=%d", $g_iHp, $iRopeMiniX, $iDxR))
                    $g_tMoveKey = TimerInit()
                    MS_Hold(($iDxR < 0 ? $g_sKeyLeft : $g_sKeyRight), MS_Rand(220, 380))
                    $g_tMoveCmd = TimerInit()
                    Return
                EndIf
                If Not $g_bOnRope Then
                    $g_bOnRope = True
                    LogAct("rope-climb", StringFormat("hp=%d rope=%d", $g_iHp, $iRopeMiniX))
                    ; Jump first: ropes whose lower end is above the platform are
                    ; grabbed in mid-air, then Up climbs.
                    MS_Tap($g_sKeyJump, 160)
                    MS_Tap($g_sKeyUp, 120)
                    ClimbRope()
                EndIf
                RestAtSpot(99)
                Return
            EndIf

            If $g_iSafeNode < 0 Then $g_iSafeNode = BestRetreatNode()
            If $g_iSafeNode >= 0 Then
                If GraphGotoNode($g_iSafeNode) Then
                    LogAct("safe-retreat", StringFormat("hp=%d node=%d dy=%d path=%d/%d", $g_iHp, $g_iSafeNode, _
                            $g_aNodeY[$g_iSafeNode] - MD_WorldFromMini($g_iPlayerX, $g_iPlayerY, $g_iMmW, $g_iMmH)[1], $g_iPathIdx, $g_iPathLen))
                    Sleep(60)
                    Return
                EndIf
            EndIf
            RestAtSpot(99)
            Return
        EndIf

        If $iNearest >= $g_iSafeDist Then
            RestAtSpot($iNearest)
            Return
        EndIf
        Local $iSafeNode = BestSafeNode()
        If $iSafeNode >= 0 Then
            If GraphGotoNode($iSafeNode) Then
                LogAct("safe-move", StringFormat("hp=%d node=%d near=%.1f path=%d/%d", $g_iHp, $iSafeNode, $iNearest, $g_iPathIdx, $g_iPathLen))
                Sleep(60)
                Return
            EndIf
        EndIf
    EndIf

    Local $iSafeX = BestSafeX()
    If $iSafeX < 0 Then
        RestAtSpot(99)
        Return
    EndIf

    Local $iPx = $g_iPlayerX
    If $iPx < 0 Then $iPx = Int($g_iMmW / 2)
    Local $iNearest = NearestMobDistance($iPx, ($g_iPlayerY < 0 ? Int($g_iMmH / 2) : $g_iPlayerY))

    If $iNearest >= $g_iSafeDist Then
        RestAtSpot($iNearest)
        Return
    EndIf

    ; Still too close to a mob: walk toward the safest x.
    Local $dx = $iSafeX - $iPx
    If Abs($dx) <= 3 Then
        ; Standing on the safest spot the map offers but mobs are here anyway:
        ; back away from the closest mob instead.
        Local $iDir = RetreatDirection()
        $g_tMoveKey = TimerInit()
        $g_iMoveDir = $iDir
        MS_Hold(($iDir < 0 ? $g_sKeyLeft : $g_sKeyRight), MS_Rand(250, 450))
        $g_tMoveCmd = TimerInit()
    Else
        $g_tMoveKey = TimerInit()
        MS_Hold(($dx < 0 ? $g_sKeyLeft : $g_sKeyRight), MS_Rand(220, 420))
        $g_tMoveCmd = TimerInit()
    EndIf
    Sleep(80)
EndFunc

Func RestAtSpot($iNearest)
    LogAct("safe-rest", StringFormat("hp=%d nearest=%.1f need=%d", $g_iHp, $iNearest, $g_iSafeDist))

    ; Detect a rope that does not regenerate (hanging gives no HP in this client):
    ; drop off with Alt and rest on the ground instead.
    If $g_iHp <> $g_iRestHp Then
        $g_iRestHp = $g_iHp
        $g_tRestStart = TimerInit()
    EndIf
    If $g_bOnRope And TimerDiff($g_tRestStart) > 15000 And $g_iHp < $g_iSafeResume Then
        MS_Log("HP not regenerating on the rope - dropping off")
        MS_Tap($g_sKeyJump, 250)
        Sleep(400)
        $g_bOnRope = False
        $g_tRestStart = TimerInit()
    EndIf

    ; Do not attack. Keep drinking if configured. The target here is the resume
    ; threshold, not the combat potion threshold: with SafeBelow=50 and
    ; PotionBelow=45 a character resting at 50% never drank and never reached
    ; SafeResume=60, so it sat in the safe spot until the 45 s timeout.
    Local $iNeed = $g_iHealBelow
    If $g_iSafeResume > $iNeed Then $iNeed = $g_iSafeResume
    If $g_iHp < $iNeed And $g_sKeyPotion <> "" Then
        If TimerDiff($g_tPotion) > 2200 Then
            $g_tPotion = TimerInit()
            MS_Log("safe spot: HP " & $g_iHp & "% - potion (" & $g_sKeyPotion & ")")
            MS_Tap($g_sKeyPotion, 200)
        EndIf
    EndIf

    ; Give up waiting if HP cannot recover: 45 s normally, but a critically low
    ; character with no potion stays out of the fight much longer - resuming at
    ; 15% HP is how it used to die.
    If $g_iHp < $g_iSafeResume Then
        Local $iWait = 45000
        If $g_iHp < 20 And $g_sKeyPotion = "" Then $iWait = 150000
        If TimerDiff($g_tSafeSince) > $iWait Then
            $g_bSafeMode = False
            $g_tClimbSearch = 0
            $g_tExpGain = TimerInit()
            MS_Log("safe spot: HP stayed at " & $g_iHp & "% - resuming carefully")
        EndIf
    EndIf
    Sleep(120)
EndFunc

; Minimap x with the largest distance to every red dot (-1 when no mobs).
Func BestSafeX()
    If $g_iMobCount = 0 Then Return -1
    Local $iPx = $g_iPlayerX
    If $iPx < 0 Then $iPx = Int($g_iMmW / 2)

    Local $iBestX = -1, $iBestScore = -1.0
    For $cx = 4 To $g_iMmW - 5 Step 6
        Local $iMin = 999.0
        For $i = 0 To $g_iMobCount - 1
            Local $d = Abs($g_aMobs[$i][0] - $cx) + Abs($g_aMobs[$i][1] - ($g_iPlayerY < 0 ? Int($g_iMmH / 2) : $g_iPlayerY)) * 0.5
            If $d < $iMin Then $iMin = $d
        Next
        ; Mild preference for the closest safe cell, so we do not cross the map.
        Local $iScore = $iMin - Abs($cx - $iPx) * 0.02
        ; A cell where we were hit while resting is a bad choice for a minute.
        If IsBadRest($cx) Then $iScore -= 50
        If $iScore > $iBestScore Then
            $iBestScore = $iScore
            $iBestX = $cx
        EndIf
    Next
    Return $iBestX
EndFunc

Func NearestMobDistance($iX, $iY)
    Local $iMin = 999.0
    For $i = 0 To $g_iMobCount - 1
        Local $dx = $g_aMobs[$i][0] - $iX
        Local $dy = $g_aMobs[$i][1] - $iY
        Local $d = Sqrt($dx * $dx + $dy * $dy)
        If $d < $iMin Then $iMin = $d
    Next
    Return $iMin
EndFunc

Func RetreatDirection()
    If $g_iMobCount = 0 Or $g_iPlayerX < 0 Then Return -$g_iPatrolDir
    Local $iBest = 1.0e9, $iDir = 1
    For $i = 0 To $g_iMobCount - 1
        Local $dx = $g_aMobs[$i][0] - $g_iPlayerX
        Local $dy = $g_aMobs[$i][1] - $g_iPlayerY
        Local $d = Sqrt($dx * $dx + $dy * $dy)
        If $d < $iBest Then
            $iBest = $d
            $iDir = ($dx < 0 ? 1 : -1)
        EndIf
    Next
    Return $iDir
EndFunc

; Flee one platform-width with a running jump. On this map the safe spot is often
; the next platform; a plain run just gets chased along the same ledge.
Func FleeStep($iDir, $iMs = 0)
    If $iDir = 0 Then $iDir = 1
    If $iMs <= 0 Then $iMs = MS_Rand(500, 800)
    $g_tMoveKey = TimerInit()
    $g_iMoveDir = $iDir
    MS_KeyDown(($iDir < 0 ? $g_sKeyLeft : $g_sKeyRight))
    If Not MS_SleepStop(MS_Rand(90, 160)) Then
        MS_KeyUp(($iDir < 0 ? $g_sKeyLeft : $g_sKeyRight))
        Return
    EndIf
    MS_Tap($g_sKeyJump, 110)
    MS_SleepStop(Int($iMs / 2))
    MS_KeyUp(($iDir < 0 ? $g_sKeyLeft : $g_sKeyRight))
    $g_tMoveCmd = TimerInit()
EndFunc

; A flee direction that does not flip every tick: recomputing it from the nearest
; dot while running past that dot reverses the bot repeatedly and keeps it in reach.
Func StickyFleeDir()
    If $g_iFleeDir <> 0 And TimerDiff($g_tFleeDir) < 1500 Then Return $g_iFleeDir
    $g_iFleeDir = FleeDirection()
    $g_tFleeDir = TimerInit()
    Return $g_iFleeDir
EndFunc

; Run away from whatever we know about: the nearest minimap mob first, then the
; side a screen-space mob was last seen on, then the patrol direction.
Func FleeDirection()
    Local $iDir
    If $g_iMobCount > 0 And $g_iPlayerX >= 0 Then
        $iDir = RetreatDirection()
    ElseIf $g_iLastScreenDir <> 0 Then
        $iDir = -$g_iLastScreenDir
    Else
        $iDir = -$g_iPatrolDir
    EndIf

    ; Do not run into the map edge: there is no room left, the camera clamps
    ; (which breaks the screen position) and on this map a portal sits there.
    If $g_iPlayerX >= 0 Then
        Local $iRoom = ($iDir > 0 ? ($g_iMmW - 3 - $g_iPlayerX) : ($g_iPlayerX - 3))
        ; A flee step is a jump covering ~40 px, so turn before that, not at 12 px.
        If $iRoom < 25 Then $iDir = -$iDir
        ; Nor into a portal marker on this row, or onto the spot the jump lands on.
        If PortalNear($g_iPlayerX + $iDir * 22, $g_iPlayerY, 8) Then $iDir = -$iDir
    EndIf
    Return $iDir
EndFunc

; True when a portal marker from the minimap is within $iTol of (x,y).
Func PortalNear($iX, $iY, $iTol = 4)
    If $g_iPortalCount = 0 Then Return False
    For $i = 0 To $g_iPortalCount - 1
        If Abs($g_aPortals[$i][0] - $iX) <= $iTol And Abs($g_aPortals[$i][1] - $iY) <= $iTol Then Return True
    Next
    Return False
EndFunc

; dx from the player to the nearest portal on the player's row (999 when none).
Func NearestPortalDx()
    If $g_iPortalCount = 0 Or $g_iPlayerX < 0 Then Return 999
    Local $iBest = 999
    For $i = 0 To $g_iPortalCount - 1
        If Abs($g_aPortals[$i][1] - $g_iPlayerY) > 6 Then ContinueLoop
        Local $dx = $g_aPortals[$i][0] - $g_iPlayerX
        If Abs($dx) < Abs($iBest) Then $iBest = $dx
    Next
    Return $iBest
EndFunc

; True when a portal marker sits between two minimap x values on the same row.
Func PortalBetween($x1, $x2, $y)
    If $g_iPortalCount = 0 Then Return False
    Local $lo = ($x1 < $x2 ? $x1 : $x2), $hi = ($x1 < $x2 ? $x2 : $x1)
    For $i = 0 To $g_iPortalCount - 1
        If Abs($g_aPortals[$i][1] - $y) <= 6 And $g_aPortals[$i][0] > $lo And $g_aPortals[$i][0] < $hi Then Return True
    Next
    Return False
EndFunc

Func Attack($iTimes)
    $g_tLastAttack = TimerInit()
    For $i = 1 To $iTimes
        If $g_bStopReq Then Return False
        ; Hold the attack key for a few frames: a 0 ms Send("{CTRL}") is often
        ; missed by the client's input polling, which looks like "never attacks".
        If Not MS_Hold($g_sKeyAttack, $g_iAttackHold) Then Return False
        If Not MS_SleepStop(MS_Rand($g_iAtkGapMin, $g_iAtkGapMax)) Then Return False
    Next
    Return True
EndFunc

; Swing to both sides. Used when we cannot trust the direction (camera offset,
; sprite target measured from an assumed player position).
Func AttackBoth($iTimesEach = 1)
    MS_Tap($g_sKeyLeft, 40)
    Attack($iTimesEach)
    MS_Tap($g_sKeyRight, 40)
    Attack($iTimesEach)
EndFunc

Func MoveBurst($iDir, $iDy = 0)
    If $iDir = 0 Then Return
    $g_tMoveCmd = TimerInit()
    $g_tMoveKey = TimerInit()
    Local $sKey = ($iDir < 0 ? $g_sKeyLeft : $g_sKeyRight)
    If $iDy < -8 And MS_Rand(1, 100) <= 45 Then MS_Tap($g_sKeyUp, 140)
    If MS_Rand(1, 100) <= $g_iJumpChance Then MS_Tap($g_sKeyJump, 110)
    MS_Hold($sKey, MS_Rand($g_iBurstMin, $g_iBurstMax))
EndFunc

Func ClimbRope()
    ; Climb in short bursts until the character stops rising (top of the rope, where
    ; the client steps off onto the platform) so it does not hang mid-rope forever.
    ; Two stalled reads are required: the minimap quantises to one pixel, and one
    ; unchanged sample used to stop the climb halfway up.
    ; Vitals are read every burst: a monster at the rope's base can hit a climbing
    ; character, and the old loop blocked for up to ten seconds with no reaction.
    Local $iLastY = $g_iPlayerY, $iStall = 0
    Local $iHpStart = $g_iHp
    For $i = 1 To 14
        If $g_bStopReq Then ExitLoop
        MS_Hold($g_sKeyUp, 400)
        If Not MS_SleepStop(140) Then ExitLoop
        MS_ReadMinimap()
        MS_ReadVitals()
        If $g_iHp >= 0 And $iHpStart > 0 And $g_iHp < $iHpStart - 1 Then
            ; Do not jump off a rope when hit: the top is the safe end. Only let go
            ; when the character is about to die and must get away right now.
            If $g_iHp <= 5 Then
                MS_Log("climb: critical HP (" & $g_iHp & "%) - letting go")
                MS_Tap($g_sKeyJump, 150)
                $g_tHop = 0
                $g_tNoTarget = TimerInit()
                Return
            EndIf
            MS_Log("climb: took damage (" & $g_iHp & "%) - climbing on")
            $iHpStart = $g_iHp
        EndIf
        If $g_iPlayerY < 0 Then ExitLoop
        If $iLastY >= 0 And $g_iPlayerY >= $iLastY Then
            $iStall += 1
            If $iStall >= 2 Then ExitLoop
        Else
            $iStall = 0
        EndIf
        $iLastY = $g_iPlayerY
    Next
EndFunc

Func PatrolStep()
    If $g_iPatrolSteps >= 12 Then
        $g_iPatrolSteps = 0
        $g_iPatrolDir *= -1
    EndIf
    $g_iPatrolSteps += 1

    ; Do not walk into a wall the stuck handler just found.
    If IsDirBlocked($g_iPatrolDir) Then $g_iPatrolDir = -$g_iPatrolDir
    ; Nor walk into the map edge: flip before the character is pinned there.
    If $g_iPlayerX >= 0 Then
        If ($g_iPatrolDir > 0 And $g_iPlayerX > $g_iMmW - 20) Or ($g_iPatrolDir < 0 And $g_iPlayerX < 20) Then
            $g_iPatrolDir = -$g_iPatrolDir
        EndIf
        ; Nor step onto a portal marker.
        If PortalNear($g_iPlayerX + $g_iPatrolDir * 12, $g_iPlayerY, 6) Then $g_iPatrolDir = -$g_iPatrolDir
    EndIf

    LogAct("sweep", StringFormat("dir=%d hp=%d mobs=%d screen=%d", $g_iPatrolDir, $g_iHp, $g_iMobCount, $g_iMobScreenCount))
    If MS_Rand(1, 100) <= 18 Then MS_Tap($g_sKeyJump, 90)

    ; Walk with a running jump: Maple Island platforms are connected by small
    ; steps, and a step up is only reachable if the character jumps while moving.
    $g_iMoveDir = $g_iPatrolDir
    $g_tMoveKey = TimerInit()
    MS_KeyDown(($g_iPatrolDir < 0 ? $g_sKeyLeft : $g_sKeyRight))
    Sleep(MS_Rand(120, 220))
    If MS_Rand(1, 100) <= 55 Then MS_Tap($g_sKeyJump, 110)
    Sleep(MS_Rand(250, 430))
    MS_KeyUp(($g_iPatrolDir < 0 ? $g_sKeyLeft : $g_sKeyRight))
    $g_tMoveCmd = TimerInit()

    ; No blind swings: the light-blob detector finds a sitting monster, so a
    ; swing at empty air just looks broken. Contact damage still triggers an
    ; immediate hit-back.
EndFunc

; -------------------------------------------------------------------------------------
; Housekeeping
; -------------------------------------------------------------------------------------
Func TrackMovement()
    ; Stuck detection only makes sense while a movement key is actually being held.
    ; Resting or standing and swinging does not move the minimap dot either, and
    ; treating that as "stuck" made the bot rope/jump in the middle of a fight.
    If TimerDiff($g_tMoveKey) > 2200 Then
        $g_tPlayerMove = TimerInit()
        Return
    EndIf

    Local $bMoved = False
    If $g_iPlayerX >= 0 And Abs($g_iPlayerX - $g_iLastPlayerX) >= 1 Then $bMoved = True
    If $g_iPlayerY >= 0 And $g_iLastPlayerY >= 0 And Abs($g_iPlayerY - $g_iLastPlayerY) >= 1 Then $bMoved = True
    If $g_iPlayerX >= 0 Then $g_iLastPlayerX = $g_iPlayerX
    If $g_iPlayerY >= 0 Then $g_iLastPlayerY = $g_iPlayerY

    If $bMoved Then
        $g_tPlayerMove = TimerInit()
        $g_iStuckCount = 0
        Return
    EndIf
    If TimerDiff($g_tMoveCmd) > 3000 Then
        $g_tPlayerMove = TimerInit()
        Return
    EndIf
    If TimerDiff($g_tPlayerMove) < 4000 Then Return

    ; Stuck against a wall / ledge: remember that side, try a rope, then a hop.
    $g_iStuckCount += 1
    BlockDir($g_iMoveDir)
    $g_iPathLen = 0                       ; force a fresh A* next tick
    MS_Log("stuck #" & $g_iStuckCount & " heading " & ($g_iMoveDir < 0 ? "left" : "right") & " - rope/jump")
    MS_ReleaseAll()
    ; If there is a rope/ladder here, grab it and climb. Holding a direction after
    ; the Up tap used to step straight back off, leaving the character bouncing on
    ; the rope for the rest of the run ("climbed the rope and got stuck").
    ; Do not press Up while standing on a portal: Up is the portal key too, and
    ; that is one way the bot kept leaving the map.
    If $g_iPlayerX < 0 Or Not PortalNear($g_iPlayerX, $g_iPlayerY, 5) Then
        Local $iYBefore = $g_iPlayerY
        MS_Tap($g_sKeyUp, 500)
        Sleep(280)
        MS_ReadMinimap()
        If $g_iPlayerY >= 0 And $iYBefore >= 0 And $g_iPlayerY < $iYBefore - 1 Then
            MS_Log("stuck: grabbed a rope - climbing")
            $g_bOnRope = True
            ClimbRope()
            $g_bOnRope = False
            $g_iStuckCount = 0
            $g_tPlayerMove = TimerInit()
            $g_tMoveCmd = TimerInit()
            Return
        EndIf
    EndIf

    MS_Hold(($g_iMoveDir < 0 ? $g_sKeyLeft : $g_sKeyRight), 220)
    MS_Tap($g_sKeyJump, 160)                    ; hop onto a ledge
    ; Back off the other way immediately. Waiting for every third attempt is how
    ; the bot spent a minute walking into the same wall.
    $g_iPatrolDir = -$g_iMoveDir
    $g_tPatrolOnly = 0
    MS_Hold(($g_iMoveDir < 0 ? $g_sKeyRight : $g_sKeyLeft), MS_Rand(600, 950))
    MS_Tap($g_sKeyJump, 120)
    $g_iStuckCount = 0
    $g_tPlayerMove = TimerInit()
EndFunc

Func Housekeeping()
    If $g_bSafeMode Then Return

    If TimerDiff($g_tLastPickup) > MS_Rand(2400, 3400) Then
        $g_tLastPickup = TimerInit()
        MS_Tap($g_sKeyPickup, 90)
    EndIf

    If TimerDiff($g_tLastTalk) > MS_Rand(9000, 14000) Then
        $g_tLastTalk = TimerInit()
        MS_Tap($g_sKeyInteract, 120)
    EndIf

    If TimerDiff($g_tLastIdle) > MS_Rand(70000, 160000) Then
        $g_tLastIdle = TimerInit()
        MS_ReleaseAll()
        Sleep(MS_Rand(1200, 4000))
    EndIf

    If TimerDiff($g_tExpGain) > 160000 Then
        $g_tExpGain = TimerInit()
        MS_Log("no EXP for 160s - sweeping dialogs and patrolling")
        For $i = 1 To 4
            MS_Tap($g_sKeyInteract, 400)
        Next
        $g_iPatrolDir *= -1
        MS_Hold(($g_iPatrolDir < 0 ? $g_sKeyLeft : $g_sKeyRight), MS_Rand(900, 1500))
    EndIf
EndFunc

Func Revive()
    If TimerDiff($g_tRevive) < 2500 Then Return
    $g_tRevive = TimerInit()
    If Not $g_bDead Then
        $g_bDead = True
        $g_sHint = "DEAD"
        MS_ReleaseAll()
        MS_Log("HP is 0% - trying to revive")
    EndIf
    MS_Tap($g_sKeyInteract, 700)
    ; The revive button is not in the middle of the dialog on this client: the
    ; "You have died." panel sits right of centre and its orange button is at
    ; ~88%/75% of the client (measured on a 1920x1080 client; 1244..1450 x
    ; 592..698 in the 1536x864 capture). Clicking the centre did nothing.
    Local $iRx = Int($g_iWinW * $g_iReviveX / 100)
    Local $iRy = Int($g_iWinH * $g_iReviveY / 100)
    MS_ClickClient($iRx, $iRy)
    Sleep(900)
    MS_ClickClient($iRx, $iRy)
    Sleep(700)
    MS_ClickClient(Int($g_iWinW / 2), Int($g_iWinH * 0.60))
    Sleep(2400)
    MS_ReadVitals()
    If $g_iHp > 0 Then
        $g_bDead = False
        MS_Log("revived")
    EndIf
EndFunc

Func CheckUiTemplates()
    Local $aHit = MS_FindOnScreen($g_sOkTemplate)
    If Not @error And IsArray($aHit) Then
        MS_Log("OK button found - clicking")
        MS_ClickClient($aHit[0], $aHit[1])
        Sleep(350)
    EndIf
    If $g_bDead Then
        Local $aRev = MS_FindOnScreen($g_sReviveTemplate)
        If Not @error And IsArray($aRev) Then
            MS_Log("revive button found - clicking")
            MS_ClickClient($aRev[0], $aRev[1])
            Sleep(500)
        EndIf
    EndIf
EndFunc

Main()
