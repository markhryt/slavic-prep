@echo off
rem Double-click on Windows: runs setup.ps1, which installs what is missing and starts the trainer.
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup.ps1"
echo.
pause
