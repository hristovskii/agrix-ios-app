import Foundation
import Testing
import UIKit
@testable import Agrix

/// Decodes the bundled JSON files, which are also the samples in docs/API_CONTRACTS.md.
@MainActor
struct DecodingTests {
    @Test func plantNetIdentifyMapsToMatches() throws {
        let matches = try BundleJSON.decode(PlantNetIdentifyResponse.self, named: "plantnet_identify").matches
        #expect(matches.count == 3)
        let top = try #require(matches.first)
        #expect(top.title == "Tomato")
        #expect(top.subtitle == "Solanum lycopersicum L.")
        #expect(top.family == "Solanaceae")
        #expect(top.score == 0.87412)
        #expect(top.referenceImageURLs.count == 2)
        #expect(matches[1].referenceImageURLs.isEmpty)
    }

    @Test func plantNetDiseasesMapToMatches() throws {
        let matches = try BundleJSON.decode(PlantNetDiseaseResponse.self, named: "plantnet_diseases").matches
        #expect(matches.map(\.subtitle) == ["PHYTIN", "ALTESO", "SEPTLY"])
        #expect(matches[0].title == "Phytophthora infestans (late blight)")
        #expect(matches[0].family == nil)
        #expect(!matches[0].isUncertain)
        #expect(matches[2].isUncertain)
    }

    @Test func openMeteoMapsToCurrentWeather() throws {
        let weather = try BundleJSON.decode(OpenMeteoResponse.self, named: "openmeteo_current").currentWeather
        #expect(weather.temperatureC == 18.4)
        #expect(weather.humidity == 88)
        #expect(weather.condition.label == "Rain")
        #expect(weather.fungalRisk == .high)
    }

    @Test func everyMockDiseaseHasCareAdvice() throws {
        let entries = try BundleJSON.decode([String: DiseaseCare].self, named: "disease_care")
        for code in ["PHYTIN", "ALTESO", "SEPTLY", "default"] {
            #expect(entries[code] != nil, "missing care advice for \(code)")
        }
        #expect(DiseaseCareGuide.care(forEPPOCode: "UNKNOWN") == entries["default"])
    }

    @Test func cropSeedsAreCompleteAndHaveImages() throws {
        let seeds = try BundleJSON.decode([CropSeed].self, named: "crops")
        #expect(seeds.count == 8)
        #expect(Set(seeds.map(\.id)).count == seeds.count)
        #expect(seeds.filter { $0.category == .fruit }.count == 4)
        for seed in seeds {
            if let name = seed.localImageName {
                #expect(UIImage(named: name) != nil, "missing asset \(name)")
            } else {
                #expect(seed.remoteImageURL.flatMap(URL.init(string:)) != nil, "\(seed.name) has no image")
            }
        }
    }
}
