@echo off
setlocal EnableExtensions DisableDelayedExpansion
pushd "%~dp0" || exit /b 1
rem Check the running copy's repository and directory before any mutation.
set "PREFIX="
for /f "delims=" %%G in ('git rev-parse --show-prefix 2^>nul') do set "PREFIX=%%G"
if not "%PREFIX%"=="CV/" goto :wrong
set "REMOTE="
for /f "delims=" %%G in ('git config --get remote.origin.url') do set "REMOTE=%%G"
if /i not "%REMOTE%"=="https://github.com/mingching/mingching.github.io.git" goto :wrong
set "BRANCH="
for /f "delims=" %%G in ('git branch --show-current') do set "BRANCH=%%G"
if not "%BRANCH%"=="main" goto :wrong
if /i "%~1"=="pull" goto :pull
if /i "%~1"=="push" goto :push
if /i "%~1"=="discard" goto :discard
echo Usage: %~nx0 pull, push, or discard
goto :failed

:pull
git pull --ff-only origin main || goto :failed
goto :ok

:push
git add -A -- . || goto :failed
git diff --cached --quiet -- .
if errorlevel 2 goto :failed
if not errorlevel 1 goto :publish
git diff --cached --stat -- .
rem Pass the message as a file, so punctuation is never evaluated by cmd.exe.
powershell.exe -NoProfile -Command "$m=Read-Host 'Commit message'; if ([string]::IsNullOrWhiteSpace($m)) {exit 1}; $t=[IO.Path]::GetTempFileName(); try {[IO.File]::WriteAllText($t,$m); git commit --only -F $t -- .; $rc=$LASTEXITCODE} finally {[IO.File]::Delete($t)}; exit $rc"
if errorlevel 1 goto :failed
:publish
git push origin main || goto :failed
goto :ok

:discard
git fetch origin main || goto :failed
git status --short -- . || goto :failed
git clean -nd -- . || goto :failed
git log --oneline origin/main..HEAD || goto :failed
echo This restores tracked CV files from GitHub and removes untracked CV sources.
echo Ignored build outputs are kept. Press Enter to cancel.
set "CONFIRM="
set /p "CONFIRM=Type DISCARD to continue: "
setlocal EnableDelayedExpansion
if not "!CONFIRM!"=="DISCARD" (
    endlocal
    echo Cancelled.
    goto :ok
)
endlocal
git merge-base --is-ancestor HEAD origin/main
if errorlevel 2 goto :failed
if errorlevel 1 goto :localcommits
git restore --source=HEAD --staged --worktree -- . || goto :failed
git clean -fd -- . || goto :failed
git merge --ff-only origin/main || goto :failed
goto :ok

:localcommits
rem Only reset the dedicated sparse checkout; first preserve the local commit tip.
set "TOP="
for /f "delims=" %%G in ('git rev-parse --show-toplevel') do set "TOP=%%G"
for %%G in ("%TOP%") do if /i not "%%~nxG"==".cv-website" goto :wrong
set "CVPATTERN="
for /f "delims=" %%G in ('git sparse-checkout list') do (
    if "%%G"=="/CV/" set "CVPATTERN=yes"
    if not "%%G"=="/CV/" if not "%%G"=="/CV_Ming-Ching_Chang.pdf" goto :wrong
)
if not defined CVPATTERN goto :wrong
for /f "delims=" %%G in ('git rev-parse --short HEAD') do set "TIP=%%G"
git update-ref "refs/heads/cv-before-discard-%TIP%" HEAD || goto :failed
echo Previous local commits saved on cv-before-discard-%TIP%.
git reset --hard origin/main || goto :failed
git clean -fd -- . || goto :failed
goto :ok

:wrong
echo Expected the CV directory of mingching/mingching.github.io on branch main.
:failed
popd
exit /b 1
:ok
popd
exit /b 0
