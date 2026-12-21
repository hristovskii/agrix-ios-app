# Agrix iOS — Architecture

## Layers

```
Views (Features/, Components/)        SwiftUI, @Query for SwiftData lists, small @Observable view models for async work
   │ read AppContainer from Environment
AppContainer / AppRouter / SettingsStore
   │ resolves protocol → Mock or Live
Services (Services/)                  protocols + Mock + Live, async throws
   │
Networking (Networking/)              APIClient (URLSession), MultipartFormData, DTOs, AppSecrets
Persistence                           SwiftData ModelContainer, UserDefaults (SettingsStore)
```

Rules: views never build services or `URLRequest`s; services never import SwiftUI; DTOs are mapped to app models (`IdentificationMatch`, `CurrentWeather`) inside the Live services, so views never see API shapes.

## Folder structure

```
agrix-ios-app/
  Agrix.xcodeproj                  hand-written, folder-synchronized groups
  Config/Secrets.example.xcconfig  committed; copy to Secrets.xcconfig (gitignored)
  scripts/generate_requirements_map.sh
  REQUIREMENTS_MAP.md              generated, Macedonian
  docs/
  Agrix/
    App/          AgrixApp.swift, AppContainer.swift, AppRouter.swift, RootView.swift, MainTabView.swift
    Theme/        AgrixColor.swift, AgrixFont.swift, Spacing.swift
    Models/       ScanRecord.swift, Crop.swift, UserProfile.swift, IdentificationMatch.swift, Organ.swift, ScanKind.swift
    Persistence/  SettingsStore.swift, LibrarySeeder.swift
    Networking/   APIClient.swift, APIError.swift, MultipartFormData.swift, PlantNetRequest.swift, PlantNetDTOs.swift,
                  OpenMeteoDTOs.swift, AppSecrets.swift, BundleJSON.swift
    Services/
      Identification/  PlantIdentificationService.swift (protocol + Mock + Live), DiseaseIdentificationService.swift, DiseaseCareGuide.swift
      Weather/         WeatherService.swift (protocol + Mock + Live, CurrentWeather), WeatherCondition.swift, FungalRisk.swift
      Location/        LocationService.swift, AgroStoreSearch.swift
      Auth/            AuthService.swift
      Notifications/   NotificationService.swift
      Biometrics/      BiometricService.swift
    Features/
      Onboarding/ Auth/ Lock/ Home/ Scan/ Results/ History/ Map/ Library/ Profile/
    Components/   ConfidenceRingView.swift, ScanPulseView.swift, WeatherRiskCard.swift, ScanRow.swift,
                  EmptyStateView.swift, MockBanner.swift, RemoteImage.swift, CameraPicker.swift
    Resources/    Assets.xcassets, Fonts/PublicSans-{Regular,SemiBold}.ttf, MockData/*.json, Data/{crops,disease_care}.json
                  (synchronized folders copy resources flat into the bundle, so every file name must be unique)
    Info.plist    UIAppFonts, PlantNetAPIKey = $(PLANTNET_API_KEY)
  AgrixTests/     DecodingTests, FungalRiskTests, NetworkingTests, PersistenceTests, SettingsStoreTests (Swift Testing)
```

## App entry and dependency container

```swift
@main struct AgrixApp: App {
    @State private var container = AppContainer()
    var body: some Scene {
        WindowGroup { RootView().environment(container).environment(container.router) }
            .modelContainer(for: [ScanRecord.self, Crop.self, UserProfile.self])
    }
}
```

`AppContainer` (`@Observable`, MainActor) owns:

- `settings: SettingsStore`
- `router: AppRouter`
- `location: LocationService` (a single long-lived `CLLocationManager`)
- `notifications: NotificationService`
- `biometrics: BiometricService`
- `auth: AuthService` (Mock only for now, see DECISIONS)
- computed `weather`, which returns Mock or Live on each call based on `settings.useMockServices`
- `identificationSource()`, which decides per scan: bundled demo data, Pl@ntNet with the app's key, or the optional Agrix server. `plantIdentifier(for:)` and `diseaseIdentifier(for:)` return the matching service, and `scanNotice` is the `MockBanner` text when scans use demo data unexpectedly (no key, server stopped or keyless)

Resolving on each call means the Settings toggle takes effect immediately, with no restart.

## Optional Agrix server

[agrix-server](https://github.com/hristovskii/agrix-server) is a separate Swift project that keeps the Pl@ntNet key off the device. It has the same paths and JSON as Pl@ntNet, so the Live services only get another `baseURL` and no key. It is off by default (`settings.useAgrixServer`). When on, `AgrixServer.currentMode()` asks `/health` (2 s timeout) before each scan; if there is no answer, bundled data is used. `NSAllowsLocalNetworking` permits plain HTTP to `localhost`.

## Service protocols

```swift
protocol PlantIdentificationService { func identify(image: Data, organ: Organ) async throws -> [IdentificationMatch] }
protocol DiseaseIdentificationService { func identify(image: Data, organ: Organ) async throws -> [IdentificationMatch] }
protocol WeatherService { func current(latitude: Double, longitude: Double) async throws -> CurrentWeather }
protocol AuthService {
    func signIn(email: String, password: String, in context: ModelContext) throws -> UserProfile
    func register(displayName: String, email: String, phone: String, password: String, in context: ModelContext) throws -> UserProfile
    func signOut()
}
```

- Live identification: JPEG (resized in the Scan flow to max 1600 px, quality 0.8) → `PlantNetRequest.make` → `MultipartFormData` (`images`, `organs`) → `POST https://my-api.plantnet.org/v2/identify/all` or `/v2/diseases/identify` with `api-key`, `lang=en`, `nb-results=3`, `include-related-images=true`.
- `APIClient` maps HTTP status to `APIError` (`.notFound` → "No plant recognised", `.rateLimited` → "Daily quota reached", `.unauthorized` → "Invalid API key", `.service(reason)` for Open-Meteo's error body, `.network`, `.decoding`). URL cancellation becomes `CancellationError` so leaving a screen never shows an error.
- Mock services decode the bundled JSON with the same DTOs as Live, so the mock path also exercises the real mapping code.
- `LocationService` is not Mock/Live: it is Apple's framework. In Mock mode the weather card uses the location if it is available, otherwise Skopje (41.9981, 21.4254). On the simulator the location comes from Features › Location.
- `NotificationService` and `BiometricService` wrap the system frameworks directly. Local notifications are the assignment's "mock notifications".

## SwiftData

- One `ModelContainer` for `ScanRecord`, `Crop` and `UserProfile`, attached at the `App` level.
- Lists use `@Query` (History sorted by `createdAt` desc, Library filtered by category).
- `LibrarySeeder.seedIfNeeded(context:settings:)` runs once from `RootView.task`. It decodes `crops.json` and inserts the crops when `settings.librarySeedVersion` is lower than the current version.
- `ScanRecord.imageData` uses `@Attribute(.externalStorage)` so photos don't bloat the SQLite file.
- `IdentificationMatch` is a `Codable` struct stored as a SwiftData composite attribute.

## Navigation and deep links

- `RootView` is a gate. It shows `LockView` when Face ID is enabled and the app is locked; otherwise `OnboardingView`, then `AuthView` (until `settings.signedInEmail != nil`), then `MainTabView`.
- `MainTabView` has a `TabView(selection: $router.selectedTab)`, and each tab owns a `NavigationStack(path:)`. Routes are a `Hashable` enum (`.scan(UUID)`, `.crop(Int)`, `.history`, …) mapped with `navigationDestination(for:)`.
- `AppRouter` (`@Observable`): `selectedTab`, one `[Route]` path per tab (`homePath`, `mapPath`, `libraryPath`, `profilePath`), `startScan(kind:)` for the crop "Check for disease" shortcut, and (Phase 6) `open(scanID:)`, which switches to Home and appends `.history` and `.scan(id)`.
- `Route` (`history`, `scan(UUID)`, `crop(Int)`) is resolved by `.agrixDestinations()`, so every stack can show every screen. Detail screens take an id and use `@Query` with an id predicate, so a deleted record shows "not found" instead of crashing.
- History filters with a `#Predicate` on `kindRaw`/`isFavorite` (rebuilt when the filter changes); the Library filters its 8 crops in memory because search needs substring matching anyway.
- Notification tap: `NotificationService` is the `UNUserNotificationCenterDelegate`. `didReceive` reads `userInfo["scanID"]` and calls `router.open(scanID:)`. `willPresent` returns `[.banner, .sound, .list]`.
- URL: `RootView.onOpenURL` parses `agrix://scan/<uuid>` and calls the same `router.open(scanID:)`. If the app is locked, the route is applied after unlock.
- Face ID lock: `scenePhase == .background` sets `isLocked = true` when Face ID is enabled; `RootView` shows `LockView`, which calls `BiometricService.authenticate()` on appear.

## Root gate and app lock

`RootView` shows `OnboardingView` until `hasCompletedOnboarding`, then `LoginView` (with `RegisterView` pushed) while `signedInEmail` is nil, then `MainTabView`. `LockView` sits on top in a `ZStack` while `AppContainer.isLocked`, so the tabs keep their state under it and VoiceOver cannot reach them (`accessibilityHidden`). The container starts locked when Face ID is on and someone is signed in, and `lockIfEnabled()` runs when `scenePhase` becomes `.background` (not `.inactive`, which the Face ID sheet itself triggers). `LockView` asks for Face ID once the scene is `.active`; `BiometricService` uses `.deviceOwnerAuthentication`, so the passcode is the fallback.

## Scan flow

`ScanView` → `ScanViewModel.identify(_:using:)` → `ImagePreparer.jpegData` (`@concurrent`, off the main actor, max 1600 px) → `container.identificationSource()` → `plantIdentifier(for:)` / `diseaseIdentifier(for:)` → `ScanDraft` (unsaved result, `Hashable` by id) → `navigationDestination(item:)` pushes `ResultView`. Saving asks `LocationService` for a fix (the first save triggers the permission prompt) and inserts a `ScanRecord`. `ScanResultContent` renders the report and is reused by the saved-scan detail screen.

Photo sources: `CameraPicker` (shown only when `UIImagePickerController.isSourceTypeAvailable(.camera)`), `PhotosPicker` (no library permission needed, it runs out of process), and bundled sample photos.

## Map

`ScanMapView` uses the iOS 17 `Map(position:)` API: `UserAnnotation`, one `Annotation` per scan with coordinates (`@Query` with a `latitude != nil` predicate; tapping pushes `.scan(id)` on `mapPath`), and `Marker`s for stores. `AgroStoreSearch` runs two `MKLocalSearch` queries ("agricultural supply", "garden center") for the visible region and merges them; the search re-runs via `.task(id:)` when the map centre moves by about 0.01° (≈1 km). Pins use a different icon as well as a different colour.

## Custom views (REQ-5)

- `ConfidenceRingView(score:)`: a background ring plus a trimmed `Circle` stroked with an `AngularGradient` (error → accent → confidence fill). `trim(to:)` animates from 0 to the score, and the percentage counts up through an `Animatable` text modifier. Accessibility element: "Confidence 87 percent". With reduce motion, the final value shows with no animation.
- `ScanPulseView`: three concentric circles scaling and fading in a `TimelineView(.animation)` loop, plus a rotating sweep gradient over a leaf SF Symbol. Labelled "Identifying, please wait". With reduce motion, it shows a static ring and a `ProgressView`.

## Languages

English is the source language, Macedonian the translation. UI texts are in `Resources/Localizable.xcstrings`, permission messages in `InfoPlist.xcstrings`. Views use literals (`Text("…")`, `LocalizedStringKey` parameters); code that returns a `String` uses `String(localized:)`. `BundleJSON` prefers `name_mk.json` over `name.json` when the app runs in Macedonian, which covers crops, disease advice and demo results. `LibrarySeeder` rewrites the crop texts in SwiftData when the language changes and keeps favourites.

## Light and dark

The app follows iOS. `AgrixColor` gives each colour a light and a dark value: foregrounds for text and icons, `…Fill` colours behind white content. PDF reports are always light. `ContrastTests` fails if a pairing drops below WCAG AA in either mode.

## AI analysis

`AnalysisCard` asks `container.analysisService(isDemo:)`: the sample text for demo results, `LiveScanAnalysisService` (Gemini) for real ones, or nothing without a key. New results are analysed right away, saved scans only on request. `AnalysisTopic` owns the headings and the instruction for each part, so headings are always in the app's language. The result is stored in `ScanRecord.analysis`, also when the scan was saved before the answer arrived.
