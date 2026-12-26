@echo off
setlocal
cd /d "%~dp0" || exit /b 1

rem Both the cv_chang junction and the website CV folder use the same output.
for %%D in ("%~dp0..") do set "OUTPUT=%%~fD"
if exist "%OUTPUT%\.git" for %%D in ("%OUTPUT%\..\CV") do set "OUTPUT=%%~fD"
for %%D in ("%OUTPUT%\..\mingching.github.io\scripts\prepare_cv.py") do set "PREP=%%~fD"
if not exist "%OUTPUT%\" goto :failed

rem Change this path if you move Tectonic. It runs LaTeX and BibTeX for you.
set "TECTONIC=%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\native\tectonic\tectonic.exe"
set "FONTCONFIG_FILE=%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\native\poppler\Library\etc\fonts\fonts.conf"
call bat_print.bat run BUILD "Compiling cv_chang.tex into CV"
call bat_print.bat file "PDF destination" "%OUTPUT%\cv_chang.pdf"
"%TECTONIC%" --outdir "%OUTPUT%" cv_chang.tex || goto :failed

if not exist "%OUTPUT%\cv_chang.pdf" goto :failed
python -B "%PREP%" record "%OUTPUT%" || goto :failed
call bat_print.bat pass BUILD "PDF saved in CV"
call bat_print.bat file "Saved PDF" "%OUTPUT%\cv_chang.pdf"
if /i not "%~1"=="--no-pause" pause
exit /b 0

:failed
call bat_print.bat fail BUILD "See the compiler message above."
if /i not "%~1"=="--no-pause" pause
exit /b 1
