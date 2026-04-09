# Running in GitHub Codespaces

This project is fully configured to run in GitHub Codespaces with zero setup!

## Quick Start

### 1. Push to GitHub

```bash
# Create a new repository on GitHub.com first, then:
git add .
git commit -m "Initial commit - Real-Time Weather Data Pipeline"
git remote add origin https://github.com/YOUR_USERNAME/weather-pipeline.git
git push -u origin main
```

### 2. Open in Codespaces

1. Go to your GitHub repository
2. Click the green **"Code"** button
3. Click **"Create codespace on main"**
4. Wait 2-3 minutes for setup (automatic!)

### 3. Start Everything

In the Codespaces terminal:

```bash
# Make script executable
chmod +x start_codespaces.sh

# Run it!
./start_codespaces.sh
```

### 4. Access Your Apps

Codespaces will show port forwarding notifications:
- **Airflow UI** (Port 8080) - Click to open
  - Username: `admin`
  - Password: `admin`
- **Streamlit Dashboard** (Port 7751) - Click to open

## What Happens Automatically?

✅ Python 3.11 environment
✅ All dependencies installed
✅ Airflow database initialized
✅ Admin user created (username: admin, password: admin)
✅ Airflow webserver config (fixes CSRF issues in Codespaces)
✅ Ports forwarded to your browser
✅ VS Code with Python extensions

## Manual Commands

### Fetch Weather Data Manually
```bash
python run_etl.py
```

### Start Services Individually
```bash
# Airflow webserver
export AIRFLOW_HOME=$(pwd)
airflow webserver --port 8080 &

# Airflow scheduler
airflow scheduler &

# Streamlit
cd app && streamlit run app.py --server.port 7751 &
```

### Stop All Services
```bash
pkill -f 'airflow|streamlit'
```

## Benefits of Codespaces

- 🚀 **No local setup** - Everything in the cloud
- 💰 **Free tier** - 120 hours/month (2-core)
- 🐧 **Full Linux** - Airflow works perfectly
- 🌐 **Access anywhere** - Just need a browser
- 💾 **Persistent** - Your work is saved
- 🔒 **Secure** - Private to you

## Free Tier Limits

- **Personal accounts:** 120 core-hours/month (60 hours on 2-core, 30 hours on 4-core)
- **Storage:** 15 GB per codespace
- **Timeout:** Stops after 30 minutes of inactivity (saves resources)

## Troubleshooting

### "Bad Request - The referrer does not match the host"

This is fixed automatically by the startup script which creates a `webserver_config.py` file with CSRF protection disabled for Codespaces. If you still see this error:

1. Make sure you ran `./start_codespaces.sh`
2. Verify `webserver_config.py` exists in your directory
3. Restart Airflow: `pkill -f airflow && ./start_codespaces.sh`

### Ports Not Showing

If you don't see port notifications:
1. Click the "PORTS" tab at the bottom of VS Code
2. Find ports 8080 and 7751
3. Click the globe icon next to each port to open in browser

### Services Not Starting

If services fail to start:
```bash
# Check what's running
ps aux | grep -E 'airflow|streamlit'

# Stop all services
pkill -f 'airflow|streamlit'

# Restart
./start_codespaces.sh
```

## Tips

1. **Stop codespace when not using** - Saves your free hours
2. **2-core is enough** for this project
3. **Codespaces auto-saves** - No need to commit constantly
4. **Use for development** - Doesn't consume your PC resources
5. **CSRF is disabled** - This is safe for development but not for production
