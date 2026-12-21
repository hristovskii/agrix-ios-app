import Foundation
import SwiftData

// [REQ-8] SwiftData: local user profile for mock sign-in (no password is stored)
@Model
final class UserProfile {
    @Attribute(.unique) var email: String
    var displayName: String
    var phone: String
    var createdAt: Date
    /// Small JPEG; nil shows the initials.
    @Attribute(.externalStorage) var photo: Data?

    init(email: String, displayName: String, phone: String, createdAt: Date = .now) {
        self.email = email
        self.displayName = displayName
        self.phone = phone
        self.createdAt = createdAt
    }
}
