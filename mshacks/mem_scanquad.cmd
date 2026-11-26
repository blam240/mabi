@echo off
rem One-click: find [HP][MaxHP][MP][MaxMP] blocks and show context.
setlocal
set "MEMDIR=C:\Users\Vung\AppData\Local\MSHack\mem"
set "LOG=%MEMDIR%\quad.log"
if not exist "%MEMDIR%" mkdir "%MEMDIR%"

net session >nul 2>&1
if errorlevel 1 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b 0
)

echo ===== %DATE% %TIME% scanquad ===== > "%LOG%"
"%~dp0tools\MemoryProbe.exe" scanquad MapleStory.exe 130 65 >> "%LOG%" 2>&1
echo.
echo ------------------ RESULT ------------------
type "%LOG%"
echo -------------------------------------------
echo.
echo Log file: %LOG%
pause
