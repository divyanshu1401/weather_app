class WeatherService
  def self.fetch_weather_data(longitude, latitude)
    # Fetch current weather
    url = URI("https://api.open-meteo.com/v1/forecast?latitude=#{latitude}&longitude=#{longitude}&current_weather=true")
    response = Net::HTTP.get(url)
    weather_data = JSON.parse(response)
    if weather_data['error']
      return { error: weather_data['reason'] }
    end

    # Fetch daily weather (max/min temp)
    daily_url = URI("https://api.open-meteo.com/v1/forecast?latitude=#{latitude}&longitude=#{longitude}&daily=temperature_2m_max,temperature_2m_min&timezone=auto")
    daily_response = Net::HTTP.get(daily_url)
    daily_data = JSON.parse(daily_response)
    max_temp = daily_data.dig('daily', 'temperature_2m_max', 0)
    min_temp = daily_data.dig('daily', 'temperature_2m_min', 0)

    temperature = weather_data.dig('current_weather', 'temperature')
    weather_data['current_weather']['temperature'] = "#{temperature}°C"
    {
      "temperature": weather_data['current_weather']['temperature'],

      "is_day": weather_data['current_weather']['is_day'],
      "max_temperature": "#{max_temp}°C",
      "min_temperature": "#{min_temp}°C"
    }
  rescue StandardError => e
    { error: e.message }
  end
end