import pandas as pd
import requests
import configparser
import json
import os
from pathlib import Path

## Get the project root directory dynamically
## This will work on both Windows and Linux
if os.environ.get('AIRFLOW_HOME'):
    # When running in Airflow
    PROJECT_ROOT = Path(os.environ['AIRFLOW_HOME'])
else:
    # When running standalone
    PROJECT_ROOT = Path(__file__).parent.parent

## Using Open-Meteo API - No API key required!
## Load the constants
URL = f"https://api.open-meteo.com/v1/forecast"
CITIES = pd.read_csv(PROJECT_ROOT / "config" / "data" / "top_20_cities_india.csv")
COLUMNS = [
    "temp",
    "feels_like",
    "pressure",
    "humidity",
    "wind_speed",
    "wind_direction",
]


## Get the temperature data from location
def get_weather_data(lat, lon):
    """
    Fetches weather data from Open-Meteo API (free, no API key needed)
    """
    params = {
        "latitude": lat,
        "longitude": lon,
        "current": "temperature_2m,apparent_temperature,relative_humidity_2m,surface_pressure,wind_speed_10m,wind_direction_10m",
        "timezone": "Asia/Kolkata"
    }

    try:
        response = requests.get(URL, params=params, timeout=10)

        if response.status_code == 200:
            json_object = response.json()
            current = json_object.get("current", {})

            # Map Open-Meteo fields to our column names
            data = [
                current.get("temperature_2m", 0),           # temp
                current.get("apparent_temperature", 0),     # feels_like
                current.get("surface_pressure", 0),         # pressure (in hPa)
                current.get("relative_humidity_2m", 0),     # humidity (%)
                current.get("wind_speed_10m", 0),           # wind_speed (km/h)
                current.get("wind_direction_10m", 0),       # wind_direction (degrees)
            ]
            return data
        else:
            print(f"API Error: {response.status_code}")
            return [0, 0, 0, 0, 0, 0]

    except Exception as e:
        print(f"Error fetching weather data for ({lat}, {lon}): {str(e)}")
        return [0, 0, 0, 0, 0, 0]


## Get the temperature data for all the locations
def get_weather_dataframe():

    weather_df = CITIES.copy()
    weather_df["weather_data"] = weather_df.apply(
        lambda x: get_weather_data(x["Latitude"], x["Longitude"]), axis=1
    )
    weather_df[COLUMNS] = weather_df["weather_data"].to_list()
    weather_df.drop(["weather_data"], axis=1, inplace=True)

    return weather_df


def export_to_json(export_time, export_path, json_file_path):
    """
    Exports the given export time and export path to a JSON file.

    Parameters:
    - export_time (str): The time when the data was exported.
    - export_path (str): The path where the data was exported.
    - json_file_path (str): The path where the JSON file will be saved.
    """
    # Create a dictionary to hold the data
    data = {"export_time": export_time, "export_path": export_path}

    # Write the dictionary to a JSON file
    with open(json_file_path, "w") as json_file:
        json.dump(data, json_file, indent=4)  # indent for pretty printing

    print(f"Data exported to {json_file_path}")
