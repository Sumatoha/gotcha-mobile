//
//  ThemeManager.swift
//  Gotcha
//

import SwiftUI

// MARK: - Theme Manager

@MainActor
final class ThemeManager: ObservableObject {
    static let shared = ThemeManager()

    @AppStorage("isDarkTheme") private var storedIsDark: Bool = true

    @Published var isDarkTheme: Bool = true

    var colorScheme: ColorScheme {
        isDarkTheme ? .dark : .light
    }

    private init() {
        isDarkTheme = storedIsDark
    }

    func toggle() {
        isDarkTheme.toggle()
        storedIsDark = isDarkTheme
    }

    func setDark(_ isDark: Bool) {
        isDarkTheme = isDark
        storedIsDark = isDark
    }
}
