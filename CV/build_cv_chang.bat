@echo off
setlocal EnableExtensions DisableDelayedExpansion
pushd "%~dp0" || exit /b 1
where tectonic.exe >nul 2>&1
if not errorlevel 1 (
    tectonic.exe cv_chang.tex
    goto :finished
)
set "BUNDLED=%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\native\tectonic\tectonic.exe"
if exist "%BUNDLED%" (
    "%BUNDLED%" cv_chang.tex
    goto :finished
)
where latexmk >nul 2>&1
if errorlevel 1 (
    echo Install Tectonic or a TeX distribution with latexmk and BibTeX.
    popd
    exit /b 1
)
call latexmk -pdf -interaction=nonstopmode -halt-on-error cv_chang.tex
:finished
set "RESULT=%ERRORLEVEL%"
if "%RESULT%"=="0" echo Built "%CD%\cv_chang.pdf"
popd
exit /b %RESULT%
