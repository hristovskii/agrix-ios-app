import Foundation
import Testing
@testable import Agrix

@MainActor
struct AnalysisTests {
    private func match(_ score: Double) -> IdentificationMatch {
        IdentificationMatch(title: "Late blight", subtitle: "PHYTIN", family: nil, score: score, referenceImageURLs: [])
    }

    @Test func requestKeepsTheKeyOutOfTheURLAndAsksForEveryTopic() throws {
        let request = try GeminiRequest.make(apiKey: "KEY", kind: .disease, matches: [match(0.8)], language: "Macedonian")
        #expect(request.url?.absoluteString.contains("KEY") == false)
        #expect(request.value(forHTTPHeaderField: "x-goog-api-key") == "KEY")
        let body = String(decoding: try #require(request.httpBody), as: UTF8.self)
        for topic in AnalysisTopic.topics(for: .disease) { #expect(body.contains("\"\(topic.rawValue)\"")) }
        #expect(body.contains("Macedonian"))
        #expect(body.contains("PHYTIN"))
    }

    @Test func weakMatchesAreDescribedAsWeak() {
        #expect(GeminiRequest.prompt(kind: .disease, matches: [match(0.19)], language: "English").contains("may well be wrong"))
        #expect(!GeminiRequest.prompt(kind: .disease, matches: [match(0.8)], language: "English").contains("may well be wrong"))
    }

    @Test func answerBecomesSectionsInReadingOrder() throws {
        let json = #"{"candidates":[{"content":{"parts":[{"text":"{\"treatment\":\" Prune. \",\"overview\":\"A disease.\",\"cause\":\"\"}"}]}}]}"#
        let response = try JSONDecoder().decode(GeminiResponse.self, from: Data(json.utf8))
        #expect(try response.sections(for: .disease) == [
            AnalysisSection(topic: "overview", text: "A disease."), AnalysisSection(topic: "treatment", text: "Prune."),
        ])
    }

    @Test(arguments: [#"{}"#, #"{"candidates":[]}"#, #"{"candidates":[{"content":{"parts":[{"text":"{\"overview\":\"cut o"}]}}]}"#])
    func blockedOrCutOffAnswersAreErrors(json: String) throws {
        let response = try JSONDecoder().decode(GeminiResponse.self, from: Data(json.utf8))
        #expect(throws: APIError.decoding) { try response.sections(for: .disease) }
    }

    @Test func demoTextCoversEveryTopicInBothLanguages() throws {
        for name in ["ai_analysis", "ai_analysis_mk"] {
            let texts = try BundleJSON.decode([String: [String: String]].self, named: name)
            for kind in ScanKind.allCases {
                for topic in AnalysisTopic.topics(for: kind) {
                    #expect(texts[kind.rawValue]?[topic.rawValue]?.isEmpty == false, "\(name) \(kind) \(topic)")
                }
            }
        }
    }

    @Test func errorsDoNotMentionPlantNet() {
        #expect(AnalysisError(.badRequest) == .keyRejected)
        #expect(AnalysisError(.rateLimited) == .limitReached)
        #expect(AnalysisError(.server(503)) == .unavailable)
    }
}
