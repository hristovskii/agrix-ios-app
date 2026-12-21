import Foundation
import SwiftData
import Testing
@testable import Agrix

@MainActor
struct PersistenceTests {
    private let settings = SettingsStore(defaults: UserDefaults(suiteName: "PersistenceTests.\(UUID().uuidString)")!)
    private let container: ModelContainer

    init() throws {
        container = try ModelContainer(
            for: ScanRecord.self, Crop.self, UserProfile.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
    }

    @Test func registerThenSignInStoresOnlyTheEmailInSettings() throws {
        let auth = MockAuthService(settings: settings)
        let context = container.mainContext

        let profile = try auth.register(displayName: " Ana ", email: "Ana@Example.com ", phone: "070 123 456", password: "secret1", in: context)
        #expect(profile.displayName == "Ana")
        #expect(settings.signedInEmail == "ana@example.com")

        auth.signOut()
        #expect(settings.signedInEmail == nil)

        _ = try auth.signIn(email: "ana@example.com", password: "anything", in: context)
        #expect(settings.signedInEmail == "ana@example.com")
    }

    @Test func authRejectsInvalidInput() throws {
        let auth = MockAuthService(settings: settings)
        let context = container.mainContext
        _ = try auth.register(displayName: "Ana", email: "ana@example.com", phone: "", password: "secret1", in: context)

        #expect(throws: AuthError.accountExists) {
            try auth.register(displayName: "Ana", email: "ana@example.com", phone: "", password: "secret1", in: context)
        }
        #expect(throws: AuthError.invalidEmail) { try auth.signIn(email: "ana@", password: "secret1", in: context) }
        #expect(throws: AuthError.passwordTooShort) { try auth.signIn(email: "ana@example.com", password: "123", in: context) }
        #expect(throws: AuthError.accountNotFound) { try auth.signIn(email: "bob@example.com", password: "secret1", in: context) }
        #expect(throws: AuthError.missingName) {
            try auth.register(displayName: " ", email: "x@example.com", phone: "", password: "secret1", in: context)
        }
    }

    @Test func seederRunsOnceAndKeepsFavourites() throws {
        let context = container.mainContext
        try LibrarySeeder.seedIfNeeded(context: context, settings: settings)
        let crops = try context.fetch(FetchDescriptor<Crop>())
        #expect(crops.count == 8)
        #expect(settings.librarySeedVersion == LibrarySeeder.currentVersion)

        crops[0].isFavorite = true
        settings.librarySeedVersion = 0
        try LibrarySeeder.seedIfNeeded(context: context, settings: settings)
        #expect(try context.fetchCount(FetchDescriptor<Crop>()) == 8)
        #expect(crops[0].isFavorite)
    }

    @Test func scanRecordDerivesTopMatchAndDiseaseState() {
        let low = IdentificationMatch(title: "A", subtitle: "AAA", family: nil, score: 0.1, referenceImageURLs: [])
        let high = IdentificationMatch(title: "B", subtitle: "BBB", family: nil, score: 0.8, referenceImageURLs: [])
        let disease = ScanRecord(kind: .disease, organ: .leaf, imageData: Data(), matches: [low, high], usedMock: true)
        let plant = ScanRecord(kind: .plant, organ: .leaf, imageData: Data(), matches: [high], usedMock: true)

        #expect(disease.topMatch == high)
        #expect(disease.isDiseased)
        #expect(!plant.isDiseased)
    }
}
