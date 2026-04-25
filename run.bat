@echo off
echo ================================================
echo   LinguaFlow - Language Learning App
echo ================================================
echo.

REM Check if Python is installed
python --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python is not installed or not in PATH.
    echo Download from: https://www.python.org/downloads/
    pause
    exit /b 1
)

REM Install dependencies if not already installed
echo Checking dependencies...
pip show flask-mysqldb >nul 2>&1
if errorlevel 1 (
    echo Installing dependencies...
    pip install -r requirements.txt
    if errorlevel 1 (
        echo ERROR: Failed to install dependencies.
        pause
        exit /b 1
    )
)

REM Load .env file if it exists
if exist .env (
    echo Loading .env file...
    for /f "usebackq tokens=1,* delims==" %%A in (".env") do (
        if not "%%A"=="" if not "%%A:~0,1%"=="#" set %%A=%%B
    )
)

echo.
echo Starting LinguaFlow on http://localhost:5000
echo Open Google Chrome and go to: http://localhost:5000
echo Press Ctrl+C to stop the server.
echo.

python app.py
pause
