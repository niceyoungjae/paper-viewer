@echo off
chcp 65001 >nul
title Paper Viewer
set "PYTHONUTF8=1"
set "PY=%LOCALAPPDATA%\paper-viewer\venv\Scripts\python.exe"
if not exist "%PY%" set "PY=%USERPROFILE%\anaconda3\python.exe"
if not exist "%PY%" set "PY=python"
if not "%~1"=="run" (
  start "Paper Viewer" /min "%~f0" run
  exit /b
)
cd /d "%~dp0"
for /d %%D in (*) do if exist "%%D\server.py" "%PY%" "%%D\server.py"
if errorlevel 1 if not "%~2"=="show" (
  start "Paper Viewer error" "%~f0" run show
  exit
)
if errorlevel 1 pause
exit
