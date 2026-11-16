@echo off
rem Mo SWI-Prolog voi he thong da nap san (ban dong lenh, ban chinh).
chcp 65001 >nul
cd /d "%~dp0"
set "SWIPL=swipl"
where swipl >nul 2>nul || set "SWIPL=C:\Program Files\swipl\bin\swipl.exe"
"%SWIPL%" prolog\he_thong.pl
