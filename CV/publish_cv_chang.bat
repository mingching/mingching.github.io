@echo off
setlocal
cd /d "%~dp0" || exit /b 1
call bat_print.bat run PUBLISH "Publish the reviewed PDF and CV bibliography"

rem Git resolves the cv_chang junction to the shared website checkout.
set "REPO="
for /f "delims=" %%G in ('git rev-parse --show-toplevel') do set "REPO=%%G"
if not defined REPO goto :failed
cd /d "%REPO%" || goto :failed
if not exist "CV\publications.tex" goto :failed
set "BRANCH="
for /f %%B in ('git branch --show-current') do set "BRANCH=%%B"
if not "%BRANCH%"=="main" goto :failed

for %%F in ("..\..\RESUME__MING\__CV_Ming\cv_chang.pdf") do set "PDF=%%~fF"
call "CV\bat_print.bat" file "PDF to publish" "%PDF%"
copy /y "%PDF%" "CV_Ming-Ching_Chang.pdf" || goto :failed

rem Commit only the CV sources and the public PDF. Push even if already committed.
git add -- CV CV_Ming-Ching_Chang.pdf || goto :failed
git diff --cached --quiet -- CV CV_Ming-Ching_Chang.pdf
if errorlevel 2 goto :failed
if errorlevel 1 (
    git commit --only -m "Update curriculum vitae" -- CV CV_Ming-Ching_Chang.pdf || goto :failed
)
git -c "credential.https://github.com.username=mingching" push origin main || goto :failed

call "%~dp0bat_print.bat" pass PUBLISH "Pushed to GitHub. Pages will build the publication list and deploy the PDF."
if /i not "%~1"=="--no-pause" pause
exit /b 0

:failed
call "%~dp0bat_print.bat" fail PUBLISH "See the copy or Git message above."
if /i not "%~1"=="--no-pause" pause
exit /b 1
