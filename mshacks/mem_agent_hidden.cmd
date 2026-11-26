@echo off
rem Starts the hidden elevated MemoryProbe queue runner (queue2.txt -> agent2.out).
rem One UAC prompt; no console window afterwards, so it cannot be paused.
setlocal
net session >nul 2>&1
if errorlevel 1 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs -WindowStyle Hidden"
    exit /b 0
)
powershell -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "%~dp0mem_agent_hidden.ps1"
exit /b 0
