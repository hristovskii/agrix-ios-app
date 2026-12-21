import Foundation

/// Builds the multipart upload request shared by plant and disease identification.
enum PlantNetRequest {
    static let baseURL = URL(string: "https://my-api.plantnet.org/v2/")!

    /// - Parameters:
    ///   - baseURL: Pl@ntNet itself, or the Agrix server, which has the same paths.
    ///   - path: `identify/all` or `diseases/identify`.
    ///   - apiKey: nil for the Agrix server, which adds its own.
    static func make(baseURL: URL = baseURL, path: String, apiKey: String?, image: Data, organ: Organ) -> URLRequest {
        var components = URLComponents(url: baseURL.appending(path: path), resolvingAgainstBaseURL: false)!
        components.queryItems = [
            URLQueryItem(name: "lang", value: "en"),
            URLQueryItem(name: "nb-results", value: "3"),
            URLQueryItem(name: "include-related-images", value: "true"),
            URLQueryItem(name: "no-reject", value: "false"),
        ]
        if let apiKey {
            components.queryItems?.append(URLQueryItem(name: "api-key", value: apiKey))
        }

        var form = MultipartFormData()
        form.addFile(name: "images", fileName: "scan.jpg", mimeType: "image/jpeg", data: image)
        form.addField(name: "organs", value: organ.rawValue)

        var request = URLRequest(url: components.url!)
        request.httpMethod = "POST"
        request.setValue(form.contentType, forHTTPHeaderField: "Content-Type")
        request.httpBody = form.finalized()
        request.timeoutInterval = 30
        return request
    }
}
