//
//  NotificationNames.swift
//  Gotcha
//

import Foundation

extension Notification.Name {
    static let expensesDidChange = Notification.Name("expensesDidChange")
    static let notesDidChange = Notification.Name("notesDidChange")
    static let calendarDidChange = Notification.Name("calendarDidChange")
    static let dataDidChange = Notification.Name("dataDidChange")
    static let aiResponseReceived = Notification.Name("aiResponseReceived")
    static let apiErrorReceived = Notification.Name("apiErrorReceived")
    static let switchToTab = Notification.Name("switchToTab")
}
