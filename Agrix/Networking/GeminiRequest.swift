import Foundation

/// Builds the Gemini `generateContent` request: names and scores in, one text per topic out.
nonisolated enum GeminiRequest {
    /// Tried in order. Flash-Lite answers in seconds but is sometimes overloaded for a moment, so it gets a second try;
    /// 3.8 Flash is slower and the last resort.
    static let models = ["gemini-3.5-flash-lite", "gemini-3.5-flash-lite", "gemini-3.8-flash"]

    static func make(model: String, apiKey: String, kind: ScanKind, matches: [IdentificationMatch], language: String) throws -> URLRequest {
        var request = URLRequest(url: URL(string: "https://generativelanguage.googleapis.com/v1beta/models/\(model):generateContent")!)
        request.httpMethod = "POST"
        // In a header rather than the URL, so the key does not end up in logs or errors.
        request.setValue(apiKey, forHTTPHeaderField: "x-goog-api-key")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 25

        // A fixed schema gives one plain text per topic instead of free-form Markdown.
        let topics = AnalysisTopic.topics(for: kind)
        let properties = Dictionary(uniqueKeysWithValues: topics.map {
            ($0.rawValue, ["type": "string", "description": $0.request])
        })
        let schema: [String: Any] = ["type": "object", "properties": properties, "required": topics.map(\.rawValue)]
        request.httpBody = try JSONSerialization.data(withJSONObject: [
            "contents": [["parts": [["text": prompt(kind: kind, matches: matches, language: language)]]]],
            "generationConfig": [
                "responseFormat": ["text": ["mimeType": "APPLICATION_JSON", "schema": schema]],
                "thinkingConfig": ["thinkingLevel": "medium"],
            ],
        ])
        return request
    }

    static func prompt(kind: ScanKind, matches: [IdentificationMatch], language: String) -> String {
        let candidates = matches.map { "- \($0.title) (\($0.subtitle)), \(Int(($0.score * 100).rounded())) %" }
        let isUncertain = matches.first?.isUncertain ?? true
        return """
        You help hobby growers understand the result of a photo identification app. You have not seen the photo.
        Pl@ntNet suggested these \(kind == .disease ? "plant diseases (with EPPO code)" : "plant species"), best match first:
        \(candidates.joined(separator: "\n"))

        Explain the best match. \(isUncertain
            ? "The match is weak and may well be wrong. Say so in the overview, never state it as a fact, and advise checking the symptoms or features before doing anything."
            : "It is a likely match, not a confirmed one.")
        If the best match is not a real \(kind == .disease ? "disease or pest" : "plant") you know, say that you have no reliable information.
        Write in \(language). Two or three short, plain sentences per field. No Markdown, no lists, no greeting.
        """
    }
}

/// The part of Gemini's answer the app uses.
nonisolated struct GeminiResponse: Decodable {
    let candidates: [Candidate]?

    struct Candidate: Decodable { let content: Content? }
    struct Content: Decodable { let parts: [Part]? }
    struct Part: Decodable { let text: String? }

    /// The generated JSON as sections in reading order. A blocked, cut-off or empty answer is an error.
    /// So is a Macedonian answer with a Russian, Serbian or Bulgarian word in it, which happens now and then.
    func sections(for kind: ScanKind, inMacedonian: Bool) throws -> [AnalysisSection] {
        let json = candidates?.first?.content?.parts?.compactMap(\.text).joined() ?? ""
        if inMacedonian, json.lowercased().contains(where: "ыэяюёйщъьђћ".contains) { throw APIError.decoding }
        guard let texts = try? JSONDecoder().decode([String: String].self, from: Data(json.utf8)) else { throw APIError.decoding }
        let sections = AnalysisTopic.topics(for: kind).compactMap { topic -> AnalysisSection? in
            guard let text = texts[topic.rawValue]?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else { return nil }
            return AnalysisSection(topic: topic.rawValue, text: text)
        }
        guard !sections.isEmpty else { throw APIError.decoding }
        return sections
    }
}
