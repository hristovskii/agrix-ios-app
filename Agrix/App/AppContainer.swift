import Foundation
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
    let biometrics = BiometricService()
    /// True while the Face ID lock screen covers the app.
    var isLocked: Bool

    /// Result of the last server check; nil before the first one.
    private(set) var serverMode: AgrixServer.Mode?
    private let checkServer: () async -> AgrixServer.Mode

    init(
        settings: SettingsStore = SettingsStore(),
        checkServer: @escaping () async -> AgrixServer.Mode = AgrixServer.currentMode
    ) {
        self.settings = settings
        self.checkServer = checkServer
        self.auth = MockAuthService(settings: settings)
        self.notifications = NotificationService(router: router)
        isLocked = settings.faceIDEnabled && settings.signedInEmail != nil
    }

    /// Called when the app goes to the background, so it reopens behind the lock
    /// (and the app-switcher snapshot shows the lock screen, not the user's data).
    func lockIfEnabled() {
        if settings.faceIDEnabled && settings.signedInEmail != nil { isLocked = true }
    }

    func signOut() {
        auth.signOut()
        router.reset()
        isLocked = false
    }

    /// Asks for permission when needed; returns false if the user has refused notifications.
    func enableNotifications() async -> Bool {
        let granted = await notifications.requestPermission()
        settings.notificationsEnabled = granted
        await syncWateringReminder()
        return granted
    }

    func disableNotifications() {
        settings.notificationsEnabled = false
        notifications.cancelAll()
    }

    /// Schedules or removes the daily reminder to match the current settings.
    func syncWateringReminder() async {
        if settings.notificationsEnabled && settings.wateringReminderEnabled {
            await notifications.scheduleWateringReminder(minutesAfterMidnight: settings.wateringReminderMinutes)
        } else {
            notifications.cancelWateringReminder()
        }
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
            diseaseName: scan.topMatch?.title ?? String(localized: "your plant"),
            after: settings.followUpDelaySeconds
        )
    }

    // Services are resolved on every access, so the mock toggle in Settings applies immediately.

    /// Where identification results come from.
    enum IdentificationSource: Equatable {
        case bundled
        case plantNet(apiKey: String)
        case server(isDemo: Bool)

        /// True when the result is sample data, not an analysis of the photo.
        var isDemo: Bool { self == .bundled || self == .server(isDemo: true) }
    }

    /// Checks the server first when it is switched on; if it is stopped, bundled data is used.
    func identificationSource() async -> IdentificationSource {
        if settings.useMockServices { return .bundled }
        if settings.useAgrixServer {
            await refreshServerMode()
            return serverMode == .live || serverMode == .demo ? .server(isDemo: serverMode == .demo) : .bundled
        }
        return AppSecrets.plantNetAPIKey.map { .plantNet(apiKey: $0) } ?? .bundled
    }

    func refreshServerMode() async {
        guard settings.useAgrixServer, !settings.useMockServices else { return }
        serverMode = await checkServer()
    }

    /// Why scans use demo data although "Use demo data" is off; nil when they do not.
    var scanNotice: String? {
        if settings.useMockServices { return nil }
        if settings.useAgrixServer {
            return switch serverMode {
            case .unreachable: String(localized: "The Agrix server is not running, so scans use demo data.")
            case .demo: String(localized: "The Agrix server has no Pl@ntNet API key, so scans use demo data.")
            case .live, nil: nil
            }
        }
        return AppSecrets.plantNetAPIKey == nil ? String(localized: "No Pl@ntNet API key is set, so scans use demo data.") : nil
    }

    func plantIdentifier(for source: IdentificationSource) -> any PlantIdentificationService {
        switch source {
        case .bundled: MockPlantIdentificationService()
        case .plantNet(let key): LivePlantIdentificationService(apiKey: key)
        case .server: LivePlantIdentificationService(baseURL: AgrixServer.baseURL.appending(path: "v2/"), apiKey: nil)
        }
    }

    func diseaseIdentifier(for source: IdentificationSource) -> any DiseaseIdentificationService {
        switch source {
        case .bundled: MockDiseaseIdentificationService()
        case .plantNet(let key): LiveDiseaseIdentificationService(apiKey: key)
        case .server: LiveDiseaseIdentificationService(baseURL: AgrixServer.baseURL.appending(path: "v2/"), apiKey: nil)
        }
    }

    /// Explains results in words; nil when a real result cannot be analysed because no Gemini key is set.
    func analysisService(isDemo: Bool) -> (any ScanAnalysisService)? {
        // Demo results get the matching sample text; there is nothing real to analyse.
        if isDemo { return MockScanAnalysisService() }
        return AppSecrets.geminiAPIKey.map { LiveScanAnalysisService(apiKey: $0) }
    }

    var weather: any WeatherService {
        settings.useMockServices ? MockWeatherService() : LiveWeatherService()
    }
}
