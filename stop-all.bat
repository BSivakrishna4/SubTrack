@echo off
title SubTrack - Stopping All Services
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0stop-all.ps1"
echo.
echo ===================================================
echo All services stopped. Press any key to exit.
echo ===================================================
pause
