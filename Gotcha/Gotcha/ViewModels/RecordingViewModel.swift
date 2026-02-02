//
//  RecordingViewModel.swift
//  Gotcha
//

import Combine
import Foundation

// MARK: - Recording State

enum RecordingState: Equatable {
    case idle
    case recording
    case processing
    case completing  // Brief "Gotcha!" state before dismiss
    case success(String)
    case error(String)
}

// MARK: - Recording View Model

@MainActor
final class RecordingViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published var state: RecordingState = .idle
    @Published var audioLevel: Float = 0
    @Published var transcript: String = ""
    @Published var actionTaken: String = ""
    @Published var aiResponse: String = ""

    // Real-time transcript while recording (показываем пользователю)
    @Published var liveTranscript: String = ""

    // MARK: - Services

    private let audioService: AudioService
    private let apiService: APIService
    private let speechService: SpeechRecognitionService

    // MARK: - Settings

    /// Set to true to use Whisper API instead of on-device recognition
    /// Можно переключить обратно на Whisper если нужно
    private let useWhisperAPI = false

    // MARK: - Cancellables

    private var cancellables = Set<AnyCancellable>()

    // MARK: - Init

    init(
        audioService: AudioService = .shared,
        apiService: APIService = .shared,
        speechService: SpeechRecognitionService = .shared
    ) {
        self.audioService = audioService
        self.apiService = apiService
        self.speechService = speechService

        setupAudioLevelObserver()
    }

    // MARK: - Setup

    private func setupAudioLevelObserver() {
        audioService.audioLevel
            .receive(on: DispatchQueue.main)
            .sink { [weak self] level in
                self?.audioLevel = level
            }
            .store(in: &cancellables)
    }

    // MARK: - Public Methods

    func startRecording() async {
        // Request microphone permission
        let hasMicPermission = await audioService.requestPermission()
        guard hasMicPermission else {
            state = .error("Микрофон недоступен")
            HapticService.error()
            return
        }

        // Request speech recognition permission (for on-device recognition)
        if !useWhisperAPI {
            let hasSpeechPermission = await speechService.requestAuthorization()
            guard hasSpeechPermission else {
                state = .error("Распознавание речи не разрешено")
                HapticService.error()
                return
            }
        }

        do {
            liveTranscript = ""

            if useWhisperAPI {
                // Old way: just record audio, will send to Whisper later
                try audioService.startRecording()
            } else {
                // New way: start on-device speech recognition
                try speechService.startRecognition(
                    onResult: { [weak self] text in
                        Task { @MainActor in
                            self?.liveTranscript = text
                        }
                    },
                    onError: { [weak self] error in
                        Task { @MainActor in
                            print("[SpeechRecognition] Error: \(error)")
                            // Don't show error to user, just log it
                        }
                    },
                    onAudioLevel: { [weak self] level in
                        Task { @MainActor in
                            self?.audioLevel = level
                        }
                    }
                )
            }

            state = .recording
            HapticService.mediumImpact()
        } catch {
            state = .error(error.localizedDescription)
            HapticService.error()
        }
    }

    func stopRecording() async {
        state = .processing
        audioLevel = 0
        HapticService.lightImpact()

        guard let userId = AuthViewModel.shared.currentUser?.id else {
            state = .error("Пользователь не авторизован")
            HapticService.error()
            return
        }

        // Get recognized text first (synchronous)
        let recognizedText: String
        var audioURL: URL?

        if useWhisperAPI {
            audioURL = audioService.stopRecording()
            guard audioURL != nil else {
                state = .error("Запись не найдена")
                HapticService.error()
                return
            }
            recognizedText = liveTranscript // Use live transcript for display
        } else {
            recognizedText = speechService.stopRecognition()
            print("[Recording] Recognized text: \"\(recognizedText)\"")

            guard !recognizedText.isEmpty else {
                print("[Recording] ERROR: Empty transcript")
                state = .error("Не удалось распознать речь")
                HapticService.error()
                return
            }
        }

        // Save transcript for display
        transcript = recognizedText

        // Brief processing delay for visual feedback
        try? await Task.sleep(nanoseconds: 800_000_000) // 0.8 sec

        // Transition to completing state (shows "Gotcha!")
        state = .completing
        HapticService.success()

        // Fire-and-forget: process in background
        // Capture all needed values before Task to avoid actor isolation issues
        let service = self.apiService
        let whisper = self.useWhisperAPI
        let text = recognizedText
        let user = userId
        let audio = audioURL

        Task {
            do {
                let response: ProcessResponse

                if whisper, let url = audio {
                    response = try await service.processAudio(audioURL: url, userId: user)
                    try? FileManager.default.removeItem(at: url)
                } else {
                    print("[Recording] Sending to backend...")
                    response = try await service.processText(text: text, userId: user)
                    print("[Recording] Backend response received: action=\(response.actionTaken)")
                }

                // Notify views to refresh - call directly without self dependency
                // because ViewModel might be deallocated when overlay closes
                await MainActor.run {
                    Self.postDataChangeNotification(action: response.actionTaken, aiResponse: response.aiResponse, createdItem: response.createdItem)
                }
            } catch {
                print("[Recording] Background processing error: \(error)")
                // Post error notification for UI to show
                await MainActor.run {
                    let errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
                    NotificationCenter.default.post(
                        name: .apiErrorReceived,
                        object: nil,
                        userInfo: ["error": errorMessage]
                    )
                }
            }
        }
    }

    // MARK: - Static Notification Helper

    private static func postDataChangeNotification(action: String, aiResponse: String?, createdItem: AnyCodable? = nil) {
        let actionLower = action.lowercased()

        if actionLower.contains("expense") || actionLower.contains("расход") {
            NotificationCenter.default.post(name: .expensesDidChange, object: nil)
        } else if actionLower.contains("note") || actionLower.contains("заметк") || actionLower.contains("идея") || actionLower.contains("список") {
            NotificationCenter.default.post(name: .notesDidChange, object: nil)
        } else if actionLower.contains("event") || actionLower.contains("calendar") || actionLower.contains("событ") || actionLower.contains("встреч") {
            NotificationCenter.default.post(name: .calendarDidChange, object: nil)

            // Sync to iOS Calendar if enabled
            if actionLower.contains("created") || actionLower.contains("создан") {
                syncToiOSCalendar(createdItem: createdItem)
            }
        }

        // Post AI response if available (for questions)
        if let response = aiResponse, !response.isEmpty {
            NotificationCenter.default.post(
                name: .aiResponseReceived,
                object: nil,
                userInfo: ["response": response]
            )
            print("[Recording] Posted AI response notification")
        }

        // Always notify general data change
        NotificationCenter.default.post(name: .dataDidChange, object: nil)
        print("[Recording] Posted data change notifications for action: \(action)")
    }

    private static func syncToiOSCalendar(createdItem: AnyCodable?) {
        guard SettingsManager.shared.iosCalendarSyncEnabled else { return }
        guard let item = createdItem?.value as? [String: Any] else { return }

        // Parse calendar event from response
        guard let id = item["id"] as? String,
              let title = item["title"] as? String,
              let dateString = item["date"] as? String else {
            print("[iOS Calendar] Failed to parse event from response")
            return
        }

        // Parse date
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        var date = formatter.date(from: dateString)
        if date == nil {
            formatter.formatOptions = [.withInternetDateTime]
            date = formatter.date(from: dateString)
        }

        guard let eventDate = date else {
            print("[iOS Calendar] Failed to parse date: \(dateString)")
            return
        }

        let duration = item["duration"] as? Int
        let location = item["location"] as? String
        let participants = item["participants"] as? [String] ?? []

        let event = CalendarEvent(
            id: id,
            title: title,
            date: eventDate,
            duration: duration,
            location: location,
            participants: participants
        )

        print("[iOS Calendar] Syncing event: \(title)")
        EventKitService.shared.syncEventAsync(event)
    }

    func cancelRecording() {
        if useWhisperAPI {
            _ = audioService.stopRecording()
        } else {
            _ = speechService.stopRecognition()
        }
        state = .idle
        transcript = ""
        liveTranscript = ""
        actionTaken = ""
        aiResponse = ""
        audioLevel = 0
        HapticService.lightImpact()
    }

    func reset() {
        state = .idle
        transcript = ""
        liveTranscript = ""
        actionTaken = ""
        aiResponse = ""
        audioLevel = 0
    }

}
