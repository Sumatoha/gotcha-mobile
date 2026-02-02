//
//  CalendarEvent.swift
//  Gotcha
//

import Foundation

// MARK: - Calendar Event Model

struct CalendarEvent: Identifiable, Codable, Equatable {
    let id: String
    var title: String
    var date: Date
    var duration: Int? // Duration in minutes
    var endDate: Date?
    var location: String?
    var participants: [String]
    var isAllDay: Bool

    init(
        id: String = UUID().uuidString,
        title: String,
        date: Date,
        duration: Int? = nil,
        endDate: Date? = nil,
        location: String? = nil,
        participants: [String] = [],
        isAllDay: Bool = false
    ) {
        self.id = id
        self.title = title
        self.date = date
        self.duration = duration
        self.endDate = endDate
        self.location = location
        self.participants = participants
        self.isAllDay = isAllDay
    }

    /// Computed end date based on duration or explicit endDate
    var computedEndDate: Date {
        if let endDate = endDate {
            return endDate
        }
        let durationMinutes = duration ?? 60 // Default 60 minutes
        return date.addingTimeInterval(TimeInterval(durationMinutes * 60))
    }

    /// Formatted duration string
    var formattedDuration: String? {
        guard let duration = duration, duration > 0 else { return nil }
        if duration < 60 {
            return "\(duration) мин"
        } else if duration == 60 {
            return "1 час"
        } else if duration == 90 {
            return "1.5 часа"
        } else if duration % 60 == 0 {
            let hours = duration / 60
            return "\(hours) ч"
        } else {
            let hours = duration / 60
            let mins = duration % 60
            return "\(hours) ч \(mins) мин"
        }
    }

    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")

        if isAllDay {
            return "Весь день"
        }

        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")

        if Calendar.current.isDateInToday(date) {
            formatter.dateFormat = "'Сегодня,' HH:mm"
        } else if Calendar.current.isDateInTomorrow(date) {
            formatter.dateFormat = "'Завтра,' HH:mm"
        } else {
            formatter.dateFormat = "d MMMM, HH:mm"
        }

        return formatter.string(from: date)
    }

    var participantsString: String {
        participants.joined(separator: ", ")
    }

    var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }
}

// MARK: - Sample Data

extension CalendarEvent {
    private static func makeDate(hour: Int, minute: Int) -> Date {
        Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: Date()) ?? Date()
    }

    private static func tomorrow() -> Date {
        Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
    }

    static let sampleEvents: [CalendarEvent] = [
        CalendarEvent(
            title: "Встреча совета директоров",
            date: makeDate(hour: 9, minute: 0),
            location: "Конференц-зал Б",
            participants: ["Джон", "Сара", "Дэвид"]
        ),
        CalendarEvent(
            title: "Обед с клиентом",
            date: makeDate(hour: 13, minute: 0),
            location: "Ресторан Атриум",
            participants: ["Алексей"]
        ),
        CalendarEvent(
            title: "Презентация проекта",
            date: makeDate(hour: 15, minute: 30),
            location: "Зал совещаний А",
            participants: ["Команда разработки"]
        ),
        CalendarEvent(
            title: "Созвон с партнёрами",
            date: tomorrow(),
            location: "Zoom",
            participants: ["Партнёры из Азии"]
        ),
    ]

    static var todayEvents: [CalendarEvent] {
        sampleEvents.filter { $0.isToday }
    }

    static var nextEvent: CalendarEvent? {
        sampleEvents
            .filter { $0.date > Date() }
            .sorted { $0.date < $1.date }
            .first
    }
}
