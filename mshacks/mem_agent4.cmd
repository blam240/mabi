@echo off
rem Hidden elevated queue runner, take 3: own queue (queue4.txt) and log (agent4.out),
rem unique temp file per command.
setlocal
net session >nul 2>&1
if errorlevel 1 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs -WindowStyle Hidden"
    exit /b 0
)
powershell -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "%~dp0mem_agent4.ps1"
exit /b 0
