# Мапа на барања – Agrix (iOS)

Генерирано автоматски со `scripts/generate_requirements_map.sh` од коментарите `// [REQ-n]` во кодот. Не уредувајте рачно: по промена во кодот, повторно извршете ја скриптата.

Секоја ставка покажува кон линијата на декларацијата (тип, функција или својство) веднаш под коментарот. Колоната „Коментар во кодот“ е цитат од изворниот код (на англиски).

## Преглед

| Барање | Опис | Места во кодот |
|---|---|---|
| [REQ-1](#req-1) | Мапи и локациски сервиси | 4 |
| [REQ-2](#req-2) | Нотификации (mock) | 7 |
| [REQ-3](#req-3) | Камера и уште еден сензор (Face ID) | 3 |
| [REQ-4](#req-4) | Повик до надворешен API и приказ на резултатот | 4 |
| [REQ-5](#req-5) | Сопствен приказ со изглед и анимација дефинирани во код | 2 |
| [REQ-6](#req-6) | Библиотека од трета страна | 1 |
| [REQ-7](#req-7) | Повеќе прикази (views) | 13 |
| [REQ-8](#req-8) | Зачувување на состојба со SwiftData и UserDefaults | 8 |

## REQ-1

**Мапи и локациски сервиси**

Мапата (MapKit за SwiftUI) ја прикажува локацијата на корисникот и по еден пин за секое зачувано скенирање со GPS координати; портокалов пин со „!“ значи откриена болест. Преклопникот „Nearby agro stores“ бара блиски агро-продавници и градинарски центри со MKLocalSearch. Локацијата се добива со CLLocationManager и се користи и за временската прогноза.

| Датотека и линија | Декларација | Коментар во кодот |
|---|---|---|
| [Agrix/Features/Map/ScanMapView.swift:6](Agrix/Features/Map/ScanMapView.swift#L6) | `struct ScanMapView: View` | Maps: SwiftUI Map with the user's location, a pin per saved scan and nearby agro stores |
| [Agrix/Features/Results/ResultView.swift:85](Agrix/Features/Results/ResultView.swift#L85) | `private func save() async` | Location: a saved scan stores the GPS position where it was taken |
| [Agrix/Services/Location/AgroStoreSearch.swift:12](Agrix/Services/Location/AgroStoreSearch.swift#L12) | `enum AgroStoreSearch` | Maps: find nearby agro and garden stores with MKLocalSearch |
| [Agrix/Services/Location/LocationService.swift:6](Agrix/Services/Location/LocationService.swift#L6) | `final class LocationService: NSObject, CLLocationManagerDelegate` | Location services: one-shot current position with CLLocationManager (when-in-use permission) |

## REQ-2

**Нотификации (mock)**

Локални нотификации (UserNotifications), без сервер: потсетник за повторна проверка по откриена болест, дневен потсетник за наводнување, тест-нотификација и симулирано предупредување за болест во близина. Допир на нотификацијата го отвора соодветното скенирање; истото го прави и врската `agrix://scan/<id>`.

| Датотека и линија | Декларација | Коментар во кодот |
|---|---|---|
| [Agrix/App/AppRouter.swift:47](Agrix/App/AppRouter.swift#L47) | `func open(scanID: UUID)` | Deep links: one entry point for notification taps and agrix://scan/&lt;id&gt; URLs |
| [Agrix/Features/Profile/NotificationSettingsSection.swift:5](Agrix/Features/Profile/NotificationSettingsSection.swift#L5) | `struct NotificationSettingsSection: View` | Notifications: settings for reminders and follow-ups, plus test and simulated-alert buttons |
| [Agrix/Services/Notifications/NotificationService.swift:5](Agrix/Services/Notifications/NotificationService.swift#L5) | `final class NotificationService: NSObject, UNUserNotificationCenterDelegate` | Notifications (mock): local notifications for follow-ups, watering, test and simulated alerts |
| [Agrix/Services/Notifications/NotificationService.swift:26](Agrix/Services/Notifications/NotificationService.swift#L26) | `func scheduleFollowUp(for scanID: UUID, diseaseName: String, after seconds: Int) async` | Notifications: treatment follow-up after a disease scan, deep-linking back to the scan |
| [Agrix/Services/Notifications/NotificationService.swift:43](Agrix/Services/Notifications/NotificationService.swift#L43) | `func scheduleWateringReminder(minutesAfterMidnight minutes: Int) async` | Notifications: repeating daily watering reminder at the chosen time |
| [Agrix/Services/Notifications/NotificationService.swift:70](Agrix/Services/Notifications/NotificationService.swift#L70) | `func simulateDiseaseAlertNearby(relatedScanID: UUID?) async` | Notifications: simulated "disease nearby" alert (no server; demo only) |
| [Agrix/Services/Notifications/NotificationService.swift:100](Agrix/Services/Notifications/NotificationService.swift#L100) | `nonisolated func userNotificationCenter(` | Notifications: tapping a notification deep-links to the related scan |

## REQ-3

**Камера и уште еден сензор (Face ID)**

Камерата се користи за фотографирање растение (UIImagePickerController; на симулатор има примерни слики). Како втор сензор се користи Face ID преку LocalAuthentication: апликацијата се заклучува при старт и при враќање од позадина, со лозинката на уредот како резерва.

| Датотека и линија | Декларација | Коментар во кодот |
|---|---|---|
| [Agrix/Components/CameraPicker.swift:5](Agrix/Components/CameraPicker.swift#L5) | `struct CameraPicker: UIViewControllerRepresentable` | Camera: UIImagePickerController wrapper for taking a plant photo |
| [Agrix/Features/Lock/LockView.swift:4](Agrix/Features/Lock/LockView.swift#L4) | `struct LockView: View` | Sensor: app lock screen, unlocked with Face ID on launch and on return from the background |
| [Agrix/Services/Biometrics/BiometricService.swift:4](Agrix/Services/Biometrics/BiometricService.swift#L4) | `struct BiometricService` | Sensor: Face ID (or Touch ID) through LocalAuthentication, with the device passcode as fallback |

## REQ-4

**Повик до надворешен API и приказ на резултатот**

Pl@ntNet API за препознавање растенија и болести (multipart прикачување на фотографија), Google Gemini API за објаснување на резултатот (по избор) и Open-Meteo API за моменталното време, од кое се пресметува ризикот од габични болести. Без API клуч апликацијата користи вградени демо-податоци и тоа јасно го прикажува.

| Датотека и линија | Декларација | Коментар во кодот |
|---|---|---|
| [Agrix/Services/Analysis/ScanAnalysisService.swift:21](Agrix/Services/Analysis/ScanAnalysisService.swift#L21) | `struct LiveScanAnalysisService: ScanAnalysisService` | External API: Google Gemini explains the Pl@ntNet result (only names and scores are sent) |
| [Agrix/Services/Identification/DiseaseIdentificationService.swift:17](Agrix/Services/Identification/DiseaseIdentificationService.swift#L17) | `struct LiveDiseaseIdentificationService: DiseaseIdentificationService` | External API: Pl@ntNet disease identification (multipart image upload) |
| [Agrix/Services/Identification/PlantIdentificationService.swift:17](Agrix/Services/Identification/PlantIdentificationService.swift#L17) | `struct LivePlantIdentificationService: PlantIdentificationService` | External API: Pl@ntNet plant identification (multipart image upload) |
| [Agrix/Services/Weather/WeatherService.swift:30](Agrix/Services/Weather/WeatherService.swift#L30) | `struct LiveWeatherService: WeatherService` | External API: Open-Meteo current weather for the user's location (no key needed) |

## REQ-5

**Сопствен приказ со изглед и анимација дефинирани во код**

Два приказа нацртани и анимирани целосно во код: прстен за сигурноста на резултатот (ConfidenceRingView, со аголен градиент и процент што брои) и пулсирачки радар додека трае анализата (ScanPulseView). Двата ја почитуваат поставката Reduce Motion.

| Датотека и линија | Декларација | Коментар во кодот |
|---|---|---|
| [Agrix/Components/ConfidenceRingView.swift:4](Agrix/Components/ConfidenceRingView.swift#L4) | `struct ConfidenceRingView: View` | Custom view: animated confidence ring (trimmed circle, angular gradient, counting percentage) |
| [Agrix/Components/ScanPulseView.swift:4](Agrix/Components/ScanPulseView.swift#L4) | `struct ScanPulseView: View` | Custom view: pulsing concentric rings and a rotating radar sweep, drawn and animated in code |

## REQ-6

**Библиотека од трета страна**

Kingfisher (Swift Package Manager) ги презема, намалува и кешира далечинските слики: референтните слики од Pl@ntNet и сликите на културите во библиотеката.

| Датотека и линија | Декларација | Коментар во кодот |
|---|---|---|
| [Agrix/Components/RemoteImage.swift:5](Agrix/Components/RemoteImage.swift#L5) | `struct RemoteImage: View` | 3rd-party library: Kingfisher downloads, downsamples and caches remote images |

## REQ-7

**Повеќе прикази (views)**

Пет таба (Home, Scan, Map, Library, Profile) и дополнителни екрани: воведување, најава, регистрација, заклучен екран, резултат, историја, статистика со графикон, детали за скенирање, детали за култура и уредување на профилот.

| Датотека и линија | Декларација | Коментар во кодот |
|---|---|---|
| [Agrix/App/MainTabView.swift:4](Agrix/App/MainTabView.swift#L4) | `struct MainTabView: View` | Multiple views: the five-tab shell (Home, Scan, Map, Library, Profile) |
| [Agrix/Features/Auth/LoginView.swift:5](Agrix/Features/Auth/LoginView.swift#L5) | `struct LoginView: View` | Multiple views: mock sign-in (profile must exist on this device; the password is never stored) |
| [Agrix/Features/Auth/RegisterView.swift:5](Agrix/Features/Auth/RegisterView.swift#L5) | `struct RegisterView: View` | Multiple views: create a local profile (saved in SwiftData) and sign in |
| [Agrix/Features/History/HistoryView.swift:5](Agrix/Features/History/HistoryView.swift#L5) | `struct HistoryView: View` | Multiple views: scan history with filters |
| [Agrix/Features/History/ScanDetailView.swift:5](Agrix/Features/History/ScanDetailView.swift#L5) | `struct ScanDetailView: View` | Multiple views: detail of a saved scan (also the deep-link target) |
| [Agrix/Features/Home/HomeView.swift:5](Agrix/Features/Home/HomeView.swift#L5) | `struct HomeView: View` | Multiple views: home dashboard (greeting, weather risk, recent scans) |
| [Agrix/Features/Library/CropDetailView.swift:5](Agrix/Features/Library/CropDetailView.swift#L5) | `struct CropDetailView: View` | Multiple views: crop detail with care guide |
| [Agrix/Features/Library/LibraryView.swift:5](Agrix/Features/Library/LibraryView.swift#L5) | `struct LibraryView: View` | Multiple views: crop library with categories, favourites and search |
| [Agrix/Features/Onboarding/OnboardingView.swift:4](Agrix/Features/Onboarding/OnboardingView.swift#L4) | `struct OnboardingView: View` | Multiple views: three-page onboarding shown on first launch |
| [Agrix/Features/Profile/ProfileView.swift:5](Agrix/Features/Profile/ProfileView.swift#L5) | `struct ProfileView: View` | Multiple views: profile, settings and sign-out |
| [Agrix/Features/Results/ResultView.swift:5](Agrix/Features/Results/ResultView.swift#L5) | `struct ResultView: View` | Multiple views: result screen for a new scan, with Save and Favourite |
| [Agrix/Features/Scan/ScanView.swift:5](Agrix/Features/Scan/ScanView.swift#L5) | `struct ScanView: View` | Multiple views: scan screen (mode, plant part, photo source) |
| [Agrix/Features/Statistics/StatisticsView.swift:6](Agrix/Features/Statistics/StatisticsView.swift#L6) | `struct StatisticsView: View` | Multiple views: statistics of saved scans (Swift Charts) |

## REQ-8

**Зачувување на состојба со SwiftData и UserDefaults**

SwiftData ги чува скенирањата (фотографија, резултати, координати, омилени), библиотеката на култури и локалниот профил. UserDefaults (SettingsStore) ги чува поставките и сесијата. Лозинки не се зачувуваат никаде.

| Датотека и линија | Декларација | Коментар во кодот |
|---|---|---|
| [Agrix/Features/History/HistoryView.swift:67](Agrix/Features/History/HistoryView.swift#L67) | `private struct HistoryList: View` | SwiftData: @Query with a #Predicate built from the chosen filter |
| [Agrix/Features/Profile/EditProfileView.swift:6](Agrix/Features/Profile/EditProfileView.swift#L6) | `struct EditProfileView: View` | SwiftData: edit the local profile |
| [Agrix/Features/Results/ResultView.swift:85](Agrix/Features/Results/ResultView.swift#L85) | `private func save() async` | SwiftData: insert the scan (photo, matches, coordinates, favourite) into the store |
| [Agrix/Models/Crop.swift:18](Agrix/Models/Crop.swift#L18) | `final class Crop` | SwiftData: crop library entry, seeded from crops.json, with a favourite flag |
| [Agrix/Models/ScanRecord.swift:7](Agrix/Models/ScanRecord.swift#L7) | `final class ScanRecord` | SwiftData: a saved scan with its photo, results and GPS position |
| [Agrix/Models/UserProfile.swift:6](Agrix/Models/UserProfile.swift#L6) | `final class UserProfile` | SwiftData: local user profile for mock sign-in (no password is stored) |
| [Agrix/Persistence/LibrarySeeder.swift:23](Agrix/Persistence/LibrarySeeder.swift#L23) | `enum LibrarySeeder` | SwiftData + UserDefaults: copy crops.json into SwiftData once; the seeded version lives in UserDefaults |
| [Agrix/Persistence/SettingsStore.swift:6](Agrix/Persistence/SettingsStore.swift#L6) | `final class SettingsStore` | UserDefaults: app preferences and session flags (never passwords) |
