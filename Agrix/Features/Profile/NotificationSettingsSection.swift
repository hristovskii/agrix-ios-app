import SwiftData
import SwiftUI

// [REQ-2] Notifications: settings for reminders and follow-ups, plus test and simulated-alert buttons
struct NotificationSettingsSection: View {
    private static var latestDiseaseScan: FetchDescriptor<ScanRecord> {
        let disease = ScanKind.disease.rawValue
        var descriptor = FetchDescriptor<ScanRecord>(
            predicate: #Predicate { $0.kindRaw == disease },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        return descriptor
    }

    @Environment(AppContainer.self) private var container
    @Environment(SettingsStore.self) private var settings
    @Environment(\.openURL) private var openURL
    @Query(Self.latestDiseaseScan) private var latestDisease: [ScanRecord]
    @State private var permissionDenied = false
    @State private var sentMessage: String?

    private static let followUpChoices: [(seconds: Int, label: LocalizedStringKey)] = [
        (seconds: 10, label: "10 seconds (demo)"),
        (seconds: 60, label: "1 minute"),
        (seconds: 86_400, label: "1 day"),
        (seconds: 259_200, label: "3 days"),
    ]

    var body: some View {
        @Bindable var settings = settings
        Section {
            Toggle(isOn: notificationsBinding) {
                Label("Notifications", systemImage: "bell")
            }
            if settings.notificationsEnabled {
                Toggle(isOn: $settings.wateringReminderEnabled) {
                    Label("Daily watering reminder", systemImage: "drop")
                }
                if settings.wateringReminderEnabled {
                    DatePicker("Reminder time", selection: wateringTime, displayedComponents: .hourAndMinute)
                }
                Picker(selection: $settings.followUpDelaySeconds) {
                    ForEach(Self.followUpChoices, id: \.seconds) { Text($0.label).tag($0.seconds) }
                } label: {
                    Label("Disease follow-up after", systemImage: "cross.case")
                }
                Button("Send test notification") {
                    Task { await send { await container.notifications.sendTestNotification() } }
                }
                Button("Simulate disease alert nearby") {
                    Task { await send { await container.notifications.simulateDiseaseAlertNearby(relatedScanID: latestDisease.first?.id) } }
                }
                .accessibilityHint("Sends a made-up alert about a disease near you")
            }
        } header: {
            Text("Notifications").foregroundStyle(Color.agrixTextSecondary)
        } footer: {
            footer.foregroundStyle(Color.agrixTextSecondary)
        }
        .onChange(of: settings.wateringReminderEnabled) { Task { await container.syncWateringReminder() } }
        .onChange(of: settings.wateringReminderMinutes) { Task { await container.syncWateringReminder() } }
    }

    @ViewBuilder
    private var footer: some View {
        if permissionDenied {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("Notifications are turned off for Agrix in iOS Settings.")
                Button("Open iOS Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
                .font(.agrixLabel)
            }
        } else if let sentMessage {
            Text(sentMessage)
        } else {
            Text("Disease follow-ups open the scan they belong to.")
        }
    }

    private var notificationsBinding: Binding<Bool> {
        Binding {
            settings.notificationsEnabled
        } set: { isOn in
            guard isOn else { container.disableNotifications(); return }
            Task { permissionDenied = !(await container.enableNotifications()) }
        }
    }

    /// The reminder time as a Date for the picker, stored as minutes after midnight.
    private var wateringTime: Binding<Date> {
        Binding {
            Calendar.current.date(
                bySettingHour: settings.wateringReminderMinutes / 60,
                minute: settings.wateringReminderMinutes % 60, second: 0, of: .now
            ) ?? .now
        } set: { date in
            let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
            settings.wateringReminderMinutes = (parts.hour ?? 8) * 60 + (parts.minute ?? 0)
        }
    }

    private func send(_ schedule: () async -> Void) async {
        await schedule()
        sentMessage = String(localized: "Sent. It arrives in about 3 seconds.")
        AccessibilityNotification.Announcement(String(localized: "Notification sent")).post()
    }
}
