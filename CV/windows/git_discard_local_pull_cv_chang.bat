@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "HELPER=%~dp0cv_chang\sync_cv_chang.bat"
if not exist "%HELPER%" (
    echo Cannot find "%HELPER%". Run this launcher from the folder containing cv_chang.
    pause
    exit /b 1
)
call "%HELPER%" discard
set "RESULT=%ERRORLEVEL%"
if /i not "%~1"=="--no-pause" pause
exit /b %RESULT%
