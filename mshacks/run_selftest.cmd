@echo off
setlocal
rem Vision self-test: logs the client rect, gauge readings, player dot and mob dots.
set "AUTOIT=C:\Program Files (x86)\AutoIt3\AutoIt3.exe"
if not exist "%AUTOIT%" goto noautoit
"%AUTOIT%" "%~dp0tools\SelfTest.au3"
echo.
echo Results are in the newest file in logs\
pause
exit /b 0

:noautoit
echo AutoIt3 not found.
pause
exit /b 1
