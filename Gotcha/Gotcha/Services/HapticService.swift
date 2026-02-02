//
//  HapticService.swift
//  Gotcha
//

#if canImport(UIKit)
import UIKit
#endif

// MARK: - Haptic Service

enum HapticService {
    // MARK: - Check if enabled

    private static var isEnabled: Bool {
        UserDefaults.standard.object(forKey: "settings.haptics") as? Bool ?? true
    }

    // MARK: - Impact Feedback

    static func impact(_ style: FeedbackStyle = .medium) {
        guard isEnabled else { return }
        #if canImport(UIKit) && !os(macOS)
        let generator = UIImpactFeedbackGenerator(style: style.uiKitStyle)
        generator.prepare()
        generator.impactOccurred()
        #endif
    }

    static func lightImpact() {
        impact(.light)
    }

    static func mediumImpact() {
        impact(.medium)
    }

    static func heavyImpact() {
        impact(.heavy)
    }

    // MARK: - Notification Feedback

    static func notification(_ type: NotificationType) {
        guard isEnabled else { return }
        #if canImport(UIKit) && !os(macOS)
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(type.uiKitType)
        #endif
    }

    static func success() {
        notification(.success)
    }

    static func warning() {
        notification(.warning)
    }

    static func error() {
        notification(.error)
    }

    // MARK: - Selection Feedback

    static func selection() {
        guard isEnabled else { return }
        #if canImport(UIKit) && !os(macOS)
        let generator = UISelectionFeedbackGenerator()
        generator.prepare()
        generator.selectionChanged()
        #endif
    }

    // MARK: - Platform-agnostic Types

    enum FeedbackStyle {
        case light, medium, heavy

        #if canImport(UIKit) && !os(macOS)
        var uiKitStyle: UIImpactFeedbackGenerator.FeedbackStyle {
            switch self {
            case .light: return .light
            case .medium: return .medium
            case .heavy: return .heavy
            }
        }
        #endif
    }

    enum NotificationType {
        case success, warning, error

        #if canImport(UIKit) && !os(macOS)
        var uiKitType: UINotificationFeedbackGenerator.FeedbackType {
            switch self {
            case .success: return .success
            case .warning: return .warning
            case .error: return .error
            }
        }
        #endif
    }
}
