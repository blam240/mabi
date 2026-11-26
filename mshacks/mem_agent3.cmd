@echo off
rem Starts the take-2 hidden elevated queue runner (queue3.txt -> agent3.out).
setlocal
net session >nul 2>&1
if errorlevel 1 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs -WindowStyle Hidden"
    exit /b 0
)
powershell -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "%~dp0mem_agent3.ps1"
exit /b 0
