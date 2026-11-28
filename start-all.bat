@echo off
title SubTrack - Starting All Services
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0start-all.ps1"
echo.
echo ===================================================
echo Services startup initiated. Press any key to exit.
echo ===================================================
pause
