//
//  CalendarViewModel.swift
//  Gotcha
//

import Combine
import Foundation

// MARK: - Calendar View Model

@MainActor
final class CalendarViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published var events: [CalendarEvent] = []
    @Published var selectedDate: Date = Date()
    @Published var isLoading = false

    // MARK: - Computed Properties

    var currentMonthYear: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "LLLL yyyy"
        return formatter.string(from: selectedDate).uppercased()
    }

    var todayEvents: [CalendarEvent] {
        events.filter { Calendar.current.isDate($0.date, inSameDayAs: Date()) }
            .sorted { $0.date < $1.date }
    }

    var upcomingEvents: [CalendarEvent] {
        events.filter { $0.date > Date() && !Calendar.current.isDateInToday($0.date) }
            .sorted { $0.date < $1.date }
    }

    private var userId: String? {
        AuthViewModel.shared.currentUser?.id
    }

    // MARK: - Services

    private let apiService = APIService.shared
    private let eventKitService = EventKitService.shared

    // MARK: - Cancellables

    private var cancellables = Set<AnyCancellable>()

    // MARK: - Init

    init() {
        loadData()
        setupNotificationObservers()
    }

    // MARK: - Setup

    private func setupNotificationObservers() {
        NotificationCenter.default.publisher(for: .calendarDidChange)
            .merge(with: NotificationCenter.default.publisher(for: .dataDidChange))
            .debounce(for: .milliseconds(500), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                Task { await self?.refresh() }
            }
            .store(in: &cancellables)
    }

    // MARK: - Public Methods

    func loadData() {
        guard let userId = userId else {
            events = []
            return
        }

        isLoading = true

        Task {
            do {
                let response = try await apiService.getCalendarEvents(userId: userId, date: nil)
                events = response.map { CalendarEvent(from: $0) }
                isLoading = false
            } catch {
                print("Failed to load events: \(error)")
                isLoading = false
            }
        }
    }

    func addEvent(_ event: CalendarEvent) {
        guard let userId = userId else { return }

        events.append(event)
        events.sort { $0.date < $1.date }
        HapticService.success()

        // Schedule notification reminder
        SettingsManager.shared.scheduleEventReminder(
            eventId: event.id,
            title: event.title,
            date: event.date
        )

        Task {
            do {
                let formatter = ISO8601DateFormatter()
                let dateString = formatter.string(from: event.date)

                // Check if Google Calendar sync is enabled
                let syncGoogle = SettingsManager.shared.googleCalendarConnected

                let response = try await apiService.createCalendarEvent(
                    userId: userId,
                    title: event.title,
                    date: dateString,
                    location: event.location,
                    participants: event.participants,
                    syncGoogle: syncGoogle
                )
                // Update with server response
                if let index = events.firstIndex(where: { $0.id == event.id }) {
                    let updatedEvent = CalendarEvent(from: response)
                    events[index] = updatedEvent
                    // Reschedule notification with correct ID
                    SettingsManager.shared.cancelEventReminder(eventId: event.id)
                    SettingsManager.shared.scheduleEventReminder(
                        eventId: response.id,
                        title: response.title,
                        date: response.date
                    )
                    // Sync to iOS Calendar if enabled (async, fire and forget)
                    if SettingsManager.shared.iosCalendarSyncEnabled {
                        eventKitService.syncEventAsync(updatedEvent)
                    }
                }
            } catch {
                // Remove on error
                events.removeAll { $0.id == event.id }
                SettingsManager.shared.cancelEventReminder(eventId: event.id)
                print("Failed to create event: \(error)")
            }
        }
    }

    func updateEvent(_ event: CalendarEvent, title: String, date: Date, location: String?, participants: [String]) {
        guard let index = events.firstIndex(where: { $0.id == event.id }) else { return }

        let oldEvent = events[index]

        // Optimistic update
        events[index].title = title
        events[index].date = date
        events[index].location = location
        events[index].participants = participants
        events.sort { $0.date < $1.date }

        // Update notification
        SettingsManager.shared.cancelEventReminder(eventId: event.id)
        SettingsManager.shared.scheduleEventReminder(eventId: event.id, title: title, date: date)

        Task {
            do {
                let formatter = ISO8601DateFormatter()
                let dateString = formatter.string(from: date)

                let response = try await apiService.updateCalendarEvent(
                    id: event.id,
                    title: title,
                    date: dateString,
                    location: location,
                    participants: participants
                )
                // Update with server response
                if let idx = self.events.firstIndex(where: { $0.id == event.id }) {
                    self.events[idx] = CalendarEvent(from: response)
                    self.events.sort { $0.date < $1.date }
                }
            } catch {
                // Revert on error
                if let idx = self.events.firstIndex(where: { $0.id == event.id }) {
                    self.events[idx] = oldEvent
                    self.events.sort { $0.date < $1.date }
                    // Revert notification
                    SettingsManager.shared.cancelEventReminder(eventId: event.id)
                    SettingsManager.shared.scheduleEventReminder(eventId: oldEvent.id, title: oldEvent.title, date: oldEvent.date)
                }
                print("Failed to update event: \(error)")
            }
        }
    }

    func deleteEvent(_ event: CalendarEvent) {
        events.removeAll { $0.id == event.id }
        HapticService.lightImpact()

        // Cancel notification reminder
        SettingsManager.shared.cancelEventReminder(eventId: event.id)

        Task {
            do {
                try await apiService.deleteCalendarEvent(id: event.id)
            } catch {
                // Re-add on error
                events.append(event)
                events.sort { $0.date < $1.date }
                // Reschedule notification
                SettingsManager.shared.scheduleEventReminder(
                    eventId: event.id,
                    title: event.title,
                    date: event.date
                )
                print("Failed to delete event: \(error)")
            }
        }
    }

    func refresh() async {
        guard let userId = userId else { return }

        isLoading = true
        do {
            let response = try await apiService.getCalendarEvents(userId: userId, date: nil)
            events = response.map { CalendarEvent(from: $0) }
        } catch is CancellationError {
            // Ignore cancellation - view might be transitioning
        } catch let error as NSError where error.code == -999 {
            // Ignore cancelled URL requests
        } catch {
            print("Failed to refresh events: \(error)")
        }
        isLoading = false
    }
}

// MARK: - CalendarEvent Extension for API Response

extension CalendarEvent {
    init(from response: CalendarEventResponse) {
        self.id = response.id
        self.title = response.title
        self.date = response.date
        self.duration = response.duration
        self.endDate = nil
        self.location = response.location
        self.participants = response.participants ?? []
        self.isAllDay = false
    }
}
