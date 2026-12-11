@echo off
setlocal
cd /d "%~dp0" || exit /b 1
call bat_print.bat run PUBLISH "Publishing the PDF from your last build"

rem Find the website folder even when this script is opened through the cv_chang shortcut.
for /f "delims=" %%G in ('git rev-parse --show-toplevel') do cd /d "%%G"
copy /y "CV\cv_chang.pdf" "CV_Ming-Ching_Chang.pdf" || goto :failed

rem Commit only the CV sources and the public PDF. Push even if already committed.
git add -- CV CV_Ming-Ching_Chang.pdf || goto :failed
git diff --cached --quiet -- CV CV_Ming-Ching_Chang.pdf
if errorlevel 2 goto :failed
if errorlevel 1 (
    git commit --only -m "Update curriculum vitae" -- CV CV_Ming-Ching_Chang.pdf || goto :failed
)
git push origin main || goto :failed

call "%~dp0bat_print.bat" pass PUBLISH "Pushed to GitHub. GitHub Pages will deploy the PDF."
if /i not "%~1"=="--no-pause" pause
exit /b 0

:failed
call "%~dp0bat_print.bat" fail PUBLISH "See the copy or Git message above."
if /i not "%~1"=="--no-pause" pause
exit /b 1
