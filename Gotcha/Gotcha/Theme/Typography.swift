//
//  Typography.swift
//  Gotcha
//

import SwiftUI

// MARK: - Typography System

enum AppTypography {
    // MARK: - Screen Title (34pt, bold)
    static func screenTitle() -> Font {
        .system(size: 34, weight: .bold, design: .default)
    }

    // MARK: - Subtitle/Label (13pt, uppercase tracking)
    static func label() -> Font {
        .system(size: 13, weight: .semibold, design: .default)
    }

    // MARK: - Body Text (17pt)
    static func body() -> Font {
        .system(size: 17, weight: .regular, design: .default)
    }

    // MARK: - Body Bold (17pt, bold)
    static func bodyBold() -> Font {
        .system(size: 17, weight: .bold, design: .default)
    }

    // MARK: - Small Text (13pt)
    static func small() -> Font {
        .system(size: 13, weight: .regular, design: .default)
    }

    // MARK: - Large Number (48pt)
    static func largeNumber() -> Font {
        .system(size: 48, weight: .bold, design: .rounded)
    }

    // MARK: - Recording Title (28pt)
    static func recordingTitle() -> Font {
        .system(size: 28, weight: .regular, design: .default)
    }

    // MARK: - Greeting (34pt, regular)
    static func greeting() -> Font {
        .system(size: 34, weight: .regular, design: .default)
    }
}

// MARK: - Text Style Modifiers

struct LabelStyle: ViewModifier {
    var color: Color = .appAccent

    func body(content: Content) -> some View {
        content
            .font(AppTypography.label())
            .foregroundColor(color)
            .textCase(.uppercase)
            .tracking(2)
    }
}

struct ScreenTitleStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(AppTypography.screenTitle())
            .foregroundColor(.textPrimary)
    }
}

struct BodyStyle: ViewModifier {
    var color: Color = .textPrimary

    func body(content: Content) -> some View {
        content
            .font(AppTypography.body())
            .foregroundColor(color)
    }
}

struct SecondaryTextStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(AppTypography.small())
            .foregroundColor(.textSecondary)
    }
}

// MARK: - View Extensions

extension View {
    func labelStyle(color: Color = .appAccent) -> some View {
        modifier(LabelStyle(color: color))
    }

    func screenTitleStyle() -> some View {
        modifier(ScreenTitleStyle())
    }

    func bodyStyle(color: Color = .textPrimary) -> some View {
        modifier(BodyStyle(color: color))
    }

    func secondaryTextStyle() -> some View {
        modifier(SecondaryTextStyle())
    }
}

// MARK: - Spacing Constants

enum AppSpacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 20
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32

    // Card corner radius
    static let cardRadius: CGFloat = 16
    static let buttonRadius: CGFloat = 20
    static let tabBarRadius: CGFloat = 24
}
