@echo off
if not exist "%~dp0docs\index.html" exit /b 1
start "" "%~dp0docs\index.html"
