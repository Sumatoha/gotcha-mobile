//
//  EventKitService.swift
//  Gotcha
//

import EventKit
import Foundation

// MARK: - EventKit Service

@MainActor
class EventKitService: ObservableObject {
    static let shared = EventKitService()

    private let eventStore = EKEventStore()

    @Published var authorizationStatus: EKAuthorizationStatus = .notDetermined
    @Published var isAuthorized: Bool = false

    private init() {
        updateAuthorizationStatus()
    }

    // MARK: - Authorization

    func updateAuthorizationStatus() {
        if #available(iOS 17.0, *) {
            authorizationStatus = EKEventStore.authorizationStatus(for: .event)
            isAuthorized = authorizationStatus == .fullAccess
        } else {
            authorizationStatus = EKEventStore.authorizationStatus(for: .event)
            isAuthorized = authorizationStatus == .authorized
        }
    }

    func requestAccess() async -> Bool {
        do {
            var granted: Bool
            if #available(iOS 17.0, *) {
                granted = try await eventStore.requestFullAccessToEvents()
            } else {
                granted = try await eventStore.requestAccess(to: .event)
            }
            await MainActor.run {
                updateAuthorizationStatus()
            }
            return granted
        } catch {
            print("[EventKit] Authorization error: \(error)")
            return false
        }
    }

    // MARK: - Create Event

    /// Creates an event in the iOS Calendar
    /// - Parameters:
    ///   - event: The CalendarEvent to sync
    /// - Returns: The EKEvent identifier if successful, nil otherwise
    func createEvent(_ event: CalendarEvent) async -> String? {
        guard isAuthorized else {
            print("[EventKit] Not authorized to access calendar")
            return nil
        }

        let ekEvent = EKEvent(eventStore: eventStore)
        ekEvent.title = event.title
        ekEvent.startDate = event.date
        ekEvent.endDate = event.computedEndDate
        ekEvent.location = event.location
        ekEvent.calendar = eventStore.defaultCalendarForNewEvents

        // Add notes with participants if any
        if !event.participants.isEmpty {
            ekEvent.notes = "Участники: \(event.participants.joined(separator: ", "))"
        }

        do {
            try eventStore.save(ekEvent, span: .thisEvent)
            print("[EventKit] Event created: \(ekEvent.eventIdentifier ?? "unknown")")
            return ekEvent.eventIdentifier
        } catch {
            print("[EventKit] Failed to save event: \(error)")
            return nil
        }
    }

    /// Creates an event in iOS Calendar asynchronously (fire and forget)
    func syncEventAsync(_ event: CalendarEvent) {
        Task.detached(priority: .utility) { [weak self] in
            guard let self = self else { return }
            let isAuth = await MainActor.run { self.isAuthorized }
            guard isAuth else { return }
            _ = await self.createEvent(event)
        }
    }

    // MARK: - Delete Event

    func deleteEvent(withIdentifier identifier: String) async -> Bool {
        guard isAuthorized else { return false }

        guard let ekEvent = eventStore.event(withIdentifier: identifier) else {
            print("[EventKit] Event not found: \(identifier)")
            return false
        }

        do {
            try eventStore.remove(ekEvent, span: .thisEvent)
            print("[EventKit] Event deleted: \(identifier)")
            return true
        } catch {
            print("[EventKit] Failed to delete event: \(error)")
            return false
        }
    }

    // MARK: - Update Event

    func updateEvent(withIdentifier identifier: String, from event: CalendarEvent) async -> Bool {
        guard isAuthorized else { return false }

        guard let ekEvent = eventStore.event(withIdentifier: identifier) else {
            print("[EventKit] Event not found for update: \(identifier)")
            return false
        }

        ekEvent.title = event.title
        ekEvent.startDate = event.date
        ekEvent.endDate = event.computedEndDate
        ekEvent.location = event.location

        if !event.participants.isEmpty {
            ekEvent.notes = "Участники: \(event.participants.joined(separator: ", "))"
        }

        do {
            try eventStore.save(ekEvent, span: .thisEvent)
            print("[EventKit] Event updated: \(identifier)")
            return true
        } catch {
            print("[EventKit] Failed to update event: \(error)")
            return false
        }
    }
}
