require "net/http"
require "json"
require "async"
require "async/http/internet"

class WeatherService
  def self.fetch_weather_data(longitude, latitude)
    Async do
      http_client = Async::HTTP::Internet.new

      current_url = "https://api.open-meteo.com/v1/forecast?latitude=#{latitude}&longitude=#{longitude}&current_weather=true"
      daily_url   = "https://api.open-meteo.com/v1/forecast?latitude=#{latitude}&longitude=#{longitude}&daily=temperature_2m_max,temperature_2m_min&timezone=auto"

      # Fetch both concurrently
      current_task = Async do
        response = http_client.get(current_url)
        JSON.parse(response.read)
      rescue StandardError => e
        { error: e.message }
      end

      daily_task = Async do
        response = http_client.get(daily_url)
        JSON.parse(response.read)
      rescue StandardError => e
        { error: e.message }
      end

      current_weather = current_task.wait
      daily_weather = daily_task.wait
      if current_weather["error"]
        return { error: "Current weather API: #{current_weather['reason'] || current_weather['error']}" }
      end

      if daily_weather["error"]
        return { error: "Daily weather API: #{daily_weather['reason'] || daily_weather['error']}" }
      end

      temperature = current_weather.dig("current_weather", "temperature")
      max_temp = daily_weather.dig("daily", "temperature_2m_max", 0)
      min_temp = daily_weather.dig("daily", "temperature_2m_min", 0)
      daily = daily_weather["daily"]
      days = daily["time"].zip(daily["temperature_2m_max"], daily["temperature_2m_min"])
      forecast = days.first(5).map do |date, max, min|
        {
          date: date,
          max_temperature: "#{max}°C",
          min_temperature: "#{min}°C"
        }
      end

      {
        temperature: "#{temperature}°C",
        is_day: current_weather.dig("current_weather", "is_day"),
        max_temperature: "#{max_temp}°C",
        min_temperature: "#{min_temp}°C",
        forecast: forecast
      }
    ensure
      http_client&.close
    end.wait
  rescue StandardError => e
    { error: e.message }
  end
end
