import SwiftData
import SwiftUI

// [REQ-7] Multiple views: mock sign-in (profile must exist on this device; the password is never stored)
struct LoginView: View {
    @Environment(AppContainer.self) private var container
    @Environment(\.modelContext) private var modelContext
    @State private var email = ""
    @State private var password = ""
    @State private var remembersEmail = false
    @State private var error: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    Image("Logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 72, height: 72)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text("Welcome back")
                            .font(.agrixTitle)
                            .foregroundStyle(Color.agrixTextPrimary)
                            .accessibilityAddTraits(.isHeader)
                        Text("Sign in to see your scans and reminders.")
                            .font(.agrixBody)
                            .foregroundStyle(Color.agrixTextSecondary)
                    }
                    AuthField(label: "Email", text: $email, contentType: .emailAddress, keyboard: .emailAddress)
                    // No .password content type: the mock password is never used, so iOS must not save it.
                    AuthField(label: "Password", text: $password, isSecure: true)
                        .submitLabel(.go)
                        .onSubmit(signIn)
                    Toggle("Remember my email", isOn: $remembersEmail)
                        .font(.agrixBody)
                        .foregroundStyle(Color.agrixTextPrimary)
                    AuthErrorText(message: error)
                    Button {
                        signIn()
                    } label: {
                        Text("Sign in").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color.agrixButtonFill)
                    .controlSize(.large)
                    .font(.agrixHeadline)

                    HStack {
                        Text("New to Agrix?")
                            .foregroundStyle(Color.agrixTextSecondary)
                        NavigationLink("Create an account") { RegisterView() }
                    }
                    .font(.agrixBody)
                    .frame(maxWidth: .infinity)
                    Text("Demo app: your account exists only on this device.")
                        .font(.agrixCaption)
                        .foregroundStyle(Color.agrixTextMuted)
                        .frame(maxWidth: .infinity)
                }
                .padding(Spacing.lg)
            }
            .background(Color.agrixBackground)
            .scrollDismissesKeyboard(.interactively)
            .onAppear {
                guard email.isEmpty, let remembered = container.settings.rememberedEmail else { return }
                email = remembered
                remembersEmail = true
            }
        }
    }

    private func signIn() {
        do {
            let profile = try container.auth.signIn(email: email, password: password, in: modelContext)
            container.settings.rememberedEmail = remembersEmail ? profile.email : nil
        } catch {
            self.error = error.localizedDescription
        }
    }
}

/// Error line under a form; also read out by VoiceOver when it appears.
struct AuthErrorText: View {
    let message: String?

    var body: some View {
        if let message {
            Label(message, systemImage: "exclamationmark.circle")
                .font(.agrixCallout)
                .foregroundStyle(Color.agrixError)
                .onAppear { AccessibilityNotification.Announcement(message).post() }
                .onChange(of: message) { AccessibilityNotification.Announcement(message).post() }
        }
    }
}
