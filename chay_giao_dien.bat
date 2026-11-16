@echo off
rem Chay giao dien web tai http://127.0.0.1:5000
chcp 65001 >nul
cd /d "%~dp0"
start "" http://127.0.0.1:5000
python giao_dien\app.py
pause
