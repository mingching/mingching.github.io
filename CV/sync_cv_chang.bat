@echo off
setlocal
rem Older shortcuts can still call this file. The Git commands live in the three buttons.
set "BUTTONS=%~dp0.."
if not exist "%BUTTONS%\git_pull_cv_chang.bat" set "BUTTONS=%~dp0..\.."
if /i "%~1"=="pull"    goto :pull
if /i "%~1"=="push"    goto :push
if /i "%~1"=="discard" goto :discard
echo Choose git_pull_cv_chang.bat, git_commit_push_all_cv_chang.bat, or git_discard_local_pull_cv_chang.bat in __CV_Ming.
exit /b 1

:pull
"%BUTTONS%\git_pull_cv_chang.bat" %2
:push
"%BUTTONS%\git_commit_push_all_cv_chang.bat" %2
:discard
"%BUTTONS%\git_discard_local_pull_cv_chang.bat" %2
