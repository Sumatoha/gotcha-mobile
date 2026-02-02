//
//  GotchaApp.swift
//  Gotcha
//
//  Created by 1 on 30.01.2026.
//

import SwiftUI

@main
struct GotchaApp: App {
    @ObservedObject private var authViewModel = AuthViewModel.shared
    @ObservedObject private var themeManager = ThemeManager.shared

    init() {
        configureAppearance()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(authViewModel)
                .environmentObject(themeManager)
                .preferredColorScheme(themeManager.colorScheme)
        }
    }

    // MARK: - Appearance Configuration

    private func configureAppearance() {
        #if canImport(UIKit) && !os(macOS)
        // Navigation Bar - use default appearance, colors will adapt
        let navBarAppearance = UINavigationBarAppearance()
        navBarAppearance.configureWithDefaultBackground()

        UINavigationBar.appearance().standardAppearance = navBarAppearance
        UINavigationBar.appearance().compactAppearance = navBarAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navBarAppearance

        // Tab Bar Appearance (hidden, using custom tab bar)
        UITabBar.appearance().isHidden = true

        // Table View Appearance
        UITableView.appearance().backgroundColor = .clear
        UITableViewCell.appearance().backgroundColor = .clear
        #endif
    }
}

// MARK: - Root View

struct RootView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showOnboarding = false

    private var hasSeenOnboarding: Bool {
        UserDefaults.standard.bool(forKey: "hasSeenOnboarding")
    }

    var body: some View {
        Group {
            switch authViewModel.authState {
            case .unknown:
                // Loading state
                ZStack {
                    Color.appBackground
                        .ignoresSafeArea()

                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .appAccent))
                        .scaleEffect(1.5)
                }

            case .authenticated:
                MainTabView()
                    .transition(.opacity)
                    .fullScreenCover(isPresented: $showOnboarding) {
                        OnboardingView(isPresented: $showOnboarding)
                    }
                    .onAppear {
                        // Show onboarding on first login
                        if !hasSeenOnboarding {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                showOnboarding = true
                            }
                        }
                    }

            case .unauthenticated:
                AuthView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: authViewModel.authState)
    }
}
