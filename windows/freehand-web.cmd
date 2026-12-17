@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0freehand-web.ps1" %*
pause
