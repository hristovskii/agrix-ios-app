import CoreLocation
import Observation

// [REQ-1] Location services: one-shot current position with CLLocationManager (when-in-use permission)
@Observable
final class LocationService: NSObject, CLLocationManagerDelegate {
    /// Skopje, used for weather when the location is unavailable.
    static let fallbackCoordinate = CLLocationCoordinate2D(latitude: 41.9981, longitude: 21.4254)

    /// Filled in by `locationManagerDidChangeAuthorization`, which Core Location calls as soon as
    /// the delegate is set. Reading `manager.authorizationStatus` in `init` blocks the main thread
    /// on a call to the location daemon and froze launch for seconds.
    private(set) var authorizationStatus: CLAuthorizationStatus = .notDetermined
    private(set) var lastLocation: CLLocation?

    @ObservationIgnored private let manager = CLLocationManager()
    @ObservationIgnored private var waiting: [CheckedContinuation<CLLocation?, Never>] = []

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    var isAuthorized: Bool {
        authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways
    }

    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    /// The current position, or nil when permission is denied or no fix arrives in time.
    /// Asks for permission first if the user has not decided yet.
    func currentLocation(timeout: Duration = .seconds(5)) async -> CLLocation? {
        // A fix from the last two minutes is good enough for weather and scan pins, and instant.
        if let lastLocation, lastLocation.timestamp.timeIntervalSinceNow > -120 {
            return lastLocation
        }
        switch authorizationStatus {
        case .denied, .restricted:
            return nil
        case .notDetermined:
            // No timeout here: the user is looking at the permission prompt.
            manager.requestWhenInUseAuthorization()
        default:
            manager.requestLocation()
            // Core Location only gives up after about 10 s; never make a save wait that long.
            Task {
                try? await Task.sleep(for: timeout)
                finish(with: nil)
            }
        }
        // Resumed by the delegate callbacks below, or by the timeout.
        return await withCheckedContinuation { waiting.append($0) }
    }

    private func finish(with location: CLLocation?) {
        if let location { lastLocation = location }
        let continuations = waiting
        waiting.removeAll()
        continuations.forEach { $0.resume(returning: location) }
    }

    // CLLocationManager calls its delegate on the thread that created it: here, the main thread.

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        guard !waiting.isEmpty else { return }
        if isAuthorized {
            manager.requestLocation()
        } else if authorizationStatus != .notDetermined {
            finish(with: nil)
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        finish(with: locations.last)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        finish(with: nil)
    }
}
