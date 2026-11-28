@echo off
title SubTrack - Live Public Demonstration Tunnel
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0start-live-tunnel.ps1"
pause
