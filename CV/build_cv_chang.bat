@echo off
setlocal
cd /d "%~dp0" || exit /b 1

rem Write to __CV_Ming from either cv_chang or .cv-website\CV.
for %%D in ("%~dp0..") do set "OUTPUT=%%~fD"
if exist "%OUTPUT%\.git" for %%D in ("%OUTPUT%\..") do set "OUTPUT=%%~fD"

rem Change this path if you move Tectonic. It runs LaTeX and BibTeX for you.
set "TECTONIC=%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\native\tectonic\tectonic.exe"
set "FONTCONFIG_FILE=%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\native\poppler\Library\etc\fonts\fonts.conf"
call bat_print.bat run BUILD "Compiling cv_chang.tex into the parent folder (..)"
call bat_print.bat file "PDF destination" "%OUTPUT%\cv_chang.pdf"
"%TECTONIC%" --outdir "%OUTPUT%" cv_chang.tex || goto :failed

if not exist "%OUTPUT%\cv_chang.pdf" goto :failed
call bat_print.bat pass BUILD "PDF saved in the parent folder (..)"
call bat_print.bat file "Saved PDF" "%OUTPUT%\cv_chang.pdf"
if /i not "%~1"=="--no-pause" pause
exit /b 0

:failed
call bat_print.bat fail BUILD "See the compiler message above."
if /i not "%~1"=="--no-pause" pause
exit /b 1
