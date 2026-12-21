import SwiftData
import SwiftUI

/// The user's own note on a saved scan.
struct ScanNotes: View {
    @Bindable var scan: ScanRecord
    @Environment(\.modelContext) private var modelContext
    @FocusState private var isEditing: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("My notes")
                .font(.agrixTitle3)
                .foregroundStyle(Color.agrixTextPrimary)
                .accessibilityAddTraits(.isHeader)
            TextField(
                "My notes", text: $scan.notes,
                prompt: Text("For example: sprayed on Monday").foregroundStyle(Color.agrixTextMuted),
                axis: .vertical
            )
            .font(.agrixBody)
            .foregroundStyle(Color.agrixTextPrimary)
            .lineLimit(2...)
            .focused($isEditing)
            .padding(Spacing.md)
            .background(Color.agrixSurface, in: RoundedRectangle(cornerRadius: Radius.md))
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { isEditing = false }
            }
        }
        .onChange(of: isEditing) { _, editing in
            if !editing { modelContext.saveNow() }
        }
        .onDisappear { modelContext.saveNow() }
    }
}
