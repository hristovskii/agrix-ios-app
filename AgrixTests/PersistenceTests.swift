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
        #expect(settings.rememberedEmail == "ana@example.com")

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

    @Test func macedonianCropsMatchTheEnglishOnes() throws {
        let english = try BundleJSON.decode([CropSeed].self, named: "crops")
        let macedonian = try BundleJSON.decode([CropSeed].self, named: "crops_mk")
        #expect(macedonian.map(\.id) == english.map(\.id))
        #expect(macedonian.map(\.category) == english.map(\.category))
        #expect(macedonian.map(\.culinaryUses.count) == english.map(\.culinaryUses.count))

        let care = try BundleJSON.decode([String: DiseaseCare].self, named: "disease_care")
        let careInMacedonian = try BundleJSON.decode([String: DiseaseCare].self, named: "disease_care_mk")
        #expect(care.keys.sorted() == careInMacedonian.keys.sorted())
    }

    @Test func changingLanguageRefreshesCropsButKeepsFavourites() throws {
        let context = container.mainContext
        try LibrarySeeder.seedIfNeeded(context: context, settings: settings, language: "en")
        let crop = try #require(try context.fetch(FetchDescriptor<Crop>()).first)
        let name = crop.name
        crop.isFavorite = true
        crop.name = "text in the previous language"

        try LibrarySeeder.seedIfNeeded(context: context, settings: settings, language: "en")
        #expect(crop.name == "text in the previous language")
        try LibrarySeeder.seedIfNeeded(context: context, settings: settings, language: "mk")
        #expect(crop.name == name)
        #expect(crop.isFavorite)
        #expect(try context.fetchCount(FetchDescriptor<Crop>()) == 8)
    }

    @Test func macedonianTextsAndPluralsAreInTheApp() throws {
        let path = try #require(Bundle.main.path(forResource: "mk", ofType: "lproj"))
        let macedonian = try #require(Bundle(path: path))
        #expect(macedonian.localizedString(forKey: "Scan a plant", value: nil, table: nil) == "Скенирај растение")
        let format = macedonian.localizedString(forKey: "%lld scans", value: nil, table: nil)
        let locale = Locale(identifier: "mk")
        #expect(String(format: format, locale: locale, 1) == "1 скенирање")
        #expect(String(format: format, locale: locale, 11) == "11 скенирања")
        #expect(String(format: format, locale: locale, 21) == "21 скенирање")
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
