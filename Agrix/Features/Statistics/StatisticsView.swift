import Charts
import SwiftData
import SwiftUI

// [REQ-7] Multiple views: statistics of saved scans (Swift Charts)
struct StatisticsView: View {
    @Query private var scans: [ScanRecord]
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Group {
            if scans.isEmpty {
                ContentUnavailableView(
                    "No statistics yet", systemImage: "chart.bar",
                    description: Text("Save a scan and its results are counted here.")
                )
                .agrixEmptyState()
            } else {
                content(ScanStatistics(scans: scans))
            }
        }
        .navigationTitle("Statistics")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func content(_ statistics: ScanStatistics) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.md) {
                results(statistics)
                weekly(statistics.weeks)
                ranking("Diseases found most often", statistics.topDiseases, empty: "No confident disease results yet.")
                ranking("Plants scanned most often", statistics.topPlants, empty: "No confident plant results yet.")
                if statistics.demoCount > 0 {
                    Text("Includes demo results: \(statistics.demoCount) of \(statistics.total).")
                        .font(.agrixCaption)
                        .foregroundStyle(Color.agrixTextSecondary)
                }
            }
            .padding(Spacing.md)
        }
        .background(Color.agrixBackground)
    }

    private func results(_ statistics: ScanStatistics) -> some View {
        card("All scans") {
            Text(statistics.total, format: .number)
                .font(.agrixDisplay)
                .foregroundStyle(Color.agrixTextPrimary)
            ForEach(ScanFinding.allCases, id: \.self) { finding in
                bar(finding.title, count: statistics.countByFinding[finding] ?? 0, of: statistics.total)
            }
        }
    }

    @ViewBuilder
    private func weekly(_ weeks: [ScanStatistics.Week]) -> some View {
        if dynamicTypeSize.isAccessibilitySize {
            // Eight dates do not fit side by side at these sizes.
            card("Scans per week") {
                ForEach(weeks.reversed()) { week in
                    bar(week.start.formatted(.dateTime.day().month()), count: week.count, of: weeks.map(\.count).max() ?? 0)
                }
            }
        } else {
            weekChart(weeks)
        }
    }

    private func weekChart(_ weeks: [ScanStatistics.Week]) -> some View {
        card("Scans per week") {
            Chart(weeks) { week in
                // A text axis, so each bar is labelled with the exact day its week starts.
                BarMark(x: .value("Week starting", Self.label(for: week.start)), y: .value("Scans", week.count), width: .ratio(0.6))
                    .foregroundStyle(Color.agrixAccent)
                    .cornerRadius(4)
                    .annotation(position: .top) {
                        if week.count > 0 {
                            Text(week.count, format: .number)
                                .font(.agrixCaption)
                                .foregroundStyle(Color.agrixTextPrimary)
                        }
                    }
                    .accessibilityLabel("Week starting \(week.start.formatted(.dateTime.day().month(.wide)))")
                    .accessibilityValue("\(week.count) scans")
            }
            // Every bar carries its number, so a value axis would only repeat them.
            .chartYAxis(.hidden)
            .chartYScale(domain: 0...max(4, (weeks.map(\.count).max() ?? 0) + 1))
            .chartXAxis {
                AxisMarks { _ in
                    AxisValueLabel()
                        .font(.agrixCaption)
                        .foregroundStyle(Color.agrixTextSecondary)
                }
            }
            .frame(height: 180)
            Text("Each bar is one week, labelled with its first day.")
                .font(.agrixCaption)
                .foregroundStyle(Color.agrixTextSecondary)
        }
    }

    private static func label(for date: Date) -> String {
        date.formatted(.dateTime.day().month(.defaultDigits))
    }

    private func ranking(_ title: LocalizedStringKey, _ items: [ScanStatistics.Ranked], empty: LocalizedStringKey) -> some View {
        card(title) {
            if items.isEmpty {
                Text(empty)
                    .font(.agrixCallout)
                    .foregroundStyle(Color.agrixTextSecondary)
            }
            ForEach(items) { bar($0.name, count: $0.count, of: items[0].count) }
        }
    }

    private func bar(_ name: String, count: Int, of maximum: Int) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack(alignment: .firstTextBaseline) {
                Text(name)
                Spacer()
                Text(count, format: .number).font(.agrixLabel)
            }
            .font(.agrixCallout)
            .foregroundStyle(Color.agrixTextPrimary)
            ProgressView(value: Double(count), total: Double(max(maximum, 1)))
                .tint(Color.agrixAccent)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(name)
        .accessibilityValue("\(count) scans")
    }

    private func card(_ title: LocalizedStringKey, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(title)
                .font(.agrixHeadline)
                .foregroundStyle(Color.agrixTextPrimary)
                .accessibilityAddTraits(.isHeader)
            content()
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.agrixSurface, in: RoundedRectangle(cornerRadius: Radius.lg))
    }
}
