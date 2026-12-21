import Foundation

/// Errors from the external APIs, with messages written for the user.
nonisolated enum APIError: LocalizedError, Equatable {
    case badRequest
    case unauthorized
    case notFound
    case payloadTooLarge
    case rateLimited
    /// The service explained the problem itself (Open-Meteo sends `{"error": true, "reason": …}`).
    case service(String)
    case server(Int)
    case network
    case decoding

    /// Maps an HTTP status (and Open-Meteo's error body, if present) to an error.
    init(status: Int, body: Data) {
        struct ReasonBody: Decodable { let reason: String }
        switch status {
        case 401, 403: self = .unauthorized
        case 404: self = .notFound
        case 413: self = .payloadTooLarge
        case 429: self = .rateLimited
        default:
            if let reason = try? JSONDecoder().decode(ReasonBody.self, from: body).reason {
                self = .service(reason)
            } else if status == 400 {
                self = .badRequest
            } else {
                self = .server(status)
            }
        }
    }

    var errorDescription: String? {
        switch self {
        case .badRequest: String(localized: "The photo could not be processed. Try another one.")
        case .unauthorized: String(localized: "The Pl@ntNet API key is missing or invalid.")
        case .notFound: String(localized: "No plant recognised. Try a closer, well-lit photo of one leaf, flower or fruit.")
        case .payloadTooLarge: String(localized: "The photo is too large.")
        case .rateLimited: String(localized: "Daily identification quota reached. Try again tomorrow or turn on demo data.")
        case .service(let reason): reason
        case .server(let code): String(localized: "The service is having trouble (error \(code)). Please retry.")
        case .network: String(localized: "Something went wrong. Check your connection and retry.")
        case .decoding: String(localized: "The service sent a response Agrix could not read.")
        }
    }
}
