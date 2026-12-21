import SwiftUI

/// The AI's explanation of a result. Hidden when there is no Gemini key; the stored advice is always there.
struct AnalysisCard: View {
    let kind: ScanKind
    let matches: [IdentificationMatch]
    let isDemo: Bool
    /// New results are analysed right away; saved scans only when asked, to spare the free quota.
    let startsAutomatically: Bool
    @Binding var sections: [AnalysisSection]

    @Environment(AppContainer.self) private var container
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        if let service = container.analysisService(isDemo: isDemo), !matches.isEmpty {
            VStack(alignment: .leading, spacing: Spacing.md) {
                Label("AI analysis", systemImage: "sparkles")
                    .font(.agrixTitle3)
                    .foregroundStyle(Color.agrixTextPrimary)
                    .accessibilityAddTraits(.isHeader)
                if !sections.isEmpty {
                    texts
                } else if isLoading {
                    ProgressView("The AI is writing an explanation…")
                        .foregroundStyle(Color.agrixTextPrimary, Color.agrixTextSecondary)
                        .frame(maxWidth: .infinity)
                } else {
                    if let errorMessage {
                        Label(errorMessage, systemImage: "exclamationmark.triangle")
                            .font(.agrixCallout)
                            .foregroundStyle(Color.agrixTextSecondary)
                    }
                    Button(errorMessage == nil ? "Explain with AI" : "Try again") {
                        Task { await load(service) }
                    }
                    .buttonStyle(.bordered)
                }
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.agrixSurface, in: RoundedRectangle(cornerRadius: Radius.md))
            .task {
                if startsAutomatically { await load(service) }
            }
        }
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            ForEach(sections, id: \.topic) { section in
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(section.title)
                        .font(.agrixHeadline)
                    Text(section.text)
                        .font(.agrixBody)
                }
                .foregroundStyle(Color.agrixTextPrimary)
                .accessibilityElement(children: .combine)
            }
            Text(isDemo
                 ? "Sample text, not written by the AI for this photo."
                 : "Written by Google Gemini from the result above, not from your photo. It can be wrong: check any treatment with an agronomist.")
                .font(.agrixCaption)
                .foregroundStyle(Color.agrixTextSecondary)
        }
    }

    private func load(_ service: any ScanAnalysisService) async {
        guard sections.isEmpty, !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            sections = try await service.analyse(kind: kind, matches: IdentificationMatch.displayed(matches))
        } catch is CancellationError {
            // The user left the screen.
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
