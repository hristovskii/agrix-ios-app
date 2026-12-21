import Foundation

// Pl@ntNet v2 response shapes (docs/API_CONTRACTS.md). Only the fields the app uses are decoded.

/// `POST /v2/identify/{project}`
nonisolated struct PlantNetIdentifyResponse: Decodable {
    let bestMatch: String
    let results: [Result]

    struct Result: Decodable {
        let score: Double
        let species: Species
        /// Present only with `include-related-images=true`.
        let images: [PlantNetImage]?
    }

    struct Species: Decodable {
        let scientificNameWithoutAuthor: String
        let scientificName: String
        let commonNames: [String]
        let family: Taxon
    }

    struct Taxon: Decodable {
        let scientificName: String
    }

    var matches: [IdentificationMatch] {
        results.map { result in
            IdentificationMatch(
                title: result.species.commonNames.first ?? result.species.scientificNameWithoutAuthor,
                subtitle: result.species.scientificName,
                family: result.species.family.scientificName,
                score: result.score,
                referenceImageURLs: result.images?.map(\.url.m) ?? []
            )
        }
    }
}

/// `POST /v2/diseases/identify`
nonisolated struct PlantNetDiseaseResponse: Decodable {
    let results: [Result]

    struct Result: Decodable {
        /// EPPO code, for example "PHYTIN".
        let name: String
        let score: Double
        /// Human-readable label.
        let description: String?
        let images: [PlantNetImage]?
    }

    var matches: [IdentificationMatch] {
        results.map { result in
            IdentificationMatch(
                title: result.description ?? result.name,
                subtitle: result.name,
                family: nil,
                score: result.score,
                referenceImageURLs: result.images?.map(\.url.m) ?? []
            )
        }
    }
}

/// A related reference image; `url.m` is the medium size.
nonisolated struct PlantNetImage: Decodable {
    let url: URLs

    struct URLs: Decodable {
        let m: String
    }
}
