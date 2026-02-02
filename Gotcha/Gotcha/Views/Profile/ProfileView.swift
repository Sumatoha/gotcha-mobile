//
//  ProfileView.swift
//  Gotcha
//

import SwiftUI

// MARK: - Profile View

struct ProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @EnvironmentObject var themeManager: ThemeManager
    @StateObject private var settings = SettingsManager.shared
    @ObservedObject var authViewModel: AuthViewModel
    @State private var showLogoutAlert = false
    @State private var showDeleteAccountAlert = false
    @State private var showLogs = false

    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: true) {
                VStack(spacing: 24) {
                    // Header with close button
                    header

                    // Profile Card
                    profileCard
                        .padding(.top, 8)

                    // Settings Sections
                    mainSettingsSection
                    appSettingsSection
                    historySection
                    supportSection

                    // Logout Button
                    logoutButton
                        .padding(.top, 8)

                    // Delete Account Button
                    deleteAccountButton

                    // Version
                    versionInfo
                        .padding(.top, 16)

                    // Extra padding for safe area
                    Color.clear.frame(height: 50)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .alert("Выйти из аккаунта?", isPresented: $showLogoutAlert) {
            Button("Отмена", role: .cancel) {}
            Button("Выйти", role: .destructive) {
                authViewModel.logout()
                dismiss()
            }
        } message: {
            Text("Вы уверены, что хотите выйти?")
        }
        .alert("Удалить аккаунт?", isPresented: $showDeleteAccountAlert) {
            Button("Отмена", role: .cancel) {}
            Button("Удалить", role: .destructive) {
                Task {
                    if await authViewModel.deleteAccount() {
                        dismiss()
                    }
                }
            }
        } message: {
            Text("Все ваши данные будут удалены безвозвратно: заметки, расходы, события календаря и история.")
        }
        .sheet(isPresented: $showLogs) {
            if let userId = authViewModel.currentUser?.id {
                LogsView(userId: userId)
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("Профиль")
                .screenTitleStyle()

            Spacer()

            Button {
                HapticService.lightImpact()
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.textSecondary)
                    .frame(width: 32, height: 32)
                    .background(Color.cardBackground)
                    .clipShape(Circle())
            }
        }
    }

    // MARK: - Profile Card

    private var profileCard: some View {
        HStack(spacing: 16) {
            // Avatar
            ZStack {
                Circle()
                    .fill(Color.appAccent.opacity(0.2))
                    .frame(width: 64, height: 64)

                Text(authViewModel.currentUser?.name.prefix(1).uppercased() ?? "?")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.appAccent)
            }

            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(authViewModel.currentUser?.name ?? "Гость")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.textPrimary)

                if let createdAt = authViewModel.currentUser?.createdAt {
                    Text("с \(createdAt.formatted(.dateTime.month(.wide).year()))")
                        .font(AppTypography.small())
                        .foregroundColor(.textSecondary)
                }
            }

            Spacer()

            // Edit Button
            Button {
                HapticService.lightImpact()
                // TODO: Edit profile
            } label: {
                Image(systemName: "pencil")
                    .font(.system(size: 14))
                    .foregroundColor(.appAccent)
                    .frame(width: 32, height: 32)
                    .background(Color.appAccent.opacity(0.15))
                    .clipShape(Circle())
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.cardBorder, lineWidth: 1)
                )
        )
    }

    // MARK: - Logout Button

    private var logoutButton: some View {
        Button {
            HapticService.mediumImpact()
            showLogoutAlert = true
        } label: {
            HStack {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.system(size: 18))

                Text("Выйти из аккаунта")
                    .font(AppTypography.body())
            }
            .foregroundColor(.red)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.red.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.red.opacity(0.3), lineWidth: 1)
                    )
            )
        }
    }

    // MARK: - Delete Account Button

    private var deleteAccountButton: some View {
        Button {
            HapticService.mediumImpact()
            showDeleteAccountAlert = true
        } label: {
            HStack {
                Image(systemName: "trash")
                    .font(.system(size: 18))

                Text("Удалить аккаунт")
                    .font(AppTypography.body())
            }
            .foregroundColor(.textSecondary)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.cardBorder, lineWidth: 1)
                    )
            )
        }
    }

    // MARK: - Version Info

    private var versionInfo: some View {
        VStack(spacing: 8) {
            Text("Gotcha v1.0.0")
                .font(AppTypography.small())
                .foregroundColor(.textSecondary.opacity(0.5))

            #if DEBUG
            Button {
                UserDefaults.standard.removeObject(forKey: "hasSeenOnboarding")
                HapticService.lightImpact()
            } label: {
                Text("Сбросить онбординг (debug)")
                    .font(.system(size: 12))
                    .foregroundColor(.textSecondary.opacity(0.5))
            }
            #endif
        }
    }

    // MARK: - Main Settings Section

    private var mainSettingsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("ОСНОВНОЕ")
                .labelStyle(color: .textSecondary)

            VStack(spacing: 0) {
                // Notifications
                settingsToggleRow(
                    icon: "bell",
                    title: "Уведомления",
                    isOn: $settings.notificationsEnabled
                )
            }
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.cardBorder, lineWidth: 1)
                    )
            )
        }
    }

    // MARK: - App Settings Section

    private var appSettingsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("ПРИЛОЖЕНИЕ")
                .labelStyle(color: .textSecondary)

            VStack(spacing: 0) {
                // Theme Row
                settingsToggleRow(
                    icon: themeManager.isDarkTheme ? "moon.fill" : "sun.max.fill",
                    title: "Тёмная тема",
                    isOn: Binding(
                        get: { themeManager.isDarkTheme },
                        set: { themeManager.setDark($0) }
                    )
                )

                Divider()
                    .background(Color.cardBorder)
                    .padding(.leading, 52)

                // Haptic Row
                settingsToggleRow(
                    icon: "hand.tap",
                    title: "Вибрация",
                    isOn: $settings.hapticsEnabled
                )

                Divider()
                    .background(Color.cardBorder)
                    .padding(.leading, 52)

                // Google Calendar Row
                googleCalendarRow

                Divider()
                    .background(Color.cardBorder)
                    .padding(.leading, 52)

                // iOS Calendar Row
                settingsToggleRow(
                    icon: "calendar.badge.clock",
                    title: "iOS Календарь",
                    isOn: $settings.iosCalendarSyncEnabled
                )
            }
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.cardBorder, lineWidth: 1)
                    )
            )
        }
    }

    // MARK: - History Section

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("ИСТОРИЯ")
                .labelStyle(color: .textSecondary)

            VStack(spacing: 0) {
                Button {
                    HapticService.lightImpact()
                    showLogs = true
                } label: {
                    settingsRowContent(icon: "clock.arrow.circlepath", title: "История запросов")
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.cardBorder, lineWidth: 1)
                    )
            )
        }
    }

    // MARK: - Support Section

    private var supportSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("ПОДДЕРЖКА")
                .labelStyle(color: .textSecondary)

            VStack(spacing: 0) {
                // Help (Telegram)
                Button {
                    HapticService.lightImpact()
                    if let url = URL(string: "https://t.me/iddlemiddle") {
                        openURL(url)
                    }
                } label: {
                    settingsRowContent(icon: "questionmark.circle", title: "Помощь")
                }

                Divider()
                    .background(Color.cardBorder)
                    .padding(.leading, 52)

                // Feedback (Telegram)
                Button {
                    HapticService.lightImpact()
                    if let url = URL(string: "https://t.me/iddlemiddle") {
                        openURL(url)
                    }
                } label: {
                    settingsRowContent(icon: "bubble.left.and.bubble.right", title: "Обратная связь")
                }

                Divider()
                    .background(Color.cardBorder)
                    .padding(.leading, 52)

                // Privacy Policy
                Button {
                    HapticService.lightImpact()
                    if let url = URL(string: "https://glp1e4va16.execute-api.eu-central-1.amazonaws.com/privacy") {
                        openURL(url)
                    }
                } label: {
                    settingsRowContent(icon: "doc.text", title: "Политика конфиденциальности")
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.cardBorder, lineWidth: 1)
                    )
            )
        }
    }

    // MARK: - Helper Views

    // MARK: - Google Calendar Row

    private var googleCalendarRow: some View {
        HStack(spacing: 12) {
            Image(systemName: "calendar")
                .font(.system(size: 18))
                .foregroundColor(.appAccent)
                .frame(width: 36, height: 36)
                .background(Color.appAccent.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text("Google Calendar")
                    .font(AppTypography.body())
                    .foregroundColor(.textPrimary)

                if authViewModel.currentUser?.googleConnected == true {
                    Text("Подключено")
                        .font(.system(size: 12))
                        .foregroundColor(.green)
                }
            }

            Spacer()

            if authViewModel.isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .appAccent))
            } else if authViewModel.currentUser?.googleConnected == true {
                // Already connected - show checkmark
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.green)
            } else {
                // Not connected - show connect button
                Button {
                    HapticService.mediumImpact()
                    authViewModel.connectGoogle()
                } label: {
                    Text("Подключить")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.appAccent)
                        .clipShape(Capsule())
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color.cardBackground)
    }

    private func settingsToggleRow(icon: String, title: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(.appAccent)
                .frame(width: 36, height: 36)
                .background(Color.appAccent.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            Text(title)
                .font(AppTypography.body())
                .foregroundColor(.textPrimary)

            Spacer()

            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(.appAccent)
                .onChange(of: isOn.wrappedValue) { _, _ in
                    HapticService.selection()
                }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color.cardBackground)
    }

    private func settingsRowContent(icon: String, title: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(.appAccent)
                .frame(width: 36, height: 36)
                .background(Color.appAccent.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            Text(title)
                .font(AppTypography.body())
                .foregroundColor(.textPrimary)

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.textSecondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color.cardBackground)
    }
}

// MARK: - Preview

#Preview {
    ProfileView(authViewModel: AuthViewModel.shared)
        .environmentObject(ThemeManager.shared)
}
