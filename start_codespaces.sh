#!/bin/bash
# Startup script for GitHub Codespaces

echo "========================================="
echo "Real-Time Weather Data Pipeline Setup"
echo "========================================="
echo ""

# Set AIRFLOW_HOME
export AIRFLOW_HOME=$(pwd)
echo "✓ AIRFLOW_HOME set to: $AIRFLOW_HOME"

# Create webserver config for Codespaces (fixes CSRF issue)
echo ""
echo "Creating Airflow webserver configuration..."
cat > webserver_config.py << 'EOF'
import os
from airflow import configuration as conf
from flask_appbuilder.security.manager import AUTH_DB

basedir = os.path.abspath(os.path.dirname(__file__))

# Disable CSRF protection for GitHub Codespaces
WTF_CSRF_ENABLED = False
WTF_CSRF_TIME_LIMIT = None

AUTH_TYPE = AUTH_DB
AUTH_ROLE_ADMIN = 'Admin'
AUTH_USER_REGISTRATION = True
AUTH_USER_REGISTRATION_ROLE = "Public"

# Allow iframes and disable host checking for Codespaces
SESSION_COOKIE_SAMESITE = None
SESSION_COOKIE_SECURE = False
SESSION_COOKIE_HTTPONLY = True
EOF
echo "✓ Webserver config created"

# Initialize Airflow database
if [ ! -f "airflow.db" ]; then
    echo ""
    echo "Initializing Airflow database..."
    airflow db init

    echo ""
    echo "Creating admin user..."
    airflow users create \
        --username admin \
        --firstname Admin \
        --lastname User \
        --role Admin \
        --email admin@example.com \
        --password admin

    echo "✓ Airflow setup complete!"
fi

echo ""
echo "========================================="
echo "Starting Services..."
echo "========================================="
echo ""

# Start Airflow webserver in background
echo "Starting Airflow webserver on port 8080..."
airflow webserver --port 8080 &

# Wait a bit for webserver to initialize
sleep 3

# Start Airflow scheduler in background
echo "Starting Airflow scheduler..."
airflow scheduler &

# Wait a bit for scheduler to initialize
sleep 3

# Fetch initial weather data
echo ""
echo "Fetching initial weather data..."
python run_etl.py

# Start Streamlit
echo ""
echo "Starting Streamlit dashboard on port 7751..."
cd app && streamlit run app.py --server.port 7751 --server.headless true &

echo ""
echo "========================================="
echo "✓ All Services Started!"
echo "========================================="
echo ""
echo "Access your applications:"
echo "  • Airflow UI:  Port 8080 (username: admin, password: admin)"
echo "  • Streamlit:   Port 7751"
echo ""
echo "GitHub Codespaces will show port forwarding notifications."
echo "Click on the notifications to open the apps in your browser!"
echo ""
echo "To stop all services: pkill -f 'airflow|streamlit'"
echo ""
