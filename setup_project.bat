@echo off
echo ========================================
echo Weather Data Pipeline Setup
echo ========================================
echo.

REM Check if Python is installed
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Python is not installed or not in PATH
    echo Please install Python 3.8-3.11 from https://www.python.org/
    pause
    exit /b 1
)

echo Step 1: Checking Python version...
python --version
echo.

REM Check if venv already exists
if exist "venv\" (
    echo Virtual environment already exists.
    set /p recreate="Do you want to recreate it? (y/n): "
    if /i "%recreate%"=="y" (
        echo Deleting existing virtual environment...
        rmdir /s /q venv
    ) else (
        echo Using existing virtual environment.
        goto :activate_venv
    )
)

echo Step 2: Creating virtual environment...
python -m venv venv
if %errorlevel% neq 0 (
    echo ERROR: Failed to create virtual environment
    pause
    exit /b 1
)
echo Virtual environment created successfully!
echo.

:activate_venv
echo Step 3: Activating virtual environment...
call venv\Scripts\activate.bat
echo.

echo Step 5: Installing Apache Airflow...
echo This may take a few minutes...
pip install "apache-airflow==2.10.3" --constraint "https://raw.githubusercontent.com/apache/airflow/constraints-2.10.3/constraints-3.11.txt"
if %errorlevel% neq 0 (
    echo ERROR: Failed to install Apache Airflow
    pause
    exit /b 1
)
echo.

echo Step 6: Installing project dependencies...
pip install pandas requests streamlit streamlit-folium streamlit-autorefresh folium branca pendulum
if %errorlevel% neq 0 (
    echo ERROR: Failed to install dependencies
    pause
    exit /b 1
)
echo.

echo Step 7: Checking for API configuration...
if not exist "config\config.cfg" (
    echo WARNING: config\config.cfg not found!
    echo.
    echo Please create config\config.cfg by copying config\config_example.txt
    echo and adding your OpenWeatherMap API key.
    echo.
    set /p create_config="Do you want to create it now? (y/n): "
    if /i "%create_config%"=="y" (
        copy config\config_example.txt config\config.cfg
        echo config\config.cfg created. Please edit it and add your API key.
        notepad config\config.cfg
    )
) else (
    echo config\config.cfg found!
)
echo.

echo Step 8: Initializing Airflow database...
set AIRFLOW_HOME=%cd%
airflow db init
if %errorlevel% neq 0 (
    echo ERROR: Failed to initialize Airflow database
    pause
    exit /b 1
)
echo.

echo Step 9: Creating Airflow admin user...
echo Default credentials - Username: admin, Password: admin
airflow users create --username admin --firstname Admin --lastname User --role Admin --email admin@example.com --password admin
echo.

echo ========================================
echo Setup Complete!
echo ========================================
echo.
echo Next steps:
echo 1. Make sure config\config.cfg has your OpenWeatherMap API key
echo 2. Run start_airflow.bat to start Airflow
echo 3. Run start_streamlit.bat to start the Streamlit app
echo.
echo Virtual environment location: %cd%\venv
echo.
echo To activate the virtual environment manually:
echo    venv\Scripts\activate
echo.
pause
