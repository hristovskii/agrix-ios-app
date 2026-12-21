import SwiftUI

extension View {
    /// Registers the screens every tab can push, so a `Route` works the same in any stack.
    func agrixDestinations() -> some View {
        navigationDestination(for: Route.self) { route in
            switch route {
            case .history: HistoryView()
            case .statistics: StatisticsView()
            case .scan(let id): ScanDetailView(scanID: id)
            case .crop(let id): CropDetailView(cropID: id)
            }
        }
    }
}
