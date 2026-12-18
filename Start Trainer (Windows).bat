@echo off
setlocal EnableExtensions
title Slavic exam trainer
cd /d "%~dp0"

rem Double-click this file on Windows. It installs what is missing (Python, then an AI grader if
rem you want one), signs you in, and starts the trainer. Run it again any time to start studying.

set "PATH=%PATH%;%LOCALAPPDATA%\agy\bin;%APPDATA%\npm;%ProgramFiles%\nodejs;%USERPROFILE%\.local\bin"
set "GRADERARG="

rem ---------- 1. Python ----------
set "PY="
py -3 --version >nul 2>&1 && set "PY=py -3"
if not defined PY python --version >nul 2>&1 && set "PY=python"
if defined PY goto havepython

echo Python is not installed. Installing it with winget...
where winget >nul 2>&1 || goto nowinget
winget install -e --id Python.Python.3.12 --accept-package-agreements --accept-source-agreements
if exist "%LOCALAPPDATA%\Programs\Python\Python312\python.exe" set PY="%LOCALAPPDATA%\Programs\Python\Python312\python.exe"
if not defined PY if exist "%ProgramFiles%\Python312\python.exe" set PY="%ProgramFiles%\Python312\python.exe"
if not defined PY py -3 --version >nul 2>&1 && set "PY=py -3"
if defined PY goto havepython
echo.
echo Python was installed but this window cannot see it yet.
echo Close this window and double-click this file again.
pause
exit /b 1

:nowinget
echo.
echo Could not install Python automatically: winget is not available on this PC.
echo Install Python 3 from https://www.python.org/downloads/ and tick "Add python.exe to PATH",
echo then double-click this file again.
pause
exit /b 1

:havepython
echo Python: OK

rem ---------- 2. AI grader ----------
where agy >nul 2>&1 && goto havegrader
where codex >nul 2>&1 && goto havegrader

echo.
echo AI grading is optional. It reads your written answers and gives a score and comments.
echo   1 = Antigravity: uses your Google account
echo   2 = Codex: uses your ChatGPT account
echo   3 = Skip: no AI grading, you grade yourself against model answers
choice /c 123 /n /m "Type 1, 2 or 3: "
if errorlevel 3 goto start
if errorlevel 2 goto codex

:antigravity
echo.
echo Installing the Antigravity CLI...
powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://antigravity.google/cli/install.ps1 | iex"
where agy >nul 2>&1 || goto graderfailed
echo.
echo Sign in with your Google account in the browser window that opens.
call agy login
set "GRADERARG=--grader agy"
goto start

:codex
where npm >nul 2>&1 && goto havenode
echo.
echo Installing Node.js, which Codex needs...
where winget >nul 2>&1 || goto graderfailed
winget install -e --id OpenJS.NodeJS.LTS --accept-package-agreements --accept-source-agreements
where npm >nul 2>&1 || goto graderfailed
:havenode
echo.
echo Installing the Codex CLI...
call npm install -g @openai/codex
where codex >nul 2>&1 || goto graderfailed
echo.
echo Sign in with your ChatGPT account in the browser window that opens.
call codex login
set "GRADERARG=--grader codex"
goto start

:graderfailed
echo.
echo The grader could not be installed automatically. The trainer will start without AI grading.
echo To set a grader up by hand, see "AI grading" in README.md, then run this file again.
echo.
pause
goto start

:havegrader
echo AI grader: found

rem ---------- 3. Start ----------
:start
echo.
echo Starting the trainer. Your browser will open at http://127.0.0.1:8765
echo Leave this window open while you study. Close it to stop.
echo.
%PY% grade_server.py %GRADERARG%
echo.
echo The trainer has stopped.
pause
