@echo off
rem One-click: restart Cheat Engine elevated with the mshacks autorun scan.
rem Kills any running CE, installs ce_scan.lua into its autorun folder, relaunches.
setlocal
net session >nul 2>&1
if errorlevel 1 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b 0
)

taskkill /IM cheatengine-x86_64.exe /F >nul 2>&1
taskkill /IM cheatengine-x86_64-SSE4-AVX2.exe /F >nul 2>&1
taskkill /IM "Cheat Engine.exe" /F >nul 2>&1
ping -n 2 127.0.0.1 >nul

copy /Y "C:\Users\Vung\AppData\Local\MSHack\mem\ce_scan.lua" "C:\Program Files\Cheat Engine 7.3\autorun\zz_mshacks_scan.lua" >nul
if errorlevel 1 (
    echo [ce_restart] could not install the autorun script
    pause
    exit /b 1
)

start "" "C:\Program Files\Cheat Engine 7.3\cheatengine-x86_64.exe"
exit /b 0
