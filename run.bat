@echo off
cd /d "%~dp0"
if not exist "compiler\mini_c.exe" (
  cd compiler
  call build.bat
  if errorlevel 1 pause & exit /b 1
  cd ..
)
python server.py
pause
