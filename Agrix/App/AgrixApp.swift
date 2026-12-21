import SwiftData
import SwiftUI

@main
struct AgrixApp: App {
    @State private var container = AppContainer()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(container)
                .environment(container.settings)
                .environment(container.router)
        }
        .modelContainer(for: [ScanRecord.self, Crop.self, UserProfile.self])
    }
}
