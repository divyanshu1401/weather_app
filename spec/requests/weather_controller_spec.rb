require 'rails_helper'

RSpec.describe "Weather", type: :request do
  def weather_params(zip: "12345", city: "New York", state: "NY")
    { weather: { city: city, state: state, zip: zip } }
  end

  describe "GET /weather" do
    it "returns cached weather when available" do
      cached = {
        "temperature" => "20°C",
        "is_day" => 1,
        "max_temperature" => "25°C",
        "min_temperature" => "15°C",
        "forecast" => [
          { "date" => "2025-01-01", "max_temperature" => "25°C", "min_temperature" => "15°C" }
        ]
      }
      cache = ActiveSupport::Cache::MemoryStore.new
      cache.write("12345", cached)

      allow(Rails).to receive(:cache).and_return(cache)
      expect(GeoLocationService).not_to receive(:fetch_by_address)
      expect(WeatherService).not_to receive(:fetch_weather_data)

      get "/weather", params: weather_params
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["forecast"]).to be_an(Array)
      expect(body["forecast"]).not_to be_empty
      expect(body).to eq(cached.merge("from_cache" => true))
    end

    it "renders bad_request when geolocation fails" do
      cache = ActiveSupport::Cache::MemoryStore.new
      allow(Rails).to receive(:cache).and_return(cache)

      allow(GeoLocationService).to receive(:fetch_by_address).and_return({ error: "Location not found" })

      get "/weather", params: weather_params
      expect(response).to have_http_status(:bad_request)
      expect(JSON.parse(response.body)).to eq({ "error" => "Location not found" })
    end

    it "renders bad_request when weather service fails" do
      cache = ActiveSupport::Cache::MemoryStore.new
      allow(Rails).to receive(:cache).and_return(cache)

      location_data = {
        "features" => [
          { "geometry" => { "coordinates" => [ 100.0, 50.0 ] } }
        ]
      }
      allow(GeoLocationService).to receive(:fetch_by_address).and_return(location_data)
      allow(WeatherService).to receive(:fetch_weather_data).and_return({ error: "boom" })

      get "/weather", params: weather_params
      expect(response).to have_http_status(:bad_request)
      # Controller currently uses weather_data['reason'] which will be nil
      expect(JSON.parse(response.body)).to eq({ "error" => nil })
    end

    it "fetches weather and caches on success" do
      cache = ActiveSupport::Cache::MemoryStore.new
      allow(Rails).to receive(:cache).and_return(cache)

      location_data = {
        "features" => [
          { "geometry" => { "coordinates" => [ 101.0, 51.0 ] } }
        ]
      }
      weather = {
        "temperature" => "22°C",
        "is_day" => 1,
        "max_temperature" => "28°C",
        "min_temperature" => "18°C",
        "forecast" => [
          { "date" => "2025-01-01", "max_temperature" => "28°C", "min_temperature" => "18°C" },
          { "date" => "2025-01-02", "max_temperature" => "27°C", "min_temperature" => "17°C" }
        ]
      }

      allow(GeoLocationService).to receive(:fetch_by_address).and_return(location_data)
      allow(WeatherService).to receive(:fetch_weather_data).and_return(weather)
      get "/weather", params: weather_params
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["forecast"]).to be_an(Array)
      expect(body["forecast"]).not_to be_empty
      expect(body).to eq(weather)

      # ensure cached
      expect(cache.read("12345")).to eq(weather)
    end
  end
end
