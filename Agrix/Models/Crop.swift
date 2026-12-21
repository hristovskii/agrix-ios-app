import Foundation
import SwiftData

nonisolated enum CropCategory: String, Codable, CaseIterable, Sendable {
    case fruit
    case vegetable

    var title: String {
        switch self {
        case .fruit: String(localized: "Fruits")
        case .vegetable: String(localized: "Vegetables")
        }
    }
}

// [REQ-8] SwiftData: crop library entry, seeded from crops.json, with a favourite flag
@Model
final class Crop {
    @Attribute(.unique) var id: Int
    var name: String
    /// Stored as the raw string so `#Predicate` can filter on it.
    var categoryRaw: String
    var summary: String
    var scientificName: String
    var family: String
    var originRegion: String
    var harvestSeason: String
    var watering: String
    var sunlight: String
    var nutritionalInfo: String
    var culinaryUses: [String]
    /// Asset catalog image name, when the photo is bundled.
    var localImageName: String?
    /// Remote photo loaded with Kingfisher, when there is no bundled one.
    var remoteImageURL: String?
    var isFavorite: Bool

    init(seed: CropSeed) {
        id = seed.id
        categoryRaw = seed.category.rawValue
        isFavorite = false
        name = seed.name
        summary = seed.summary
        scientificName = seed.scientificName
        family = seed.family
        originRegion = seed.originRegion
        harvestSeason = seed.harvestSeason
        watering = seed.watering
        sunlight = seed.sunlight
        nutritionalInfo = seed.nutritionalInfo
        culinaryUses = seed.culinaryUses
        localImageName = seed.localImageName
        remoteImageURL = seed.remoteImageURL
    }

    /// Takes over new texts from crops.json without touching the user's favourite flag.
    func update(from seed: CropSeed) {
        categoryRaw = seed.category.rawValue
        name = seed.name
        summary = seed.summary
        scientificName = seed.scientificName
        family = seed.family
        originRegion = seed.originRegion
        harvestSeason = seed.harvestSeason
        watering = seed.watering
        sunlight = seed.sunlight
        nutritionalInfo = seed.nutritionalInfo
        culinaryUses = seed.culinaryUses
        localImageName = seed.localImageName
        remoteImageURL = seed.remoteImageURL
    }

    var category: CropCategory { CropCategory(rawValue: categoryRaw) ?? .vegetable }
}
