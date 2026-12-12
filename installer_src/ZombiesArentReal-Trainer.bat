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
set "PS_EXE=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if exist "%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe" set "PS_EXE=%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe"
set "PSModulePath=%SystemRoot%\System32\WindowsPowerShell\v1.0\Modules"
if "%~1"=="" (
  start "" /b "%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%PS_SCRIPT%"
  exit /b 0
)
"%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -File "%PS_SCRIPT%" %*
exit /b %ERRORLEVEL%
