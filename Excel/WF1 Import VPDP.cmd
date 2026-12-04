@echo off
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0WF1 Controls.ps1" -Action ImportProfiles
if errorlevel 1 pause
