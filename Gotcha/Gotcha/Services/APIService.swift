//
//  APIService.swift
//  Gotcha
//

import Foundation

// MARK: - API Service Protocol

protocol APIServiceProtocol {
    func processAudio(audioURL: URL, userId: String) async throws -> ProcessResponse
    func processText(text: String, userId: String) async throws -> ProcessResponse
    func getNotes(userId: String, type: String?) async throws -> [NoteResponse]
    func createNote(userId: String, title: String, subtitle: String?, type: String) async throws -> NoteResponse
    func updateNote(id: String, isCompleted: Bool) async throws -> NoteResponse
    func deleteNote(id: String) async throws
    func getExpenses(userId: String, month: String?) async throws -> ExpenseSummaryResponse
    func createExpense(userId: String, title: String, amount: Int, category: String) async throws -> ExpenseResponse
    func deleteExpense(id: String) async throws
    func getCalendarEvents(userId: String, date: String?) async throws -> [CalendarEventResponse]
    func createCalendarEvent(userId: String, title: String, date: String, location: String?, participants: [String], syncGoogle: Bool) async throws -> CalendarEventResponse
    func deleteCalendarEvent(id: String) async throws
    func getLogs(userId: String, period: String?, limit: Int) async throws -> [LogEntryResponse]
}

// MARK: - API Errors

enum APIError: LocalizedError {
    case networkError
    case invalidResponse
    case unauthorized
    case serverError(String)
    case decodingError
    case rateLimitExceeded

    private static let supportContact = "Telegram: @iddlemiddle"

    var errorDescription: String? {
        switch self {
        case .networkError:
            return "Ошибка сети. Проверьте подключение к интернету."
        case .invalidResponse:
            return "Что-то пошло не так. Попробуйте позже или напишите нам: \(Self.supportContact)"
        case .unauthorized:
            return "Сессия истекла. Войдите снова."
        case .serverError(let message):
            if message.isEmpty {
                return "Ошибка сервера. Напишите нам: \(Self.supportContact)"
            }
            return message
        case .decodingError:
            return "Ошибка обработки данных. Напишите нам: \(Self.supportContact)"
        case .rateLimitExceeded:
            return "Лимит запросов исчерпан (20 в день). Попробуйте завтра!"
        }
    }
}

// MARK: - API Response Models

struct APIResponse<T: Decodable>: Decodable {
    let success: Bool
    let data: T?
    let error: String?
}

struct ProcessResponse: Decodable {
    let transcript: String
    let intent: String
    let confidence: Double
    let parsed: [String: AnyCodable]?
    let actionTaken: String
    let createdItem: AnyCodable?
    let queryResult: AnyCodable?
    let aiResponse: String?
    let logId: String

    enum CodingKeys: String, CodingKey {
        case transcript, intent, confidence, parsed
        case actionTaken = "action_taken"
        case createdItem = "created_item"
        case queryResult = "query_result"
        case aiResponse = "ai_response"
        case logId = "log_id"
    }
}

struct NoteItemResponse: Decodable, Identifiable {
    let id: String
    let content: String
    let completed: Bool
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id, content, completed
        case createdAt = "created_at"
    }
}

struct NoteResponse: Decodable, Identifiable {
    let id: String
    let userId: String
    let title: String
    let subtitle: String?
    let items: [NoteItemResponse]?
    let isCompleted: Bool
    let type: String
    let createdAt: Date
    let updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id, title, subtitle, items, type
        case userId = "user_id"
        case isCompleted = "is_completed"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct ExpenseResponse: Decodable, Identifiable {
    let id: String
    let userId: String
    let title: String
    let amount: Int
    let currency: String
    let category: String
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id, title, amount, currency, category
        case userId = "user_id"
        case createdAt = "created_at"
    }
}

struct ExpenseSummaryResponse: Decodable {
    let total: Int
    let currency: String
    let transactions: [ExpenseResponse]
}

struct CalendarEventResponse: Decodable, Identifiable {
    let id: String
    let title: String
    let date: Date
    let duration: Int?
    let location: String?
    let participants: [String]?
}

struct LogEntryResponse: Decodable, Identifiable {
    let id: String
    let transcript: String
    let intent: String
    let actionTaken: String
    let createdItemId: String?
    let timestamp: Date
    let wasEdited: Bool

    enum CodingKeys: String, CodingKey {
        case id, transcript, intent, timestamp
        case actionTaken = "action_taken"
        case createdItemId = "created_item_id"
        case wasEdited = "was_edited"
    }
}

struct AuthResponse: Decodable {
    let user: UserResponse
    let token: String
}

struct UserResponse: Decodable {
    let id: String
    let name: String
    let email: String?
    let googleConnected: Bool
    let appleConnected: Bool
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id, name, email
        case googleConnected = "google_connected"
        case appleConnected = "apple_connected"
        case createdAt = "created_at"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        email = try container.decodeIfPresent(String.self, forKey: .email)
        googleConnected = try container.decodeIfPresent(Bool.self, forKey: .googleConnected) ?? false
        appleConnected = try container.decodeIfPresent(Bool.self, forKey: .appleConnected) ?? false
        createdAt = try container.decode(Date.self, forKey: .createdAt)
    }
}

struct GoogleAuthURLResponse: Decodable {
    let url: String
}

// MARK: - AnyCodable for dynamic JSON

struct AnyCodable: Decodable {
    let value: Any

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()

        if let intVal = try? container.decode(Int.self) {
            value = intVal
        } else if let doubleVal = try? container.decode(Double.self) {
            value = doubleVal
        } else if let stringVal = try? container.decode(String.self) {
            value = stringVal
        } else if let boolVal = try? container.decode(Bool.self) {
            value = boolVal
        } else if let arrayVal = try? container.decode([AnyCodable].self) {
            value = arrayVal.map { $0.value }
        } else if let dictVal = try? container.decode([String: AnyCodable].self) {
            value = dictVal.mapValues { $0.value }
        } else {
            value = NSNull()
        }
    }
}

// MARK: - API Service Implementation

final class APIService: APIServiceProtocol {
    // MARK: - Singleton

    static let shared = APIService()

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = APIConfiguration.timeout
        config.timeoutIntervalForResource = APIConfiguration.timeout
        self.session = URLSession(configuration: config)
    }

    // MARK: - Properties

    private let session: URLSession

    private var decoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let dateString = try container.decode(String.self)

            // Try ISO8601 with fractional seconds
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let date = formatter.date(from: dateString) {
                return date
            }

            // Try ISO8601 without fractional seconds
            formatter.formatOptions = [.withInternetDateTime]
            if let date = formatter.date(from: dateString) {
                return date
            }

            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Cannot decode date: \(dateString)")
        }
        return decoder
    }

    // MARK: - Auth Token

    var authToken: String? {
        get { UserDefaults.standard.string(forKey: "authToken") }
        set { UserDefaults.standard.set(newValue, forKey: "authToken") }
    }

    // MARK: - Auth Methods

    func register(name: String, password: String, email: String? = nil) async throws -> AuthResponse {
        var body: [String: Any] = ["name": name, "password": password]
        if let email = email {
            body["email"] = email
        }
        let response: APIResponse<AuthResponse> = try await post(endpoint: "/auth/register", body: body, authenticated: false)

        guard let data = response.data else {
            throw APIError.serverError(response.error ?? "Registration failed")
        }

        authToken = data.token
        return data
    }

    func login(name: String, password: String) async throws -> AuthResponse {
        let body: [String: Any] = ["name": name, "password": password]
        let response: APIResponse<AuthResponse> = try await post(endpoint: "/auth/login", body: body, authenticated: false)

        guard let data = response.data else {
            throw APIError.serverError(response.error ?? "Неверное имя или пароль")
        }

        authToken = data.token
        return data
    }

    func logout() {
        authToken = nil
    }

    // MARK: - Google OAuth

    func getGoogleAuthURL(mobile: Bool = true) async throws -> String {
        let endpoint = mobile ? "/auth/google/url?mobile=true" : "/auth/google/url"
        let response: APIResponse<GoogleAuthURLResponse> = try await get(endpoint: endpoint)
        guard let data = response.data else {
            throw APIError.serverError(response.error ?? "Failed to get Google auth URL")
        }
        return data.url
    }

    /// Get Google OAuth URL for connecting Google to an existing account (requires auth)
    func getGoogleConnectURL() async throws -> String {
        let response: APIResponse<GoogleAuthURLResponse> = try await get(endpoint: "/auth/google/connect/url")
        guard let data = response.data else {
            throw APIError.serverError(response.error ?? "Failed to get Google connect URL")
        }
        return data.url
    }

    func loginWithGoogle(code: String, name: String? = nil) async throws -> AuthResponse {
        var body: [String: Any] = ["code": code]
        if let name = name {
            body["name"] = name
        }

        let response: APIResponse<AuthResponse> = try await post(endpoint: "/auth/google/callback", body: body, authenticated: false)
        guard let data = response.data else {
            throw APIError.serverError(response.error ?? "Google login failed")
        }

        authToken = data.token
        return data
    }

    func deleteAccount() async throws {
        try await delete(endpoint: "/auth/account")
        authToken = nil
    }

    // MARK: - Apple Sign-In

    func signInWithApple(identityToken: String, name: String?) async throws -> AuthResponse {
        var body: [String: Any] = ["identity_token": identityToken]
        if let name = name {
            body["name"] = name
        }

        let response: APIResponse<AuthResponse> = try await post(endpoint: "/auth/apple/callback", body: body, authenticated: false)
        guard let data = response.data else {
            throw APIError.serverError(response.error ?? "Apple login failed")
        }

        authToken = data.token
        return data
    }

    // MARK: - Process (Voice/Text -> Action)

    func processAudio(audioURL: URL, userId: String) async throws -> ProcessResponse {
        let audioData = try Data(contentsOf: audioURL)

        var request = try makeRequest(endpoint: "/process", method: "POST")

        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()

        // Add user_id field
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"user_id\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(userId)\r\n".data(using: .utf8)!)

        // Add audio file
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"audio\"; filename=\"audio.m4a\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: audio/m4a\r\n\r\n".data(using: .utf8)!)
        body.append(audioData)
        body.append("\r\n".data(using: .utf8)!)

        body.append("--\(boundary)--\r\n".data(using: .utf8)!)

        request.httpBody = body

        let (data, httpResponse) = try await session.data(for: request)
        try validateResponse(httpResponse)

        let response = try decoder.decode(APIResponse<ProcessResponse>.self, from: data)
        guard let result = response.data else {
            throw APIError.serverError(response.error ?? "Processing failed")
        }

        return result
    }

    func processText(text: String, userId: String) async throws -> ProcessResponse {
        print("[API] processText: \"\(text)\" for user: \(userId)")

        let body: [String: Any] = ["user_id": userId, "text": text]
        let response: APIResponse<ProcessResponse> = try await post(endpoint: "/process/text", body: body)

        guard let data = response.data else {
            print("[API] processText ERROR: \(response.error ?? "unknown")")
            throw APIError.serverError(response.error ?? "Processing failed")
        }

        print("[API] processText RESPONSE:")
        print("  - intent: \(data.intent)")
        print("  - action_taken: \(data.actionTaken)")
        print("  - ai_response: \(data.aiResponse ?? "nil")")

        return data
    }

    // MARK: - Notes

    func getNotes(userId: String, type: String?) async throws -> [NoteResponse] {
        var query = "user_id=\(userId)"
        if let type = type {
            query += "&type=\(type)"
        }

        let response: APIResponse<[NoteResponse]> = try await get(endpoint: "/notes?\(query)")
        return response.data ?? []
    }

    func createNote(userId: String, title: String, subtitle: String?, type: String) async throws -> NoteResponse {
        var body: [String: Any] = [
            "user_id": userId,
            "title": title,
            "type": type
        ]
        if let subtitle = subtitle {
            body["subtitle"] = subtitle
        }

        let response: APIResponse<NoteResponse> = try await post(endpoint: "/notes", body: body)
        guard let data = response.data else {
            throw APIError.serverError(response.error ?? "Failed to create note")
        }
        return data
    }

    func updateNote(id: String, isCompleted: Bool) async throws -> NoteResponse {
        let body: [String: Any] = ["is_completed": isCompleted]
        let response: APIResponse<NoteResponse> = try await patch(endpoint: "/notes/\(id)", body: body)
        guard let data = response.data else {
            throw APIError.serverError(response.error ?? "Failed to update note")
        }
        return data
    }

    func updateNoteContent(id: String, title: String, subtitle: String?) async throws -> NoteResponse {
        var body: [String: Any] = ["title": title]
        if let subtitle = subtitle {
            body["subtitle"] = subtitle
        }
        let response: APIResponse<NoteResponse> = try await patch(endpoint: "/notes/\(id)", body: body)
        guard let data = response.data else {
            throw APIError.serverError(response.error ?? "Failed to update note")
        }
        return data
    }

    func deleteNote(id: String) async throws {
        try await delete(endpoint: "/notes/\(id)")
    }

    // MARK: - Note Items

    func addNoteItem(noteId: String, content: String) async throws -> NoteResponse {
        let body: [String: Any] = ["content": content]
        let response: APIResponse<NoteResponse> = try await post(endpoint: "/notes/\(noteId)/items", body: body)
        guard let data = response.data else {
            throw APIError.serverError(response.error ?? "Failed to add item")
        }
        return data
    }

    func toggleNoteItem(noteId: String, itemId: String) async throws -> NoteResponse {
        let response: APIResponse<NoteResponse> = try await patch(endpoint: "/notes/\(noteId)/items/\(itemId)/toggle", body: [:])
        guard let data = response.data else {
            throw APIError.serverError(response.error ?? "Failed to toggle item")
        }
        return data
    }

    func deleteNoteItem(noteId: String, itemId: String) async throws -> NoteResponse {
        // Custom delete that returns the updated note
        let request = try makeRequest(endpoint: "/notes/\(noteId)/items/\(itemId)", method: "DELETE")
        let (data, response) = try await session.data(for: request)
        try validateResponse(response)

        let apiResponse = try decoder.decode(APIResponse<NoteResponse>.self, from: data)
        guard let noteData = apiResponse.data else {
            throw APIError.serverError(apiResponse.error ?? "Failed to delete item")
        }
        return noteData
    }

    // MARK: - Expenses

    func getExpenses(userId: String, month: String?) async throws -> ExpenseSummaryResponse {
        var query = "user_id=\(userId)"
        if let month = month {
            query += "&month=\(month)"
        }

        let response: APIResponse<ExpenseSummaryResponse> = try await get(endpoint: "/expenses?\(query)")
        return response.data ?? ExpenseSummaryResponse(total: 0, currency: "KZT", transactions: [])
    }

    func createExpense(userId: String, title: String, amount: Int, category: String) async throws -> ExpenseResponse {
        let body: [String: Any] = [
            "user_id": userId,
            "title": title,
            "amount": amount,
            "category": category.lowercased()
        ]

        let response: APIResponse<ExpenseResponse> = try await post(endpoint: "/expenses", body: body)
        guard let data = response.data else {
            throw APIError.serverError(response.error ?? "Failed to create expense")
        }
        return data
    }

    func updateExpense(id: String, title: String?, amount: Int?, category: String?) async throws -> ExpenseResponse {
        var body: [String: Any] = [:]
        if let title = title {
            body["title"] = title
        }
        if let amount = amount {
            body["amount"] = amount
        }
        if let category = category {
            body["category"] = category
        }
        let response: APIResponse<ExpenseResponse> = try await patch(endpoint: "/expenses/\(id)", body: body)
        guard let data = response.data else {
            throw APIError.serverError(response.error ?? "Failed to update expense")
        }
        return data
    }

    func deleteExpense(id: String) async throws {
        try await delete(endpoint: "/expenses/\(id)")
    }

    // MARK: - Calendar Events

    func getCalendarEvents(userId: String, date: String?) async throws -> [CalendarEventResponse] {
        var query = "user_id=\(userId)"
        if let date = date {
            query += "&date=\(date)"
        }

        let response: APIResponse<[CalendarEventResponse]> = try await get(endpoint: "/calendar/events?\(query)")
        return response.data ?? []
    }

    func createCalendarEvent(userId: String, title: String, date: String, location: String?, participants: [String], syncGoogle: Bool = false) async throws -> CalendarEventResponse {
        var body: [String: Any] = [
            "user_id": userId,
            "title": title,
            "date": date,
            "participants": participants,
            "sync_google": syncGoogle
        ]
        if let location = location {
            body["location"] = location
        }

        let response: APIResponse<CalendarEventResponse> = try await post(endpoint: "/calendar/events", body: body)
        guard let data = response.data else {
            throw APIError.serverError(response.error ?? "Failed to create event")
        }
        return data
    }

    func updateCalendarEvent(id: String, title: String?, date: String?, location: String?, participants: [String]?) async throws -> CalendarEventResponse {
        var body: [String: Any] = [:]
        if let title = title {
            body["title"] = title
        }
        if let date = date {
            body["date"] = date
        }
        if let location = location {
            body["location"] = location
        }
        if let participants = participants {
            body["participants"] = participants
        }
        let response: APIResponse<CalendarEventResponse> = try await patch(endpoint: "/calendar/events/\(id)", body: body)
        guard let data = response.data else {
            throw APIError.serverError(response.error ?? "Failed to update event")
        }
        return data
    }

    func deleteCalendarEvent(id: String) async throws {
        try await delete(endpoint: "/calendar/events/\(id)")
    }

    // MARK: - Logs

    func getLogs(userId: String, period: String?, limit: Int) async throws -> [LogEntryResponse] {
        var endpoint = "/logs?user_id=\(userId)&limit=\(limit)"
        if let period = period {
            endpoint += "&period=\(period)"
        }
        let response: APIResponse<[LogEntryResponse]> = try await get(endpoint: endpoint)
        return response.data ?? []
    }

    // MARK: - Private HTTP Methods

    private func makeRequest(endpoint: String, method: String) throws -> URLRequest {
        guard let url = URL(string: APIConfiguration.baseURL + endpoint) else {
            throw APIError.invalidResponse
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let token = authToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        return request
    }

    private func get<T: Decodable>(endpoint: String) async throws -> T {
        let request = try makeRequest(endpoint: endpoint, method: "GET")
        let (data, response) = try await session.data(for: request)
        try validateResponse(response)

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            print("Decoding error: \(error)")
            throw APIError.decodingError
        }
    }

    private func post<T: Decodable>(endpoint: String, body: [String: Any], authenticated: Bool = true) async throws -> T {
        var request = try makeRequest(endpoint: endpoint, method: "POST")

        if !authenticated {
            request.setValue(nil, forHTTPHeaderField: "Authorization")
        }

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await session.data(for: request)

        // Try to extract error message from response body before validation
        if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
            // Try to decode error response
            if let errorResponse = try? JSONDecoder().decode(APIResponse<EmptyResponse>.self, from: data),
               let errorMessage = errorResponse.error {
                throw APIError.serverError(errorMessage)
            }
            try validateResponse(response)
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            print("Decoding error: \(error)")
            print("Response: \(String(data: data, encoding: .utf8) ?? "nil")")
            throw APIError.decodingError
        }
    }

    // Empty response for error parsing
    private struct EmptyResponse: Decodable {}

    private func patch<T: Decodable>(endpoint: String, body: [String: Any]) async throws -> T {
        var request = try makeRequest(endpoint: endpoint, method: "PATCH")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await session.data(for: request)
        try validateResponse(response)

        return try decoder.decode(T.self, from: data)
    }

    private func delete(endpoint: String) async throws {
        let request = try makeRequest(endpoint: endpoint, method: "DELETE")
        let (_, response) = try await session.data(for: request)
        try validateResponse(response)
    }

    private func validateResponse(_ response: URLResponse) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200...299:
            return
        case 401:
            throw APIError.unauthorized
        case 429:
            throw APIError.rateLimitExceeded
        case 400...499:
            throw APIError.invalidResponse
        case 500...599:
            throw APIError.serverError("Ошибка сервера. Напишите нам: Telegram @iddlemiddle")
        default:
            throw APIError.networkError
        }
    }
}

// MARK: - API Configuration

enum APIConfiguration {
    // Change this to your backend URL
    // Local development (simulator): http://localhost:3000/api/v1
    // Local development (physical device): use Mac's IP
    // Production: https://your-api-gateway-url/api/v1
    static let baseURL = "https://glp1e4va16.execute-api.eu-central-1.amazonaws.com/api/v1"

    static var timeout: TimeInterval {
        return 30.0
    }
}
