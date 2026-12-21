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

    @Test func displayedMatchesDropZeroPercentButKeepTheBest() {
        func match(_ score: Double) -> IdentificationMatch {
            IdentificationMatch(title: "\(score)", subtitle: "", family: nil, score: score, referenceImageURLs: [])
        }
        #expect(IdentificationMatch.displayed([match(0.002), match(0.5), match(0.1)]).map(\.score) == [0.5, 0.1])
        #expect(IdentificationMatch.displayed([0.4, 0.3, 0.2, 0.05].map(match)).count == 3)
        #expect(IdentificationMatch.displayed([match(0.004)]).count == 1)
        #expect(IdentificationMatch.displayed([]).isEmpty)
    }

    @Test func mapGroupsScansFromTheSameSpot() {
        func scan(_ kind: ScanKind, _ latitude: Double?, minutesAgo: Double) -> ScanRecord {
            let match = IdentificationMatch(title: "M", subtitle: "S", family: nil, score: 0.8, referenceImageURLs: [])
            return ScanRecord(
                kind: kind, organ: .leaf, imageData: Data(), matches: [match], latitude: latitude,
                longitude: latitude.map { _ in 21.4254 }, usedMock: true, createdAt: .now.addingTimeInterval(-60 * minutesAgo)
            )
        }
        let older = scan(.disease, 41.99810, minutesAgo: 5)
        let newer = scan(.plant, 41.99811, minutesAgo: 1)
        let far = scan(.plant, 42.1, minutesAgo: 1)
        let places = ScanPlace.group([older, far, scan(.plant, nil, minutesAgo: 0), newer])

        #expect(places.map(\.scans.count) == [2, 1])
        #expect(places[0].scans.map(\.id) == [newer.id, older.id])
        #expect(places[0].finding == .disease)
        #expect(places[1].finding == .plant)
    }

    @Test func scanRecordDerivesTopMatchAndDiseaseState() {
        let low = IdentificationMatch(title: "A", subtitle: "AAA", family: nil, score: 0.1, referenceImageURLs: [])
        let high = IdentificationMatch(title: "B", subtitle: "BBB", family: nil, score: 0.8, referenceImageURLs: [])
        let disease = ScanRecord(kind: .disease, organ: .leaf, imageData: Data(), matches: [low, high], usedMock: true)
        let plant = ScanRecord(kind: .plant, organ: .leaf, imageData: Data(), matches: [high], usedMock: true)

        #expect(disease.topMatch == high)
        #expect(disease.finding == .disease)
        #expect(plant.finding == .plant)

        let weak = ScanRecord(kind: .disease, organ: .leaf, imageData: Data(), matches: [low], usedMock: false)
        #expect(weak.finding == .uncertainDisease)
    }
}
