//
//  LogEntry.swift
//  Gotcha
//

import Foundation

// MARK: - Intent Type

enum IntentType: String, Codable, CaseIterable {
    case note = "note"
    case expense = "expense"
    case calendar = "calendar"
    case unknown = "unknown"

    var displayName: String {
        switch self {
        case .note: return "Заметка"
        case .expense: return "Расход"
        case .calendar: return "Событие"
        case .unknown: return "Неизвестно"
        }
    }

    var iconName: String {
        switch self {
        case .note: return "doc.text.fill"
        case .expense: return "creditcard.fill"
        case .calendar: return "calendar"
        case .unknown: return "questionmark.circle"
        }
    }
}

// MARK: - Parsed Intent

struct ParsedIntent: Equatable {
    let type: IntentType
    let data: [String: String]

    init(type: IntentType, data: [String: String] = [:]) {
        self.type = type
        self.data = data
    }

    static func == (lhs: ParsedIntent, rhs: ParsedIntent) -> Bool {
        lhs.type == rhs.type && lhs.data == rhs.data
    }
}

// MARK: - Log Entry Model

struct LogEntry: Identifiable, Codable, Equatable {
    let id: UUID
    let transcript: String
    let intentType: IntentType
    let actionTaken: String
    let timestamp: Date
    var wasEdited: Bool

    init(
        id: UUID = UUID(),
        transcript: String,
        intentType: IntentType,
        actionTaken: String,
        timestamp: Date = Date(),
        wasEdited: Bool = false
    ) {
        self.id = id
        self.transcript = transcript
        self.intentType = intentType
        self.actionTaken = actionTaken
        self.timestamp = timestamp
        self.wasEdited = wasEdited
    }

    var formattedTimestamp: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "d MMM, HH:mm"
        return formatter.string(from: timestamp)
    }
}

// MARK: - Sample Data

extension LogEntry {
    static let sampleEntries: [LogEntry] = [
        LogEntry(
            transcript: "Добавь молоко в список покупок",
            intentType: .note,
            actionTaken: "Создана заметка: Молоко"
        ),
        LogEntry(
            transcript: "Потратил 45 долларов на ужин",
            intentType: .expense,
            actionTaken: "Добавлен расход: $45.00 (Еда)"
        ),
        LogEntry(
            transcript: "Напомни о встрече завтра в 10",
            intentType: .calendar,
            actionTaken: "Создано событие: Встреча"
        ),
    ]
}
