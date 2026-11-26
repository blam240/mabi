@echo off
rem  mem_probe.cmd - run the 64-bit memory probe elevated (the game client is
rem  elevated, so a non-elevated process cannot open it).
rem
rem    mem_probe.cmd modules MapleStory.exe
rem    mem_probe.cmd scan  MapleStory.exe int 122
rem    mem_probe.cmd next  MapleStory.exe int 130
rem    mem_probe.cmd read  MapleStory.exe base+1A2B3C,10,20
rem    mem_probe.cmd watch MapleStory.exe base+1A2B3C,10,20 "%LOCALAPPDATA%\MSHack\mem\player.txt" 200
setlocal
net session >nul 2>&1
if errorlevel 1 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -ArgumentList '%*' -Verb RunAs"
    exit /b 0
)
"%~dp0tools\MemoryProbe.exe" %*
echo.
pause
