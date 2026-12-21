import Foundation

/// Build-time secrets that `Config/*.xcconfig` injects into Info.plist.
enum AppSecrets {
    /// nil when no key is configured; identification then falls back to mock data.
    static let plantNetAPIKey = key(named: "PlantNetAPIKey")
    /// nil when no key is configured; live results then come without an AI analysis.
    static let geminiAPIKey = key(named: "GeminiAPIKey")

    private static func key(named name: String) -> String? {
        let raw = Bundle.main.object(forInfoDictionaryKey: name) as? String ?? ""
        let key = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        // The example file's placeholders ("your-…") count as "no key".
        return key.isEmpty || key.hasPrefix("your-") ? nil : key
    }
}
