/// A readable label and SF Symbol for an Open-Meteo WMO weather code.
nonisolated struct WeatherCondition: Equatable, Sendable {
    let label: String
    let symbolName: String

    init(wmoCode: Int) {
        switch wmoCode {
        case 0: (label, symbolName) = ("Clear sky", "sun.max")
        case 1, 2: (label, symbolName) = ("Partly cloudy", "cloud.sun")
        case 3: (label, symbolName) = ("Overcast", "cloud")
        case 45, 48: (label, symbolName) = ("Fog", "cloud.fog")
        case 51...57: (label, symbolName) = ("Drizzle", "cloud.drizzle")
        case 61...67, 80...82: (label, symbolName) = ("Rain", "cloud.rain")
        case 71...77, 85, 86: (label, symbolName) = ("Snow", "cloud.snow")
        case 95...99: (label, symbolName) = ("Thunderstorm", "cloud.bolt.rain")
        default: (label, symbolName) = ("Unknown", "questionmark.circle")
        }
    }
}
