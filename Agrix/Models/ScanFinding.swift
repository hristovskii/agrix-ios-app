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

    /// For text and icons on the app's backgrounds.
    var color: Color {
        switch self {
        case .plant: .agrixAccent
        case .disease: .agrixDisease
        case .uncertainDisease: .agrixTextSecondary
        }
    }

    /// For map pins and legend dots, behind a white icon.
    var fill: Color {
        switch self {
        case .plant: .agrixAccentFill
        case .disease: .agrixDiseaseFill
        case .uncertainDisease: .agrixNeutralFill
        }
    }
}
