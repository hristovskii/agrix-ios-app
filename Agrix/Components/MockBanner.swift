import SwiftUI

/// Tells the user that what they see is bundled demo data, not a real analysis.
struct MockBanner: View {
    let text: String

    var body: some View {
        Label(text, systemImage: "info.circle")
            .font(.agrixCallout)
            .foregroundStyle(Color.agrixTextPrimary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Spacing.md)
            .background(Color.agrixSurfaceAlt, in: RoundedRectangle(cornerRadius: Radius.md))
    }
}
