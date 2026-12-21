import SwiftUI

// [REQ-3] Sensor: app lock screen, unlocked with Face ID on launch and on return from the background
struct LockView: View {
    @Environment(AppContainer.self) private var container
    @Environment(\.scenePhase) private var scenePhase
    @State private var failed = false
    @State private var isAuthenticating = false

    private var methodName: String { container.biometrics.biometryName ?? String(localized: "passcode") }

    var body: some View {
        VStack(spacing: Spacing.lg) {
            Spacer()
            Image("Logo")
                .resizable()
                .scaledToFit()
                .frame(width: 96, height: 96)
                .accessibilityHidden(true)
            VStack(spacing: Spacing.sm) {
                Text("Agrix is locked")
                    .font(.agrixTitle2)
                    .foregroundStyle(Color.agrixTextPrimary)
                    .accessibilityAddTraits(.isHeader)
                Text(failed ? "Agrix is still locked. Try again." : "Your scans and profile are protected.")
                    .font(.agrixBody)
                    .foregroundStyle(failed ? Color.agrixError : Color.agrixTextSecondary)
                    .multilineTextAlignment(.center)
            }
            Spacer()
            Button {
                Task { await unlock() }
            } label: {
                Label("Unlock with \(methodName)", systemImage: methodName == "Face ID" ? "faceid" : "lock.open")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.agrixButtonFill)
            .controlSize(.large)
            .font(.agrixHeadline)
        }
        .padding(Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.agrixBackground)
        // Ask as soon as the app is in front (iOS refuses Face ID in the background);
        // the button is there after a cancel or a miss.
        .task(id: scenePhase) {
            if scenePhase == .active { await unlock() }
        }
    }

    private func unlock() async {
        guard !isAuthenticating else { return }
        isAuthenticating = true
        defer { isAuthenticating = false }
        if await container.biometrics.authenticate(reason: String(localized: "Unlock your plant scans")) {
            container.isLocked = false
        } else {
            failed = true
        }
    }
}
