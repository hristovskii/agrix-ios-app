import OSLog
import SwiftData
import SwiftUI

/// Top-level gate: onboarding, then sign-in, then the tabs, with the Face ID lock on top.
struct RootView: View {
    @Environment(AppContainer.self) private var container
    @Environment(SettingsStore.self) private var settings
    @Environment(AppRouter.self) private var router
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            if !settings.hasCompletedOnboarding {
                OnboardingView()
            } else if settings.signedInEmail == nil {
                LoginView()
            } else {
                // Kept alive under the lock so an unfinished scan or open screen survives.
                MainTabView()
                    .accessibilityHidden(container.isLocked)
            }
            if container.isLocked {
                LockView()
                    .accessibilityAddTraits(.isModal)
            }
        }
            .tint(.agrixPrimary)
            // The brand palette is designed for light backgrounds only (as in the Flutter app).
            .preferredColorScheme(.light)
            .onOpenURL { router.open(url: $0) }
            // Only .background locks: the Face ID prompt itself makes the scene briefly .inactive.
            .onChange(of: scenePhase) { _, phase in
                if phase == .background { container.lockIfEnabled() }
            }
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
