# About the App
A simple Rails API that returns current and daily weather for a given city/state/zip. It uses Open-Meteo for weather and OpenStreetMap Nominatim for geocoding. Results are cached per zip for 30 minutes.

# How to use
- Setup: bundle install
- Run: rails s (http://localhost:3000)
- Request: GET /weather?weather[city]=New+York&weather[state]=NY&weather[zip]=10001
  Example:
  curl "http://localhost:3000/weather?weather[city]=New%20York&weather[state]=NY&weather[zip]=10001"
- Response (example):
  {
    "temperature": "22°C",
    "is_day": 1,
    "max_temperature": "28°C",
    "min_temperature": "18°C"
  }
- If cached: same payload plus { "from_cache": true }

# Test coverage
- RSpec request specs cover WeatherController:
  - returns cached weather
  - geolocation error -> 400
  - weather service error -> 400
  - success caches and returns data
- Run tests: bundle exec rspec
