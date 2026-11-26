@echo off
rem Elevated memory-agent. Double-click once, approve UAC, leave the window open
rem (minimise it). It polls mem\queue.txt, runs every line as a MemoryProbe command,
rem and appends the output to mem\agent.out. Close the window when finished.
setlocal enabledelayedexpansion
set "MEMDIR=C:\Users\Vung\AppData\Local\MSHack\mem"
set "Q=%MEMDIR%\queue.txt"
set "OUT=%MEMDIR%\agent.out"
if not exist "%MEMDIR%" mkdir "%MEMDIR%"

net session >nul 2>&1
if errorlevel 1 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b 0
)

title MSHack memory agent - leave this window open
echo agent started %DATE% %TIME%> "%OUT%"
:loop
if exist "%Q%" (
    echo ===== %DATE% %TIME% queue ===== >> "%OUT%"
    for /f "usebackq delims=" %%L in ("%Q%") do (
        echo --- %%L >> "%OUT%"
        "%~dp0tools\MemoryProbe.exe" %%L >> "%OUT%" 2>&1
        echo --- end %%L >> "%OUT%"
    )
    del "%Q%" >nul 2>&1
)
ping -n 2 127.0.0.1 >nul
goto loop
