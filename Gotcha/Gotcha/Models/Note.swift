//
//  Note.swift
//  Gotcha
//

import Foundation

// MARK: - Note Type (kept for backwards compatibility)

enum NoteType: String, Codable, CaseIterable {
    case note = "note"  // Unified type
    case list = "list"  // Legacy
    case idea = "idea"  // Legacy
}

// MARK: - Note Item (for list items within a note)

struct NoteItem: Identifiable, Codable, Equatable {
    let id: String
    var content: String
    var completed: Bool
    let createdAt: Date

    init(
        id: String = UUID().uuidString,
        content: String,
        completed: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.content = content
        self.completed = completed
        self.createdAt = createdAt
    }

    enum CodingKeys: String, CodingKey {
        case id, content, completed
        case createdAt = "created_at"
    }
}

// MARK: - Note Model

struct Note: Identifiable, Codable, Equatable {
    let id: String
    var title: String
    var subtitle: String?
    var items: [NoteItem]
    var isCompleted: Bool
    var type: NoteType
    let createdAt: Date

    init(
        id: String = UUID().uuidString,
        title: String,
        subtitle: String? = nil,
        items: [NoteItem] = [],
        isCompleted: Bool = false,
        type: NoteType = .note,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.items = items
        self.isCompleted = isCompleted
        self.type = type
        self.createdAt = createdAt
    }

    // Computed property: note is completed if all items are completed (when items exist)
    var allItemsCompleted: Bool {
        guard !items.isEmpty else { return isCompleted }
        return items.allSatisfy { $0.completed }
    }

    // Computed property: progress of completed items
    var completionProgress: Double {
        guard !items.isEmpty else { return isCompleted ? 1.0 : 0.0 }
        let completedCount = items.filter { $0.completed }.count
        return Double(completedCount) / Double(items.count)
    }

    // Computed property: count of completed items
    var completedItemsCount: Int {
        items.filter { $0.completed }.count
    }
}

// MARK: - Sample Data

extension Note {
    static let sampleNotes: [Note] = [
        Note(
            title: "Продукты на неделю",
            items: [
                NoteItem(content: "Молоко 2Л", completed: false),
                NoteItem(content: "Хлеб белый", completed: true),
                NoteItem(content: "Яйца 10 шт", completed: false),
                NoteItem(content: "Сыр пармезан", completed: false)
            ]
        ),
        Note(
            title: "Дела на завтра",
            items: [
                NoteItem(content: "Позвонить врачу", completed: false),
                NoteItem(content: "Оплатить счета", completed: true)
            ]
        ),
        Note(
            title: "Приложение для заметок",
            subtitle: "Идея для голосового интерфейса с распознаванием речи и интеграцией с календарём"
        ),
        Note(
            title: "Автоматизация дома",
            subtitle: "Умные датчики для контроля температуры и освещения"
        ),
    ]
}
