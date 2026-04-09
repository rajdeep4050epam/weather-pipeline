"""
Airflow Webserver Configuration for GitHub Codespaces

This configuration file fixes the "Bad Request - The referrer does not match the host"
error that occurs when running Airflow in GitHub Codespaces or other proxy environments.

The file is automatically created by start_codespaces.sh, but is included here as reference.
"""

import os
from airflow import configuration as conf
from flask_appbuilder.security.manager import AUTH_DB

basedir = os.path.abspath(os.path.dirname(__file__))

# Disable CSRF protection for GitHub Codespaces
# This is safe in Codespaces since it's a private development environment
WTF_CSRF_ENABLED = False
WTF_CSRF_TIME_LIMIT = None

# Authentication configuration
AUTH_TYPE = AUTH_DB
AUTH_ROLE_ADMIN = 'Admin'
AUTH_USER_REGISTRATION = True
AUTH_USER_REGISTRATION_ROLE = "Public"

# Session cookie configuration for proxy environments
SESSION_COOKIE_SAMESITE = None
SESSION_COOKIE_SECURE = False
SESSION_COOKIE_HTTPONLY = True

# Note: For production deployments, you should enable CSRF protection
# and configure proper reverse proxy settings
