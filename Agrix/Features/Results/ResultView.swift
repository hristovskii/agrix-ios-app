import SwiftData
import SwiftUI

// [REQ-7] Multiple views: result screen for a new scan, with Save and Favourite
struct ResultView: View {
    let draft: ScanDraft

    @Environment(AppContainer.self) private var container
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var isFavorite = false
    @State private var analysis: [AnalysisSection] = []
    @State private var isSaving = false
    @State private var savedRecord: ScanRecord?
    @State private var errorMessage: String?

    var body: some View {
        ScrollView {
            ScanResultContent(
                kind: draft.kind,
                imageData: draft.imageData,
                matches: draft.matches,
                usedMock: draft.usedMock,
                startsAnalysis: true,
                analysis: $analysis
            )
            .padding(Spacing.md)
        }
        .background(Color.agrixBackground)
        .navigationTitle(draft.kind == .plant ? "Plant report" : "Disease report")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isFavorite.toggle()
                    savedRecord?.isFavorite = isFavorite
                    modelContext.saveNow()
                } label: {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(isFavorite ? Color.agrixError : Color.agrixPrimary)
                }
                .accessibilityLabel(isFavorite ? "Remove from favourites" : "Add to favourites")
            }
        }
        .onChange(of: analysis) {
            // The scan may have been saved before the AI finished.
            savedRecord?.analysis = analysis
            modelContext.saveNow()
        }
        .safeAreaInset(edge: .bottom) { actions }
        .alert("Could not save the scan", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
            Button("OK") { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private var actions: some View {
        HStack(spacing: Spacing.sm) {
            Button("Scan again") { dismiss() }
                .buttonStyle(.bordered)
            Button {
                Task { await save() }
            } label: {
                Label(saveTitle, systemImage: savedRecord == nil ? "square.and.arrow.down" : "checkmark")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.agrixButtonFill)
            .disabled(isSaving || savedRecord != nil)
        }
        .font(.agrixHeadline)
        .controlSize(.large)
        .padding(Spacing.md)
        .background(.bar)
    }

    private var saveTitle: String {
        if savedRecord != nil { return String(localized: "Saved") }
        return isSaving ? String(localized: "Saving…") : String(localized: "Save scan")
    }

    // [REQ-1] Location: a saved scan stores the GPS position where it was taken
    // [REQ-8] SwiftData: insert the scan (photo, matches, coordinates, favourite) into the store
    private func save() async {
        isSaving = true
        defer { isSaving = false }
        // Asking for location here, when it is clearly useful, rather than at launch.
        let location = await container.location.currentLocation()
        let record = ScanRecord(
            kind: draft.kind,
            organ: draft.organ,
            imageData: draft.imageData,
            matches: draft.matches,
            latitude: location?.coordinate.latitude,
            longitude: location?.coordinate.longitude,
            usedMock: draft.usedMock
        )
        record.isFavorite = isFavorite
        record.analysis = analysis
        modelContext.insert(record)
        do {
            try modelContext.save()
            savedRecord = record
            if record.kind == .disease {
                await container.scheduleFollowUpIfAllowed(for: record)
            }
        } catch {
            modelContext.delete(record)
            errorMessage = error.localizedDescription
        }
    }
}
