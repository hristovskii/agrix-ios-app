import Observation

/// App-wide navigation state: the selected tab now, deep-link routes in later phases.
@Observable
final class AppRouter {
    enum Tab: Hashable {
        case home, scan, map, library, profile
    }

    var selectedTab: Tab = .home
}
