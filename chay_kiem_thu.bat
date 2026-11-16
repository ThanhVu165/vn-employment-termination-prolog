@echo off
rem Chay 7 kich ban kiem thu (plunit). Ket qua ghi vao KET_QUA_KIEM_THU.txt.
chcp 65001 >nul
cd /d "%~dp0"
set "SWIPL=swipl"
where swipl >nul 2>nul || set "SWIPL=C:\Program Files\swipl\bin\swipl.exe"
"%SWIPL%" -g run_tests -t halt kiem_thu\kiem_thu.pl > KET_QUA_KIEM_THU.txt 2>&1
type KET_QUA_KIEM_THU.txt
pause
