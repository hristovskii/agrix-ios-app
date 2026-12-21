import MapKit
import SwiftData
import SwiftUI

// [REQ-1] Maps: SwiftUI Map with the user's location, a pin per saved scan and nearby agro stores
struct ScanMapView: View {
    private static let defaultRegion = MKCoordinateRegion(
        center: LocationService.fallbackCoordinate,
        span: MKCoordinateSpan(latitudeDelta: 0.15, longitudeDelta: 0.15)
    )

    @Environment(AppContainer.self) private var container
    @Environment(AppRouter.self) private var router
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Grows with Dynamic Type, like the symbol inside it.
    @ScaledMetric(relativeTo: .caption2) private var legendIconSize: CGFloat = 20
    @Query(
        filter: #Predicate<ScanRecord> { $0.latitude != nil && $0.longitude != nil },
        sort: \.createdAt,
        order: .reverse
    ) private var scans: [ScanRecord]

    @State private var position = MapCameraPosition.userLocation(fallback: .region(Self.defaultRegion))
    @State private var visibleRegion = Self.defaultRegion
    @State private var showStores = false
    @State private var stores: [AgroStore] = []
    @State private var isSearching = false

    var body: some View {
        @Bindable var router = router
        NavigationStack(path: $router.mapPath) {
            Map(position: $position) {
                UserAnnotation()
                ForEach(scans) { scan in
                    if let coordinate = scan.coordinate {
                        Annotation(scan.topMatch?.title ?? "Scan", coordinate: coordinate) {
                            Button {
                                router.mapPath.append(.scan(scan.id))
                            } label: {
                                ScanPin(isDiseased: scan.isDiseased, kind: scan.kind)
                            }
                            .accessibilityLabel("\(scan.topMatch?.title ?? "Scan"), \(scan.kind.title)")
                            .accessibilityHint("Opens the scan")
                        }
                    }
                }
                if showStores {
                    ForEach(stores) { store in
                        Marker(store.name, systemImage: "storefront", coordinate: store.coordinate)
                            .tint(Color.agrixPrimaryVariant)
                    }
                }
            }
            .mapControls {
                MapUserLocationButton()
                MapCompass()
                MapScaleView()
            }
            .onMapCameraChange(frequency: .onEnd) { context in
                visibleRegion = context.region
            }
            .safeAreaInset(edge: .bottom) { controls }
            // Re-search when the toggle changes or the map moves by about a kilometre.
            .task(id: storeSearchKey) { await refreshStores() }
            .onAppear {
                // The map is where location is obviously useful, so ask here if nobody has yet.
                if container.location.authorizationStatus == .notDetermined {
                    container.location.requestPermission()
                }
            }
            .onChange(of: router.mapFocusScanID, initial: true) { _, scanID in
                focus(on: scanID)
            }
            .navigationTitle("Map")
            .navigationBarTitleDisplayMode(.inline)
            .agrixDestinations()
        }
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Toggle(isOn: $showStores) {
                Label("Nearby agro stores", systemImage: "storefront")
                    .font(.agrixHeadline)
            }
            .tint(Color.agrixAccent)
            if showStores {
                Text(storeStatus)
                    .font(.agrixCaption)
                    .foregroundStyle(Color.agrixTextSecondary)
            }
            // Side by side when it fits, stacked at large text sizes.
            ViewThatFits {
                HStack(spacing: Spacing.md) { legend }
                VStack(alignment: .leading, spacing: Spacing.xs) { legend }
            }
            if scans.isEmpty {
                Text("Saved scans appear here as pins.")
                    .font(.agrixCaption)
                    .foregroundStyle(Color.agrixTextSecondary)
            }
        }
        .padding(Spacing.md)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: Radius.lg))
        .padding(Spacing.md)
    }

    @ViewBuilder
    private var legend: some View {
        legendItem(color: .agrixAccent, symbol: "leaf.fill", text: "Plant or healthy")
        legendItem(color: .agrixDisease, symbol: "exclamationmark", text: "Disease found")
        if showStores {
            legendItem(color: .agrixPrimaryVariant, symbol: "storefront", text: "Store")
        }
    }

    private func legendItem(color: Color, symbol: String, text: String) -> some View {
        Label {
            Text(text)
                .font(.agrixCaption)
                .foregroundStyle(Color.agrixTextPrimary)
        } icon: {
            Image(systemName: symbol)
                .font(.caption2.bold())
                .foregroundStyle(.white)
                .frame(width: legendIconSize, height: legendIconSize)
                .background(color, in: Circle())
        }
    }

    private var storeStatus: String {
        if isSearching { return "Searching this area…" }
        return stores.isEmpty ? "No agro or garden stores found in this area." : "\(stores.count) stores in this area."
    }

    private var storeSearchKey: String {
        guard showStores else { return "off" }
        let center = visibleRegion.center
        return String(format: "%.2f,%.2f", center.latitude, center.longitude)
    }

    private func refreshStores() async {
        guard showStores else {
            stores = []
            return
        }
        isSearching = true
        stores = await AgroStoreSearch.stores(in: visibleRegion)
        isSearching = false
    }

    private func focus(on scanID: UUID?) {
        guard let scanID, let coordinate = scans.first(where: { $0.id == scanID })?.coordinate else { return }
        withAnimation(reduceMotion ? nil : .default) {
            position = .region(MKCoordinateRegion(center: coordinate, span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)))
        }
        router.mapFocusScanID = nil
    }
}

/// Map pin for a scan. The icon differs as well as the colour, so the meaning never relies on colour alone.
private struct ScanPin: View {
    let isDiseased: Bool
    let kind: ScanKind

    var body: some View {
        Image(systemName: isDiseased ? "exclamationmark" : (kind == .plant ? "leaf.fill" : "checkmark"))
            .font(.system(size: 14, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: 34, height: 34)
            .background(isDiseased ? Color.agrixDisease : Color.agrixAccent, in: Circle())
            .overlay(Circle().stroke(.white, lineWidth: 2))
            .shadow(radius: 2)
    }
}
