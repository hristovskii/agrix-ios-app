import Foundation
import Testing
@testable import Agrix

@MainActor
struct SettingsStoreTests {
    /// A fresh, isolated defaults domain per test so tests never touch the app's real settings.
    private func makeDefaults() -> UserDefaults {
        UserDefaults(suiteName: "SettingsStoreTests.\(UUID().uuidString)")!
    }

    @Test func defaultsMatchSpec() {
        let store = SettingsStore(defaults: makeDefaults())
        #expect(store.useMockServices)
        #expect(!store.hasCompletedOnboarding)
        #expect(store.signedInEmail == nil)
        #expect(!store.faceIDEnabled)
        #expect(store.wateringReminderMinutes == 480)
        #expect(store.followUpDelaySeconds == 10)
    }

    @Test func changesPersistAcrossInstances() {
        let defaults = makeDefaults()
        let store = SettingsStore(defaults: defaults)
        store.useMockServices = false
        store.signedInEmail = "ana@example.com"

        let reloaded = SettingsStore(defaults: defaults)
        #expect(!reloaded.useMockServices)
        #expect(reloaded.signedInEmail == "ana@example.com")

        reloaded.rememberedEmail = "ana@example.com"
        #expect(SettingsStore(defaults: defaults).rememberedEmail == "ana@example.com")
        reloaded.rememberedEmail = nil
        #expect(SettingsStore(defaults: defaults).rememberedEmail == nil)
        reloaded.signedInEmail = nil
        #expect(SettingsStore(defaults: defaults).signedInEmail == nil)
    }
}
