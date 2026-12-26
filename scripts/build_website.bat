@echo off
setlocal EnableExtensions DisableDelayedExpansion
pushd "%~dp0.." || exit /b 1
if not defined MING_SITE_WORK set "MING_SITE_WORK=G:\Codex\Temp\mingching-website"
set "TEMP=%MING_SITE_WORK%\temp"
set "TMP=%TEMP%"
set "PYTHONUTF8=1"
set "PYTHONDONTWRITEBYTECODE=1"
set "PYTHONPATH="
set "VENV=%MING_SITE_WORK%\venv"
set "PY=%VENV%\Scripts\python.exe"
if not exist "%TEMP%\" mkdir "%TEMP%" || goto :failure
if not exist "%PY%" python -m venv "%VENV%" || goto :failure
if not exist "%VENV%\site-requirements.txt" goto :install
fc /b "requirements.txt" "%VENV%\site-requirements.txt" >nul 2>&1
if not errorlevel 1 goto :build
:install
"%PY%" -m pip install --disable-pip-version-check --no-cache-dir -r requirements.txt || goto :failure
copy /y "requirements.txt" "%VENV%\site-requirements.txt" >nul || goto :failure
:build
"%PY%" -B scripts\build_website.py --output "%MING_SITE_WORK%\build" || goto :failure
if /i "%~1"=="--preview" (
    echo Open http://127.0.0.1:4000/ and press Ctrl+C to stop.
    "%PY%" -B -m http.server 4000 --bind 127.0.0.1 --directory "%MING_SITE_WORK%\build"
    if errorlevel 1 goto :failure
)
popd
if "%~1"=="" pause
exit /b 0
:failure
echo Website build failed. No Git commands were run.
popd
if /i not "%~1"=="--no-pause" pause
exit /b 1
