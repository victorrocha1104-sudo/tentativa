@echo off
cd /d %~dp0
:loop
git pull
timeout /t 20 /nobreak >nul
goto loop
