import Foundation
import SwiftData

nonisolated enum CropCategory: String, Codable, CaseIterable, Sendable {
    case fruit
    case vegetable

    var title: String {
        switch self {
        case .fruit: "Fruits"
        case .vegetable: "Vegetables"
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

    init(
        id: Int,
        name: String,
        category: CropCategory,
        summary: String,
        scientificName: String,
        family: String,
        originRegion: String,
        harvestSeason: String,
        watering: String,
        sunlight: String,
        nutritionalInfo: String,
        culinaryUses: [String],
        localImageName: String?,
        remoteImageURL: String?
    ) {
        self.id = id
        self.name = name
        self.categoryRaw = category.rawValue
        self.summary = summary
        self.scientificName = scientificName
        self.family = family
        self.originRegion = originRegion
        self.harvestSeason = harvestSeason
        self.watering = watering
        self.sunlight = sunlight
        self.nutritionalInfo = nutritionalInfo
        self.culinaryUses = culinaryUses
        self.localImageName = localImageName
        self.remoteImageURL = remoteImageURL
        self.isFavorite = false
    }

    var category: CropCategory { CropCategory(rawValue: categoryRaw) ?? .vegetable }
}
