import SwiftUI

/// One identification candidate with its confidence ring.
struct MatchRow: View {
    let match: IdentificationMatch
    let kind: ScanKind

    var body: some View {
        HStack(spacing: Spacing.md) {
            ConfidenceRingView(score: match.score)
                .frame(width: 64, height: 64)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(match.title)
                    .font(.agrixHeadline)
                    .foregroundStyle(Color.agrixTextPrimary)
                Text(kind == .plant ? match.subtitle : String(localized: "EPPO code \(match.subtitle)"))
                    .font(.agrixCallout)
                    .italic(kind == .plant)
                    .foregroundStyle(Color.agrixTextSecondary)
                if let family = match.family {
                    Text("Family: \(family)")
                        .font(.agrixCaption)
                        .foregroundStyle(Color.agrixTextMuted)
                }
                if match.isUncertain {
                    Label("Uncertain: confirm with an agronomist", systemImage: "exclamationmark.triangle")
                        .font(.agrixCaption)
                        .foregroundStyle(Color.agrixTextSecondary)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(Spacing.md)
        .background(Color.agrixSurface, in: RoundedRectangle(cornerRadius: Radius.md))
        .accessibilityElement(children: .combine)
    }
}
