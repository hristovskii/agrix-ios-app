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
    /// Bump when crops.json gains new crops.
    static let currentVersion = 1

    static func seedIfNeeded(context: ModelContext, settings: SettingsStore) throws {
        guard settings.librarySeedVersion < currentVersion else { return }

        let seeds = try BundleJSON.decode([CropSeed].self, named: "crops")
        let existingIDs = Set(try context.fetch(FetchDescriptor<Crop>()).map(\.id))
        // Only add missing crops, so favourites on existing ones survive a version bump.
        for seed in seeds where !existingIDs.contains(seed.id) {
            context.insert(Crop(
                id: seed.id,
                name: seed.name,
                category: seed.category,
                summary: seed.summary,
                scientificName: seed.scientificName,
                family: seed.family,
                originRegion: seed.originRegion,
                harvestSeason: seed.harvestSeason,
                watering: seed.watering,
                sunlight: seed.sunlight,
                nutritionalInfo: seed.nutritionalInfo,
                culinaryUses: seed.culinaryUses,
                localImageName: seed.localImageName,
                remoteImageURL: seed.remoteImageURL
            ))
        }
        try context.save()
        settings.librarySeedVersion = currentVersion
    }
}
