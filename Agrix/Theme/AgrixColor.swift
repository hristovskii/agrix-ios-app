import SwiftUI

/// Brand palette ported from the Flutter theme (`lib/theme/app_theme.dart`).
extension Color {
    static let agrixPrimary = Color(hex: 0x1D351D)
    static let agrixPrimaryVariant = Color(hex: 0x2E5A2E)
    static let agrixAccent = Color(hex: 0x3F7D3F)
    static let agrixBackground = Color(hex: 0xF8F6F0)
    static let agrixSurface = Color.white
    static let agrixSurfaceAlt = Color(hex: 0xF1ECE0)
    static let agrixTextPrimary = Color(hex: 0x1A1A1A)
    static let agrixTextSecondary = Color(hex: 0x5C5C5C)
    /// Darker than Flutter's #9A9A9A (2.6:1) so small text keeps at least 4.5:1 contrast on the background.
    static let agrixTextMuted = Color(hex: 0x6B6B6B)
    static let agrixDivider = Color(hex: 0xE5E5E0)
    static let agrixConfidence = Color(hex: 0x5D8E5D)
    /// Darker than the Flutter #E67E22 so a white icon on it reaches 4.5:1.
    static let agrixDisease = Color(hex: 0xB85A00)
    static let agrixError = Color(hex: 0xC0392B)

    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
