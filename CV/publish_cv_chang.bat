@echo off
setlocal EnableExtensions DisableDelayedExpansion
pushd "%~dp0" || exit /b 1
set "TOP="
set "PREFIX="
set "REMOTE="
set "BRANCH="
for /f "delims=" %%R in ('git rev-parse --show-toplevel') do set "TOP=%%R"
for /f "delims=" %%R in ('git rev-parse --show-prefix') do set "PREFIX=%%R"
for /f "delims=" %%R in ('git config --get remote.origin.url') do set "REMOTE=%%R"
for /f "delims=" %%R in ('git branch --show-current') do set "BRANCH=%%R"
if not defined TOP goto :wrong
if not "%PREFIX%"=="CV/" goto :wrong
if not "%BRANCH%"=="main" goto :wrong
if /i not "%REMOTE%"=="https://github.com/mingching/mingching.github.io.git" goto :wrong
set "ASSET=CV_Ming-Ching_Chang.pdf"
git pull --ff-only origin main || goto :fail
set "SPARSE="
for /f "delims=" %%R in ('git config --bool core.sparseCheckout') do set "SPARSE=%%R"
if /i "%SPARSE%"=="true" (
    git -C "%TOP%" sparse-checkout add "/%ASSET%" || goto :fail
)
call "%~dp0build_cv_chang.bat" --no-pause
if errorlevel 1 goto :fail
copy /b /y "%~dp0cv_chang.pdf" "%TOP%\%ASSET%" >nul || goto :fail
git -C "%TOP%" add -A -- CV "%ASSET%" || goto :fail
git -C "%TOP%" diff --cached --quiet -- CV "%ASSET%"
if errorlevel 2 goto :fail
if errorlevel 1 (
    git -C "%TOP%" commit --only -m "Publish rebuilt curriculum vitae" -- CV "%ASSET%" || goto :fail
)
git push origin main || goto :fail
echo Published to GitHub. After Pages deploys, open https://mingching.github.io/CV_Ming-Ching_Chang.pdf
popd
exit /b 0
:wrong
echo Run this from the CV folder on the main branch of mingching/mingching.github.io.
:fail
echo CV publication stopped. Review the messages above.
popd
pause
exit /b 1
@pause
