import Foundation

/// One part of the AI analysis. Stored inside `ScanRecord`.
nonisolated struct AnalysisSection: Codable, Hashable, Sendable {
    /// An `AnalysisTopic` raw value; a plain string so SwiftData stores it like `IdentificationMatch`.
    var topic: String
    var text: String

    var title: String { AnalysisTopic(rawValue: topic)?.title ?? topic }
}

/// What the AI is asked about. The app supplies the headings, so they are always in the app's language.
nonisolated enum AnalysisTopic: String, Sendable {
    case overview, cause, symptoms, treatment, prevention
    case growing, harvest, water, sunlight, kitchen

    static func topics(for kind: ScanKind) -> [AnalysisTopic] {
        switch kind {
        case .disease: [.overview, .cause, .symptoms, .treatment, .prevention]
        case .plant: [.overview, .growing, .water, .sunlight, .harvest, .kitchen]
        }
    }

    var title: String {
        switch self {
        case .overview: String(localized: "What it is")
        case .cause: String(localized: "Cause")
        case .symptoms: String(localized: "Symptoms")
        case .treatment: String(localized: "Treatment")
        case .prevention: String(localized: "Prevention")
        case .growing: String(localized: "Where it grows")
        case .harvest: String(localized: "Harvest")
        case .water: String(localized: "Watering")
        case .sunlight: String(localized: "Sunlight")
        case .kitchen: String(localized: "In the kitchen")
        }
    }

    /// The instruction for this part of the answer.
    var request: String {
        switch self {
        case .overview: "What it is, in plain words."
        case .cause: "What causes it: fungus, bacterium, virus, pest or growing conditions, and what helps it spread."
        case .symptoms: "Typical symptoms a grower can see, so they can compare them with their plant."
        case .treatment: "What to do now. Start with removing infected parts and changing the growing conditions. Never give doses or brand names; for any product say it must be registered for this crop locally and used as the label says."
        case .prevention: "How to prevent it next season."
        case .growing: "Origin and the climates it grows in."
        case .harvest: "When it is harvested in a temperate climate."
        case .water: "How much water it needs."
        case .sunlight: "How much sun it needs."
        case .kitchen: "Taste and common uses in the kitchen, or that it is not edible or is poisonous."
        }
    }
}
