# Agrix iOS — Decisions

| # | Date | Decision | Why |
|---|---|---|---|
| 1 | 2026-12-21 | Local-first: SwiftData is the only database; the backend is not used. | The backend only implements Pl@ntNet proxying and `/User/me`. History, favourites and the crop catalogue the Flutter app calls do not exist there. |
| 2 | 2026-12-21 | Pl@ntNet is called directly; the key comes from the gitignored `Secrets.xcconfig` → Info.plist → `AppSecrets`. | No server to run during grading; the key never enters git. |
| 3 | 2026-12-21 | Mock/Live per service, chosen at call time from `useMockServices` (default on). Live without a key falls back to Mock with a banner. | The demo works offline and without a key, and the toggle needs no restart. |
| 4 | 2026-12-21 | Open-Meteo for weather. | No key, so REQ-4 works in Live mode today. |
| 5 | 2026-12-21 | `Agrix.xcodeproj` is hand-written, mirroring the Xcode 27.3 App template settings (Swift 5 mode, MainActor default isolation, approachable concurrency). | The project folder did not exist; the user asked Claude Code to create everything. |
| 6 | 2026-12-21 | Mock JSON follows the documented Pl@ntNet/Open-Meteo shapes, not the Flutter app. | The Flutter app has no mock layer and renders the raw response as Markdown. |
| 7 | 2026-12-21 | Disease treatment/prevention text comes from a bundled `disease_care.json` keyed by EPPO code, with a default entry. | Pl@ntNet returns only an EPPO code, a label and a score. |
| 8 | 2026-12-21 | `AuthService` has only a local mock implementation; `useMockServices` does not affect it. No password is stored anywhere; sign-in checks that the email exists and the password has at least 6 characters. | Firebase is out of scope; the protocol lets it be added later without touching views. |
| 9 | 2026-12-21 | Crop library: 8 crops written by us into `crops.json` (the FAQ list). Local photos for 5; Apple, Strawberry and Mango load from the Flutter app's Wikimedia URLs with Kingfisher. | There is no seed data in any repo. |
| 10 | 2026-12-21 | Confidence below 30 % is labelled "Uncertain". Map pins: orange for disease scans with top score ≥ 30 %, green otherwise. | The threshold is the website's own rule. |
| 11 | 2026-12-21 | Fungal risk is a simple humidity/temperature rule, shown with a disclaimer. | Enough for the demo; honest about its limits. |
| 12 | 2026-12-21 | Deep links: notification `scanID` and `agrix://scan/<uuid>` both go through `AppRouter.open(scanID:)`. | One code path; the URL makes the demo testable with `simctl openurl`. |
| 13 | 2026-12-21 | Simulator: iPhone 17 Pro on iOS 26.5, destination pinned with `OS=26.5`. | Its name exists on several installed runtimes. |
| 14 | 2026-12-21 | The Pl@ntNet key flows `Config/Agrix.xcconfig` (committed, empty key) → `#include? "Secrets.xcconfig"` (optional, gitignored) → Info.plist `PlantNetAPIKey`. | A clean clone builds without the secrets file. |
| 15 | 2026-12-21 | Light appearance only (`.preferredColorScheme(.light)`); iPhone only, portrait. | The Flutter palette has no dark variant; it keeps contrast predictable. |
| 16 | 2026-12-21 | `textMuted` is #6B6B6B instead of Flutter's #9A9A9A. | #9A9A9A is 2.6:1 on the background; #6B6B6B is about 4.9:1 (WCAG AA). |
| 17 | 2026-12-21 | Enums used in queries (`ScanRecord.kindRaw`, `Crop.categoryRaw`) are stored as raw strings; value types are marked `nonisolated`. | `#Predicate` cannot reliably compare enum properties; with MainActor default isolation, value types used by SwiftData must not be actor-isolated. |
| 18 | 2026-12-21 | Favourite toggles and deletes call `ModelContext.saveNow()` instead of relying on autosave. | In testing, a favourite was lost when the app was killed before autosave ran. |
| 19 | 2026-12-21 | Home never triggers the location prompt: it shows Skopje weather with a "Use my location" button until permission is granted; the first prompt otherwise comes from saving a scan. | Ask for permission when its benefit is visible, not at launch. |
| 20 | 2026-12-21 | Segmented filters sit inside the List (Library) or use an inline title (History). | A `safeAreaInset` bar hid the large navigation title on iOS 26. |
| 21 | 2026-12-21 | Nearby stores = two MKLocalSearch queries ("agricultural supply", "garden center") merged; re-searched when the map moves ~1 km. | Apple Maps has no agro-store category; two queries returned 26 relevant shops in Skopje. |
| 22 | 2026-12-21 | Notification permission is requested after the first disease scan is saved; afterwards the in-app "Notifications" switch decides. | The follow-up is the first moment a notification clearly helps the user. |
| 23 | 2026-12-21 | Notification delegate methods are `nonisolated` and hop to the main actor with plain values (scan id, route). | The system may call them off the main thread; `UNNotificationResponse` is not Sendable. |
| 24 | 2026-12-21 | Location requests time out after 5 s and reuse a fix under 2 minutes old. | Core Location's own timeout is ~10 s, which blocked Save. |
| 25 | 2026-12-21 | The app locks on `.background` only, and the lock screen prompts once the scene is `.active`. | The Face ID sheet makes the scene `.inactive`; prompting while in the background fails at once. |
| 26 | 2026-12-21 | The lock is a `ZStack` overlay over the tabs, not a replacement view. | An unfinished scan or open screen survives the lock; tabs are hidden from VoiceOver meanwhile. |
| 27 | 2026-12-21 | Password fields have no `.password`/`.newPassword` content type. | The mock password is never used; iOS should not offer to generate a strong password for it. iOS may still offer "Save Password?" after sign-in, which the user can decline. |
| 28 | 2026-12-21 | Turning the Face ID lock on asks for Face ID first. | Proves it works before the user can be locked out. |
| 29 | 2026-12-21 | Disease orange darkened to #B85A00. | White "!" on #E67E22 was 2.85:1, below the 3:1 for graphics; #B85A00 gives 4.67:1 and still reads as orange. |
| 30 | 2026-12-21 | Text that iOS styles `.secondary` (list headings, footers, values, empty states) is mapped to the brand grey #5C5C5C. | The system grey is about 3.4:1 on the cream background, below AA for normal text. |
| 31 | 2026-12-21 | `REQUIREMENTS_MAP.md` is generated, never edited: it points at the declaration under each `// [REQ-n]` comment. | Line numbers then stay right after every change; the script fails on a requirement with no marker. |
| 32 | 2026-12-21 | `LocationService` no longer reads `manager.authorizationStatus` in `init`; the delegate callback supplies it. | That getter is a synchronous call to the location daemon on the main thread; in the simulator it froze launch on a white screen for 15+ s. |
| 33 | 2026-12-21 | The optional Agrix server mirrors Pl@ntNet's paths and JSON, and is off by default. | The app reuses its request and decoding code, and building or running it never depends on a server. |
| 34 | 2026-12-21 | A disease scan below 30 % is "Disease uncertain" (grey "?"), not green. | Pl@ntNet always names a disease, so a weak match proves neither illness nor health; green read as "healthy". |
| 35 | 2026-12-21 | Scans within about 10 m share one map pin with a count and a menu. | Scans from one garden covered each other, so only one could be opened. |
| 36 | 2026-12-21 | Charts use one green with every bar named and numbered; no colour-coded series. | The app's green and orange are too close for red-green colour blindness (delta E 5.1; 8 is the target). |
| 37 | 2026-12-21 | The PDF is one page that grows with long notes, and is only rendered when the user picks a share target. | Nothing is cut off, and opening a scan stays fast. |
| 38 | 2026-12-21 | The language is chosen in Profile and applies after reopening the app. | iOS loads texts at launch, and the link to iOS Settings did not reliably open the app's own page. |
| 39 | 2026-12-21 | Live plant and disease names stay in English and Latin; a saved scan keeps the names it was saved with. | Pl@ntNet has no Macedonian (`/v2/languages`), and inventing names for a diagnosis would be unsafe. |
| 40 | 2026-12-21 | Colours are split into foregrounds (lighter in dark mode) and fills behind white text (`…Fill`, `agrixCard…`). | One green cannot be both readable text on a dark page and a readable background for white text. |
| 41 | 2026-12-21 | Gemini explains results, as in the original project, but it is optional and called from the app. | The course needs no backend, and a scan must work without a second key. Like the Pl@ntNet key, this one is inside a built app, so builds with keys are not for distribution. |
| 42 | 2026-12-21 | Gemini is told when a match is weak and must not give doses or brand names; specific stored advice stays visible beside it. | People may act on treatment advice, and a language model can sound certain when it is wrong. |
| 43 | 2026-12-21 | Models `gemini-3.5-flash-lite`, with `gemini-3.8-flash` as backup, instead of the original `gemini-2.5-flash`. | Google limits the 2.5 models to existing users. Measured with a real key: Flash-Lite answered in 2–11 s (2 of 15 requests got 503), 3.8 Flash in 31 s or with 503 (overloaded). |
| 44 | 2026-12-21 | Library and sample photos are previewed before identification; camera photos are not. | A blurred photo would cost one of the daily identifications. The iOS camera already asks "Retake / Use Photo". |
