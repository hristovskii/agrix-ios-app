import SwiftUI
import Testing
import UIKit
@testable import Agrix

/// WCAG AA in light and dark mode: 4.5:1 for text, 3:1 for icons and chart bars.
@MainActor
struct ContrastTests {
    private static let backgrounds: [(String, Color)] = [
        ("background", .agrixBackground), ("surface", .agrixSurface), ("surfaceAlt", .agrixSurfaceAlt),
    ]

    private func luminance(_ color: Color, _ style: UIUserInterfaceStyle) -> Double {
        var (r, g, b): (CGFloat, CGFloat, CGFloat) = (0, 0, 0)
        UIColor(color).resolvedColor(with: UITraitCollection(userInterfaceStyle: style)).getRed(&r, green: &g, blue: &b, alpha: nil)
        func linear(_ c: CGFloat) -> Double { c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4) }
        return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
    }

    private func contrast(_ a: Color, _ b: Color, _ style: UIUserInterfaceStyle) -> Double {
        let (x, y) = (luminance(a, style), luminance(b, style))
        return (max(x, y) + 0.05) / (min(x, y) + 0.05)
    }

    @Test(arguments: [UIUserInterfaceStyle.light, .dark])
    func textAndIconsAreReadable(style: UIUserInterfaceStyle) {
        let text: [(String, Color)] = [
            ("textPrimary", .agrixTextPrimary), ("textSecondary", .agrixTextSecondary), ("textMuted", .agrixTextMuted),
            ("primary", .agrixPrimary),
        ]
        for (backgroundName, background) in Self.backgrounds {
            for (name, color) in text {
                let ratio = contrast(color, background, style)
                #expect(ratio >= 4.5, "\(name) on \(backgroundName): \(ratio)")
            }
            for (name, color) in [("accent", Color.agrixAccent), ("confidence", .agrixConfidence)] {
                let ratio = contrast(color, background, style)
                #expect(ratio >= 3, "\(name) on \(backgroundName): \(ratio)")
            }
        }
        // Status text only appears on the page and on cards.
        for (name, color) in [("disease", Color.agrixDisease), ("error", .agrixError), ("accent", .agrixAccent)] {
            for (backgroundName, background) in Self.backgrounds.prefix(2) {
                let ratio = contrast(color, background, style)
                #expect(ratio >= 4.5, "\(name) on \(backgroundName): \(ratio)")
            }
        }
    }

    @Test(arguments: [UIUserInterfaceStyle.light, .dark])
    func whiteIsReadableOnEveryFill(style: UIUserInterfaceStyle) {
        let fills: [(String, Color)] = [
            ("button", .agrixButtonFill), ("cardStart", .agrixCardStart), ("cardEnd", .agrixCardEnd), ("accent", .agrixAccentFill),
            ("disease", .agrixDiseaseFill), ("warning", .agrixWarningFill), ("error", .agrixErrorFill), ("neutral", .agrixNeutralFill),
        ]
        for (name, fill) in fills {
            let ratio = contrast(.white, fill, style)
            #expect(ratio >= 4.5, "white on \(name): \(ratio)")
        }
    }
}
