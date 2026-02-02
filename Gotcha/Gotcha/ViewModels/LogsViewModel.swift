//
//  LogsViewModel.swift
//  Gotcha
//

import Foundation

// MARK: - Period Filter

enum LogPeriod: String, CaseIterable {
    case day = "24h"
    case threeDays = "3d"

    var displayName: String {
        switch self {
        case .day: return "24 часа"
        case .threeDays: return "3 дня"
        }
    }
}

// MARK: - Log Display Item

struct LogDisplayItem: Identifiable {
    let id: String
    let transcript: String
    let intent: String
    let actionTaken: String
    let timestamp: Date
    let wasEdited: Bool

    var intentDisplayName: String {
        switch intent {
        case "note": return "Заметка"
        case "generate_note": return "AI Заметка"
        case "update_note": return "Обновление"
        case "expense": return "Расход"
        case "calendar": return "Событие"
        case "delete_calendar": return "Удаление"
        case "query_calendar": return "Запрос календаря"
        case "query_expenses": return "Запрос расходов"
        case "query_notes": return "Запрос заметок"
        case "question": return "Вопрос"
        default: return intent
        }
    }

    var actionDisplayName: String {
        switch actionTaken {
        case "created_note": return "Создана заметка"
        case "created_generated_note": return "Создана AI заметка"
        case "updated_note": return "Обновлена заметка"
        case "created_expense": return "Создан расход"
        case "created_calendar_event": return "Создано событие"
        case "deleted_calendar_event": return "Удалено событие"
        case "delete_calendar_failed": return "Событие не найдено"
        case "queried_calendar": return "Показан календарь"
        case "queried_expenses": return "Показаны расходы"
        case "queried_notes": return "Показаны заметки"
        case "answered_question": return "Получен ответ"
        case "no_action": return "Без действия"
        default: return actionTaken
        }
    }

    var intentIcon: String {
        switch intent {
        case "note", "generate_note", "update_note", "query_notes": return "note.text"
        case "expense", "query_expenses": return "creditcard"
        case "calendar", "query_calendar": return "calendar"
        case "delete_calendar": return "calendar.badge.minus"
        case "question": return "questionmark.bubble"
        default: return "doc"
        }
    }

    var intentColorName: String {
        switch intent {
        case "note", "generate_note", "update_note", "query_notes": return "blue"
        case "expense", "query_expenses": return "green"
        case "calendar", "query_calendar": return "orange"
        case "delete_calendar": return "red"
        case "question": return "purple"
        default: return "gray"
        }
    }
}

// MARK: - Logs ViewModel

@MainActor
class LogsViewModel: ObservableObject {
    @Published var logs: [LogDisplayItem] = []
    @Published var isLoading = false
    @Published var selectedPeriod: LogPeriod = .day
    @Published var error: String?

    private let apiService: APIServiceProtocol
    private let userId: String

    init(userId: String, apiService: APIServiceProtocol = APIService.shared) {
        self.userId = userId
        self.apiService = apiService
    }

    func loadLogs() async {
        isLoading = true
        error = nil

        do {
            let responses = try await apiService.getLogs(
                userId: userId,
                period: selectedPeriod.rawValue,
                limit: 200
            )

            logs = responses.map { response in
                LogDisplayItem(
                    id: response.id,
                    transcript: response.transcript,
                    intent: response.intent,
                    actionTaken: response.actionTaken,
                    timestamp: response.timestamp,
                    wasEdited: response.wasEdited
                )
            }
        } catch {
            self.error = error.localizedDescription
            logs = []
        }

        isLoading = false
    }

    func changePeriod(_ period: LogPeriod) {
        selectedPeriod = period
        Task {
            await loadLogs()
        }
    }

    // Group logs by date
    var groupedLogs: [(date: Date, logs: [LogDisplayItem])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: logs) { log in
            calendar.startOfDay(for: log.timestamp)
        }
        return grouped.sorted { $0.key > $1.key }
            .map { (date: $0.key, logs: $0.value) }
    }
}
