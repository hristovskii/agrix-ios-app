import Foundation

/// Build-time secrets that `Config/*.xcconfig` injects into Info.plist.
enum AppSecrets {
    /// nil when no key is configured; identification then falls back to mock data.
    static let plantNetAPIKey: String? = {
        let raw = Bundle.main.object(forInfoDictionaryKey: "PlantNetAPIKey") as? String ?? ""
        let key = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        // The example file's placeholder counts as "no key".
        return key.isEmpty || key == "your-plantnet-api-key" ? nil : key
    }()
}
