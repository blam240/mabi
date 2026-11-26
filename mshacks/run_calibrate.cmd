@echo off
setlocal
rem Live calibration overlay. Keep the game window in front while using it.
set "AUTOIT=C:\Program Files (x86)\AutoIt3\AutoIt3.exe"

if exist "%~dp0dist\mshacks-calibrate.exe" goto runexe
if not exist "%AUTOIT%" goto noautoit
start "" "%AUTOIT%" "%~dp0tools\Calibrate.au3"
exit /b 0

:runexe
start "" "%~dp0dist\mshacks-calibrate.exe"
exit /b 0

:noautoit
echo AutoIt3 not found.
pause
exit /b 1
