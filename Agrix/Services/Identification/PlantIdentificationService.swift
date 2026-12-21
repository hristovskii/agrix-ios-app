import Foundation

/// Identifies the plant species in a JPEG photo.
protocol PlantIdentificationService {
    func identify(image: Data, organ: Organ) async throws -> [IdentificationMatch]
}

/// Returns the bundled sample response after a short, realistic delay.
struct MockPlantIdentificationService: PlantIdentificationService {
    func identify(image: Data, organ: Organ) async throws -> [IdentificationMatch] {
        try await Task.sleep(for: .seconds(1.5))
        return try BundleJSON.decode(PlantNetIdentifyResponse.self, named: "plantnet_identify").matches
    }
}

// [REQ-4] External API: Pl@ntNet plant identification (multipart image upload)
struct LivePlantIdentificationService: PlantIdentificationService {
    var baseURL = PlantNetRequest.baseURL
    let apiKey: String?
    var client = APIClient()

    func identify(image: Data, organ: Organ) async throws -> [IdentificationMatch] {
        let request = PlantNetRequest.make(baseURL: baseURL, path: "identify/all", apiKey: apiKey, image: image, organ: organ)
        return try await client.send(request, as: PlantNetIdentifyResponse.self).matches
    }
}
