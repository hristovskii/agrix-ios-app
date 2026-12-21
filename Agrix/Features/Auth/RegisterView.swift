import SwiftData
import SwiftUI

// [REQ-7] Multiple views: create a local profile (saved in SwiftData) and sign in
struct RegisterView: View {
    @Environment(AppContainer.self) private var container
    @Environment(\.modelContext) private var modelContext
    @State private var name = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var password = ""
    @State private var error: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                Text("Create your account")
                    .font(.agrixTitle)
                    .foregroundStyle(Color.agrixTextPrimary)
                    .accessibilityAddTraits(.isHeader)
                AuthField(label: "Name", text: $name, contentType: .name)
                AuthField(label: "Email", text: $email, contentType: .emailAddress, keyboard: .emailAddress)
                AuthField(label: "Phone (optional)", text: $phone, contentType: .telephoneNumber, keyboard: .phonePad)
                // No .newPassword content type: iOS would offer to create and save a password nobody needs.
                AuthField(label: "Password", text: $password, isSecure: true)
                    .submitLabel(.join)
                    .onSubmit(register)
                Text("At least \(MockAuthService.minimumPasswordLength) characters. It is checked, never saved.")
                    .font(.agrixCaption)
                    .foregroundStyle(Color.agrixTextMuted)
                AuthErrorText(message: error)
                Button {
                    register()
                } label: {
                    Text("Create account").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.agrixButtonFill)
                .controlSize(.large)
                .font(.agrixHeadline)
            }
            .padding(Spacing.lg)
        }
        .background(Color.agrixBackground)
        .scrollDismissesKeyboard(.interactively)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func register() {
        do {
            _ = try container.auth.register(displayName: name, email: email, phone: phone, password: password, in: modelContext)
        } catch {
            self.error = error.localizedDescription
        }
    }
}
