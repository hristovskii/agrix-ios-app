# Agrix iOS — Specification

Agrix helps growers identify plants and detect crop diseases from a photo, then get treatment and prevention guidance. It is a local-first port of the Flutter app: SwiftData is the only database, Pl@ntNet is called directly for identification, and Open-Meteo provides weather.

Tone (from the website): plain, practical and honest about limits. Results below 30 % confidence are labelled "Uncertain — confirm with an agronomist".

## 1. Flow

```
Launch ─► [Face ID lock, if enabled] ─► Onboarding (first launch) ─► Login / Register ─► Tab shell
```

Tabs: **Home · Scan · Map · Library · Profile**. History opens from Home ("View all") and Profile.

## 2. Screens

| Screen | Contents | Actions |
|---|---|---|
| Onboarding | 3 pages: Identify plants · Detect diseases · Get reminders. Logo, PublicSans headings. | Next / Skip / Get started. Sets `hasCompletedOnboarding`. |
| Login | Email, password (show/hide), "Remember my email" switch, "Create account" link | Mock sign-in: email must match a local `UserProfile`, password ≥ 6 chars (not stored). |
| Register | Name, email, phone, password | Creates a `UserProfile`, signs in. |
| Lock | Logo, "Unlock with Face ID" | `LAContext` evaluation; device-passcode fallback. |
| Home | Greeting "Hi, {name}", weather + fungal-risk card, quick Scan button, 3 recent scans, "View all" | Opens Scan, a scan detail, History. |
| Scan | Mode segmented control (Plant ID / Disease ID), organ picker (auto, leaf, flower, fruit, bark), image source buttons: Camera (when available), Photo library, Sample images | Picking an image starts identification. `ScanPulseView` runs while it waits. |
| Result | Photo, top 3 matches each with `ConfidenceRingView`, name, scientific name / EPPO code, family; uncertain badge below 30 %; for diseases, treatment + prevention text; AI analysis (labelled as such; sample text in demo mode, hidden without a Gemini key); reference images (Kingfisher); mock banner when Mock is in use | Save (stores the scan with GPS, schedules the follow-up for diseases), Favourite, Scan again. |
| History | List grouped by day, filter All / Plants / Diseases, favourites toggle, swipe to delete | Opens Scan detail. |
| Scan detail | Same layout as Result, plus date, location and "My notes" | Favourite, Delete (confirmation), "Show on map", share the report as PDF. |
| Statistics | Totals per result, scans per week (last 8 weeks), most frequent confident diseases and plants, how many are demo results | Opens from History and Profile. |
| Map | `Map` with user location, one pin per scan that has coordinates (green = plant, orange = disease ≥ 30 %, grey "?" = disease below 30 %), "Nearby agro stores" toggle | Tap a pin → Scan detail. Store results come from `MKLocalSearch`. |
| Library | Segmented Fruits / Vegetables / Favourites, search, crop cards | Opens Crop detail. |
| Crop detail | Image, scientific name, Info & Care rows (watering, planting/harvest season, sunlight, family, origin, nutrition), description, culinary uses | Favourite; "Check for disease" opens Scan in disease mode. |
| Profile | Avatar initials, name, email, links to History and Edit profile | Sign out (confirmation). |
| Edit profile | Name, phone | Saves to SwiftData. |
| Settings (inside Profile) | Face ID lock toggle, notifications toggle, daily watering reminder (toggle + time), follow-up delay, demo data toggle, Agrix server toggle (only when demo data is off), "Send test notification", "Simulate disease alert nearby", About | Writes `SettingsStore`. |

States on every data screen: loading (`ProgressView` or `ScanPulseView`), empty (`EmptyStateView`), error (message + Retry).

## 3. Data model

### SwiftData (`@Model`)

| Model | Fields |
|---|---|
| `ScanRecord` | `id: UUID`, `kindRaw: String` (`ScanKind` plant/disease, raw so `#Predicate` can filter), `organ: Organ`, `createdAt: Date`, `imageData: Data` (`.externalStorage`), `latitude: Double?`, `longitude: Double?`, `matches: [IdentificationMatch]`, `isFavorite: Bool`, `notes: String`, `analysis: [AnalysisSection]`, `usedMock: Bool` |
| `Crop` | `id: Int`, `name`, `categoryRaw: String` (`CropCategory` fruit/vegetable), `summary`, `scientificName`, `family`, `originRegion`, `harvestSeason`, `watering`, `sunlight`, `nutritionalInfo`, `culinaryUses: [String]`, `localImageName: String?`, `remoteImageURL: String?`, `isFavorite: Bool` |
| `UserProfile` | `email` (unique), `displayName`, `phone`, `createdAt`, `photo: Data?` (`.externalStorage`, max 512 px) |

`IdentificationMatch` (Codable value stored inside `ScanRecord`): `title` (common name or disease label), `subtitle` (scientific name or EPPO code), `family: String?`, `score: Double`, `referenceImageURLs: [String]`.

Derived: `ScanRecord.topMatch`, `isDiseased` (`kind == .disease && topMatch.score >= 0.3`).

### UserDefaults (`SettingsStore`)

| Key | Type | Default |
|---|---|---|
| `hasCompletedOnboarding` | Bool | false |
| `signedInEmail` | String? | nil |
| `rememberedEmail` | String? (filled in at sign-in; set when registering or by the switch) | nil |
| `useMockServices` | Bool | true |
| `useAgrixServer` | Bool | false |
| `librarySeedLanguage` | String (language of the crop texts in SwiftData) | en |
| `AppleLanguages` | iOS's own key for the app's language, written by the language choice in Profile | not set |
| `faceIDEnabled` | Bool | false |
| `notificationsEnabled` | Bool | false |
| `wateringReminderEnabled` | Bool | false |
| `wateringReminderMinutes` | Int (minutes after midnight) | 480 (08:00) |
| `followUpDelaySeconds` | Int | 10 |
| `librarySeedVersion` | Int | 0 |

## 4. Mock data plan

All files live in `Agrix/Resources/MockData/` and match `docs/API_CONTRACTS.md` byte for byte.

| File | Used by | Content |
|---|---|---|
| `plantnet_identify.json` | `MockPlantIdentificationService` | Tomato (*Solanum lycopersicum*) 0.874, *S. pimpinellifolium* 0.061, *Physalis philadelphica* 0.012 |
| `plantnet_diseases.json` | `MockDiseaseIdentificationService` | PHYTIN (late blight) 0.781, ALTESO (early blight) 0.118, SEPTLY (Septoria leaf spot) 0.043 |
| `openmeteo_current.json` | `MockWeatherService` | Skopje, 18.4 °C, 88 % RH (shows "High" fungal risk in the demo) |

Mock latency: identification 1.5 s, weather 0.6 s (the values the Flutter config defined).

Bundled content files (`Agrix/Resources/Data/`):

- `crops.json`: 8 crops (Apple, Banana, Strawberry, Mango, Tomato, Carrot, Spinach, Broccoli), seeded into SwiftData on first launch.
- `disease_care.json`: treatment and prevention text keyed by EPPO code, plus a `default` entry for unknown codes.

Sample images for the simulator: the crop photos from the Flutter app (tomato, spinach, broccoli, carrot, banana) in the asset catalog.

## 5. Notifications (local only)

| Trigger | Content | Deep link |
|---|---|---|
| Saving a disease scan | "Check your {crop}: time for the follow-up treatment" after `followUpDelaySeconds` | `scanID` → Scan detail |
| Daily watering reminder | Repeating calendar trigger at the chosen time | Home |
| "Send test notification" | 3 s later | Home |
| "Simulate disease alert nearby" | "Late blight reported 2 km from you" after 3 s | Latest disease scan, else Map |

Permission is requested the first time the user saves a disease scan or turns on a notification setting, not at launch. A `UNUserNotificationCenterDelegate` shows banners while the app is in the foreground.

## 6. Requirement → feature

| REQ | Feature | Main types |
|---|---|---|
| 1 Maps & location | Map tab with scan pins, user location, nearby agro stores; GPS on save; weather for the current location | `ScanMapView`, `LocationService`, `AgroStoreSearch` |
| 2 Notifications (mock) | Follow-up, watering reminder, test + simulated alert, foreground banners, tap → deep link | `NotificationService`, `AppRouter` |
| 3 Camera + sensor | Camera capture (with simulator fallback); Face ID app lock | `CameraPicker`, `BiometricService`, `LockView` |
| 4 External API | Pl@ntNet plant + disease identification; Open-Meteo weather | `LivePlantIdentificationService`, `LiveDiseaseIdentificationService`, `LiveWeatherService`, `APIClient` |
| 5 Custom view | `ConfidenceRingView`, `ScanPulseView` (shapes, gradients, animation in code) | `Components/` |
| 6 3rd-party library | Kingfisher for remote reference and crop images | `RemoteImage` |
| 7 Multiple views | 5 tabs + onboarding, auth, result, detail, history, settings screens | `RootView`, `MainTabView` |
| 8 SwiftData + UserDefaults | Scans, crops, profile in SwiftData; settings and session in UserDefaults | `ScanRecord`, `Crop`, `UserProfile`, `SettingsStore` |
