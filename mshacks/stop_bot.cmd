@echo off
setlocal
rem Emergency stop: kills the bot if it is running and releases stuck keys.
echo Stopping mshacks-tutorialbot...
taskkill /IM mshacks-tutorialbot.exe /F >nul 2>&1
taskkill /IM AutoIt3.exe /F >nul 2>&1
taskkill /IM AutoIt3_x64.exe /F >nul 2>&1
echo done.
timeout /t 1 >nul
