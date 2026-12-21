import Foundation
import SwiftData

/// One entry of the bundled crops.json.
nonisolated struct CropSeed: Decodable, Sendable {
    let id: Int
    let name: String
    let category: CropCategory
    let summary: String
    let scientificName: String
    let family: String
    let originRegion: String
    let harvestSeason: String
    let watering: String
    let sunlight: String
    let nutritionalInfo: String
    let culinaryUses: [String]
    let localImageName: String?
    let remoteImageURL: String?
}

// [REQ-8] SwiftData + UserDefaults: copy crops.json into SwiftData once; the seeded version lives in UserDefaults
enum LibrarySeeder {
    /// Bump when crops.json changes.
    static let currentVersion = 1

    static func seedIfNeeded(
        context: ModelContext, settings: SettingsStore,
        language: String = Bundle.main.preferredLocalizations.first ?? "en"
    ) throws {
        // The texts are stored in one language, so they are refreshed when the app's language changes.
        guard settings.librarySeedVersion < currentVersion || settings.librarySeedLanguage != language else { return }

        let seeds = try BundleJSON.decode([CropSeed].self, named: "crops")
        let existing = Dictionary(uniqueKeysWithValues: try context.fetch(FetchDescriptor<Crop>()).map { ($0.id, $0) })
        for seed in seeds {
            if let crop = existing[seed.id] {
                crop.update(from: seed)  // keeps the favourite flag
            } else {
                context.insert(Crop(seed: seed))
            }
        }
        try context.save()
        settings.librarySeedVersion = currentVersion
        settings.librarySeedLanguage = language
    }
}
