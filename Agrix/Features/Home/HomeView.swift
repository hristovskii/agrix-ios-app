import SwiftData
import SwiftUI

// [REQ-7] Multiple views: home dashboard (greeting, weather risk, recent scans)
struct HomeView: View {
    private static var recentScans: FetchDescriptor<ScanRecord> {
        var descriptor = FetchDescriptor<ScanRecord>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        descriptor.fetchLimit = 3
        return descriptor
    }

    @Environment(AppContainer.self) private var container
    @Environment(AppRouter.self) private var router
    @Environment(SettingsStore.self) private var settings
    @Query(Self.recentScans) private var recent: [ScanRecord]
    @Query private var profiles: [UserProfile]
    @State private var weather = WeatherViewModel()

    var body: some View {
        @Bindable var router = router
        NavigationStack(path: $router.homePath) {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    greeting
                    weatherSection
                    Button {
                        router.selectedTab = .scan
                    } label: {
                        Label("Scan a plant", systemImage: "camera.viewfinder")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color.agrixButtonFill)
                    .controlSize(.large)
                    .font(.agrixHeadline)
                    recentSection
                }
                .padding(Spacing.md)
            }
            .background(Color.agrixBackground)
            .navigationTitle("Agrix")
            .agrixDestinations()
            // Reload when mock mode or location permission changes.
            .task(id: "\(settings.useMockServices)-\(container.location.authorizationStatus.rawValue)") {
                await weather.load(using: container)
            }
            .refreshable { await weather.load(using: container) }
        }
    }

    private var greeting: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("Hi, \(displayName) 👋")
                .font(.agrixTitle2)
                .foregroundStyle(Color.agrixTextPrimary)
            Text("What are you growing today?")
                .font(.agrixBody)
                .foregroundStyle(Color.agrixTextSecondary)
        }
    }

    private var displayName: String {
        profiles.first { $0.email == settings.signedInEmail }?.displayName ?? String(localized: "grower")
    }

    @ViewBuilder
    private var weatherSection: some View {
        switch weather.state {
        case .loading:
            ProgressView("Loading weather…")
                .foregroundStyle(Color.agrixTextPrimary, Color.agrixTextSecondary)
                .frame(maxWidth: .infinity, minHeight: 160)
                .background(Color.agrixSurfaceAlt, in: RoundedRectangle(cornerRadius: Radius.lg))
        case .loaded(let current):
            VStack(alignment: .leading, spacing: Spacing.sm) {
                WeatherRiskCard(weather: current, placeName: weather.usesDeviceLocation ? String(localized: "Your location") : String(localized: "Skopje (default)"))
                if container.location.authorizationStatus == .notDetermined {
                    Button("Use my location", systemImage: "location") {
                        container.location.requestPermission()
                    }
                    .font(.agrixLabel)
                } else if !container.location.isAuthorized, let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                    Link(destination: settingsURL) {
                        Label("Turn on location for local weather", systemImage: "location.slash")
                    }
                    .font(.agrixLabel)
                    .accessibilityHint("Opens iOS Settings")
                }
            }
        case .failed(let message):
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Label(message, systemImage: "cloud.slash")
                    .font(.agrixCallout)
                    .foregroundStyle(Color.agrixError)
                Button("Retry") {
                    Task { await weather.load(using: container) }
                }
                .buttonStyle(.bordered)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Spacing.md)
            .background(Color.agrixSurface, in: RoundedRectangle(cornerRadius: Radius.lg))
        }
    }

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack {
                Text("Recent scans")
                    .font(.agrixTitle3)
                    .foregroundStyle(Color.agrixTextPrimary)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                NavigationLink("View all", value: Route.history)
                    .font(.agrixLabel)
            }
            if recent.isEmpty {
                Text("No scans yet. Tap \"Scan a plant\" to identify your first one.")
                    .font(.agrixCallout)
                    .foregroundStyle(Color.agrixTextSecondary)
            } else {
                VStack(spacing: Spacing.sm) {
                    ForEach(recent) { scan in
                        NavigationLink(value: Route.scan(scan.id)) {
                            ScanRow(scan: scan, showsDate: true)
                                .padding(Spacing.sm)
                                .background(Color.agrixSurface, in: RoundedRectangle(cornerRadius: Radius.md))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}
