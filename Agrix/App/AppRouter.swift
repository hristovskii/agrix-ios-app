import Foundation
import Observation

/// Screens that can be pushed onto any tab's navigation stack.
enum Route: Hashable {
    case history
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

    func showOnMap(scanID: UUID) {
        mapFocusScanID = scanID
        mapPath = []
        selectedTab = .map
    }

    func startScan(kind: ScanKind) {
        requestedScanKind = kind
        selectedTab = .scan
    }
}
