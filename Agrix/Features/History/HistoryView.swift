import SwiftData
import SwiftUI

// [REQ-7] Multiple views: scan history with filters
struct HistoryView: View {
    enum Filter: String, CaseIterable, Identifiable {
        case all, plants, diseases

        var id: Self { self }

        var title: LocalizedStringKey {
            switch self {
            case .all: "All"
            case .plants: "Plants"
            case .diseases: "Diseases"
            }
        }

        var kind: ScanKind? {
            switch self {
            case .all: nil
            case .plants: .plant
            case .diseases: .disease
            }
        }
    }

    @State private var filter = Filter.all
    @State private var favouritesOnly = false

    var body: some View {
        // The list is a separate view so its @Query can be rebuilt with the current filter.
        HistoryList(kind: filter.kind, favouritesOnly: favouritesOnly)
            .safeAreaInset(edge: .top) {
                Picker("Show", selection: $filter) {
                    ForEach(Filter.allCases) { Text($0.title) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.sm)
                .background(.bar)
            }
            .navigationTitle("History")
            // A large title would sit behind the filter bar inset.
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink(value: Route.statistics) {
                        Image(systemName: "chart.bar")
                    }
                    .accessibilityLabel("Statistics")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        favouritesOnly.toggle()
                    } label: {
                        Image(systemName: favouritesOnly ? "heart.fill" : "heart")
                    }
                    .accessibilityLabel("Favourites only")
                    .accessibilityValue(favouritesOnly ? "On" : "Off")
                }
            }
    }
}

// [REQ-8] SwiftData: @Query with a #Predicate built from the chosen filter
private struct HistoryList: View {
    @Environment(AppContainer.self) private var container
    @Environment(\.modelContext) private var modelContext
    @Query private var scans: [ScanRecord]
    private let isFiltered: Bool

    init(kind: ScanKind?, favouritesOnly: Bool) {
        // An empty string means "any kind"; predicates cannot unwrap optionals cleanly.
        let kindRaw = kind?.rawValue ?? ""
        _scans = Query(
            filter: #Predicate<ScanRecord> { scan in
                (kindRaw == "" || scan.kindRaw == kindRaw) && (!favouritesOnly || scan.isFavorite)
            },
            sort: \.createdAt,
            order: .reverse
        )
        isFiltered = kind != nil || favouritesOnly
    }

    var body: some View {
        if scans.isEmpty {
            ContentUnavailableView(
                isFiltered ? "No matching scans" : "No scans yet",
                systemImage: "clock.arrow.circlepath",
                description: Text(isFiltered ? "Try another filter." : "Take your first photo in the Scan tab to get started.")
            )
            .agrixEmptyState()
        } else {
            List {
                Group {
                    ForEach(groupedByDay, id: \.day) { group in
                        Section {
                            ForEach(group.scans) { scan in
                                NavigationLink(value: Route.scan(scan.id)) {
                                    ScanRow(scan: scan)
                                }
                                .swipeActions {
                                    Button("Delete", systemImage: "trash", role: .destructive) {
                                        container.notifications.cancelFollowUp(for: scan.id)
                                        modelContext.delete(scan)
                                        modelContext.saveNow()
                                    }
                                    .tint(Color.agrixErrorFill)  // the app tint would make it green
                                }
                            }
                        } header: {
                            Text(Self.title(for: group.day))
                                .foregroundStyle(Color.agrixTextSecondary)
                        }
                    }
                }
                .listRowBackground(Color.agrixSurface)
            }
            .scrollContentBackground(.hidden)
            .background(Color.agrixBackground)
        }
    }

    private var groupedByDay: [(day: Date, scans: [ScanRecord])] {
        Dictionary(grouping: scans) { Calendar.current.startOfDay(for: $0.createdAt) }
            .sorted { $0.key > $1.key }
            .map { (day: $0.key, scans: $0.value) }
    }

    private static func title(for day: Date) -> String {
        if Calendar.current.isDateInToday(day) { return String(localized: "Today") }
        if Calendar.current.isDateInYesterday(day) { return String(localized: "Yesterday") }
        return day.formatted(.dateTime.weekday(.wide).day().month(.wide))
    }
}
