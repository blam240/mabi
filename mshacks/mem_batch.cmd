@echo off
rem Runs a list of MemoryProbe command lines with one UAC prompt.
rem File format: one command line per line, process name first argument after the
rem command, e.g.   dump MapleStory.exe D39F92DB 800
setlocal
set "MEMDIR=%LOCALAPPDATA%\MSHack\mem"
if not exist "%MEMDIR%" mkdir "%MEMDIR%"
set "LOG=%MEMDIR%\probe.log"

net session >nul 2>&1
if errorlevel 1 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -ArgumentList '%~1' -Verb RunAs"
    exit /b 0
)

echo ===== %DATE% %TIME% batch %~nx1 >> "%LOG%"
for /f "usebackq delims=" %%L in ("%~1") do (
    echo --- %%L >> "%LOG%"
    "%~dp0tools\MemoryProbe.exe" %%L >> "%LOG%" 2>&1
)
echo DONE >> "%LOG%"
exit /b 0
