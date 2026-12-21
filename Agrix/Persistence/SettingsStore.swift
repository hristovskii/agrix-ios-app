import Foundation
import Observation

// [REQ-8] UserDefaults: app preferences and session flags (never passwords)
@Observable
final class SettingsStore {
    private let defaults: UserDefaults

    var hasCompletedOnboarding: Bool {
        didSet { defaults.set(hasCompletedOnboarding, forKey: Key.hasCompletedOnboarding) }
    }
    /// Email of the signed-in local profile; nil means signed out.
    var signedInEmail: String? {
        didSet { defaults.set(signedInEmail, forKey: Key.signedInEmail) }
    }
    /// Filled in on the sign-in screen after signing out; nil when the user does not want that.
    var rememberedEmail: String? {
        didSet { defaults.set(rememberedEmail, forKey: Key.rememberedEmail) }
    }
    var useMockServices: Bool {
        didSet { defaults.set(useMockServices, forKey: Key.useMockServices) }
    }
    /// Send identification through the optional Agrix server instead of straight to Pl@ntNet.
    var useAgrixServer: Bool {
        didSet { defaults.set(useAgrixServer, forKey: Key.useAgrixServer) }
    }
    var faceIDEnabled: Bool {
        didSet { defaults.set(faceIDEnabled, forKey: Key.faceIDEnabled) }
    }
    var notificationsEnabled: Bool {
        didSet { defaults.set(notificationsEnabled, forKey: Key.notificationsEnabled) }
    }
    var wateringReminderEnabled: Bool {
        didSet { defaults.set(wateringReminderEnabled, forKey: Key.wateringReminderEnabled) }
    }
    /// Minutes after midnight, so 480 means 08:00.
    var wateringReminderMinutes: Int {
        didSet { defaults.set(wateringReminderMinutes, forKey: Key.wateringReminderMinutes) }
    }
    /// Delay before the disease follow-up notification; short by default for the demo.
    var followUpDelaySeconds: Int {
        didSet { defaults.set(followUpDelaySeconds, forKey: Key.followUpDelaySeconds) }
    }
    /// Version of crops.json already copied into SwiftData.
    var librarySeedVersion: Int {
        didSet { defaults.set(librarySeedVersion, forKey: Key.librarySeedVersion) }
    }
    /// Language of the crop texts now in SwiftData.
    var librarySeedLanguage: String {
        didSet { defaults.set(librarySeedLanguage, forKey: Key.librarySeedLanguage) }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: [
            Key.useMockServices: true,
            Key.wateringReminderMinutes: 480,
            Key.followUpDelaySeconds: 10,
        ])
        hasCompletedOnboarding = defaults.bool(forKey: Key.hasCompletedOnboarding)
        signedInEmail = defaults.string(forKey: Key.signedInEmail)
        rememberedEmail = defaults.string(forKey: Key.rememberedEmail)
        useMockServices = defaults.bool(forKey: Key.useMockServices)
        useAgrixServer = defaults.bool(forKey: Key.useAgrixServer)
        faceIDEnabled = defaults.bool(forKey: Key.faceIDEnabled)
        notificationsEnabled = defaults.bool(forKey: Key.notificationsEnabled)
        wateringReminderEnabled = defaults.bool(forKey: Key.wateringReminderEnabled)
        wateringReminderMinutes = defaults.integer(forKey: Key.wateringReminderMinutes)
        followUpDelaySeconds = defaults.integer(forKey: Key.followUpDelaySeconds)
        librarySeedVersion = defaults.integer(forKey: Key.librarySeedVersion)
        librarySeedLanguage = defaults.string(forKey: Key.librarySeedLanguage) ?? "en"
    }

    private enum Key {
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
        static let signedInEmail = "signedInEmail"
        static let rememberedEmail = "rememberedEmail"
        static let useMockServices = "useMockServices"
        static let useAgrixServer = "useAgrixServer"
        static let faceIDEnabled = "faceIDEnabled"
        static let notificationsEnabled = "notificationsEnabled"
        static let wateringReminderEnabled = "wateringReminderEnabled"
        static let wateringReminderMinutes = "wateringReminderMinutes"
        static let followUpDelaySeconds = "followUpDelaySeconds"
        static let librarySeedVersion = "librarySeedVersion"
        static let librarySeedLanguage = "librarySeedLanguage"
    }
}
