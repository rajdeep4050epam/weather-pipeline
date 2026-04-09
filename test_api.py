"""
Test script to verify Open-Meteo API is working
Run this to test before starting the full pipeline
"""
import requests
import json

def test_open_meteo():
    """Test Open-Meteo API with Mumbai coordinates"""
    print("Testing Open-Meteo API...")
    print("=" * 50)

    # Mumbai coordinates
    lat, lon = 19.076, 72.8777

    url = "https://api.open-meteo.com/v1/forecast"
    params = {
        "latitude": lat,
        "longitude": lon,
        "current": "temperature_2m,apparent_temperature,relative_humidity_2m,surface_pressure,wind_speed_10m,wind_direction_10m",
        "timezone": "Asia/Kolkata"
    }

    try:
        print(f"\nFetching weather data for Mumbai ({lat}, {lon})...")
        response = requests.get(url, params=params, timeout=10)

        if response.status_code == 200:
            data = response.json()
            current = data.get("current", {})

            print("\n[SUCCESS] API Request Successful!")
            print("=" * 50)
            print(f"Temperature: {current.get('temperature_2m')} C")
            print(f"Feels Like: {current.get('apparent_temperature')} C")
            print(f"Humidity: {current.get('relative_humidity_2m')}%")
            print(f"Pressure: {current.get('surface_pressure')} hPa")
            print(f"Wind Speed: {current.get('wind_speed_10m')} km/h")
            print(f"Wind Direction: {current.get('wind_direction_10m')} degrees")
            print(f"Time: {current.get('time')}")
            print("=" * 50)
            print("\n*** Open-Meteo API is working perfectly! ***")
            print("You can now run the full pipeline.\n")
            return True
        else:
            print(f"\n[ERROR] API Error: {response.status_code}")
            print(f"Response: {response.text}")
            return False

    except Exception as e:
        print(f"\n[ERROR] {str(e)}")
        return False

if __name__ == "__main__":
    test_open_meteo()
