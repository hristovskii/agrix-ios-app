import SwiftUI

/// What a scan says about the plant. Drives the icon, colour and wording of list rows and map pins.
enum ScanFinding: CaseIterable {
    case plant
    case disease
    /// Pl@ntNet always names a disease, so a weak match must read neither as a finding nor as "healthy".
    case uncertainDisease

    var title: String {
        switch self {
        case .plant: String(localized: "Plant")
        case .disease: String(localized: "Disease found")
        case .uncertainDisease: String(localized: "Disease uncertain")
        }
    }

    var symbol: String {
        switch self {
        case .plant: "leaf.fill"
        case .disease: "exclamationmark"
        case .uncertainDisease: "questionmark"
        }
    }

    var color: Color {
        switch self {
        case .plant: .agrixAccent
        case .disease: .agrixDisease
        case .uncertainDisease: .agrixTextSecondary
        }
    }
}
