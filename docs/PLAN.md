# Agrix iOS — Plan

Every phase ends with the build gate (`CLAUDE.md`), tests once they exist, a commit, and a report.

## Phase 0 — Recon and docs
- [x] Read the Flutter app, backend models/controllers, and website copy
- [x] Check the Pl@ntNet and Open-Meteo docs
- [x] Record Xcode 27.3 and the iPhone 17 Pro (iOS 26.5) simulator
- [x] CLAUDE.md, SPEC, ARCHITECTURE, API_CONTRACTS, PLAN, DECISIONS, README

## Phase 1 — Foundation
- [x] `git init`, `.gitignore` (Secrets.xcconfig, DerivedData, build/, xcuserdata, .DS_Store)
- [x] Hand-written `Agrix.xcodeproj` (template Swift settings, folder-synchronized groups, app + test target, shared scheme)
- [x] Kingfisher SPM reference (check the current version with Context7), resolve packages
- [x] `Config/Secrets.example.xcconfig` + gitignored `Secrets.xcconfig`, `Info.plist` with `PlantNetAPIKey`, `UIAppFonts`
- [x] `INFOPLIST_KEY_*` usage descriptions (camera, photo library, location when in use, Face ID) for Debug and Release
- [x] Theme: colours, PublicSans fonts (Dynamic Type), spacing, radius
- [x] Asset catalog: logo, crop images, AppIcon, accent colour
- [x] `AgrixApp`, `ModelContainer`, `SettingsStore`, `AppContainer`, `AppRouter`, `MainTabView` with placeholder screens
- [x] SwiftData models moved here from Phase 2 (`ModelContainer` needs a schema)
- [x] Verify that a new file under `Agrix/` is compiled without pbxproj edits
- [x] Build gate, commit

## Phase 2 — Services and data
- [x] `crops.json` (8 crops), `disease_care.json`, `LibrarySeeder`
- [x] Mock JSON files (identical to API_CONTRACTS)
- [x] `APIClient`, `MultipartFormData`, `APIError`, `AppSecrets`
- [x] Plant / Disease identification: protocol + Mock + Live
- [x] Weather: protocol + Mock + Live, `FungalRisk`
- [x] `LocationService`, `AuthService` (mock)
- [x] Tests: decoding fixtures, fungal risk, multipart body, request builder, error mapping, mock auth, seeder
- [x] EPPO codes PHYTIN, ALTESO, SEPTLY confirmed on gd.eppo.int
- [x] Build + test gate, commit

## Phase 3 — Scan flow
- [x] Mode + organ picker, camera availability check
- [x] `CameraPicker` (UIImagePickerController), PhotosPicker, sample images
- [x] `ScanPulseView` (REQ-5)
- [x] Result screen with `ConfidenceRingView` (REQ-5), Kingfisher reference images, care text, mock banner
- [x] Save with GPS coordinates, favourite
- [x] Checked in the simulator: disease scan of a sample photo, Kingfisher reference image, save stored GPS 41.9981, 21.4254 in SwiftData
- [x] Build gate, commit

## Phase 4 — History, favourites, Library
- [x] History: grouped by day, filter, swipe to delete, favourites
- [x] Scan detail
- [x] Library list (Fruits / Vegetables / Favourites, search) and crop detail with Kingfisher
- [x] Home: recent scans, weather + risk card
- [x] `Route` enum + per-tab paths in `AppRouter`; "Check for disease" on a crop opens Scan in disease mode
- [x] Favourite/delete edits saved immediately (`ModelContext.saveNow`); PublicSans Italic bundled for scientific names
- [x] Checked in the simulator: Home weather card, History, scan detail with location, Library (Kingfisher images), crop favourite stored
- [x] Build gate, commit

## Phase 5 — Map
- [x] `Map` with `UserAnnotation`, scan pins coloured by health, tap → detail
- [x] "Nearby agro stores" toggle via `MKLocalSearch`
- [x] "Show on map" in scan detail (`AppRouter.showOnMap`), legend with icons as well as colours, location prompt when the Map tab first opens
- [x] Checked in the simulator: disease pin over Skopje, 26 stores found, pin opens the scan, "Show on map" zooms to it
- [x] Build gate, commit

## Phase 6 — Notifications and deep links
- [x] `NotificationService` with permission request, foreground banners, tap handling
- [x] Disease follow-up, daily watering reminder, test notification, simulated disease alert
- [x] `agrix://scan/<uuid>` with `onOpenURL`, routed through `AppRouter`
- [x] Watering, test and simulated-alert notifications implemented in `NotificationService`; their Settings buttons come in Phase 7
- [x] Follow-up cancelled when its scan is deleted
- [x] `LocationService.currentLocation` reuses a fix under 2 minutes old and times out after 5 s (saving waited 10 s when the simulator lost its location)
- [x] Checked in the simulator: permission prompt after the first disease save, banner in the foreground ~10 s later, tap opens the scan; `simctl openurl agrix://scan/<uuid>` opens the scan
- [x] Build gate, commit

## Phase 7 — Onboarding, auth, Face ID, Profile
- [x] Onboarding pages
- [x] Login / Register (mock), sign out
- [x] `BiometricService` + `LockView`, lock on launch and on return from background
- [x] Profile, edit profile, settings (all toggles and buttons)
- [x] Checked in the simulator: onboarding → register (short password rejected) → Home greets by name; Face ID lock on launch and after the background, wrong face stays locked; simulated alert arrives; sign out → sign in with a mixed-case email; edit profile saved in SwiftData; no password found anywhere in the app container
- [x] `AppLockTests`: lock only when signed in with Face ID on; background locks; sign-out unlocks and resets navigation
- [x] Build gate, commit

## Phase 8 — Polish and delivery
- [x] Accessibility pass: labels/hints, Dynamic Type at XXXL, reduce motion, contrast, decorative images hidden
- [x] Empty, error and loading states everywhere
- [x] `scripts/generate_requirements_map.sh` → `REQUIREMENTS_MAP.md` (Macedonian), with line numbers spot-checked
- [x] README and CLAUDE.md refresh, no TODOs or dead code
- [x] Clean build + tests, `simctl` boot/install/launch, screenshot, check the app stays alive
- [x] Contrast measured (WCAG formula) for every colour pair in use; fixed: disease orange (#E67E22 → #B85A00, white icon 2.85 → 4.67:1), list headings/footers/values and empty states (system grey 3.4:1 → brand grey 6.2:1)
- [x] Dynamic Type checked at Accessibility XXXL on Home, Scan, Map, Library, Profile; fixed: weather figures and risk badge stack, scan names wrap fully, crop rows stack, legend circles and avatar scale
- [x] VoiceOver: weather card reads as one sentence with named figures; map zoom respects Reduce Motion
- [x] Map script verified independently: 40 links, each matches its declaration line; all 40 markers present
- [x] Launch freeze found during the final `simctl` run (white screen 15+ s; `sample` showed `LocationService.init` blocked on the location daemon) and fixed; fresh install now shows the app within 3 s and it stays alive with no faults logged
- [x] Final commit

## Phase 9 — Optional server
- [x] `agrix-server` (Swift, Hummingbird) in its own repo, with tests
- [x] "Use Agrix server" setting, off by default; falls back to demo data with a banner
- [x] Checked in the simulator: server in demo mode, stopped, with an invalid key, and switched off
- [x] Real plant and disease identification with a valid Pl@ntNet key, directly and through the server

## Phase 10 — Improvements
- [x] Polish: uncertain diseases no longer look healthy, scans at one spot share a pin with a menu, dates on Home, no 0 % matches, red delete buttons, a way to turn location on, no page jump when the weather refreshes
- [x] Checked in the simulator: favourites filter, both ways to delete, deleted scans send no reminder, location denied
- [x] Statistics (Swift Charts), notes on scans, sharing a report as PDF; stores from earlier versions open with their scans intact
- [x] Macedonian: every text, crops, disease advice, demo results, notifications and permission messages; language choice in Profile; every main screen checked
- [x] Dark mode following iOS; `ContrastTests` measures every text, icon and fill pairing in both modes
- [x] AI analysis with Gemini: demo text, no key and an invalid key checked in the simulator
- [x] AI analysis with a valid Gemini key: real plant and disease scans, English and Macedonian, saved scan and PDF
- [x] From the updated Flutter app: photo preview, profile photo (saved, unlike the original), remembered email
