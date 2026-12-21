import Foundation
import PDFKit
import Testing
@testable import Agrix

@MainActor
struct StatisticsTests {
    private let calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        calendar.firstWeekday = 2
        return calendar
    }()
    /// Wednesday, 16 December 2026.
    private let now = Date(timeIntervalSince1970: 1_797_422_400)

    private func scan(_ kind: ScanKind, _ title: String, score: Double = 0.8, daysAgo: Double = 0, mock: Bool = false) -> ScanRecord {
        let match = IdentificationMatch(title: title, subtitle: "PHYTIN", family: nil, score: score, referenceImageURLs: [])
        return ScanRecord(
            kind: kind, organ: .leaf, imageData: Data(), matches: [match], usedMock: mock,
            createdAt: now.addingTimeInterval(-86_400 * daysAgo)
        )
    }

    @Test func countsWeeksIncludingEmptyOnesAndIgnoresOlderScans() {
        let scans = [scan(.plant, "A"), scan(.plant, "A", daysAgo: 2), scan(.plant, "A", daysAgo: 3), scan(.plant, "A", daysAgo: 100)]
        let statistics = ScanStatistics(scans: scans, now: now, calendar: calendar)
        #expect(statistics.weeks.map(\.count) == [0, 0, 0, 0, 0, 0, 1, 2])
        #expect(statistics.total == 4)
    }

    @Test func ranksConfidentResultsOnly() {
        let scans = [
            scan(.disease, "Blight"), scan(.disease, "Blight"), scan(.disease, "Mildew"), scan(.disease, "Rust", score: 0.1),
            scan(.plant, "Tomato", mock: true), scan(.plant, "Guess", score: 0.05),
        ]
        let statistics = ScanStatistics(scans: scans, now: now, calendar: calendar)
        #expect(statistics.topDiseases == [.init(name: "Blight", count: 2), .init(name: "Mildew", count: 1)])
        #expect(statistics.topPlants == [.init(name: "Tomato", count: 1)])
        #expect(statistics.countByFinding == [.disease: 3, .uncertainDisease: 1, .plant: 2])
        #expect(statistics.demoCount == 1)
    }

    @Test func noScansGiveEmptyStatistics() {
        let statistics = ScanStatistics(scans: [], now: now, calendar: calendar)
        #expect(statistics.weeks.map(\.count) == Array(repeating: 0, count: 8))
        #expect(statistics.topDiseases.isEmpty)
    }

    @Test func reportPDFHasTheResultCareAndWholeNote() throws {
        let record = scan(.disease, "Late blight: tomato/potato", mock: true)
        record.notes = String(repeating: "Checked the leaves again. ", count: 200) + "LASTWORD"
        let url = try ScanReport(scan: record).writePDF()
        defer { try? FileManager.default.removeItem(at: url) }

        let pdf = try #require(PDFDocument(url: url))
        let text = try #require(pdf.string)
        #expect(pdf.pageCount == 1)
        #expect(text.contains("Late blight"))
        #expect(text.contains("Demo result"))
        #expect(text.contains("Treatment"))
        #expect(text.contains("LASTWORD"))
    }
}
