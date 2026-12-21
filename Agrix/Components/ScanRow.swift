import SwiftUI

/// A saved scan in a list: thumbnail, best match, type and time.
struct ScanRow: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let scan: ScanRecord
    /// History groups scans by day, so only lists without day headers need the date.
    var showsDate = false

    var body: some View {
        HStack(spacing: Spacing.md) {
            // shortcut: decodes the stored JPEG for every row; fine for tens of scans, cache thumbnails if history grows large.
            Image(uiImage: UIImage(data: scan.imageData) ?? UIImage())
                .resizable()
                .scaledToFill()
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: Radius.sm))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(scan.topMatch?.title ?? String(localized: "No match"))
                    .font(.agrixHeadline)
                    .foregroundStyle(Color.agrixTextPrimary)
                    // Two lines keep the list scannable; at accessibility sizes the full name matters more.
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                // Not a Label: inside a List that would indent the text past a wide icon column.
                HStack(spacing: Spacing.xs) {
                    Image(systemName: scan.finding.symbol)
                        .accessibilityHidden(true)
                    Text(scan.finding.title)
                }
                .font(.agrixCaption)
                .foregroundStyle(scan.finding.color)
                Text(scan.createdAt, format: showsDate ? .dateTime.day().month().hour().minute() : .dateTime.hour().minute())
                    .font(.agrixCaption)
                    .foregroundStyle(Color.agrixTextMuted)
            }
            Spacer(minLength: 0)
            if scan.isFavorite {
                Image(systemName: "heart.fill")
                    .foregroundStyle(Color.agrixError)
                    .accessibilityLabel("Favourite")
            }
        }
        .accessibilityElement(children: .combine)
    }
}
