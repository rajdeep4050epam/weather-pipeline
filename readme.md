# Real-Time Weather Data Pipeline ☁️🌡️

> Automated weather data collection and visualization for 28 Indian cities using Apache Airflow and Streamlit

---

## 📺 What This Does

- 🔄 **Automatically fetches** weather data every 5 minutes using Apache Airflow
- 🗺️ **Displays real-time data** on an interactive map with Streamlit
- 🌡️ **Monitors 28 Indian cities** with temperature, humidity, wind speed, etc.
- ☁️ **Runs in the cloud** using GitHub Codespaces (no local setup!)
- 📊 **Exports data** to CSV for analysis

---

## ⚡ Quick Start (5 Minutes)

### Prerequisites
- GitHub account (free)
- Web browser
- That's it! No installation needed!

### 🚀 Steps to Run

#### 1. Fork or Clone This Repository
Click the "Fork" button at the top right, or clone directly.

#### 2. Open in GitHub Codespaces

1. Click the green **"Code"** button on GitHub
2. Select the **"Codespaces"** tab
3. Click **"Create codespace on main"**
4. Wait 2-3 minutes while everything sets up automatically

#### 3. Start All Services

Once Codespaces opens (you'll see VS Code in your browser), run in the terminal:

\`\`\`bash
./start_codespaces.sh
\`\`\`

This single command will:
- ✅ Initialize Airflow database
- ✅ Create admin user (username: \`admin\`, password: \`admin\`)
- ✅ Start Airflow webserver (port 8080)
- ✅ Start Airflow scheduler
- ✅ Fetch initial weather data
- ✅ Start Streamlit dashboard (port 7751)

#### 4. Access Your Dashboards

Look for **port forwarding notifications** in the bottom-right corner, or:

1. Click the **"PORTS"** tab at the bottom of VS Code
2. Find ports **8080** and **7751**
3. Click the **globe icon** next to each port

**Airflow UI** (Port 8080):
- Login: \`admin\` / \`admin\`
- Find DAG: \`dag_weather_update_v2\`
- Toggle it ON (unpause) and trigger it manually

**Streamlit Dashboard** (Port 7751):
- Interactive map with temperature markers
- Auto-refreshes every 5 seconds

---

## 🔧 Customization

### Change Update Frequency

Edit \`dags/weather_data_dag.py\`:

\`\`\`python
schedule_interval="*/10 * * * *"  # Every 10 minutes
\`\`\`

### Add More Cities

Edit \`config/data/top_20_cities_india.csv\`:

\`\`\`csv
City,Latitude,Longitude
Goa,15.2993,74.1240
\`\`\`

---

## 🛠️ Manual Commands

\`\`\`bash
# Fetch weather data manually
python run_etl.py

# Stop all services
pkill -f 'airflow|streamlit'

# Restart everything
./start_codespaces.sh

# View latest data
cat dags/weather.csv
\`\`\`

---

## 🐛 Troubleshooting

### Port Not Showing?

1. Click **"PORTS"** tab at the bottom of VS Code
2. Click **"Forward a Port"**
3. Enter port: \`8080\` or \`7751\`

### Airflow Login Not Working?

- Username: \`admin\`, Password: \`admin\`
- If "Bad Request" error: Run \`pkill -f airflow && ./start_codespaces.sh\`

### No Data in Streamlit?

1. Trigger the DAG manually in Airflow UI
2. Or run: \`python run_etl.py\`

---

## 📊 Technologies

| Component | Technology | Purpose |
|-----------|-----------|---------|
| **Orchestration** | Apache Airflow 2.10.3 | Workflow scheduling & monitoring |
| **Visualization** | Streamlit | Interactive web dashboard |
| **Data Processing** | Pandas | Data transformation |
| **Mapping** | Folium | Interactive map rendering |
| **API** | Open-Meteo | Free weather data source |
| **Language** | Python 3.11 | Core programming |
| **Deployment** | GitHub Codespaces | Cloud dev environment |

---

## 📚 Documentation

- **[SUMMARY.md](SUMMARY.md)** - Complete technical deep-dive, architecture, and interview Q&A
- **[CODESPACES_SETUP.md](CODESPACES_SETUP.md)** - Detailed Codespaces setup guide
- **[DEPLOYMENT_OPTIONS.md](DEPLOYMENT_OPTIONS.md)** - Deployment options comparison

---

## 🌟 Features

✅ **No API Key Required** - Uses free Open-Meteo API  
✅ **Zero Local Setup** - Runs entirely in GitHub Codespaces  
✅ **Automatic Scheduling** - Airflow fetches data every 5 minutes  
✅ **Real-Time Visualization** - Interactive map with live updates  
✅ **Production-Ready** - Proper error handling and logging  
✅ **Scalable** - Easy to add more cities or features  

---

## 📝 License

Apache License 2.0

---

**Built with ❤️ using Apache Airflow, Streamlit, and GitHub Codespaces**

*Perfect for learning data engineering, building portfolios, and real-time data visualization!*
