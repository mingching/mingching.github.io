@echo off
setlocal
cd /d "%~dp0" || exit /b 1
call bat_print.bat run PUBLISH "Publish the reviewed PDF and CV bibliography"

rem Find the website folder even when this script is opened through the cv_chang shortcut.
for /f "delims=" %%G in ('git rev-parse --show-toplevel') do cd /d "%%G" || goto :failed
if not exist "CV\chang.bib" goto :failed
if not exist "CV\publications.tex" goto :failed
for %%F in ("..\cv_chang.pdf") do call "CV\bat_print.bat" file "PDF to publish" "%%~fF"
call "CV\bat_print.bat" file "Website bibliography" "%CD%\CV\chang.bib"
copy /y "..\cv_chang.pdf" "CV_Ming-Ching_Chang.pdf" || goto :failed

rem Commit only the CV sources and the public PDF. Push even if already committed.
git add -- CV CV_Ming-Ching_Chang.pdf || goto :failed
git diff --cached --quiet -- CV CV_Ming-Ching_Chang.pdf
if errorlevel 2 goto :failed
if errorlevel 1 (
    git commit --only -m "Update curriculum vitae" -- CV CV_Ming-Ching_Chang.pdf || goto :failed
)
git push origin main || goto :failed

call "%~dp0bat_print.bat" pass PUBLISH "Pushed to GitHub. Pages will build the publication list and deploy the PDF."
if /i not "%~1"=="--no-pause" pause
exit /b 0

:failed
call "%~dp0bat_print.bat" fail PUBLISH "See the copy or Git message above."
if /i not "%~1"=="--no-pause" pause
exit /b 1
