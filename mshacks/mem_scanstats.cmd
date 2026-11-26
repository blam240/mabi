@echo off
rem One-click player-stat scan. Double-click this file, approve the UAC prompt,
rem and the console stays open with the result. Everything is also written to
rem the absolute log path below.
setlocal
set "MEMDIR=C:\Users\Vung\AppData\Local\MSHack\mem"
set "LOG=%MEMDIR%\probe.log"
if not exist "%MEMDIR%" mkdir "%MEMDIR%"

net session >nul 2>&1
if errorlevel 1 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b 0
)

echo ===== %DATE% %TIME% scanpair ===== >> "%LOG%"
"%~dp0tools\MemoryProbe.exe" scanpair MapleStory.exe 130 65 200 >> "%LOG%" 2>&1
echo.
echo ------------------ RESULT ------------------
type "%LOG%"
echo -------------------------------------------
echo.
echo Log file: %LOG%
echo.
pause
