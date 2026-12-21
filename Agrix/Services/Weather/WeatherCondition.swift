import Foundation
/// A readable label and SF Symbol for an Open-Meteo WMO weather code.
nonisolated struct WeatherCondition: Equatable, Sendable {
    let label: String
    let symbolName: String

    init(wmoCode: Int) {
        switch wmoCode {
        case 0: (label, symbolName) = (String(localized: "Clear sky"), "sun.max")
        case 1, 2: (label, symbolName) = (String(localized: "Partly cloudy"), "cloud.sun")
        case 3: (label, symbolName) = (String(localized: "Overcast"), "cloud")
        case 45, 48: (label, symbolName) = (String(localized: "Fog"), "cloud.fog")
        case 51...57: (label, symbolName) = (String(localized: "Drizzle"), "cloud.drizzle")
        case 61...67, 80...82: (label, symbolName) = (String(localized: "Rain"), "cloud.rain")
        case 71...77, 85, 86: (label, symbolName) = (String(localized: "Snow"), "cloud.snow")
        case 95...99: (label, symbolName) = (String(localized: "Thunderstorm"), "cloud.bolt.rain")
        default: (label, symbolName) = (String(localized: "Unknown"), "questionmark.circle")
        }
    }
}
