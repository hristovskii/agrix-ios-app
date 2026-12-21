import LocalAuthentication

// [REQ-3] Sensor: Face ID (or Touch ID) through LocalAuthentication, with the device passcode as fallback
struct BiometricService {
    /// "Face ID", "Touch ID" or "Optic ID"; nil when no biometrics are set up on the device.
    var biometryName: String? {
        let context = LAContext()
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil) else { return nil }
        return switch context.biometryType {
        case .faceID: "Face ID"
        case .touchID: "Touch ID"
        case .opticID: "Optic ID"
        default: nil
        }
    }

    /// False when the device has neither biometrics nor a passcode, so a lock could never be opened.
    var canAuthenticate: Bool {
        LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error: nil)
    }

    /// Shows the system Face ID prompt (passcode after failed attempts). Cancelling counts as failure.
    func authenticate(reason: String) async -> Bool {
        (try? await LAContext().evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason)) ?? false
    }
}
