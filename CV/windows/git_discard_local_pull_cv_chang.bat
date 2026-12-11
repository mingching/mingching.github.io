@echo off
setlocal
rem This button lives in __CV_Ming, beside the dedicated website checkout.
set "REPO=%~dp0.cv-website"
set "PRINT=%REPO%\CV\bat_print.bat"
if not exist "%REPO%\.git" (
    echo Cannot find the website checkout at "%REPO%".
    goto :fail
)
call "%PRINT%" run DISCARD "Replace local CV changes with the GitHub version"
set "BRANCH="
for /f %%B in ('git -C "%REPO%" branch --show-current') do set "BRANCH=%%B"
if not "%BRANCH%"=="main" (
    echo Switch the CV checkout to main before using this button.
    goto :fail
)
git -C "%REPO%" fetch origin main || goto :fail
git -C "%REPO%" status --short || goto :fail
git -C "%REPO%" log --oneline origin/main..HEAD || goto :fail
call "%PRINT%" warning "This discards uncommitted edits and deletes untracked CV sources."
set "ANSWER="
set /p "ANSWER=Type DISCARD to continue, or press Enter to cancel: "
setlocal EnableDelayedExpansion
if not "!ANSWER!"=="DISCARD" goto :done
endlocal

rem Keep a recovery branch if main has local commits.
for /f %%H in ('git -C "%REPO%" rev-list -1 --abbrev-commit origin/main..HEAD') do (
    git -C "%REPO%" update-ref refs/heads/cv-before-discard-%%H HEAD || goto :fail
)
git -C "%REPO%" reset --hard origin/main || goto :fail
git -C "%REPO%" clean -fd -- CV || goto :fail
call "%PRINT%" pass DISCARD "Local CV now matches origin/main."

:done
if /i not "%~1"=="--no-pause" pause
exit /b 0

:fail
if exist "%PRINT%" call "%PRINT%" fail "%~nx0" "Stopped. See the message above."
if /i not "%~1"=="--no-pause" pause
exit /b 1
