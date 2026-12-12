@echo off
setlocal
cd /d "%~dp0" || exit /b 1
call bat_print.bat run COUNTS "Saving Excel counts in the parent folder (..)"
call bat_print.bat file "Publication list" "%~dp0publications.tex"
call bat_print.bat file "Bibliography" "%~dp0chang.bib"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0publication_counts.ps1"
if errorlevel 1 (
    call bat_print.bat fail COUNTS "See the message above. Close the output workbook if it is open."
    if /i not "%~1"=="--no-pause" pause
    exit /b 1
)
if /i not "%~1"=="--no-pause" pause
exit /b 0
