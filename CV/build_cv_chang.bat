@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "WAIT_FOR_KEY=1"
if /i "%~1"=="--no-pause" set "WAIT_FOR_KEY="

pushd "%~dp0"
if errorlevel 1 (
    echo Could not open the CV folder "%~dp0". >&2
    set "RESULT=1"
    goto :done
)

set "NATIVE=%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\native"
set "TECTONIC=tectonic.exe"
where tectonic.exe >nul 2>&1
if not errorlevel 1 goto :tectonic
set "TECTONIC=%NATIVE%\tectonic\tectonic.exe"
if exist "%TECTONIC%" goto :tectonic

where latexmk >nul 2>&1
if errorlevel 1 (
    echo No TeX compiler found. Install Tectonic or a TeX distribution with latexmk and BibTeX. >&2
    set "RESULT=1"
    goto :report
)

echo Building cv_chang.pdf with latexmk...
call latexmk -pdf -interaction=nonstopmode -halt-on-error cv_chang.tex
set "RESULT=%ERRORLEVEL%"
goto :report

:tectonic
set "BUNDLED_FONTS=%NATIVE%\poppler\Library\etc\fonts\fonts.conf"
if not defined FONTCONFIG_FILE if not defined FONTCONFIG_PATH if exist "%BUNDLED_FONTS%" set "FONTCONFIG_FILE=%BUNDLED_FONTS%"
echo Building cv_chang.pdf with Tectonic...
"%TECTONIC%" cv_chang.tex
set "RESULT=%ERRORLEVEL%"

:report
if "%RESULT%"=="0" (
    echo Built "%CD%\cv_chang.pdf"
) else (
    echo CV build failed ^(exit code %RESULT%^). Review the messages above. >&2
)
popd

:done
if defined WAIT_FOR_KEY pause
exit /b %RESULT%
