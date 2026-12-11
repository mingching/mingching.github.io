@echo off
setlocal
rem This button lives in __CV_Ming, beside the dedicated website checkout.
set "REPO=%~dp0.cv-website"
set "PRINT=%REPO%\CV\bat_print.bat"
if not exist "%REPO%\.git" (
    echo Cannot find the website checkout at "%REPO%".
    goto :fail
)
call "%PRINT%" run PULL "Get the latest CV changes from GitHub"
git -C "%REPO%" pull --ff-only origin main || goto :fail
call "%PRINT%" pass PULL "Up to date with origin/main."

:done
if /i not "%~1"=="--no-pause" pause
exit /b 0

:fail
if exist "%PRINT%" call "%PRINT%" fail "%~nx0" "Stopped. See the message above."
if /i not "%~1"=="--no-pause" pause
exit /b 1
