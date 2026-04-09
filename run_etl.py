#!/usr/bin/env python3
"""
Run the weather ETL script directly to generate fresh weather data
"""
import sys
from pathlib import Path
from datetime import datetime

# Add the dags directory to the path
sys.path.insert(0, str(Path(__file__).parent / "dags"))

from weather_etl import get_weather_dataframe, export_to_json

def main():
    print("=" * 50)
    print("Fetching weather data from Open-Meteo API...")
    print("=" * 50)

    # Get weather data
    weather_df = get_weather_dataframe()

    # Export to CSV
    output_path = Path(__file__).parent / "dags" / "weather.csv"
    weather_df.to_csv(output_path, index=False)
    print(f"\n[OK] Weather data saved to: {output_path}")
    print(f"[OK] Total cities: {len(weather_df)}")

    # Export metadata
    export_time = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    json_path = Path(__file__).parent / "dags" / "metadata.json"
    export_to_json(export_time, str(output_path), str(json_path))

    print(f"\n[OK] Metadata saved to: {json_path}")
    print(f"[OK] Export time: {export_time}")

    # Display sample data
    print("\n" + "=" * 50)
    print("Sample Weather Data:")
    print("=" * 50)
    print(weather_df[["City", "temp", "humidity", "wind_speed"]].head(10).to_string(index=False))
    print("\n[OK] ETL complete!")

if __name__ == "__main__":
    main()
