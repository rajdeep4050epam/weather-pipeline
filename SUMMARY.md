# Real-Time Weather Data Pipeline - Technical Summary

## 📋 Project Overview

A cloud-based, automated weather data pipeline that fetches real-time weather information for 28 major Indian cities every 5 minutes using Apache Airflow for orchestration and Streamlit for interactive visualization.

**Tech Stack:**
- **Apache Airflow 2.10.3** - Workflow orchestration and scheduling
- **Streamlit** - Interactive web dashboard
- **Python 3.11** - Core programming language
- **Folium** - Interactive map rendering
- **Pandas** - Data processing
- **Open-Meteo API** - Free weather data source (no API key required)
- **GitHub Codespaces** - Cloud development environment

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    GitHub Codespaces (Cloud)                 │
│                                                              │
│  ┌────────────────┐        ┌──────────────┐                │
│  │ Apache Airflow │        │  Streamlit   │                │
│  │   Scheduler    │        │  Dashboard   │                │
│  │                │        │              │                │
│  │  • Triggers    │        │  • Map View  │                │
│  │    every 5min  │        │  • Real-time │                │
│  │  • Runs ETL    │◄───────┤    data      │                │
│  └────────┬───────┘        └──────────────┘                │
│           │                                                  │
│           ▼                                                  │
│  ┌────────────────┐        ┌──────────────┐                │
│  │  Weather ETL   │───────►│ weather.csv  │                │
│  │                │        │ metadata.json│                │
│  │  • Fetch data  │        └──────────────┘                │
│  │  • Transform   │                                         │
│  │  • Export CSV  │                                         │
│  └────────┬───────┘                                         │
│           │                                                  │
└───────────┼──────────────────────────────────────────────────┘
            │
            ▼
   ┌────────────────┐
   │ Open-Meteo API │ (External - Free)
   │  Weather Data  │
   └────────────────┘
```

---

## 📁 Project Structure

```
weather-pipeline/
├── .devcontainer/
│   └── devcontainer.json          # Codespaces configuration
│
├── app/
│   ├── app.py                     # Streamlit dashboard application
│   └── requirements.txt           # Streamlit dependencies
│
├── config/
│   ├── config.cfg                 # Configuration file (no API key needed)
│   ├── config_example.txt         # Configuration template
│   └── data/
│       └── top_20_cities_india.csv # List of cities with coordinates
│
├── dags/
│   ├── weather_data_dag.py        # Airflow DAG definition
│   ├── weather_etl.py             # ETL logic (Extract-Transform-Load)
│   ├── weather.csv                # Generated weather data (gitignored)
│   └── metadata.json              # Export metadata (gitignored)
│
├── docs/
│   └── images/                    # Documentation images
│
├── start_codespaces.sh            # One-command startup script
├── run_etl.py                     # Standalone ETL runner
├── requirements.txt               # Python dependencies
├── README.md                      # Main documentation
├── CODESPACES_SETUP.md           # Codespaces setup guide
├── DEPLOYMENT_OPTIONS.md          # Comparison of deployment methods
└── .gitignore                     # Git ignore rules
```

---

## 🔍 Component Breakdown

### 1. **Apache Airflow (Orchestration Layer)**

**Purpose:** Schedules and manages the weather data collection workflow

**Key Files:**
- `dags/weather_data_dag.py` - Defines the DAG (Directed Acyclic Graph)

**How it Works:**
```python
@dag(
    dag_id="dag_weather_update_v2",
    schedule_interval="*/5 * * * *",  # Every 5 minutes
    catchup=False,
    tags=["weather_updates", "airflow"]
)
def weather_taskflow_api():
    @task()
    def ETL():
        # 1. Fetch weather data for all cities
        df = get_weather_dataframe()
        
        # 2. Export to CSV
        df.to_csv("weather.csv", index=False)
        
        # 3. Save metadata (timestamp, path)
        export_to_json(export_time, path, metadata_path)
```

**Key Concepts:**
- **DAG (Directed Acyclic Graph):** Workflow definition with tasks and dependencies
- **Scheduler:** Background process that triggers DAGs based on schedule
- **Webserver:** UI for monitoring and managing DAGs
- **Task:** Individual unit of work (in our case, the ETL function)
- **TaskFlow API:** Modern Airflow syntax using Python decorators

---

### 2. **Weather ETL (Data Processing Layer)**

**Purpose:** Fetches, transforms, and loads weather data

**Key Files:**
- `dags/weather_etl.py` - ETL implementation

**ETL Pipeline Steps:**

#### **Extract:**
```python
def get_weather_data(lat, lon):
    """Fetches weather from Open-Meteo API"""
    params = {
        "latitude": lat,
        "longitude": lon,
        "current": "temperature_2m,apparent_temperature,..."
    }
    response = requests.get(URL, params=params)
    return parsed_data
```

#### **Transform:**
```python
def get_weather_dataframe():
    """Processes data for all cities"""
    weather_df = CITIES.copy()
    
    # Apply get_weather_data to each city
    weather_df["weather_data"] = weather_df.apply(
        lambda x: get_weather_data(x["Latitude"], x["Longitude"]), 
        axis=1
    )
    
    # Expand weather_data into columns
    weather_df[COLUMNS] = weather_df["weather_data"].to_list()
    return weather_df
```

#### **Load:**
```python
# Export to CSV
df.to_csv("dags/weather.csv", index=False)

# Export metadata
export_to_json(timestamp, path, "dags/metadata.json")
```

**Data Schema:**
```
City, Latitude, Longitude, temp, feels_like, pressure, humidity, wind_speed, wind_direction
```

---

### 3. **Streamlit Dashboard (Visualization Layer)**

**Purpose:** Displays real-time weather data on an interactive map

**Key Files:**
- `app/app.py` - Dashboard implementation

**How it Works:**

#### **Data Loading:**
```python
def load_data(path):
    df = pd.read_csv(path)
    df = df.sort_values(by="temp")  # Sort by temperature
    return df
```

#### **Map Rendering:**
```python
def plot_city_on_map(df, current_time):
    # Create base map centered on India
    m = folium.Map(location=[20.5937, 78.9629], zoom_start=5)
    
    # Create color map (blue = cold, red = hot)
    colormap = LinearColormap(
        colors=['blue', 'green', 'yellow', 'orange', 'red'],
        vmin=min_temp, vmax=max_temp
    )
    
    # Add markers for each city
    for city in df.itertuples():
        folium.CircleMarker(
            location=[city.Latitude, city.Longitude],
            radius=10,
            popup=f"{city.City}: {city.temp}°C",
            color=colormap(city.temp)
        ).add_to(m)
    
    return m
```

#### **Auto-Refresh:**
```python
# Refresh every 5 seconds
st_autorefresh(interval=5000, key="weather_refresh")
```

**UI Components:**
- Header with last update time
- Interactive Folium map
- Color-coded temperature markers
- Popup information on marker click

---

## 🔄 Data Flow

```
1. Airflow Scheduler (every 5 minutes)
   ↓
2. Triggers DAG: dag_weather_update_v2
   ↓
3. Runs ETL Task
   ↓
4. weather_etl.py reads config/data/top_20_cities_india.csv
   ↓
5. For each city:
   - Calls Open-Meteo API with lat/lon
   - Receives JSON response
   - Extracts: temp, feels_like, pressure, humidity, wind_speed, wind_direction
   ↓
6. Combines all city data into DataFrame
   ↓
7. Exports to dags/weather.csv
   ↓
8. Saves metadata to dags/metadata.json
   ↓
9. Streamlit Dashboard (auto-refresh every 5s)
   - Reads dags/weather.csv
   - Reads dags/metadata.json
   - Renders updated map
   ↓
10. User sees updated temperatures on map
```

---

## 🎯 Key Technical Decisions

### **1. Why Open-Meteo API?**
- ✅ **Free** - No API key required
- ✅ **Reliable** - High uptime
- ✅ **No rate limits** for reasonable use
- ✅ **Good data quality** - Accurate weather information

**Alternative:** OpenWeatherMap (requires API key, rate limits on free tier)

### **2. Why Apache Airflow?**
- ✅ **Industry standard** for data pipelines
- ✅ **Scheduling** - Built-in cron-like scheduler
- ✅ **Monitoring** - Web UI for tracking runs
- ✅ **Retry logic** - Automatic failure handling
- ✅ **Scalability** - Can handle complex workflows

**Alternative:** Cron jobs (simpler but less features), Prefect, Dagster

### **3. Why Streamlit?**
- ✅ **Fast development** - Pure Python, no HTML/CSS/JS
- ✅ **Interactive** - Built-in widgets and auto-refresh
- ✅ **Beautiful** - Modern UI out of the box
- ✅ **Easy deployment** - Single command to run

**Alternative:** Flask/Django (more code), Dash (similar but more complex)

### **4. Why GitHub Codespaces?**
- ✅ **Zero setup** - Works immediately in browser
- ✅ **Linux environment** - Airflow compatibility
- ✅ **Free tier** - 120 hours/month
- ✅ **Accessible** - Work from anywhere
- ✅ **Pre-configured** - .devcontainer/devcontainer.json handles setup

**Alternative:** WSL2 (local), Docker (requires installation), Gitpod (similar)

### **5. Why CSV instead of Database?**
- ✅ **Simplicity** - Easy to inspect and debug
- ✅ **Small data** - Only 28 cities, ~1KB file
- ✅ **Fast** - Pandas reads CSV quickly
- ✅ **Portability** - Works anywhere

**Note:** For production with 1000s of cities, use PostgreSQL/MySQL

---

## 🔧 Configuration

### **Airflow Configuration**

**Schedule:**
```python
schedule_interval="*/5 * * * *"  # Cron expression
# Minute Hour Day Month DayOfWeek
# */5 = every 5 minutes
# * = any value
```

**Change frequency:**
- Every 10 minutes: `*/10 * * * *`
- Hourly: `0 * * * *`
- Daily at 9 AM: `0 9 * * *`

### **City Configuration**

**Add more cities:** Edit `config/data/top_20_cities_india.csv`

```csv
City,Latitude,Longitude
New City,28.6139,77.2090
```

Find coordinates: https://www.latlong.net/

### **Streamlit Configuration**

**Change refresh rate:** Edit `app/app.py`
```python
st_autorefresh(interval=10000)  # 10 seconds (milliseconds)
```

---

## 🐛 Common Issues & Solutions

### **Issue 1: "Bad Request - The referrer does not match the host"**

**Cause:** Airflow CSRF protection conflicts with Codespaces proxy

**Solution:** Already fixed! `start_codespaces.sh` creates `webserver_config.py` with:
```python
WTF_CSRF_ENABLED = False  # Disable CSRF for development
```

### **Issue 2: DAG Not Showing in Airflow**

**Cause:** DAG file not in correct location or syntax error

**Check:**
```bash
# Verify DAG location
ls dags/weather_data_dag.py

# Check for syntax errors
python dags/weather_data_dag.py

# Check Airflow logs
tail -f logs/scheduler/latest/scheduler.log
```

### **Issue 3: No Data in Streamlit**

**Cause:** ETL hasn't run yet or CSV not generated

**Solution:**
```bash
# Manually run ETL
python run_etl.py

# Or trigger DAG in Airflow UI
# Go to Airflow → dag_weather_update_v2 → Click Play button
```

### **Issue 4: Port Not Accessible**

**Cause:** Port forwarding not set up in Codespaces

**Solution:**
1. Click "PORTS" tab at bottom of VS Code
2. If port missing, click "Forward a Port"
3. Enter port number (8080 or 7751)
4. Click globe icon to open

---

## 📊 Monitoring & Debugging

### **Check Service Status:**
```bash
# See running processes
ps aux | grep -E 'airflow|streamlit'

# Check port listeners
netstat -tuln | grep -E '8080|7751'
```

### **View Logs:**
```bash
# Airflow scheduler logs
tail -f logs/scheduler/latest/scheduler.log

# Airflow webserver logs
tail -f logs/dag_id=dag_weather_update_v2/run_id=*/task_id=*/attempt=*.log

# Streamlit logs (if redirected)
tail -f streamlit.log
```

### **Test API Connection:**
```bash
# Test Open-Meteo API
curl "https://api.open-meteo.com/v1/forecast?latitude=28.7041&longitude=77.1025&current=temperature_2m"
```

### **Airflow CLI Commands:**
```bash
# List all DAGs
airflow dags list

# Test DAG
airflow dags test dag_weather_update_v2

# Trigger DAG manually
airflow dags trigger dag_weather_update_v2

# View DAG runs
airflow dags list-runs -d dag_weather_update_v2
```

---

## 🚀 Performance Considerations

### **Current Performance:**
- **28 cities** × **~200ms API call** = **~5.6 seconds per run**
- **Runs every 5 minutes** = **288 runs/day**
- **Data size:** ~1KB per export
- **Total daily data:** ~288KB

### **Scaling Considerations:**

**For 100+ cities:**
- Add **parallelization** to API calls (asyncio/concurrent.futures)
- Consider **caching** to reduce API calls
- Use **database** instead of CSV (PostgreSQL recommended)

**For production:**
- Enable **Celery Executor** for distributed task execution
- Add **retry logic** with exponential backoff
- Implement **data validation** (check for nulls, ranges)
- Add **alerting** (email on DAG failure)
- Use **PostgreSQL** for Airflow metadata DB

---

## 🎤 Interview Questions & Answers

### **Q1: Explain the ETL process in your pipeline.**

**Answer:**
"Our ETL pipeline runs every 5 minutes via Airflow. In the **Extract** phase, we fetch weather data from Open-Meteo API for 28 Indian cities using their latitude and longitude. The **Transform** phase processes the JSON responses into a structured DataFrame with columns for temperature, humidity, wind speed, etc. Finally, the **Load** phase exports this data to a CSV file and saves metadata with timestamps for tracking."

### **Q2: Why did you choose Apache Airflow?**

**Answer:**
"Airflow is industry-standard for data orchestration. It provides built-in scheduling with cron expressions, a web UI for monitoring, automatic retry logic for failures, and scalability for complex workflows. Compared to simple cron jobs, Airflow gives us better observability and reliability. For this project, it handles our 5-minute scheduling and provides visual monitoring of each run."

### **Q3: How does your system handle API failures?**

**Answer:**
"We have multiple layers of error handling. First, the ETL code wraps API calls in try-except blocks and returns default values (zeros) on failure. Second, Airflow provides automatic retry logic - if a task fails, it can retry with configurable delays. Third, we use timeouts (10 seconds) on API calls to prevent hanging. In production, I'd add alerting to notify on repeated failures."

### **Q4: How would you scale this to 1000 cities?**

**Answer:**
"For 1000 cities, I'd make several changes:
1. **Parallelize API calls** using asyncio or ThreadPoolExecutor to fetch multiple cities concurrently
2. **Switch to PostgreSQL** from CSV for better performance with larger datasets
3. **Add caching** with Redis to reduce redundant API calls
4. **Batch processing** - split cities into chunks and process in parallel using Airflow's dynamic task mapping
5. **Monitoring** - add metrics for API latency and failure rates
6. **Rate limiting** - implement backoff if we hit API limits"

### **Q5: Explain the Codespaces architecture.**

**Answer:**
"Codespaces is GitHub's cloud-based development environment. It provisions a Linux container in Azure with our project pre-configured. The `.devcontainer/devcontainer.json` file defines the environment - it installs Python 3.11, all dependencies, and forwards ports 8080 and 7751. When I access these ports from my browser, Codespaces proxies the connection to the container. This solves the Airflow Windows compatibility issue while providing a consistent environment accessible from anywhere."

### **Q6: What's the difference between your DAG and traditional cron jobs?**

**Answer:**
"Cron jobs are simple schedulers that run commands at specific times, but they lack visibility, dependency management, and error handling. Our Airflow DAG provides:
1. **Web UI** - visual monitoring of runs, logs, and failures
2. **Task dependencies** - define which tasks must run before others
3. **Retry logic** - automatic retries with exponential backoff
4. **Backfilling** - rerun historical data if needed
5. **Dynamic workflows** - generate tasks based on configuration
6. **State management** - track success/failure/running states"

### **Q7: How do you ensure data quality?**

**Answer:**
"Currently, we validate at the API response level - checking for 200 status codes and handling exceptions. For production, I'd add:
1. **Schema validation** - ensure all expected fields exist
2. **Range checks** - temperature between -50 and 60°C, humidity 0-100%
3. **Null checks** - no missing critical fields
4. **Freshness checks** - data timestamp within expected range
5. **Anomaly detection** - flag sudden temperature changes >20°C
6. **Data quality metrics** - track completion rates and accuracy over time"

---

## 📚 Technologies Deep Dive

### **Apache Airflow**
- **Version:** 2.10.3
- **Architecture:** Webserver (UI) + Scheduler (trigger) + Executor (run tasks)
- **Database:** SQLite (dev), PostgreSQL (prod recommended)
- **Our use:** Schedule ETL every 5 minutes, monitor runs

### **Streamlit**
- **Version:** Latest
- **Framework:** Python-based web framework
- **Rendering:** Converts Python to HTML/CSS/JS
- **Our use:** Real-time dashboard with auto-refresh

### **Folium**
- **Based on:** Leaflet.js (JavaScript mapping library)
- **Integration:** Generates HTML maps in Python
- **Our use:** Interactive map with temperature markers

### **Open-Meteo API**
- **Type:** RESTful API
- **Authentication:** None required
- **Rate limits:** Reasonable for non-commercial use
- **Data source:** Global weather models (GFS, ICON)

---

## 🎓 Learning Resources

**Apache Airflow:**
- Official Docs: https://airflow.apache.org/docs/
- Tutorial: https://airflow.apache.org/docs/apache-airflow/stable/tutorial.html

**Streamlit:**
- Official Docs: https://docs.streamlit.io/
- Gallery: https://streamlit.io/gallery

**Data Engineering:**
- Book: "Fundamentals of Data Engineering" by Joe Reis
- Course: "Data Engineering Zoomcamp" (free)

---

## 📝 Project Statistics

- **Lines of Code:** ~500 (Python)
- **Files:** 15 core files
- **API Calls:** 288/day (every 5 min × 24 hours)
- **Data Generated:** ~288KB/day
- **Cities Monitored:** 28
- **Technologies Used:** 7+
- **Deployment Time:** <5 minutes

---

## ✅ Project Highlights for Resume/Portfolio

1. **Built end-to-end data pipeline** with Apache Airflow for orchestration
2. **Automated data collection** every 5 minutes using scheduled DAGs
3. **Interactive dashboard** with Streamlit and Folium for real-time visualization
4. **Cloud deployment** on GitHub Codespaces for accessibility
5. **RESTful API integration** with Open-Meteo for weather data
6. **Data processing** with Pandas for 28+ cities
7. **DevOps setup** with containerized development environment

---

This summary covers all aspects of the project for technical discussions, interviews, and documentation. Keep it handy for reference!
