import Foundation
import Testing
@testable import Agrix

@MainActor
struct AppLockTests {
    private func makeSettings(faceID: Bool, email: String?) -> SettingsStore {
        let settings = SettingsStore(defaults: UserDefaults(suiteName: "AppLockTests.\(UUID().uuidString)")!)
        settings.faceIDEnabled = faceID
        settings.signedInEmail = email
        return settings
    }

    @Test func startsLockedOnlyWhenSignedInWithFaceIDOn() {
        #expect(AppContainer(settings: makeSettings(faceID: true, email: "a@b.mk")).isLocked)
        #expect(!AppContainer(settings: makeSettings(faceID: false, email: "a@b.mk")).isLocked)
        #expect(!AppContainer(settings: makeSettings(faceID: true, email: nil)).isLocked)
    }

    @Test func backgroundLocksAndSignOutUnlocksAndResets() {
        let container = AppContainer(settings: makeSettings(faceID: true, email: "a@b.mk"))
        container.isLocked = false
        container.router.selectedTab = .profile
        container.router.profilePath = [.history]

        container.lockIfEnabled()
        #expect(container.isLocked)

        container.signOut()
        #expect(!container.isLocked)
        #expect(container.settings.signedInEmail == nil)
        #expect(container.router.selectedTab == .home)
        #expect(container.router.profilePath.isEmpty)
    }
}
