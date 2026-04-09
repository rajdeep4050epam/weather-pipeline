@echo off
REM Quick start script for Airflow on Windows
echo ========================================
echo Starting Apache Airflow...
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

REM Set Airflow Home to current directory
set AIRFLOW_HOME=%cd%
echo AIRFLOW_HOME set to: %AIRFLOW_HOME%
echo.

REM Check if airflow.db exists
if not exist "airflow.db" (
    echo First time setup detected. Initializing Airflow...
    echo.
    airflow db init
    echo.
    echo Creating admin user...
    airflow users create --username admin --firstname Admin --lastname User --role Admin --email admin@example.com --password admin
    echo.
)

REM Start Airflow in standalone mode
echo Starting Airflow Standalone...
echo Access Airflow UI at: http://localhost:8080
echo Username: admin
echo Password: admin
echo.
echo Press Ctrl+C to stop Airflow
echo.
airflow standalone
