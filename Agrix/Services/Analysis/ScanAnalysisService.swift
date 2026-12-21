import Foundation

/// Explains an identification result in words.
protocol ScanAnalysisService {
    /// - Parameter matches: best match first; never empty.
    func analyse(kind: ScanKind, matches: [IdentificationMatch]) async throws -> [AnalysisSection]
}

/// Returns the bundled sample text, which describes the bundled sample results.
struct MockScanAnalysisService: ScanAnalysisService {
    func analyse(kind: ScanKind, matches: [IdentificationMatch]) async throws -> [AnalysisSection] {
        try await Task.sleep(for: .seconds(1))
        let texts = try BundleJSON.decode([String: [String: String]].self, named: "ai_analysis")
        return AnalysisTopic.topics(for: kind).compactMap { topic in
            texts[kind.rawValue]?[topic.rawValue].map { AnalysisSection(topic: topic.rawValue, text: $0) }
        }
    }
}

// [REQ-4] External API: Google Gemini explains the Pl@ntNet result (only names and scores are sent)
struct LiveScanAnalysisService: ScanAnalysisService {
    let apiKey: String
    var client = APIClient()

    func analyse(kind: ScanKind, matches: [IdentificationMatch]) async throws -> [AnalysisSection] {
        let inMacedonian = Bundle.main.preferredLocalizations.first == "mk"
        let language = inMacedonian
            ? "standard Macedonian, using only Macedonian words, spelling and letters, never Russian, Serbian or Bulgarian ones"
            : "English"
        var failure = AnalysisError.unavailable
        for model in GeminiRequest.models {
            let request = try GeminiRequest.make(model: model, apiKey: apiKey, kind: kind, matches: matches, language: language)
            do {
                return try await client.send(request, as: GeminiResponse.self).sections(for: kind, inMacedonian: inMacedonian)
            } catch let error as APIError {
                failure = AnalysisError(error)
                // The next model would refuse the same key.
                if failure == .keyRejected { break }
            }
        }
        throw failure
    }
}

/// `APIError` speaks about photos and Pl@ntNet, so the analysis has its own messages.
nonisolated enum AnalysisError: LocalizedError, Equatable {
    case keyRejected, limitReached, offline, unavailable

    init(_ error: APIError) {
        switch error {
        // Gemini answers an invalid key with 400, not 401.
        case .badRequest, .unauthorized: self = .keyRejected
        case .rateLimited: self = .limitReached
        case .network: self = .offline
        default: self = .unavailable
        }
    }

    var errorDescription: String? {
        switch self {
        case .keyRejected: String(localized: "Gemini did not accept the request. Check the Gemini API key.")
        case .limitReached: String(localized: "The free AI limit is used up for now. Try again later.")
        case .offline: String(localized: "The AI could not be reached. Check your connection and retry.")
        case .unavailable: String(localized: "The AI analysis is not available right now.")
        }
    }
}
