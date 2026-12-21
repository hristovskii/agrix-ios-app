import Foundation

/// Open-Meteo `/v1/forecast` response with `current=…` (docs/API_CONTRACTS.md).
nonisolated struct OpenMeteoResponse: Decodable {
    let timezone: String
    let current: Current

    struct Current: Decodable {
        /// Local time without an offset, e.g. "2026-12-21T12:15".
        let time: String
        let temperature2m: Double
        let relativeHumidity2m: Double
        let precipitation: Double
        let weatherCode: Int
        let windSpeed10m: Double

        enum CodingKeys: String, CodingKey {
            case time, precipitation
            case temperature2m = "temperature_2m"
            case relativeHumidity2m = "relative_humidity_2m"
            case weatherCode = "weather_code"
            case windSpeed10m = "wind_speed_10m"
        }
    }

    var currentWeather: CurrentWeather {
        CurrentWeather(
            temperatureC: current.temperature2m,
            humidity: current.relativeHumidity2m,
            precipitationMM: current.precipitation,
            windKmh: current.windSpeed10m,
            condition: WeatherCondition(wmoCode: current.weatherCode),
            observedAt: current.time
        )
    }
}
