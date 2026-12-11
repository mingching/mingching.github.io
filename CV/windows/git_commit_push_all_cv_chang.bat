@echo off
setlocal
rem This button lives in __CV_Ming, beside the dedicated website checkout.
set "REPO=%~dp0.cv-website"
set "PRINT=%REPO%\CV\bat_print.bat"
if not exist "%REPO%\.git" (
    echo Cannot find the website checkout at "%REPO%".
    goto :fail
)
call "%PRINT%" run PUSH "Commit CV source changes and push main to GitHub"
git -C "%REPO%" add -A -- CV || goto :fail
git -C "%REPO%" diff --cached --stat -- CV || goto :fail
git -C "%REPO%" diff --cached --quiet -- CV
if errorlevel 2 goto :fail
if not errorlevel 1 goto :push

set "MESSAGE="
set /p "MESSAGE=Commit message (Enter to cancel): "
if not defined MESSAGE goto :done
setlocal EnableDelayedExpansion
git -C "!REPO!" commit --only -m "!MESSAGE:"=\"!" -- CV || goto :fail
endlocal

:push
git -C "%REPO%" push origin main || goto :fail
call "%PRINT%" pass PUSH "Pushed to GitHub."

:done
if /i not "%~1"=="--no-pause" pause
exit /b 0

:fail
if exist "%PRINT%" call "%PRINT%" fail "%~nx0" "Stopped. See the message above."
if /i not "%~1"=="--no-pause" pause
exit /b 1
