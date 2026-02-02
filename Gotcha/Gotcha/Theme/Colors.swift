//
//  Colors.swift
//  Gotcha
//

import SwiftUI

extension Color {
    // MARK: - Tab Bar (aliases)

    /// Tab bar background - same as app background
    static var tabBarBackground: Color { Color("AppBackground") }

    /// Inactive tab icon color - same as secondary text
    static var tabInactive: Color { Color("TextSecondary") }

    // MARK: - Gradient Colors

    /// Expense card gradient end - same as app background
    static var expenseGradientEnd: Color { Color("AppBackground") }

    // MARK: - Fixed Colors (for specific use cases)

    /// Dark background (always dark)
    static let darkBackground = Color(hex: "1A1A1A")

    /// Light beige background (always light)
    static let lightBackground = Color(hex: "F7F3ED")

    // MARK: - Hex Initializer

    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - UIColor Extension for compatibility

#if canImport(UIKit) && !os(macOS)
import UIKit

extension UIColor {
    static let appBackgroundColor = UIColor(named: "AppBackground") ?? UIColor(red: 0x1A/255.0, green: 0x1A/255.0, blue: 0x1A/255.0, alpha: 1.0)
    static let cardBackgroundColor = UIColor(named: "CardBackground") ?? UIColor(red: 0x25/255.0, green: 0x25/255.0, blue: 0x25/255.0, alpha: 1.0)
    static let appAccentColor = UIColor(named: "AppAccent") ?? UIColor(red: 0xE8/255.0, green: 0xA8/255.0, blue: 0x38/255.0, alpha: 1.0)
    static let textPrimaryColor = UIColor(named: "TextPrimary") ?? UIColor.white
}
#endif
