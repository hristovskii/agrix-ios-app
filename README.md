# Agrix for iOS

A native SwiftUI app that identifies plants and crop diseases from a photo, gives treatment and prevention guidance, shows your scans on a map, and reminds you to follow up. It ports the Agrix Flutter app (FINKI Mobile Applications final project).

> Status: complete (Phases 0–10). `docs/PLAN.md` records what was built and checked in each phase.

## Requirements

- Xcode 27.3 or later
- iOS 17.0+ (tested on the iPhone 17 Pro simulator, iOS 26.5)
- Internet for Live mode (Pl@ntNet, Open-Meteo) and Kingfisher images

## Open, build, run

1. Open `Agrix.xcodeproj`. Xcode resolves the Kingfisher package on first open.
2. Choose the `Agrix` scheme and the **iPhone 17 Pro** simulator, then press Run.

From the terminal (repo root):

```bash
xcodebuild -project Agrix.xcodeproj -scheme Agrix -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=26.5' -quiet build
```

## Pl@ntNet API key (optional)

The app works without a key in Mock mode. To use real identification:

1. Get a free key at https://my.plantnet.org (account → API keys).
2. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` and set `PLANTNET_API_KEY = <your key>`. This file is gitignored.
3. Rebuild, then turn off **Profile › Data › Use demo data**.

If Live mode is on but the key is missing, the app falls back to mock results and shows a banner saying so.

## Gemini API key (optional)

After a scan, Google Gemini can explain the Pl@ntNet result in words. Get a free key at https://aistudio.google.com/apikey and set `GEMINI_API_KEY` in `Config/Secrets.xcconfig`. Only the names and scores of the matches are sent, never the photo or location. Without the key, live results show the advice stored in the app; demo mode shows a sample text.

## Backend

**No backend is needed.** The app calls Pl@ntNet, Gemini and Open-Meteo directly and stores its data on the device.

There is an optional companion server, [agrix-server](https://github.com/hristovskii/agrix-server), which keeps the Pl@ntNet key out of the app. To try it, start it with `swift run`, then in the simulator open **Profile › Data**, turn **Use demo data** off and **Use Agrix server** on.

## Mock vs Live

| Service | Mock | Live |
|---|---|---|
| Plant ID | `MockData/plantnet_identify.json`, 1.5 s delay | Pl@ntNet `/v2/identify/all` |
| Disease ID | `MockData/plantnet_diseases.json`, 1.5 s delay | Pl@ntNet `/v2/diseases/identify` |
| AI analysis | `MockData/ai_analysis.json`, 1 s delay | Gemini `generateContent` |
| Weather | `MockData/openmeteo_current.json`, 0.6 s delay | Open-Meteo `/v1/forecast` |

The toggle in Settings takes effect immediately. Notifications, maps, location and Face ID always use the real system frameworks.

## Presentation demo script

Before you start, in the Simulator menu:

- **Features › Face ID › Enrolled**
- **Features › Location › Custom Location…**, for example 41.9981, 21.4254 (Skopje). Set it again if scans save without a location: the simulator sometimes drops it after a relaunch.

Steps:

1. **Onboarding → Register** with any name and email and a password of at least 6 characters.
2. **Home**: the weather card for your location shows **High** fungal risk in mock mode (REQ-4, REQ-1).
3. **Scan → Disease ID → organ Leaf → Sample images → Tomato → Check for disease**. The pulse animation runs (REQ-5), then results appear with confidence rings (REQ-5), reference images via Kingfisher (REQ-6), treatment and prevention text, and the AI analysis.
   - **Take a photo** appears only when the device reports a camera (REQ-3). The iOS 26.5 simulator reports one; for a reliable demo use the sample photos or the photo library.
4. **Save**. The app asks for notification permission, and the scan is stored with GPS coordinates (REQ-8, REQ-1).
5. Wait about 10 s: the follow-up notification appears as a banner. Tap it to open that scan (REQ-2).
6. **Map**: the orange pin is the saved scan; tap it for details. Toggle **Nearby agro stores** (REQ-1).
7. **History › Statistics**: charts of your scans. Open a scan to add a note, or share it as a PDF report.
8. **Library**: browse fruits and vegetables, open a crop, mark it as a favourite (REQ-7, REQ-8).
9. **Profile › Settings**:
   - Turn on the Face ID lock.
   - Send the app to the background (⇧⌘H), then reopen it.
   - Choose **Features › Face ID › Matching Face** to unlock (REQ-3). **Non-matching Face** keeps it locked.
   - From the terminal instead: `xcrun simctl spawn booted notifyutil -p com.apple.BiometricKit_Sim.pearl.match` (or `.nomatch`).
   - Try **Send test notification** and **Simulate disease alert nearby**.
10. Deep link from the terminal: `xcrun simctl openurl booted agrix://scan/<uuid>`, then confirm "Open in Agrix". The scan id can be read from the app's SwiftData store (`hex(ZID)` in `ZSCANRECORD`).

## Requirements map

`REQUIREMENTS_MAP.md` (in Macedonian) lists the file and line of every place a requirement is implemented. It is generated from the `// [REQ-n]` comments in the code; regenerate it after code changes:

```bash
scripts/generate_requirements_map.sh
```

The script fails if a requirement has no marker or a marker is not directly above a declaration.

## Language

The app is in English and Macedonian. It follows the iPhone's language, or choose one in **Profile › About › Language** and reopen the app. Names in live results come from Pl@ntNet, which has no Macedonian.

## Accessibility

- Every icon-only button has a VoiceOver label; decorative images are hidden; the weather card and list rows read as one sentence each.
- Text uses Public Sans through `Font.custom(_:size:relativeTo:)`, so it follows Dynamic Type. At accessibility sizes the weather figures, crop rows and map legend stack vertically instead of squeezing.
- Animations (confidence ring, scan pulse, onboarding, map zoom) respect Reduce Motion.
- Light and dark mode. Text colours meet WCAG AA (4.5:1) on the app's backgrounds in both, measured by `ContrastTests`; list headings, footers and empty states use the brand grey because the system grey is about 3.4:1 on cream. Map pins use #B85A00 (not the Flutter #E67E22) so the white "!" on map pins is readable.
- Meaning never depends on colour alone: pins, risk badges and scan types also differ by icon or text.

## Project docs

`docs/SPEC.md` · `docs/ARCHITECTURE.md` · `docs/API_CONTRACTS.md` · `docs/PLAN.md` · `docs/DECISIONS.md`
