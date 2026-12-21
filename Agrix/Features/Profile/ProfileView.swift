import SwiftData
import SwiftUI

// [REQ-7] Multiple views: profile, settings and sign-out
struct ProfileView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppRouter.self) private var router
    @Environment(SettingsStore.self) private var settings
    @Query private var profiles: [UserProfile]
    @State private var confirmSignOut = false
    @ScaledMetric(relativeTo: .title3) private var avatarSize: CGFloat = 56

    private var profile: UserProfile? {
        profiles.first { $0.email == settings.signedInEmail }
    }

    var body: some View {
        @Bindable var router = router
        @Bindable var settings = settings
        NavigationStack(path: $router.profilePath) {
            List {
                Group {
                    Section {
                        header
                        NavigationLink(value: Route.history) {
                            Label("Scan history", systemImage: "clock.arrow.circlepath")
                        }
                        NavigationLink(value: Route.statistics) {
                            Label("Statistics", systemImage: "chart.bar")
                        }
                        if let profile {
                            NavigationLink {
                                EditProfileView(profile: profile)
                            } label: {
                                Label("Edit profile", systemImage: "person.text.rectangle")
                            }
                        }
                    }

                    securitySection
                    NotificationSettingsSection()

                    Section {
                        Toggle(isOn: $settings.useMockServices) {
                            Label("Use demo data", systemImage: "shippingbox")
                        }
                        if !settings.useMockServices {
                            Toggle(isOn: $settings.useAgrixServer) {
                                Label("Use Agrix server", systemImage: "server.rack")
                            }
                        }
                    } header: {
                        Text("Data").foregroundStyle(Color.agrixTextSecondary)
                    } footer: {
                        Text(dataFooter).foregroundStyle(Color.agrixTextSecondary)
                    }

                    Section {
                        LanguagePicker()
                        LabeledContent("Version", value: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0")
                        LabeledContent("Plant and disease ID", value: "Pl@ntNet")
                        LabeledContent("AI analysis", value: "Google Gemini")
                        LabeledContent("Weather", value: "Open-Meteo")
                    } header: {
                        Text("About").foregroundStyle(Color.agrixTextSecondary)
                    }

                    Section {
                        Button("Sign out", role: .destructive) { confirmSignOut = true }
                            .foregroundStyle(Color.agrixError)  // the list-wide text style would hide the red
                            // Attached to the button so the iOS 26 popover points at it.
                            .confirmationDialog("Sign out of Agrix?", isPresented: $confirmSignOut, titleVisibility: .visible) {
                                Button("Sign out", role: .destructive) { container.signOut() }
                            } message: {
                                Text("Your scans stay on this device.")
                            }
                    }
                }
                .listRowBackground(Color.agrixSurface)
            }
            .font(.agrixBody)
            // Row values (LabeledContent) use the secondary style; the system grey fails AA here.
            .foregroundStyle(Color.agrixTextPrimary, Color.agrixTextSecondary)
            .scrollContentBackground(.hidden)
            .background(Color.agrixBackground)
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .agrixDestinations()
        }
    }

    private var header: some View {
        HStack(spacing: Spacing.md) {
            Text(initials)
                .font(.agrixTitle3)
                .foregroundStyle(.white)
                .frame(width: avatarSize, height: avatarSize)
                .background(Color.agrixAccentFill, in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(profile?.displayName ?? String(localized: "Grower"))
                    .font(.agrixHeadline)
                    .foregroundStyle(Color.agrixTextPrimary)
                Text(settings.signedInEmail ?? "")
                    .font(.agrixCallout)
                    .foregroundStyle(Color.agrixTextSecondary)
            }
        }
        .padding(.vertical, Spacing.xs)
        .accessibilityElement(children: .combine)
    }

    private var initials: String {
        let words = (profile?.displayName ?? String(localized: "Grower")).split(separator: " ")
        return words.prefix(2).compactMap(\.first).map(String.init).joined().uppercased()
    }

    // MARK: Face ID

    private var securitySection: some View {
        let method = container.biometrics.biometryName ?? String(localized: "passcode")
        return Section {
            Toggle(isOn: faceIDBinding) {
                Label("Lock with \(method)", systemImage: method == "Face ID" ? "faceid" : "lock")
            }
            .disabled(!container.biometrics.canAuthenticate && !settings.faceIDEnabled)
        } header: {
            Text("Security").foregroundStyle(Color.agrixTextSecondary)
        } footer: {
            Text(container.biometrics.canAuthenticate
                 ? "Agrix asks for \(method) when it opens and when you come back to it."
                 : "Set up Face ID or a passcode in iOS Settings to lock Agrix.")
                .foregroundStyle(Color.agrixTextSecondary)
        }
    }

    /// Turning the lock on asks for Face ID first, so nobody locks themselves out by mistake.
    private var faceIDBinding: Binding<Bool> {
        Binding {
            settings.faceIDEnabled
        } set: { isOn in
            guard isOn else { settings.faceIDEnabled = false; return }
            Task {
                if await container.biometrics.authenticate(reason: String(localized: "Turn on the app lock")) {
                    settings.faceIDEnabled = true
                }
            }
        }
    }

    private var dataFooter: String {
        if settings.useMockServices {
            return String(localized: "Identification and weather use bundled sample data, so the app works offline and without an API key.")
        }
        if settings.useAgrixServer {
            return String(localized: "Weather is live. Identification goes through the Agrix server on your Mac (localhost:8080). If it is not running, scans use sample data.")
        }
        return AppSecrets.plantNetAPIKey == nil
            ? String(localized: "Weather is live. No Pl@ntNet API key is set, so identification still uses sample data.")
            : String(localized: "Identification uses Pl@ntNet and weather uses Open-Meteo.")
    }
}
