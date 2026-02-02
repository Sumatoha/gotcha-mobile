//
//  SettingsManager.swift
//  Gotcha
//

import SwiftUI
import UserNotifications

// MARK: - App Language

enum AppLanguage: String, CaseIterable {
    case russian = "ru"
    case english = "en"

    var displayName: String {
        switch self {
        case .russian: return "Русский"
        case .english: return "English"
        }
    }
}

// MARK: - Settings Manager

@MainActor
final class SettingsManager: ObservableObject {
    // MARK: - Singleton

    static let shared = SettingsManager()

    // MARK: - Published Properties

    @Published var hapticsEnabled: Bool {
        didSet {
            UserDefaults.standard.set(hapticsEnabled, forKey: Keys.hapticsEnabled)
        }
    }

    @Published var notificationsEnabled: Bool {
        didSet {
            UserDefaults.standard.set(notificationsEnabled, forKey: Keys.notificationsEnabled)
            if notificationsEnabled {
                requestNotificationPermission()
            }
        }
    }

    @Published var voiceInputEnabled: Bool {
        didSet {
            UserDefaults.standard.set(voiceInputEnabled, forKey: Keys.voiceInputEnabled)
        }
    }

    @Published var language: AppLanguage {
        didSet {
            UserDefaults.standard.set(language.rawValue, forKey: Keys.language)
        }
    }

    @Published var googleCalendarConnected: Bool {
        didSet {
            UserDefaults.standard.set(googleCalendarConnected, forKey: Keys.googleCalendarConnected)
        }
    }

    @Published var iosCalendarSyncEnabled: Bool {
        didSet {
            UserDefaults.standard.set(iosCalendarSyncEnabled, forKey: Keys.iosCalendarSync)
            if iosCalendarSyncEnabled {
                requestCalendarPermission()
            }
        }
    }

    // MARK: - Keys

    private enum Keys {
        static let hapticsEnabled = "settings.haptics"
        static let notificationsEnabled = "settings.notifications"
        static let voiceInputEnabled = "settings.voiceInput"
        static let language = "settings.language"
        static let googleCalendarConnected = "settings.googleCalendar"
        static let iosCalendarSync = "settings.iosCalendarSync"
    }

    // MARK: - Init

    private init() {
        // Load saved settings or use defaults
        self.hapticsEnabled = UserDefaults.standard.object(forKey: Keys.hapticsEnabled) as? Bool ?? true
        self.notificationsEnabled = UserDefaults.standard.object(forKey: Keys.notificationsEnabled) as? Bool ?? false
        self.voiceInputEnabled = UserDefaults.standard.object(forKey: Keys.voiceInputEnabled) as? Bool ?? true
        self.googleCalendarConnected = UserDefaults.standard.object(forKey: Keys.googleCalendarConnected) as? Bool ?? false
        self.iosCalendarSyncEnabled = UserDefaults.standard.object(forKey: Keys.iosCalendarSync) as? Bool ?? false

        let languageCode = UserDefaults.standard.string(forKey: Keys.language) ?? "ru"
        self.language = AppLanguage(rawValue: languageCode) ?? .russian

        // Check iOS Calendar authorization on init
        Task {
            await updateCalendarAuthStatus()
        }
    }

    // MARK: - Notifications

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if let error = error {
                print("Notification permission error: \(error)")
            }

            DispatchQueue.main.async {
                if !granted {
                    self.notificationsEnabled = false
                }
            }
        }
    }

    func scheduleEventReminder(eventId: String, title: String, date: Date, minutesBefore: Int = 15) {
        guard notificationsEnabled else { return }

        let content = UNMutableNotificationContent()
        content.title = language == .russian ? "Напоминание" : "Reminder"
        content.body = title
        content.sound = .default

        let triggerDate = date.addingTimeInterval(-Double(minutesBefore * 60))
        guard triggerDate > Date() else { return }

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: triggerDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(identifier: "event-\(eventId)", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Failed to schedule notification: \(error)")
            }
        }
    }

    func cancelEventReminder(eventId: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["event-\(eventId)"])
    }

    // MARK: - iOS Calendar

    private func requestCalendarPermission() {
        Task {
            let granted = await EventKitService.shared.requestAccess()
            await MainActor.run {
                if !granted {
                    self.iosCalendarSyncEnabled = false
                }
            }
        }
    }

    private func updateCalendarAuthStatus() async {
        let isAuthorized = await MainActor.run { EventKitService.shared.isAuthorized }
        await MainActor.run {
            if iosCalendarSyncEnabled && !isAuthorized {
                // Permission was revoked
                iosCalendarSyncEnabled = false
            }
        }
    }
}
