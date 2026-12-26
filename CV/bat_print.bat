@echo off
rem Colored console lines for .bat files, as in PyCVApp_Console_Messages.md.
rem   call bat_print.bat run     NAME "what it does"   run card: the script starts
rem   call bat_print.bat step    "text"                an important step (plain)
rem   call bat_print.bat file    "label" "path"        label, then the path in light cyan
rem   call bat_print.bat warning "text"                light yellow line
rem   call bat_print.bat error   "text"                light red line
rem   call bat_print.bat action  NAME "value"          light yellow card: a step for the user
rem   call bat_print.bat pass    NAME "detail"         bright green card: it succeeded
rem   call bat_print.bat fail    NAME "detail"         bright red card: it failed
rem The caller's ERRORLEVEL is kept. It lives beside var.py; a copy is in
rem _Setup\PyCVInstallers for the live installer folder.
setlocal EnableDelayedExpansion & set "CODE=%ERRORLEVEL%"
for /f %%e in ('echo prompt $E ^| cmd') do set "E=%%e"
set "N=%~2"
set "V=%~3"
if defined V set "V=  !V!"
if /i "%~1"=="run"     echo(!E![104;92m !N!!E![97m!V! !E![0m
if /i "%~1"=="step"    echo(!N!
if /i "%~1"=="file"    echo(!N!: !E![96m%~3!E![0m
if /i "%~1"=="warning" echo(!E![93m!N!!E![0m
if /i "%~1"=="error"   echo(!E![91m!N!!E![0m
if /i "%~1"=="action"  echo(!E![103;30m !N!!E![34m!V! !E![0m
if /i "%~1"=="pass"    echo(!E![102;30m !N!!V! !E![0m
if /i "%~1"=="fail"    echo(!E![101;30m !N!!V! !E![0m
endlocal & exit /b %CODE%
