@echo off
setlocal
for %%D in ("%~dp0..\..") do set "OUTPUT=%%~fD"
set "PREP=%~dp0prepare_cv.py"
cd /d "%~dp0..\_CV" || exit /b 1
if not exist "cv_chang.tex" goto :failed

rem Change this path if you move Tectonic. It runs LaTeX and BibTeX for you.
set "TECTONIC=%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\native\tectonic\tectonic.exe"
set "FONTCONFIG_FILE=%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\native\poppler\Library\etc\fonts\fonts.conf"
call "%~dp0bat_print.bat" run BUILD "Compiling cv_chang.tex into CV_WEBSITE"
call "%~dp0bat_print.bat" file "PDF destination" "%OUTPUT%\cv_chang.pdf"
"%TECTONIC%" --outdir "%OUTPUT%" cv_chang.tex || goto :failed

if not exist "%OUTPUT%\cv_chang.pdf" goto :failed
python -B "%PREP%" record "%OUTPUT%" || goto :failed
call "%~dp0bat_print.bat" pass BUILD "PDF saved in CV_WEBSITE"
call "%~dp0bat_print.bat" file "Saved PDF" "%OUTPUT%\cv_chang.pdf"
if /i not "%~1"=="--no-pause" pause
exit /b 0

:failed
call "%~dp0bat_print.bat" fail BUILD "See the compiler message above."
if /i not "%~1"=="--no-pause" pause
exit /b 1
