import SwiftData
import SwiftUI

// [REQ-7] Multiple views: crop detail with care guide
struct CropDetailView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.modelContext) private var modelContext
    @Query private var matches: [Crop]

    init(cropID: Int) {
        _matches = Query(filter: #Predicate<Crop> { $0.id == cropID })
    }

    var body: some View {
        if let crop = matches.first {
            content(crop)
        } else {
            ContentUnavailableView("Crop not found", systemImage: "leaf")
                .agrixEmptyState()
        }
    }

    private func content(_ crop: Crop) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                CropImage(crop: crop)
                    .frame(maxWidth: .infinity)
                    .frame(height: 240)
                    .clipped()
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text(crop.scientificName)
                            .font(.agrixBody)
                            .italic()
                            .foregroundStyle(Color.agrixTextSecondary)
                        Text(crop.summary)
                            .font(.agrixBody)
                            .foregroundStyle(Color.agrixTextPrimary)
                    }
                    Button {
                        router.startScan(kind: .disease)
                    } label: {
                        Label("Check for disease", systemImage: "cross.case")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color.agrixButtonFill)
                    .controlSize(.large)
                    .font(.agrixHeadline)
                    .accessibilityHint("Opens the Scan tab in disease mode")

                    heading("Info & care")
                    VStack(spacing: Spacing.sm) {
                        InfoRow(symbol: "drop", label: "Watering", value: crop.watering)
                        InfoRow(symbol: "sun.max", label: "Sunlight", value: crop.sunlight)
                        InfoRow(symbol: "calendar", label: "Season", value: crop.harvestSeason)
                        InfoRow(symbol: "tree", label: "Family", value: crop.family)
                        InfoRow(symbol: "globe.europe.africa", label: "Origin", value: crop.originRegion)
                        InfoRow(symbol: "heart.text.square", label: "Nutrition", value: crop.nutritionalInfo)
                    }

                    heading("In the kitchen")
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        ForEach(crop.culinaryUses, id: \.self) { use in
                            Label(use, systemImage: "fork.knife")
                                .font(.agrixBody)
                                .foregroundStyle(Color.agrixTextPrimary)
                        }
                    }
                }
                .padding(.horizontal, Spacing.md)
            }
            .padding(.bottom, Spacing.lg)
        }
        .background(Color.agrixBackground)
        .navigationTitle(crop.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    crop.isFavorite.toggle()
                    modelContext.saveNow()
                } label: {
                    Image(systemName: crop.isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(crop.isFavorite ? Color.agrixError : Color.agrixPrimary)
                }
                .accessibilityLabel(crop.isFavorite ? "Remove from favourites" : "Add to favourites")
            }
        }
    }

    private func heading(_ text: LocalizedStringKey) -> some View {
        Text(text)
            .font(.agrixTitle3)
            .foregroundStyle(Color.agrixTextPrimary)
            .accessibilityAddTraits(.isHeader)
    }
}

/// A labelled fact with an icon (the Flutter `InfoRow`).
private struct InfoRow: View {
    let symbol: String
    let label: LocalizedStringKey
    let value: String

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(Color.agrixAccent)
                .frame(width: 32)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.agrixHeadline)
                    .foregroundStyle(Color.agrixTextPrimary)
                Text(value)
                    .font(.agrixCallout)
                    .foregroundStyle(Color.agrixTextSecondary)
            }
            Spacer(minLength: 0)
        }
        .padding(Spacing.md)
        .background(Color.agrixSurface, in: RoundedRectangle(cornerRadius: Radius.md))
        .accessibilityElement(children: .combine)
    }
}
