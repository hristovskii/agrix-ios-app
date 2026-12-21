import Observation

/// Owns the app's long-lived objects and hands out services.
/// Injected once through the SwiftUI Environment, so views never build services themselves.
@Observable
final class AppContainer {
    let settings: SettingsStore
    let router = AppRouter()
    let location = LocationService()
    let auth: any AuthService

    init(settings: SettingsStore = SettingsStore()) {
        self.settings = settings
        self.auth = MockAuthService(settings: settings)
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
