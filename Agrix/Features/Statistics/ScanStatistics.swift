import Foundation

/// The numbers behind the statistics screen.
struct ScanStatistics {
    struct Week: Identifiable, Equatable {
        let start: Date
        let count: Int
        var id: Date { start }
    }

    struct Ranked: Identifiable, Equatable {
        let name: String
        let count: Int
        var id: String { name }
    }

    static let weekCount = 8

    let total: Int
    let demoCount: Int
    let countByFinding: [ScanFinding: Int]
    /// The last eight weeks, oldest first, including empty ones.
    let weeks: [Week]
    let topDiseases: [Ranked]
    let topPlants: [Ranked]

    init(scans: [ScanRecord], now: Date = .now, calendar: Calendar = .current) {
        total = scans.count
        demoCount = scans.count { $0.usedMock }
        countByFinding = Dictionary(grouping: scans, by: \.finding).mapValues(\.count)

        func weekStart(of date: Date) -> Date { calendar.dateInterval(of: .weekOfYear, for: date)?.start ?? date }
        let countByWeek = Dictionary(grouping: scans) { weekStart(of: $0.createdAt) }.mapValues(\.count)
        weeks = (0..<Self.weekCount).reversed().compactMap { weeksAgo in
            guard let date = calendar.date(byAdding: .weekOfYear, value: -weeksAgo, to: now) else { return nil }
            let start = weekStart(of: date)
            return Week(start: start, count: countByWeek[start] ?? 0)
        }

        // Uncertain diseases are left out: they are not findings.
        topDiseases = Self.rank(scans.filter { $0.finding == .disease })
        // A weak plant match is a guess too.
        topPlants = Self.rank(scans.filter { $0.kind == .plant && $0.topMatch?.isUncertain == false })
    }

    private static func rank(_ scans: [ScanRecord]) -> [Ranked] {
        Dictionary(grouping: scans.compactMap { $0.topMatch?.title }) { $0 }
            .map { Ranked(name: $0.key, count: $0.value.count) }
            .sorted { ($1.count, $0.name) < ($0.count, $1.name) }
            .prefix(5).map { $0 }
    }
}
