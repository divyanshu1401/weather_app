class WeatherController < ApplicationController
  def show
    location_info = fetch_location_info
    # if weather data for this zip is cached, return it
    cached_weather = Rails.cache.read(location_info[:zip])

    if cached_weather
      return render json: cached_weather.merge(from_cache: true)
    end
    location_info_string = "#{location_info[:city]}+#{location_info[:state]}+#{location_info[:zip]}"
    location_data = GeoLocationService.fetch_by_address(location_info_string)
    if location_data[:error]
      return render json: { error: location_data[:error] }, status: :bad_request
    end
    longitude, latitude = location_data.dig("features", 0, "geometry", "coordinates")
    weather_data = WeatherService.fetch_weather_data(longitude, latitude)
    if weather_data[:error]
      render json: { error: weather_data["reason"] }, status: :bad_request
    else
      # cache the weather data for 30 minutes with key as zip
      Rails.cache.write(location_info[:zip], weather_data, expires_in: 30.minutes)
      render json: weather_data
    end
  end

  private

  def fetch_location_info
    params.require(:weather).permit(:city, :state, :zip)
  end
end
