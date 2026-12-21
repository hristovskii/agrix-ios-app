import SwiftUI

/// The body of a scan report, shared by the new-result screen and the saved-scan detail screen.
struct ScanResultContent: View {
    let kind: ScanKind
    let imageData: Data
    let matches: [IdentificationMatch]
    let usedMock: Bool
    let startsAnalysis: Bool
    @Binding var analysis: [AnalysisSection]

    private var topMatch: IdentificationMatch? { matches.max { $0.score < $1.score } }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            photo
            if usedMock {
                MockBanner(text: String(localized: "Demo result from bundled sample data, not an analysis of this photo."))
            }
            section(kind == .plant ? "Top matches" : "Possible diseases") {
                ForEach(IdentificationMatch.displayed(matches), id: \.self) { match in
                    MatchRow(match: match, kind: kind)
                }
            }
            // The general advice is only a stand-in for the AI's text about this disease.
            if kind == .disease, let topMatch, let care = DiseaseCareGuide.care(forEPPOCode: topMatch.subtitle),
               analysis.isEmpty || DiseaseCareGuide.hasSpecificCare(forEPPOCode: topMatch.subtitle) {
                section("Treatment") { careText(care.treatment, symbol: "cross.case") }
                section("Prevention") { careText(care.prevention, symbol: "shield.lefthalf.filled") }
            }
            AnalysisCard(kind: kind, matches: matches, isDemo: usedMock, startsAutomatically: startsAnalysis, sections: $analysis)
            if let urls = topMatch?.referenceImageURLs, !urls.isEmpty {
                section("Reference photos") { referencePhotos(urls) }
            }
            Text("Results are estimates. Confirm important decisions with an agronomist.")
                .font(.agrixCaption)
                .foregroundStyle(Color.agrixTextMuted)
        }
    }

    private var photo: some View {
        Image(uiImage: UIImage(data: imageData) ?? UIImage())
            .resizable()
            .scaledToFill()
            .frame(maxWidth: .infinity)
            .frame(height: 220)
            .clipShape(RoundedRectangle(cornerRadius: Radius.lg))
            .accessibilityLabel("Your photo")
    }

    private func section(_ title: LocalizedStringKey, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(title)
                .font(.agrixTitle3)
                .foregroundStyle(Color.agrixTextPrimary)
                .accessibilityAddTraits(.isHeader)
            content()
        }
    }

    private func careText(_ text: String, symbol: String) -> some View {
        Label {
            Text(text)
                .font(.agrixBody)
                .foregroundStyle(Color.agrixTextPrimary)
        } icon: {
            Image(systemName: symbol)
                .foregroundStyle(Color.agrixAccent)
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.agrixSurface, in: RoundedRectangle(cornerRadius: Radius.md))
    }

    private func referencePhotos(_ urls: [String]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Spacing.sm) {
                ForEach(urls, id: \.self) { url in
                    RemoteImage(url: URL(string: url))
                        .frame(width: 140, height: 140)
                        .clipShape(RoundedRectangle(cornerRadius: Radius.md))
                        .accessibilityLabel("Reference photo of \(topMatch?.title ?? "")")
                }
            }
        }
    }
}
