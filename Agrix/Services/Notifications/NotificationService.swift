import Foundation
import UserNotifications

// [REQ-2] Notifications (mock): local notifications for follow-ups, watering, test and simulated alerts
final class NotificationService: NSObject, UNUserNotificationCenterDelegate {
    private let center = UNUserNotificationCenter.current()
    private let router: AppRouter

    init(router: AppRouter) {
        self.router = router
        super.init()
        // Must be set at launch so a tap that cold-starts the app is still delivered here.
        center.delegate = self
    }

    /// Asks for permission (the system shows the prompt only the first time) and returns whether alerts are allowed.
    func requestPermission() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    func authorizationStatus() async -> UNAuthorizationStatus {
        await center.notificationSettings().authorizationStatus
    }

    // [REQ-2] Notifications: treatment follow-up after a disease scan, deep-linking back to the scan
    func scheduleFollowUp(for scanID: UUID, diseaseName: String, after seconds: Int) async {
        let content = UNMutableNotificationContent()
        content.title = String(localized: "Check your plant: \(diseaseName)")
        content.body = String(localized: "Time for the follow-up. Look at the leaves again and repeat the treatment if the spots have spread.")
        content.sound = .default
        content.userInfo = ["scanID": scanID.uuidString]
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(max(seconds, 1)), repeats: false)
        await add(id: Self.followUpID(scanID), content: content, trigger: trigger)
    }

    func cancelFollowUp(for scanID: UUID) {
        center.removePendingNotificationRequests(withIdentifiers: [Self.followUpID(scanID)])
        // One that already arrived would only open "Scan not found".
        center.removeDeliveredNotifications(withIdentifiers: [Self.followUpID(scanID)])
    }

    // [REQ-2] Notifications: repeating daily watering reminder at the chosen time
    func scheduleWateringReminder(minutesAfterMidnight minutes: Int) async {
        let content = UNMutableNotificationContent()
        content.title = String(localized: "Time to water")
        content.body = String(localized: "Check the soil first: water when the top 2–3 cm feel dry.")
        content.sound = .default
        let time = DateComponents(hour: minutes / 60, minute: minutes % 60)
        let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)
        await add(id: Self.wateringID, content: content, trigger: trigger)
    }

    func cancelWateringReminder() {
        center.removePendingNotificationRequests(withIdentifiers: [Self.wateringID])
    }

    func cancelAll() {
        center.removeAllPendingNotificationRequests()
    }

    func sendTestNotification() async {
        let content = UNMutableNotificationContent()
        content.title = String(localized: "Agrix notifications work")
        content.body = String(localized: "This is a test. Follow-ups and reminders will look like this.")
        content.sound = .default
        await add(id: "test", content: content, trigger: UNTimeIntervalNotificationTrigger(timeInterval: 3, repeats: false))
    }

    // [REQ-2] Notifications: simulated "disease nearby" alert (no server; demo only)
    func simulateDiseaseAlertNearby(relatedScanID: UUID?) async {
        let content = UNMutableNotificationContent()
        content.title = String(localized: "Disease alert nearby")
        content.subtitle = String(localized: "Simulated alert")
        content.body = String(localized: "Late blight was reported about 2 km from you. Humid weather helps it spread, so check your tomatoes and potatoes.")
        content.sound = .default
        // Opens the related scan if there is one, otherwise the map.
        content.userInfo = relatedScanID.map { ["scanID": $0.uuidString] } ?? ["route": "map"]
        await add(id: "disease-alert", content: content, trigger: UNTimeIntervalNotificationTrigger(timeInterval: 3, repeats: false))
    }

    private func add(id: String, content: UNNotificationContent, trigger: UNNotificationTrigger) async {
        // Same id replaces the pending request, so repeated taps never stack duplicates.
        try? await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }

    private static let wateringID = "watering-reminder"
    private static func followUpID(_ scanID: UUID) -> String { "follow-up-\(scanID.uuidString)" }

    // MARK: UNUserNotificationCenterDelegate (called by the system, possibly off the main thread)

    /// Shows banners even while Agrix is open; by default iOS hides them for the foreground app.
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound, .list]
    }

    // [REQ-2] Notifications: tapping a notification deep-links to the related scan
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        // Read plain values here; the response object itself must not cross to the main actor.
        let userInfo = response.notification.request.content.userInfo
        let scanID = (userInfo["scanID"] as? String).flatMap(UUID.init(uuidString:))
        let route = userInfo["route"] as? String
        await MainActor.run {
            if let scanID {
                router.open(scanID: scanID)
            } else if route == "map" {
                router.selectedTab = .map
            }
        }
    }
}
