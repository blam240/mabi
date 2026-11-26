@echo off
rem Non-interactive elevated runner for MemoryProbe.exe.
rem The client runs elevated, so the probe needs the same integrity level; this
rem re-launches itself with UAC once, then appends all output to mem\probe.log.
rem
rem   mem_run.cmd scanstr MapleStory.exe Pilgamesh
rem   mem_run.cmd dump    MapleStory.exe 1A2B3C40 400
rem   mem_run.cmd ptrs    MapleStory.exe 1A2B3C40 3
setlocal
set "MEMDIR=%LOCALAPPDATA%\MSHack\mem"
if not exist "%MEMDIR%" mkdir "%MEMDIR%"
set "LOG=%MEMDIR%\probe.log"

net session >nul 2>&1
if errorlevel 1 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -ArgumentList '%*' -Verb RunAs"
    exit /b 0
)

echo ===== %DATE% %TIME% : %* >> "%LOG%"
"%~dp0tools\MemoryProbe.exe" %* >> "%LOG%" 2>&1
echo exit=%ERRORLEVEL% >> "%LOG%"
exit /b 0
