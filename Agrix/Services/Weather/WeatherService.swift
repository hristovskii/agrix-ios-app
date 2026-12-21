import Foundation

/// Current conditions at a location, already mapped from the API's JSON.
nonisolated struct CurrentWeather: Equatable, Sendable {
    let temperatureC: Double
    /// Relative humidity in percent.
    let humidity: Double
    let precipitationMM: Double
    let windKmh: Double
    let condition: WeatherCondition
    /// Local observation time as the API sent it.
    let observedAt: String

    var fungalRisk: FungalRisk { FungalRisk.assess(temperatureC: temperatureC, humidity: humidity) }
}

protocol WeatherService {
    func current(latitude: Double, longitude: Double) async throws -> CurrentWeather
}

/// Returns the bundled Skopje sample after a short delay.
struct MockWeatherService: WeatherService {
    func current(latitude: Double, longitude: Double) async throws -> CurrentWeather {
        try await Task.sleep(for: .seconds(0.6))
        return try BundleJSON.decode(OpenMeteoResponse.self, named: "openmeteo_current").currentWeather
    }
}

// [REQ-4] External API: Open-Meteo current weather for the user's location (no key needed)
struct LiveWeatherService: WeatherService {
    var client = APIClient()

    func current(latitude: Double, longitude: Double) async throws -> CurrentWeather {
        var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
        components.queryItems = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "current", value: "temperature_2m,relative_humidity_2m,precipitation,weather_code,wind_speed_10m"),
            URLQueryItem(name: "timezone", value: "auto"),
        ]
        let request = URLRequest(url: components.url!, timeoutInterval: 15)
        return try await client.send(request, as: OpenMeteoResponse.self).currentWeather
    }
}
