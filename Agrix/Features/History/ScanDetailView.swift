import SwiftData
import SwiftUI

// [REQ-7] Multiple views: detail of a saved scan (also the deep-link target)
struct ScanDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(AppRouter.self) private var router
    @Environment(AppContainer.self) private var container
    @Query private var matches: [ScanRecord]
    @State private var confirmDelete = false

    init(scanID: UUID) {
        _matches = Query(filter: #Predicate<ScanRecord> { $0.id == scanID })
    }

    var body: some View {
        if let scan = matches.first {
            content(scan)
        } else {
            ContentUnavailableView("Scan not found", systemImage: "questionmark.folder", description: Text("It may have been deleted."))
                .agrixEmptyState()
        }
    }

    private func content(_ scan: ScanRecord) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.md) {
                details(scan)
                ScanNotes(scan: scan)
                ScanResultContent(
                    kind: scan.kind, imageData: scan.imageData, matches: scan.matches, usedMock: scan.usedMock,
                    startsAnalysis: false,
                    analysis: Binding { scan.analysis } set: { scan.analysis = $0; modelContext.saveNow() }
                )
                Button("Delete scan", systemImage: "trash", role: .destructive) {
                    confirmDelete = true
                }
                .buttonStyle(.bordered)
                .tint(Color.agrixError)
                // Attached to the button so the iOS 26 popover points at it.
                .confirmationDialog("Delete this scan?", isPresented: $confirmDelete, titleVisibility: .visible) {
                    Button("Delete", role: .destructive) {
                        container.notifications.cancelFollowUp(for: scan.id)
                        modelContext.delete(scan)
                        modelContext.saveNow()
                        dismiss()
                    }
                } message: {
                    Text("This cannot be undone.")
                }
                .frame(maxWidth: .infinity)
            }
            .padding(Spacing.md)
        }
        .background(Color.agrixBackground)
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle(scan.kind == .plant ? "Plant scan" : "Disease scan")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                let report = ScanReport(scan: scan)
                ShareLink(item: report, preview: SharePreview(report.title, image: Image("Logo")))
                    .accessibilityLabel("Share report as PDF")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    scan.isFavorite.toggle()
                    modelContext.saveNow()
                } label: {
                    Image(systemName: scan.isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(scan.isFavorite ? Color.agrixError : Color.agrixPrimary)
                }
                .accessibilityLabel(scan.isFavorite ? "Remove from favourites" : "Add to favourites")
            }
        }
    }

    private func details(_ scan: ScanRecord) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Label(scan.createdAt.formatted(date: .long, time: .shortened), systemImage: "calendar")
            Label("Plant part: \(scan.organ.title)", systemImage: "leaf")
            if let latitude = scan.latitude, let longitude = scan.longitude {
                Label(String(format: "%.4f, %.4f", latitude, longitude), systemImage: "location")
                    .accessibilityLabel("Location saved")
                Button("Show on map", systemImage: "map") {
                    router.showOnMap(scanID: scan.id)
                }
                .font(.agrixLabel)
                .foregroundStyle(Color.agrixPrimary)
                .padding(.top, Spacing.xs)
            } else {
                Label("No location saved", systemImage: "location.slash")
            }
        }
        .font(.agrixCallout)
        .foregroundStyle(Color.agrixTextSecondary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.md)
        .background(Color.agrixSurfaceAlt, in: RoundedRectangle(cornerRadius: Radius.md))
    }
}
