# About the App
This app provides the current temperature, as well as the minimum and maximum temperatures of the day for a given location, plus a 5-day future forecast.  
It fetches weather data using external APIs and supports caching for faster repeated queries.

Simply provide a location (city, state, zip) and receive up-to-date weather information including:
- Current temperature
- Minimum temperature of the day
- Maximum temperature of the day
- 5-day forecast (date, min and max per day)
Results are cached per zip for 30 minutes.

# How to use
- Setup: bundle install
- Run: rails s (http://localhost:3000)
- Request: GET /weather?weather[city]=New+York&weather[state]=NY&weather[zip]=10001
  Examples:
  curl "http://localhost:3000/weather?weather[city]=New%20York&weather[state]=NY&weather[zip]=10001"
  
  curl "http://localhost:3000/weather?weather[city]=San%20Francisco&weather[state]=CA&weather[zip]=94103"
  
  curl "http://localhost:3000/weather?weather[city]=Seattle&weather[state]=WA&weather[zip]=98101"
- Response (example):
  {
    "temperature": "22°C",
    "is_day": 1,
    "max_temperature": "28°C",
    "min_temperature": "18°C"
  }
- If cached: same payload plus { "from_cache": true }
