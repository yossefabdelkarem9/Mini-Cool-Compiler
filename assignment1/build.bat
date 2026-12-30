@echo off
rem Works with winflexbison (win_flex, win_bison) or with flex and bison
cd /d "%~dp0"
set FLEX=flex
set BISON=bison
where win_flex >nul 2>nul && set FLEX=win_flex
where win_bison >nul 2>nul && set BISON=win_bison
%FLEX% scanner.l || exit /b 1
gcc -Wall -o scanner.exe lex.yy.c main.c || exit /b 1
echo Build OK: scanner.exe
