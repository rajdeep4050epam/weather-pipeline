# Real-Time Weather Data Pipeline

Weather data pipeline using Apache Airflow and Streamlit - fetches weather data for 20 cities in India every 5 minutes and displays it on an interactive map.

## What It Does

- Fetches weather data from OpenWeatherMap API every 5 minutes using Airflow
- Exports data to CSV file
- Displays interactive map with temperature markers using Streamlit
- Auto-refreshes every 5 seconds

## Prerequisites

- Python 3.8-3.11 (recommended)
- **No API key required!** (Using Open-Meteo free API)

## Quick Start Options

### ⭐ Option 1: GitHub Codespaces (Recommended)

**Easiest way to run this project with full Airflow support!**

1. Click the green "Code" button on GitHub
2. Select "Codespaces" tab
3. Click "Create codespace on main"
4. Wait 2-3 minutes for automatic setup
5. Run: `./start_codespaces.sh`
6. Access Airflow (port 8080) and Streamlit (port 7751) via port forwarding

✅ No installation needed  
✅ Works on any device with a browser  
✅ Free 120 hours/month  
✅ Full Linux environment  

See [CODESPACES_SETUP.md](CODESPACES_SETUP.md) for detailed instructions.

### Option 2: Windows Local Setup

**Note:** Airflow has limited Windows support. Streamlit works perfectly, but Airflow scheduler may have issues.

## Setup & Run

### 1. Run Setup Script

```bash
setup_project.bat
```

This will:
- Create virtual environment
- Install Apache Airflow and dependencies
- Initialize Airflow database
- Create admin user (username: admin, password: admin)

### 2. Config File Created

The config file has been automatically created for you!
- Using **Open-Meteo API** (completely free, no API key needed)
- File: `config\config.cfg` ✅ Already created!

### 3. Start Services 
 
Open two Command Prompt windows :

**Terminal 1 - Start Airflow:**
```bash
start_airflow.bat
```
- Access: http://localhost:8080
- Login: admin / admin
- Enable DAG `dag_weather_update_v2` and trigger it

**Terminal 2 - Start Streamlit:**
```bash
start_streamlit.bat
```
- Access: http://localhost:7751

## Project Structure

```
real_time_weather_data/
├── setup_project.bat       # Run this first
├── start_airflow.bat       # Start Airflow
├── start_streamlit.bat     # Start Streamlit
├── requirements.txt        # Dependencies
├── venv/                   # Virtual environment
├── app/
│   └── app.py             # Streamlit application
├── config/
│   ├── config.cfg         # Your API key (create this)
│   └── data/
│       └── top_20_cities_india.csv
└── dags/
    ├── weather_data_dag.py    # Airflow DAG
    ├── weather_etl.py         # ETL logic
    ├── weather.csv            # Generated data
    └── metadata.json          # Generated metadata
```

## Troubleshooting

| Problem | Solution |
|---------|----------|
| "Virtual environment not found" | Run `setup_project.bat` first |
| DAG not showing | Refresh Airflow UI |
| "Config file not found" | Create `config/config.cfg` with API key |
| No data in Streamlit | Trigger DAG manually in Airflow UI |
| Port in use | Change port in `.bat` files or kill process |

## Configuration

### Change Update Frequency

Edit `dags/weather_data_dag.py`:
```python
schedule_interval="*/10 * * * *"  # Every 10 minutes
```

### Add More Cities

Edit `config/data/top_20_cities_india.csv` and add rows with city name, latitude, longitude.

## Technologies

- Apache Airflow 2.10.3 - Workflow orchestration
- Streamlit - Web interface
- Folium - Interactive maps
- Pandas - Data processing
- Open-Meteo API - Free weather data (no API key required)

## License

Apache License 2.0
