import Observation

/// Owns the app's long-lived objects and hands out services.
/// Injected once through the SwiftUI Environment, so views never build services themselves.
@Observable
final class AppContainer {
    let settings: SettingsStore
    let router = AppRouter()

    init(settings: SettingsStore = SettingsStore()) {
        self.settings = settings
    }
}
