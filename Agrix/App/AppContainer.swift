import Observation
import UserNotifications

/// Owns the app's long-lived objects and hands out services.
/// Injected once through the SwiftUI Environment, so views never build services themselves.
@Observable
final class AppContainer {
    let settings: SettingsStore
    let router = AppRouter()
    let location = LocationService()
    let auth: any AuthService
    let notifications: NotificationService

    init(settings: SettingsStore = SettingsStore()) {
        self.settings = settings
        self.auth = MockAuthService(settings: settings)
        self.notifications = NotificationService(router: router)
    }

    /// Schedules the treatment follow-up for a saved disease scan.
    /// The first time, this is where notification permission is requested; after that the
    /// in-app switch in Settings decides.
    func scheduleFollowUpIfAllowed(for scan: ScanRecord) async {
        if !settings.notificationsEnabled {
            guard await notifications.authorizationStatus() == .notDetermined,
                  await notifications.requestPermission() else { return }
            settings.notificationsEnabled = true
        }
        await notifications.scheduleFollowUp(
            for: scan.id,
            diseaseName: scan.topMatch?.title ?? "your plant",
            after: settings.followUpDelaySeconds
        )
    }

    // Services are resolved on every access, so the mock toggle in Settings applies immediately.

    /// Live mode is on but no Pl@ntNet key is configured: identification quietly uses mock data
    /// and the UI shows a banner saying so.
    var isUsingMockFallback: Bool {
        !settings.useMockServices && AppSecrets.plantNetAPIKey == nil
    }

    /// True when identification results come from bundled mock data.
    var usesMockIdentification: Bool {
        settings.useMockServices || AppSecrets.plantNetAPIKey == nil
    }

    var plantIdentifier: any PlantIdentificationService {
        guard !settings.useMockServices, let key = AppSecrets.plantNetAPIKey else {
            return MockPlantIdentificationService()
        }
        return LivePlantIdentificationService(apiKey: key)
    }

    var diseaseIdentifier: any DiseaseIdentificationService {
        guard !settings.useMockServices, let key = AppSecrets.plantNetAPIKey else {
            return MockDiseaseIdentificationService()
        }
        return LiveDiseaseIdentificationService(apiKey: key)
    }

    var weather: any WeatherService {
        settings.useMockServices ? MockWeatherService() : LiveWeatherService()
    }
}
