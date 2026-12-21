import SwiftUI

/// Top-level gate. Onboarding, sign-in and the Face ID lock are added here in Phase 7.
struct RootView: View {
    var body: some View {
        MainTabView()
            .tint(.agrixPrimary)
            // The brand palette is designed for light backgrounds only (as in the Flutter app).
            .preferredColorScheme(.light)
    }
}
