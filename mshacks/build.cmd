@echo off
setlocal
rem Builds dist\mshacks-tutorialbot.exe and dist\mshacks-calibrate.exe.
rem
rem Aut2Exe cannot overwrite an exe that is running, and it fails *silently* in
rem that case: the build used to print "done" while the old exe stayed on disk.
rem That is why runs kept using stale code. Delete the outputs first and refuse
rem to build while the bot is up.
set "AUT2EXE=C:\Program Files (x86)\AutoIt3\Aut2Exe\Aut2exe.exe"
set "AU3CHECK=C:\Program Files (x86)\AutoIt3\Au3Check.exe"

if not exist "%AUT2EXE%" goto no_autoit
if not exist "%~dp0dist" mkdir "%~dp0dist"

tasklist /FI "IMAGENAME eq mshacks-tutorialbot.exe" 2>nul | find /I "mshacks-tutorialbot.exe" >nul
if not errorlevel 1 (
    echo [build] the bot is running - close it before building
    exit /b 1
)

if exist "%~dp0dist\mshacks-tutorialbot.exe" del /f "%~dp0dist\mshacks-tutorialbot.exe" >nul 2>&1
if exist "%~dp0dist\mshacks-tutorialbot.exe" (
    echo [build] cannot replace dist\mshacks-tutorialbot.exe - it is running
    exit /b 1
)
if exist "%~dp0dist\mshacks-calibrate.exe" del /f "%~dp0dist\mshacks-calibrate.exe" >nul 2>&1
if exist "%~dp0dist\mshacks-calibrate.exe" (
    echo [build] cannot replace dist\mshacks-calibrate.exe - it is running
    exit /b 1
)

echo [build] checking syntax...
"%AU3CHECK%" -w 4 "%~dp0src\TutorialBot.au3"
if errorlevel 1 goto fail
"%AU3CHECK%" -w 4 "%~dp0tools\Calibrate.au3"
if errorlevel 1 goto fail

echo [build] compiling bot...
"%AUT2EXE%" /in "%~dp0src\TutorialBot.au3" /out "%~dp0dist\mshacks-tutorialbot.exe" /x86 /comp 4
if errorlevel 1 goto fail
if not exist "%~dp0dist\mshacks-tutorialbot.exe" goto fail

echo [build] compiling calibration tool...
"%AUT2EXE%" /in "%~dp0tools\Calibrate.au3" /out "%~dp0dist\mshacks-calibrate.exe" /x86 /comp 4
if errorlevel 1 goto fail
if not exist "%~dp0dist\mshacks-calibrate.exe" goto fail

echo [build] done:
echo         %~dp0dist\mshacks-tutorialbot.exe
echo         %~dp0dist\mshacks-calibrate.exe
exit /b 0

:no_autoit
echo [build] Aut2Exe not found: %AUT2EXE%
echo [build] Install AutoIt3 or edit this file.
exit /b 1

:fail
echo [build] failed
exit /b 1
