import CoreLocation
import Foundation
import Observation

/// Loads current weather for the user's location, or for Skopje until location is allowed.
@Observable
final class WeatherViewModel {
    enum State {
        case loading
        case loaded(CurrentWeather)
        case failed(String)
    }

    private(set) var state = State.loading
    private(set) var usesDeviceLocation = false

    func load(using container: AppContainer) async {
        // Keep showing the last weather while refreshing, so returning to Home does not make the page jump.
        if case .loaded = state {} else { state = .loading }
        var coordinate = LocationService.fallbackCoordinate
        var foundLocation = false
        // Never prompts here: the card offers a button for that instead of asking at launch.
        if container.location.isAuthorized, let location = await container.location.currentLocation() {
            coordinate = location.coordinate
            foundLocation = true
        }
        do {
            let weather = try await container.weather.current(latitude: coordinate.latitude, longitude: coordinate.longitude)
            usesDeviceLocation = foundLocation
            state = .loaded(weather)
        } catch is CancellationError {
            // A newer load replaced this one.
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
