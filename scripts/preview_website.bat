@echo off
call "%~dp0build_website.bat" --preview
exit /b %errorlevel%
