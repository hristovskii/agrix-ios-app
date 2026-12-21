import SwiftData
import SwiftUI

// [REQ-7] Multiple views: crop library with categories, favourites and search
struct LibraryView: View {
    enum Section: String, CaseIterable, Identifiable {
        case fruits, vegetables, favourites

        var id: Self { self }

        var title: LocalizedStringKey {
            switch self {
            case .fruits: "Fruits"
            case .vegetables: "Vegetables"
            case .favourites: "Favourites"
            }
        }
    }

    @Environment(AppRouter.self) private var router
    @Query(sort: \Crop.name) private var crops: [Crop]
    @State private var section = Section.fruits
    @State private var searchText = ""

    var body: some View {
        @Bindable var router = router
        NavigationStack(path: $router.libraryPath) {
            List {
                Group {
                    // Inside the list (not a safe-area inset) so the large title stays visible.
                    Picker("Category", selection: $section) {
                        ForEach(Section.allCases) { Text($0.title) }
                    }
                    .pickerStyle(.segmented)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                    if section != .favourites && searchText.isEmpty {
                        header
                    }
                    ForEach(visibleCrops) { crop in
                        NavigationLink(value: Route.crop(crop.id)) {
                            CropRow(crop: crop)
                        }
                    }
                }
                .listRowBackground(Color.agrixSurface)
            }
            .scrollContentBackground(.hidden)
            .background(Color.agrixBackground)
            .overlay {
                if visibleCrops.isEmpty {
                    emptyState
                }
            }
            .searchable(text: $searchText, prompt: "Search crops")
            .navigationTitle("Library")
            .agrixDestinations()
        }
    }

    /// Eight crops fit in memory, so filtering and search happen here rather than in the query.
    private var visibleCrops: [Crop] {
        let query = searchText.trimmingCharacters(in: .whitespaces)
        return crops.filter { crop in
            let matchesSearch = query.isEmpty
                || crop.name.localizedCaseInsensitiveContains(query)
                || crop.scientificName.localizedCaseInsensitiveContains(query)
                || crop.family.localizedCaseInsensitiveContains(query)
            switch section {
            case .favourites:
                return crop.isFavorite && matchesSearch
            case .fruits, .vegetables:
                // Like the Flutter app, a search looks across both categories.
                guard query.isEmpty else { return matchesSearch }
                return crop.category == (section == .fruits ? .fruit : .vegetable)
            }
        }
    }

    private var header: some View {
        Image(section == .fruits ? "fruits_card" : "vegetables_card")
            .resizable()
            .scaledToFill()
            .frame(height: 120)
            .overlay(alignment: .leading) {
                Text(section.title)
                    .font(.agrixTitle)
                    .foregroundStyle(.white)
                    .padding(Spacing.md)
                    .frame(maxHeight: .infinity, alignment: .bottomLeading)
                    .background(LinearGradient(colors: [Color.agrixCardStart.opacity(0.9), .clear], startPoint: .leading, endPoint: .trailing))
            }
            .clipShape(RoundedRectangle(cornerRadius: Radius.lg))
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var emptyState: some View {
        if section == .favourites && searchText.isEmpty {
            ContentUnavailableView("No favourites yet", systemImage: "heart", description: Text("Tap the heart on a crop to keep it here."))
                .agrixEmptyState()
        } else {
            ContentUnavailableView.search(text: searchText)
                .agrixEmptyState()
        }
    }
}

/// A crop in the library list (layout from the Flutter `PlantCard`).
private struct CropRow: View {
    let crop: Crop
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // At accessibility sizes the names get the full width instead of a narrow column.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(spacing: Spacing.md))
        layout {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(crop.name)
                    .font(.agrixHeadline)
                    .foregroundStyle(Color.agrixTextPrimary)
                Text(crop.scientificName)
                    .font(.agrixCallout)
                    .italic()
                    .foregroundStyle(Color.agrixTextSecondary)
            }
            Spacer(minLength: 0)
            if crop.isFavorite {
                Image(systemName: "heart.fill")
                    .foregroundStyle(Color.agrixError)
                    .accessibilityLabel("Favourite")
            }
            CropImage(crop: crop)
                .frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: Radius.md))
                .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }
}
