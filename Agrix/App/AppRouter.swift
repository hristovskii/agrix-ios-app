import Foundation
import Observation

/// Screens that can be pushed onto any tab's navigation stack.
enum Route: Hashable {
    case history
    case statistics
    case scan(UUID)
    case crop(Int)
}

/// App-wide navigation state: the selected tab, each tab's stack, and cross-tab requests.
@Observable
final class AppRouter {
    enum Tab: Hashable {
        case home, scan, map, library, profile
    }

    var selectedTab: Tab = .home
    var homePath: [Route] = []
    var mapPath: [Route] = []
    var libraryPath: [Route] = []
    var profilePath: [Route] = []
    /// Set by "Check for disease" on a crop; the Scan tab applies it once and clears it.
    var requestedScanKind: ScanKind?

    /// Set by "Show on map"; the Map tab centres on this scan once and clears it.
    var mapFocusScanID: UUID?

    /// Back to Home with every tab at its root (after sign-out).
    func reset() {
        homePath = []
        mapPath = []
        libraryPath = []
        profilePath = []
        selectedTab = .home
    }

    func showOnMap(scanID: UUID) {
        mapFocusScanID = scanID
        mapPath = []
        selectedTab = .map
    }

    // [REQ-2] Deep links: one entry point for notification taps and agrix://scan/<id> URLs
    /// Shows a saved scan on top of Home › History, whatever tab was open.
    func open(scanID: UUID) {
        homePath = [.history, .scan(scanID)]
        selectedTab = .home
    }

    /// Handles `agrix://scan/<uuid>`; returns false for anything else.
    @discardableResult
    func open(url: URL) -> Bool {
        guard url.scheme == "agrix", url.host() == "scan",
              let scanID = UUID(uuidString: url.lastPathComponent) else { return false }
        open(scanID: scanID)
        return true
    }

    func startScan(kind: ScanKind) {
        requestedScanKind = kind
        selectedTab = .scan
    }
}
