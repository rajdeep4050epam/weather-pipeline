@echo off
REM Quick start script for Streamlit app on Windows
echo ========================================
echo Starting Streamlit Weather App...
echo ========================================
echo.

REM Check if virtual environment exists
if not exist "venv\Scripts\activate.bat" (
    echo ERROR: Virtual environment not found!
    echo Please run setup_project.bat first.
    pause
    exit /b 1
)

REM Activate virtual environment
echo Activating virtual environment...
call venv\Scripts\activate.bat
echo.

REM Change to app directory
cd app

REM Start Streamlit
echo Access Streamlit app at: http://localhost:7751
echo.
echo Press Ctrl+C to stop Streamlit
echo.
streamlit run app.py --server.port 7751
