@echo off
setlocal
where bison >nul 2>nul || (echo Bison was not found on PATH. Install Win flex-bison and add its bin folder to PATH.& exit /b 1)
where flex >nul 2>nul || (echo Flex was not found on PATH. Install Win flex-bison and add its bin folder to PATH.& exit /b 1)
where gcc >nul 2>nul || (echo GCC was not found on PATH. Install MinGW-w64 and add its bin folder to PATH.& exit /b 1)

bison -d -o parser.tab.c parser.y
if errorlevel 1 exit /b 1
flex -o lex.yy.c lexer.l
if errorlevel 1 exit /b 1
gcc -std=c11 -Wall -Wextra -o mini_c.exe parser.tab.c lex.yy.c main.c
if errorlevel 1 exit /b 1

echo Build complete: compiler\mini_c.exe
endlocal
