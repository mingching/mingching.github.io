@echo off
setlocal
cd /d "%~dp0" || exit /b 1

rem Change this path if you move Tectonic. It runs LaTeX and BibTeX for you.
set "TECTONIC=%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\native\tectonic\tectonic.exe"
set "FONTCONFIG_FILE=%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\native\poppler\Library\etc\fonts\fonts.conf"
call bat_print.bat run BUILD "Compiling cv_chang.tex"
"%TECTONIC%" cv_chang.tex || goto :failed

call bat_print.bat pass BUILD "Created cv_chang.pdf"
if /i not "%~1"=="--no-pause" pause
exit /b 0

:failed
call bat_print.bat fail BUILD "See the compiler message above."
if /i not "%~1"=="--no-pause" pause
exit /b 1
