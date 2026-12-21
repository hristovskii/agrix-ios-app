import Foundation

nonisolated struct DiseaseCare: Decodable, Equatable, Sendable {
    let treatment: String
    let prevention: String
}

/// Treatment and prevention text for diseases, keyed by EPPO code (Pl@ntNet returns no advice itself).
enum DiseaseCareGuide {
    /// Loaded once from the bundled disease_care.json; a unit test guarantees the file decodes.
    private static let entries: [String: DiseaseCare] =
        (try? BundleJSON.decode([String: DiseaseCare].self, named: "disease_care")) ?? [:]

    /// Advice for the code, or the general `default` advice for codes not in the file.
    static func care(forEPPOCode code: String) -> DiseaseCare? {
        entries[code] ?? entries["default"]
    }
}
