import Foundation

/// A simple rule of thumb for fungal disease pressure: long leaf wetness at mild temperatures
/// favours blights and mildews. Shown with a disclaimer; it is not agronomic advice.
nonisolated enum FungalRisk: String, Sendable {
    case low, medium, high

    static func assess(temperatureC: Double, humidity: Double) -> FungalRisk {
        if humidity >= 85 && (15...25).contains(temperatureC) { return .high }
        if humidity >= 70 { return .medium }
        return .low
    }

    var title: String {
        switch self {
        case .high: String(localized: "High")
        case .medium: String(localized: "Medium")
        case .low: String(localized: "Low")
        }
    }

    var advice: String {
        switch self {
        case .high: String(localized: "Humid and mild: check leaves for spots today and avoid wetting foliage.")
        case .medium: String(localized: "Some risk: water at the base and keep an eye on lower leaves.")
        case .low: String(localized: "Conditions are unfavourable for fungal diseases right now.")
        }
    }
}
