require "net/http"
require "json"

class GeoLocationService
  BASE_URL = "https://nominatim.openstreetmap.org/search"
  def self.fetch_by_address(address)
    url = URI("#{BASE_URL}?q=#{address}&format=geojson&limit=1")
    response = JSON.parse(Net::HTTP.get(url))
    if response["features"].empty?
      return { error: "Location not found" }
    end
    response
  rescue StandardError => e
    { error: e.message }
  end
end
