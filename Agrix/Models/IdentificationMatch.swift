/// One identification candidate, already mapped from the API's JSON. Stored inside `ScanRecord`.
nonisolated struct IdentificationMatch: Codable, Hashable, Sendable {
    /// Common name for plants, human-readable label for diseases.
    var title: String
    /// Scientific name for plants, EPPO code for diseases.
    var subtitle: String
    var family: String?
    /// Confidence from 0 to 1.
    var score: Double
    var referenceImageURLs: [String]

    /// Below this score the UI labels a match "Uncertain" (the Agrix website's 30 % rule).
    static let uncertainThreshold = 0.3

    var isUncertain: Bool { score < Self.uncertainThreshold }
}
