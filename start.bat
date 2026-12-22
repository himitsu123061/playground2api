@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo ============================================
echo   playground2api - Google Playground 2API
echo ============================================
python -c "import aiohttp, playwright" 2>nul
if errorlevel 1 (
    echo [INFO] Installing dependencies from requirements.txt ...
    pip install -r requirements.txt
)
echo [INFO] Starting server on http://127.0.0.1:8765 (CDP: http://127.0.0.1:9222)
python server.py
pause
