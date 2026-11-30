@echo off
chcp 65001 >nul
setlocal EnableExtensions
set "PS_SCRIPT=%~dp0ZombiesArentReal-Trainer.ps1"
if not exist "%PS_SCRIPT%" (
  echo ОШИБКА: рядом со скриптом не найден ZombiesArentReal-Trainer.ps1.
  echo Распакуйте архив целиком в отдельную папку.
  pause
  exit /b 1
)
if "%~1"=="" (
  start "" /b powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%PS_SCRIPT%"
  exit /b 0
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_SCRIPT%" %*
exit /b %ERRORLEVEL%
