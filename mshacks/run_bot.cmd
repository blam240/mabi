@echo off
setlocal
rem Starts the tutorial island bot. Accept the UAC prompt: the game client runs
rem elevated and ignores input from a non-elevated process.
set "AUTOIT=C:\Program Files (x86)\AutoIt3\AutoIt3.exe"

if exist "%~dp0dist\mshacks-tutorialbot.exe" goto runexe
if not exist "%AUTOIT%" goto noautoit

start "" "%AUTOIT%" "%~dp0src\TutorialBot.au3"
exit /b 0

:runexe
start "" "%~dp0dist\mshacks-tutorialbot.exe"
exit /b 0

:noautoit
echo AutoIt3 not found. Run build.cmd on a machine with AutoIt3 installed.
pause
exit /b 1
