@echo off
chcp 65001 >nul
title Paper Viewer Setup
cd /d "%~dp0"
set "PS1="
if exist "app\server.py" if exist "app\install.ps1" set "PS1=%~dp0app\install.ps1"
if not defined PS1 (
  echo install.ps1 not found. Copy the whole folder and try again.
  pause
  exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS1%" %*
set "RC=%errorlevel%"
if "%~1"=="" pause
exit /b %RC%
