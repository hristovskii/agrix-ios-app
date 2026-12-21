import Foundation

/// Detects crop diseases in a JPEG photo.
protocol DiseaseIdentificationService {
    func identify(image: Data, organ: Organ) async throws -> [IdentificationMatch]
}

/// Returns the bundled sample response after a short, realistic delay.
struct MockDiseaseIdentificationService: DiseaseIdentificationService {
    func identify(image: Data, organ: Organ) async throws -> [IdentificationMatch] {
        try await Task.sleep(for: .seconds(1.5))
        return try BundleJSON.decode(PlantNetDiseaseResponse.self, named: "plantnet_diseases").matches
    }
}

// [REQ-4] External API: Pl@ntNet disease identification (multipart image upload)
struct LiveDiseaseIdentificationService: DiseaseIdentificationService {
    var baseURL = PlantNetRequest.baseURL
    let apiKey: String?
    var client = APIClient()

    func identify(image: Data, organ: Organ) async throws -> [IdentificationMatch] {
        let request = PlantNetRequest.make(baseURL: baseURL, path: "diseases/identify", apiKey: apiKey, image: image, organ: organ)
        return try await client.send(request, as: PlantNetDiseaseResponse.self).matches
    }
}
