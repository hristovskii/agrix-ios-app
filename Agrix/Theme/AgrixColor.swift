import SwiftUI
import UIKit

/// Brand palette from the Flutter theme (`lib/theme/app_theme.dart`), with a dark variant of each.
/// `ContrastTests` checks every text and icon pairing in both modes.
extension Color {
    // MARK: Backgrounds

    static let agrixBackground = Color(light: 0xF8F6F0, dark: 0x121712)
    static let agrixSurface = Color(light: 0xFFFFFF, dark: 0x1E251E)
    static let agrixSurfaceAlt = Color(light: 0xF1ECE0, dark: 0x2A322A)
    static let agrixDivider = Color(light: 0xE5E5E0, dark: 0x3A433A)

    // MARK: Text, icons and lines on those backgrounds

    static let agrixTextPrimary = Color(light: 0x1A1A1A, dark: 0xF2F2EC)
    static let agrixTextSecondary = Color(light: 0x5C5C5C, dark: 0xB9BFB6)
    /// Darker than Flutter's #9A9A9A (2.6:1) so small text keeps at least 4.5:1 contrast on the background.
    static let agrixTextMuted = Color(light: 0x6B6B6B, dark: 0xA3AAA0)
    static let agrixPrimary = Color(light: 0x1D351D, dark: 0xA8D8A0)
    static let agrixAccent = Color(light: 0x3F7D3F, dark: 0x7CC47C)
    static let agrixConfidence = Color(light: 0x5D8E5D, dark: 0x7DB87D)
    static let agrixDisease = Color(light: 0xAD5400, dark: 0xF0A35E)
    static let agrixError = Color(light: 0xC0392B, dark: 0xFF8A7A)

    // MARK: Fills behind white text and icons

    static let agrixButtonFill = Color(light: 0x1D351D, dark: 0x3F7D3F)
    static let agrixCardStart = Color(hex: 0x1D351D)
    static let agrixCardEnd = Color(hex: 0x2E5A2E)
    static let agrixAccentFill = Color(hex: 0x3F7D3F)
    /// Darker than the Flutter #E67E22 so a white icon on it reaches 4.5:1.
    static let agrixDiseaseFill = Color(hex: 0xB85A00)
    static let agrixWarningFill = Color(hex: 0xA15C00)
    static let agrixErrorFill = Color(hex: 0xC0392B)
    static let agrixNeutralFill = Color(hex: 0x5C5C5C)

    init(hex: UInt32) {
        self.init(uiColor: UIColor(hex: hex))
    }

    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light) })
    }
}

private extension UIColor {
    nonisolated convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}
