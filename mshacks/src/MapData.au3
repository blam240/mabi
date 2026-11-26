; =====================================================================================
;  MapData.au3 - map graph + monster sprites from maplestory.io (GMS v83 data)
;
;  For a given map id this module downloads:
;    * vrBounds, footholds and ladder/rope positions  -> navigation graph
;    * monster ids that spawn on the map              -> sprite templates
;  and caches everything under %LOCALAPPDATA%\MSHack\maps\<id>\.
;
;  A* runs over sampled foothold points plus rope links, so the bot can walk a real
;  path instead of pushing into walls.
; =====================================================================================
#include-once
#include <File.au3>
#include <GDIPlus.au3>
#include <String.au3>

Global $g_sMapDir = ""
Global $g_iMapId = 0
Global Const $MD_API = "https://maplestory.io/api/GMS/83"

; Map bounds (world coordinates)
Global $g_iMapX0 = 0, $g_iMapY0 = 0, $g_iMapW = 0, $g_iMapH = 0

; Graph
Global Const $MD_MAXNODES = 3000
Global $g_aNodeX[$MD_MAXNODES], $g_aNodeY[$MD_MAXNODES]
Global $g_aAdjN[$MD_MAXNODES][4], $g_aAdjC[$MD_MAXNODES][4]
Global $g_iNodeCount = 0
Global $g_bGraphOk = False

; Ropes / mob ids
Global $g_aRopeX[64], $g_aRopeY1[64], $g_aRopeY2[64], $g_iRopeCount = 0
Global $g_aMobId[32], $g_iMobIdCount = 0
Global $g_aSpawnX[64], $g_aSpawnY[64], $g_iSpawnCount = 0

; Sprites (pipe separated paths)
Global $g_sMapSprites = ""

; -------------------------------------------------------------------------------------
Func MD_Init($sDataDir)
    $g_sMapDir = $sDataDir & "\maps"
    If Not FileExists($g_sMapDir) Then DirCreate($g_sMapDir)
EndFunc

; Downloads and parses a map. Returns the number of nodes, or -1 on failure.
Func MD_Load($iMapId, $bAllowDownload = True)
    $g_sMapSprites = ""
    $g_iNodeCount = 0
    $g_iRopeCount = 0
    $g_iMobIdCount = 0
    $g_bGraphOk = False
    $g_iMapId = $iMapId
    If $iMapId <= 0 Then Return SetError(1, 0, -1)

    Local $sDir = $g_sMapDir & "\" & $iMapId
    If Not FileExists($sDir) Then DirCreate($sDir)
    Local $sJson = $sDir & "\map.json"
    Local $sIni = $sDir & "\map.ini"

    If Not FileExists($sIni) Then
        If Not $bAllowDownload Then Return SetError(2, 0, -1)
        If Not MD_Download($MD_API & "/map/" & $iMapId, $sJson) Then Return SetError(3, 0, -1)
        If Not MD_ParseJson($sJson, $sIni) Then Return SetError(4, 0, -1)
    EndIf

    Local $iNodes = MD_LoadIni($sIni)
    If $iNodes < 2 Then Return SetError(5, 0, -1)

    MD_LoadSpawns($sJson)
    MD_BuildGraph()
    MD_AddJumpEdges()
    $g_bGraphOk = ($g_iNodeCount >= 2)
    Return $g_iNodeCount
EndFunc

; -------------------------------------------------------------------------------------
Func MD_Download($sUrl, $sFile, $iTimeoutMs = 15000)
    Local $hDownload = InetGet($sUrl, $sFile, 1, 1) ; background, ignore cache
    If @error Or $hDownload = 0 Then Return False
    Local $iWait = 0
    While Not InetGetInfo($hDownload, 2) And $iWait < $iTimeoutMs
        Sleep(100)
        $iWait += 100
    WEnd
    Local $iSize = InetGetInfo($hDownload, 0)
    Local $bOk = InetGetInfo($hDownload, 3)
    InetClose($hDownload)
    If Not $bOk Or $iSize < 200 Then
        FileDelete($sFile)
        Return False
    EndIf
    Return True
EndFunc

; -------------------------------------------------------------------------------------
; Map name -> map id lookup (the api returns the whole list, so cache it once
; as a TSV: name <TAB> street <TAB> id).
; -------------------------------------------------------------------------------------
Func MD_EnsureMapList()
    Local $sList = $g_sMapDir & "\maplist.tsv"
    If FileExists($sList) And FileGetSize($sList) > 20000 Then Return True

    Local $sJson = $g_sMapDir & "\maplist.json"
    If Not FileExists($sJson) Or FileGetSize($sJson) < 20000 Then
        If Not MD_Download($MD_API & "/map", $sJson, 45000) Then Return False
    EndIf

    Local $s = FileRead($sJson)
    If StringLen($s) < 20000 Then Return False

    Local $a = StringRegExp($s, '"name":\s*"([^"]*)",\s*"streetName":\s*"([^"]*)",\s*"id":\s*(\d+)', 3)
    Local $h = FileOpen($sList, 2)
    If $h = -1 Then Return False
    For $i = 0 To UBound($a) - 1 Step 3
        FileWriteLine($h, $a[$i] & @TAB & $a[$i + 1] & @TAB & $a[$i + 2])
    Next
    FileClose($h)
    FileDelete($sJson)
    Return True
EndFunc

; Finds a map id by name. Returns -1 when nothing plausible matches.
; $sStreet (optional) disambiguates maps with the same name.
Func MD_FindMapId($sName, $sStreet = "")
    If $sName = "" Then Return -1
    If Not MD_EnsureMapList() Then Return -1

    Local $q = MD_Norm($sName)
    Local $qs = MD_Norm($sStreet)
    Local $h = FileOpen($g_sMapDir & "\maplist.tsv", 0)
    If $h = -1 Then Return -1

    Local $iExact = -1, $iExactStreet = -1, $iPartial = -1
    While True
        Local $line = FileReadLine($h)
        If @error Then ExitLoop
        Local $p = StringSplit($line, @TAB, 2)
        If UBound($p) < 3 Then ContinueLoop
        Local $n = MD_Norm($p[0])
        Local $st = MD_Norm($p[1])
        Local $id = Int($p[2])
        If $n = $q Then
            If $iExact < 0 Then $iExact = $id
            If $qs <> "" And $st = $qs Then
                $iExactStreet = $id
                ExitLoop
            EndIf
        ElseIf $iPartial < 0 And $q <> "" And (StringInStr($n, $q) Or StringInStr($q, $n)) Then
            If StringLen($n) >= 4 Then $iPartial = $id
        EndIf
    WEnd
    FileClose($h)

    If $iExactStreet > 0 Then Return $iExactStreet
    If $iExact > 0 Then Return $iExact
    Return $iPartial
EndFunc

Func MD_Norm($s)
    $s = StringLower($s)
    $s = StringRegExpReplace($s, "[^a-z0-9 ]", "")
    $s = StringStripWS($s, 7)
    Return $s
EndFunc

; Returns the Maple Island maps (Maple Road / Rainbow Street) as [name, street, id].
Func MD_IslandMaps()
    Local $aOut[0][3]
    If Not MD_EnsureMapList() Then Return $aOut

    Local $aRows[256][3], $iN = 0
    Local $h = FileOpen($g_sMapDir & "\maplist.tsv", 0)
    If $h = -1 Then Return $aOut
    While True
        Local $line = FileReadLine($h)
        If @error Then ExitLoop
        Local $p = StringSplit($line, @TAB, 2)
        If UBound($p) < 3 Then ContinueLoop
        If $p[1] <> "Maple Road" And $p[1] <> "Rainbow Street" Then ContinueLoop
        If $iN >= 256 Then ExitLoop
        $aRows[$iN][0] = $p[0]
        $aRows[$iN][1] = $p[1]
        $aRows[$iN][2] = Int($p[2])
        $iN += 1
    WEnd
    FileClose($h)

    Local $aRes[$iN][3]
    For $i = 0 To $iN - 1
        $aRes[$i][0] = $aRows[$i][0]
        $aRes[$i][1] = $aRows[$i][1]
        $aRes[$i][2] = $aRows[$i][2]
    Next
    Return $aRes
EndFunc

; -------------------------------------------------------------------------------------
; Minimal JSON extraction: the fields we need are flat and predictable.
; -------------------------------------------------------------------------------------
Func MD_ParseJson($sJsonFile, $sIniFile)
    Local $s = FileRead($sJsonFile)
    If StringLen($s) < 500 Then Return False

    ; vrBounds
    Local $a = StringRegExp($s, '"vrBounds":\s*\{\s*"x":\s*(-?\d+),\s*"y":\s*(-?\d+),\s*"width":\s*(\d+),\s*"height":\s*(\d+)', 1)
    If UBound($a) = 4 Then
        $g_iMapX0 = Int($a[0])
        $g_iMapY0 = Int($a[1])
        $g_iMapW = Int($a[2])
        $g_iMapH = Int($a[3])
    Else
        ; fall back to a generous default so navigation still has a frame
        $g_iMapX0 = 0
        $g_iMapY0 = 0
        $g_iMapW = 2000
        $g_iMapH = 1000
    EndIf

    Local $sBuf = "[map]" & @CRLF & "id=" & $g_iMapId & @CRLF & "x=" & $g_iMapX0 & @CRLF & _
            "y=" & $g_iMapY0 & @CRLF & "w=" & $g_iMapW & @CRLF & "h=" & $g_iMapH & @CRLF & @CRLF & "[foothold]" & @CRLF

    ; footholds: x1,x2,y1,y2 (duplicates from npc blocks are harmless)
    Local $aF = StringRegExp($s, '"x1":\s*(-?\d+),\s*"x2":\s*(-?\d+),\s*"y1":\s*(-?\d+),\s*"y2":\s*(-?\d+)', 3)
    Local $iF = 0
    For $i = 0 To UBound($aF) - 1 Step 4
        If Abs(Int($aF[$i + 2]) - Int($aF[$i + 3])) > 120 Then ContinueLoop ; vertical piece, not walkable
        $sBuf &= $iF & "=" & $aF[$i] & "," & $aF[$i + 1] & "," & $aF[$i + 2] & "," & $aF[$i + 3] & @CRLF
        $iF += 1
        If $iF >= 900 Then ExitLoop
    Next

    ; ladder ropes
    $sBuf &= @CRLF & "[rope]" & @CRLF
    Local $aR = StringRegExp($s, '"x":\s*(-?\d+),\s*"y1":\s*(-?\d+),\s*"y2":\s*(-?\d+),\s*"isLadder":\s*(true|false)', 3)
    Local $iR = 0
    For $i = 0 To UBound($aR) - 1 Step 4
        $sBuf &= $iR & "=" & $aR[$i] & "," & $aR[$i + 1] & "," & $aR[$i + 2] & "," & ($aR[$i + 3] = "true" ? 1 : 0) & @CRLF
        $iR += 1
        If $iR >= 40 Then ExitLoop
    Next

    ; monster ids: spawn objects look like {"x":n,"y":n,...,"id":<mobid>,"footholdId":n}
    $sBuf &= @CRLF & "[mob]" & @CRLF
    Local $aM = StringRegExp($s, '"id":\s*(\d+),\s*"footholdId":', 3)
    Local $sSeen = "|"
    Local $iM = 0
    For $i = 0 To UBound($aM) - 1
        If StringLen($aM[$i]) < 6 Then ContinueLoop ; npc ids are 4-5 digits
        If StringInStr($sSeen, "|" & $aM[$i] & "|") Then ContinueLoop
        $sSeen &= $aM[$i] & "|"
        $sBuf &= $iM & "=" & $aM[$i] & @CRLF
        $iM += 1
        If $iM >= 12 Then ExitLoop
    Next

    Local $h = FileOpen($sIniFile, 2)
    If $h = -1 Then Return False
    FileWrite($h, $sBuf)
    FileClose($h)
    Return True
EndFunc

; Monster spawn points from the map json (approximate hunt list).
Func MD_LoadSpawns($sJson)
    $g_iSpawnCount = 0
    If Not FileExists($sJson) Then Return 0
    Local $s = FileRead($sJson)
    If StringLen($s) < 200 Then Return 0
    ; The stored map json is pretty-printed ("x": 1319, "y": -85), not minified,
    ; so allow whitespace between the keys. Anchoring on walkAreaX1 keeps portals
    ; and NPCs (which also carry x/y) out of the spawn list.
    Local $a = StringRegExp($s, '"x"\s*:\s*(-?\d+)\s*,\s*"y"\s*:\s*(-?\d+)\s*,\s*"walkAreaX1"', 3)
    If @error Then Return 0
    For $i = 0 To UBound($a) - 1 Step 2
        If $g_iSpawnCount >= UBound($g_aSpawnX) Then ExitLoop
        $g_aSpawnX[$g_iSpawnCount] = Int($a[$i])
        $g_aSpawnY[$g_iSpawnCount] = Int($a[$i + 1])
        $g_iSpawnCount += 1
    Next
    Return $g_iSpawnCount
EndFunc

; -------------------------------------------------------------------------------------
Func MD_LoadIni($sIni)
    $g_iMapX0 = Int(IniRead($sIni, "map", "x", 0))
    $g_iMapY0 = Int(IniRead($sIni, "map", "y", 0))
    $g_iMapW = Int(IniRead($sIni, "map", "w", 2000))
    $g_iMapH = Int(IniRead($sIni, "map", "h", 1000))

    $g_iNodeCount = 0
    Local $iN = 0
    While True
        Local $v = IniRead($sIni, "foothold", $iN, "")
        If $v = "" Then ExitLoop
        Local $p = StringSplit($v, ",", 2)
        If UBound($p) = 4 Then
            MD_AddFoothold(Int($p[0]), Int($p[1]), Int($p[2]), Int($p[3]))
        EndIf
        $iN += 1
        If $iN > 900 Then ExitLoop
    WEnd

    $g_iRopeCount = 0
    Local $iR = 0
    While True
        Local $vr = IniRead($sIni, "rope", $iR, "")
        If $vr = "" Then ExitLoop
        Local $pr = StringSplit($vr, ",", 2)
        If UBound($pr) = 4 And $g_iRopeCount < UBound($g_aRopeX) Then
            $g_aRopeX[$g_iRopeCount] = Int($pr[0])
            $g_aRopeY1[$g_iRopeCount] = Int($pr[1])
            $g_aRopeY2[$g_iRopeCount] = Int($pr[2])
            $g_iRopeCount += 1
        EndIf
        $iR += 1
        If $iR > 40 Then ExitLoop
    WEnd

    $g_iMobIdCount = 0
    Local $iM = 0
    While True
        Local $vm = IniRead($sIni, "mob", $iM, "")
        If $vm = "" Then ExitLoop
        If $g_iMobIdCount < UBound($g_aMobId) Then
            $g_aMobId[$g_iMobIdCount] = Int($vm)
            $g_iMobIdCount += 1
        EndIf
        $iM += 1
        If $iM > 12 Then ExitLoop
    WEnd

    Return $g_iNodeCount
EndFunc

; Samples a foothold segment into nodes (step ~40 world px).
Func MD_AddFoothold($x1, $x2, $y1, $y2)
    Local $iLen = Abs($x2 - $x1)
    If $iLen < 8 Then Return
    Local $iSteps = Int($iLen / 40)
    If $iSteps < 1 Then $iSteps = 1
    If $iSteps > 60 Then $iSteps = 60

    Local $iStart = $g_iNodeCount
    For $j = 0 To $iSteps
        If $g_iNodeCount >= $MD_MAXNODES Then Return
        Local $t = $j / $iSteps
        $g_aNodeX[$g_iNodeCount] = Round($x1 + ($x2 - $x1) * $t)
        $g_aNodeY[$g_iNodeCount] = Round($y1 + ($y2 - $y1) * $t)
        For $k = 0 To 3
            $g_aAdjN[$g_iNodeCount][$k] = -1
            $g_aAdjC[$g_iNodeCount][$k] = 0
        Next
        If $j > 0 Then MD_Link($g_iNodeCount - 1, $g_iNodeCount, 40)
        $g_iNodeCount += 1
    Next
    Return $iStart
EndFunc

Func MD_Link($a, $b, $iCost)
    If $a < 0 Or $b < 0 Or $a >= $g_iNodeCount Or $b >= $g_iNodeCount Then Return
    For $k = 0 To 3
        If $g_aAdjN[$a][$k] = -1 Then
            $g_aAdjN[$a][$k] = $b
            $g_aAdjC[$a][$k] = $iCost
            ExitLoop
        EndIf
    Next
    For $k = 0 To 3
        If $g_aAdjN[$b][$k] = -1 Then
            $g_aAdjN[$b][$k] = $a
            $g_aAdjC[$b][$k] = $iCost
            ExitLoop
        EndIf
    Next
EndFunc

Func MD_NearestNode($x, $y)
    Local $iBest = -1, $iBestD = 1.0e9
    For $i = 0 To $g_iNodeCount - 1
        Local $dx = $g_aNodeX[$i] - $x
        Local $dy = $g_aNodeY[$i] - $y
        Local $d = Sqrt($dx * $dx + $dy * $dy)
        If $d < $iBestD Then
            $iBestD = $d
            $iBest = $i
        EndIf
    Next
    Return $iBest
EndFunc

Func MD_NearestNodeAt($x, $y, $iMaxD)
    Local $i = MD_NearestNode($x, $y)
    If $i < 0 Then Return -1
    If Abs($g_aNodeX[$i] - $x) > $iMaxD Then Return -1
    If Abs($g_aNodeY[$i] - $y) > $iMaxD Then Return -1
    Return $i
EndFunc

; Connects rope ends to the closest foothold nodes.
Func MD_BuildGraph()
    For $r = 0 To $g_iRopeCount - 1
        Local $iTop = MD_NearestNodeAt($g_aRopeX[$r], $g_aRopeY1[$r], 90)
        Local $iBot = MD_NearestNodeAt($g_aRopeX[$r], $g_aRopeY2[$r], 90)
        If $iTop >= 0 And $iBot >= 0 And $iTop <> $iBot Then
            Local $iCost = Abs($g_aNodeY[$iTop] - $g_aNodeY[$iBot]) * 2
            If $iCost < 40 Then $iCost = 40
            MD_Link($iTop, $iBot, $iCost)
        EndIf
    Next
EndFunc

; Platforms without ropes are still reachable by jumping; link nearby nodes so A*
; can cross them. Kept deliberately tight (140x220) to avoid impossible shortcuts.
Func MD_AddJumpEdges()
    Local $n = $g_iNodeCount
    If $n < 2 Or $n > 900 Then Return
    For $i = 0 To $n - 1
        Local $iAdded = 0
        For $j = $i + 1 To $n - 1
            If MD_IsLinked($i, $j) Then ContinueLoop
            Local $dx = Abs($g_aNodeX[$j] - $g_aNodeX[$i])
            Local $dy = Abs($g_aNodeY[$j] - $g_aNodeY[$i])
            If $dx > 140 Or $dy > 220 Then ContinueLoop
            If ($dx + $dy) < 24 Then ContinueLoop
            If Not MD_HasSlot($i) Then ExitLoop
            If Not MD_HasSlot($j) Then ContinueLoop
            MD_Link($i, $j, Round(Sqrt($dx * $dx + $dy * $dy) * 1.6))
            $iAdded += 1
            If $iAdded >= 2 Then ExitLoop
        Next
    Next
EndFunc

Func MD_IsLinked($a, $b)
    For $k = 0 To 3
        If $g_aAdjN[$a][$k] = $b Then Return True
    Next
    Return False
EndFunc

Func MD_HasSlot($a)
    For $k = 0 To 3
        If $g_aAdjN[$a][$k] = -1 Then Return True
    Next
    Return False
EndFunc

; -------------------------------------------------------------------------------------
; Minimap <-> world conversion
; -------------------------------------------------------------------------------------
Func MD_WorldFromMini($mx, $my, $iMmW, $iMmH)
    If $g_iMapW <= 0 Or $g_iMapH <= 0 Or $iMmW <= 1 Or $iMmH <= 1 Then Return SetError(1, 0, 0)
    Local $a[2]
    $a[0] = $g_iMapX0 + ($mx / ($iMmW - 1)) * $g_iMapW
    $a[1] = $g_iMapY0 + ($my / ($iMmH - 1)) * $g_iMapH
    Return $a
EndFunc

Func MD_MiniFromWorld($x, $y, $iMmW, $iMmH)
    If $g_iMapW <= 0 Or $g_iMapH <= 0 Then Return SetError(1, 0, 0)
    Local $a[2]
    $a[0] = ($x - $g_iMapX0) / $g_iMapW * ($iMmW - 1)
    $a[1] = ($y - $g_iMapY0) / $g_iMapH * ($iMmH - 1)
    Return $a
EndFunc

; -------------------------------------------------------------------------------------
; A* over the node graph. Returns an array of node indices (path), or empty.
; -------------------------------------------------------------------------------------
Func MD_Path($iFrom, $iTo)
    If $iFrom < 0 Or $iTo < 0 Or $g_iNodeCount < 2 Then Return SetError(1, 0, 0)
    If $iFrom = $iTo Then
        Local $a0[1] = [$iFrom]
        Return $a0
    EndIf

    Local $n = $g_iNodeCount
    Local $g[$n], $f[$n], $from[$n], $closed[$n], $open[$n]
    For $i = 0 To $n - 1
        $g[$i] = 1.0e9
        $f[$i] = 1.0e9
        $from[$i] = -1
        $closed[$i] = False
        $open[$i] = False
    Next
    $g[$iFrom] = 0
    $f[$iFrom] = MD_Heur($iFrom, $iTo)
    $open[$iFrom] = True

    Local $iIter = 0
    While $iIter < 4000
        $iIter += 1
        ; pick the open node with the smallest f
        Local $iCur = -1, $iBest = 1.0e9
        For $i = 0 To $n - 1
            If $open[$i] And $f[$i] < $iBest Then
                $iBest = $f[$i]
                $iCur = $i
            EndIf
        Next
        If $iCur < 0 Then ExitLoop
        If $iCur = $iTo Then
            ; reconstruct
            Local $aTmp[256], $c = 0
            Local $p = $iTo
            While $p >= 0 And $c < 256
                $aTmp[$c] = $p
                $c += 1
                $p = $from[$p]
            WEnd
            Local $aOut[$c]
            For $k = 0 To $c - 1
                $aOut[$k] = $aTmp[$c - 1 - $k]
            Next
            Return $aOut
        EndIf
        $open[$iCur] = False
        $closed[$iCur] = True

        For $k = 0 To 3
            Local $nb = $g_aAdjN[$iCur][$k]
            If $nb < 0 Or $closed[$nb] Then ContinueLoop
            Local $tent = $g[$iCur] + $g_aAdjC[$iCur][$k]
            If $tent < $g[$nb] Then
                $from[$nb] = $iCur
                $g[$nb] = $tent
                $f[$nb] = $tent + MD_Heur($nb, $iTo)
                $open[$nb] = True
            EndIf
        Next
    WEnd
    Return SetError(2, 0, 0)
EndFunc

Func MD_Heur($a, $b)
    Local $dx = $g_aNodeX[$a] - $g_aNodeX[$b]
    Local $dy = $g_aNodeY[$a] - $g_aNodeY[$b]
    Return Sqrt($dx * $dx + $dy * $dy)
EndFunc

; Mirrors a sprite horizontally (the api ignores the flip parameter).
Func MD_MirrorSprite($sSrc, $sDst)
    If FileExists($sDst) Then Return True
    _GDIPlus_Startup()
    Local $hBmp = _GDIPlus_ImageLoadFromFile($sSrc)
    If Not $hBmp Then
        _GDIPlus_Shutdown()
        Return False
    EndIf
    _GDIPlus_ImageRotateFlip($hBmp, 1) ; RotateNoneFlipX
    Local $bOk = _GDIPlus_ImageSaveToFile($hBmp, $sDst)
    _GDIPlus_BitmapDispose($hBmp)
    _GDIPlus_Shutdown()
    Return $bOk
EndFunc

; Cuts a small fully-opaque square out of the sprite's alpha bounding box. The
; ImageSearch DLL cannot match a template with transparent pixels, so the opaque
; core is what actually gets searched (the shell/face of the monster).
Func MD_MakeOpaqueCore($sPng, $sOut)
    If FileExists($sOut) Then Return True
    _GDIPlus_Startup()
    Local $hBmp = _GDIPlus_ImageLoadFromFile($sPng)
    If Not $hBmp Then
        _GDIPlus_Shutdown()
        Return False
    EndIf
    Local $iW = _GDIPlus_ImageGetWidth($hBmp), $iH = _GDIPlus_ImageGetHeight($hBmp)
    Local $iMinX = $iW, $iMinY = $iH, $iMaxX = -1, $iMaxY = -1
    For $y = 0 To $iH - 1
        For $x = 0 To $iW - 1
            Local $c = _GDIPlus_BitmapGetPixel($hBmp, $x, $y)
            If BitAND(BitShift($c, 24), 0xFF) > 200 Then
                If $x < $iMinX Then $iMinX = $x
                If $x > $iMaxX Then $iMaxX = $x
                If $y < $iMinY Then $iMinY = $y
                If $y > $iMaxY Then $iMaxY = $y
            EndIf
        Next
    Next

    Local $bOk = False
    If $iMaxX > $iMinX And $iMaxY > $iMinY Then
        Local $iBestX = -1, $iBestY = -1, $iBestSize = 0
        For $iSize = 14 To 4 Step -1
            For $y = $iMinY To $iMaxY - $iSize + 1
                For $x = $iMinX To $iMaxX - $iSize + 1
                    Local $bSolid = True
                    For $yy = $y To $y + $iSize - 1
                        For $xx = $x To $x + $iSize - 1
                            Local $c = _GDIPlus_BitmapGetPixel($hBmp, $xx, $yy)
                            If BitAND(BitShift($c, 24), 0xFF) < 250 Then
                                $bSolid = False
                                ExitLoop 2
                            EndIf
                        Next
                    Next
                    If $bSolid Then
                        $iBestX = $x
                        $iBestY = $y
                        $iBestSize = $iSize
                        ExitLoop 3
                    EndIf
                Next
            Next
        Next

        If $iBestSize > 0 Then
            Local $hCrop = _GDIPlus_BitmapCloneArea($hBmp, $iBestX, $iBestY, $iBestSize, $iBestSize, $GDIP_PXF32ARGB)
            If $hCrop Then
                $bOk = _GDIPlus_ImageSaveToFile($hCrop, $sOut)
                _GDIPlus_BitmapDispose($hCrop)
            EndIf
        EndIf
    EndIf

    _GDIPlus_BitmapDispose($hBmp)
    _GDIPlus_Shutdown()
    Return $bOk
EndFunc
; Returns a pipe-separated list of PNG paths (empty on failure).
; -------------------------------------------------------------------------------------
Func MD_FetchSprites($sDataDir, $iMaxMobs = 4)
    $g_sMapSprites = ""
    If $g_iMobIdCount <= 0 Then Return ""
    Local $sRoot = $sDataDir & "\sprites"
    If Not FileExists($sRoot) Then DirCreate($sRoot)

    Local $iMobs = 0
    For $i = 0 To $g_iMobIdCount - 1
        If $iMobs >= $iMaxMobs Then ExitLoop
        Local $iId = $g_aMobId[$i]
        Local $sMobDir = $sRoot & "\" & $iId
        If Not FileExists($sMobDir) Then DirCreate($sMobDir)

        ; stand frame + two move frames; the flip is done locally because the
        ; api ignores ?flip=1 for these monsters
        Local $aActs[3][2] = [["stand", 0], ["move", 0], ["move", 2]]
        Local $bAny = False
        For $k = 0 To 2
            Local $sFile = $sMobDir & "\" & $aActs[$k][0] & "_" & $aActs[$k][1] & ".png"
            If Not FileExists($sFile) Or FileGetSize($sFile) < 120 Then
                Local $sUrl = $MD_API & "/mob/" & $iId & "/render/" & $aActs[$k][0] & "?frame=" & $aActs[$k][1]
                If Not MD_Download($sUrl, $sFile) Then ContinueLoop
            EndIf
            If FileGetSize($sFile) < 120 Then ContinueLoop

            Local $sFlip = StringReplace($sFile, ".png", "_f.png")
            MD_MirrorSprite($sFile, $sFlip)

            Local $aVariants[2] = [$sFile, $sFlip]
            For $v = 0 To 1
                If Not FileExists($aVariants[$v]) Then ContinueLoop
                Local $sCore = StringReplace($aVariants[$v], ".png", "_core.png")
                If MD_MakeOpaqueCore($aVariants[$v], $sCore) Then
                    $g_sMapSprites &= ($g_sMapSprites = "" ? "" : "|") & $sCore
                    $bAny = True
                EndIf
            Next
        Next
        If $bAny Then $iMobs += 1
    Next
    Return $g_sMapSprites
EndFunc
