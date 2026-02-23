@echo off
echo Stopping any running Python servers...
taskkill /F /IM python.exe /T 2>nul
timeout /t 2 /nobreak >nul
echo.
echo Clearing cache and starting fresh...
echo.
python src/api/app.py
pause
