@echo off
setlocal
cd /d "%~dp0" || exit /b 1
call bat_print.bat run COUNTS "Updating Publication_Counts.xlsx from the CV"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0publication_counts.ps1"
if errorlevel 1 (
    call bat_print.bat fail COUNTS "See the message above. Close the output workbook if it is open."
    if /i not "%~1"=="--no-pause" pause
    exit /b 1
)
call bat_print.bat pass COUNTS "Created Publication_Counts.xlsx in the CV folder."
if /i not "%~1"=="--no-pause" pause
exit /b 0
