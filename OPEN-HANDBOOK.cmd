@echo off
if not exist "%~dp0handbook\index.html" exit /b 1
start "" "%~dp0handbook\index.html"
