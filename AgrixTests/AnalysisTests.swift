import Foundation
import Testing
@testable import Agrix

@MainActor
struct AnalysisTests {
    private func match(_ score: Double) -> IdentificationMatch {
        IdentificationMatch(title: "Late blight", subtitle: "PHYTIN", family: nil, score: score, referenceImageURLs: [])
    }

    @Test func requestKeepsTheKeyOutOfTheURLAndAsksForEveryTopic() throws {
        let request = try GeminiRequest.make(model: "m", apiKey: "KEY", kind: .disease, matches: [match(0.8)], language: "Macedonian")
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
        #expect(try response.sections(for: .disease, inMacedonian: false) == [
            AnalysisSection(topic: "overview", text: "A disease."), AnalysisSection(topic: "treatment", text: "Prune."),
        ])
    }

    @Test(arguments: [#"{}"#, #"{"candidates":[]}"#, #"{"candidates":[{"content":{"parts":[{"text":"{\"overview\":\"cut o"}]}}]}"#])
    func blockedOrCutOffAnswersAreErrors(json: String) throws {
        let response = try JSONDecoder().decode(GeminiResponse.self, from: Data(json.utf8))
        #expect(throws: APIError.decoding) { try response.sections(for: .disease, inMacedonian: false) }
    }

    @Test func foreignWordsInMacedonianAreRejected() throws {
        func sections(_ text: String) throws -> [AnalysisSection] {
            let part = GeminiResponse.Part(text: #"{"cause":"\#(text)"}"#)
            return try GeminiResponse(candidates: [.init(content: .init(parts: [part]))]).sections(for: .disease, inMacedonian: true)
        }
        #expect(throws: APIError.decoding) { try sections("Се шири преку спорные.") }
        #expect(try sections("Се шири преку спори, ѕвезди, ќерамиди, џвакање.").count == 1)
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

    @Test func overloadedModelFallsBackToTheNextOne() async throws {
        let sections = try await service(key: "overloaded").analyse(kind: .plant, matches: [match(0.8)])
        #expect(sections == [AnalysisSection(topic: "overview", text: "gemini-3.8-flash")])
    }

    @Test func rejectedKeyIsReported() async {
        await #expect(throws: AnalysisError.keyRejected) {
            try await service(key: "rejected").analyse(kind: .plant, matches: [match(0.8)])
        }
    }

    private func service(key: String) -> LiveScanAnalysisService {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [FakeGemini.self]
        return LiveScanAnalysisService(apiKey: key, client: APIClient(session: URLSession(configuration: configuration)))
    }

    @Test func errorsDoNotMentionPlantNet() {
        #expect(AnalysisError(.badRequest) == .keyRejected)
        #expect(AnalysisError(.rateLimited) == .limitReached)
        #expect(AnalysisError(.server(503)) == .unavailable)
    }
}

/// Answers instead of Google. The API key chooses the scenario; a success returns the model's name as the overview.
private nonisolated final class FakeGemini: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        guard let url = request.url else { return }
        let model = url.lastPathComponent.components(separatedBy: ":")[0]
        let status = switch request.value(forHTTPHeaderField: "x-goog-api-key") {
        case "rejected": 400
        default: model == GeminiRequest.models[0] ? 503 : 200
        }
        let body = #"{"candidates":[{"content":{"parts":[{"text":"{\"overview\":\"\#(model)\"}"}]}}]}"#
        client?.urlProtocol(self, didReceive: HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil)!, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(body.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }
}
