import Foundation
import SwiftData

nonisolated enum AuthError: LocalizedError, Equatable {
    case missingName
    case invalidEmail
    case passwordTooShort
    case accountNotFound
    case accountExists

    var errorDescription: String? {
        switch self {
        case .missingName: String(localized: "Please enter your name.")
        case .invalidEmail: String(localized: "Please enter a valid email address.")
        case .passwordTooShort: String(localized: "The password must have at least \(MockAuthService.minimumPasswordLength) characters.")
        case .accountNotFound: String(localized: "No account with this email on this device. Create one first.")
        case .accountExists: String(localized: "An account with this email already exists. Sign in instead.")
        }
    }
}

/// Sign-in and registration. A Firebase implementation can replace the mock without touching views.
protocol AuthService {
    func signIn(email: String, password: String, in context: ModelContext) throws -> UserProfile
    func register(displayName: String, email: String, phone: String, password: String, in context: ModelContext) throws -> UserProfile
    func signOut()
}

/// Local mock: profiles live in SwiftData, the session is the signed-in email in UserDefaults.
/// The password is only length-checked and never stored anywhere.
struct MockAuthService: AuthService {
    nonisolated static let minimumPasswordLength = 6
    let settings: SettingsStore

    func signIn(email: String, password: String, in context: ModelContext) throws -> UserProfile {
        let email = try validatedEmail(email)
        try validate(password: password)
        guard let profile = try profile(for: email, in: context) else { throw AuthError.accountNotFound }
        settings.signedInEmail = profile.email
        return profile
    }

    func register(displayName: String, email: String, phone: String, password: String, in context: ModelContext) throws -> UserProfile {
        let name = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { throw AuthError.missingName }
        let email = try validatedEmail(email)
        try validate(password: password)
        guard try profile(for: email, in: context) == nil else { throw AuthError.accountExists }

        let profile = UserProfile(email: email, displayName: name, phone: phone.trimmingCharacters(in: .whitespaces))
        context.insert(profile)
        try context.save()
        settings.signedInEmail = profile.email
        settings.rememberedEmail = profile.email
        return profile
    }

    func signOut() {
        settings.signedInEmail = nil
    }

    private func validatedEmail(_ raw: String) throws -> String {
        let email = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let parts = email.split(separator: "@")
        guard parts.count == 2, !parts[0].isEmpty, parts[1].contains("."), !parts[1].hasSuffix(".") else {
            throw AuthError.invalidEmail
        }
        return email
    }

    private func validate(password: String) throws {
        guard password.count >= Self.minimumPasswordLength else { throw AuthError.passwordTooShort }
    }

    private func profile(for email: String, in context: ModelContext) throws -> UserProfile? {
        var descriptor = FetchDescriptor<UserProfile>(predicate: #Predicate { $0.email == email })
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }
}
