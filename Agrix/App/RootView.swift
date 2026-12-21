import OSLog
import SwiftData
import SwiftUI

/// Top-level gate. Onboarding, sign-in and the Face ID lock are added here in Phase 7.
struct RootView: View {
    @Environment(SettingsStore.self) private var settings
    @Environment(AppRouter.self) private var router
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        MainTabView()
            .tint(.agrixPrimary)
            // The brand palette is designed for light backgrounds only (as in the Flutter app).
            .preferredColorScheme(.light)
            .onOpenURL { router.open(url: $0) }
            .task {
                do {
                    try LibrarySeeder.seedIfNeeded(context: modelContext, settings: settings)
                } catch {
                    // The library stays empty; the next launch retries because the version was not saved.
                    Logger(subsystem: "mk.finki.agrix", category: "seed").error("Library seeding failed: \(error)")
                }
            }
    }
}
