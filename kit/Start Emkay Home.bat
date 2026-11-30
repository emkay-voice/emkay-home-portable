@echo off
rem Start Emkay Home on this PC (Windows). Double-click it.
rem The first time, Windows may say it protected your PC: click "More info",
rem then "Run anyway". See README.txt.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0windows\emkay-home.ps1" start
