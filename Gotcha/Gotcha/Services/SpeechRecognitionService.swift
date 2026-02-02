//
//  SpeechRecognitionService.swift
//  Gotcha
//
//  On-device speech recognition using Apple's SFSpeechRecognizer
//  This is much faster than sending audio to Whisper API
//

import AVFoundation
import Speech

enum SpeechRecognitionError: LocalizedError {
    case notAuthorized
    case notAvailable
    case recognitionFailed
    case noResult

    var errorDescription: String? {
        switch self {
        case .notAuthorized:
            return "Распознавание речи не разрешено"
        case .notAvailable:
            return "Распознавание речи недоступно"
        case .recognitionFailed:
            return "Ошибка распознавания"
        case .noResult:
            return "Не удалось распознать речь"
        }
    }
}

final class SpeechRecognitionService: NSObject, @unchecked Sendable {
    // MARK: - Singleton

    static let shared = SpeechRecognitionService()

    // MARK: - Properties

    private let speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()

    private var resultHandler: ((String) -> Void)?
    private var errorHandler: ((Error) -> Void)?
    private var audioLevelHandler: ((Float) -> Void)?

    // Latest recognized text (updates in real-time)
    private(set) var currentTranscript: String = ""

    // Current audio level (0.0 - 1.0)
    private(set) var currentAudioLevel: Float = 0

    // MARK: - Init

    private override init() {
        // Initialize with Russian locale
        self.speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "ru-RU"))
        super.init()
        speechRecognizer?.delegate = self
    }

    // MARK: - Authorization

    func requestAuthorization() async -> Bool {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
    }

    var isAvailable: Bool {
        speechRecognizer?.isAvailable ?? false
    }

    // MARK: - Recognition

    /// Start real-time speech recognition
    func startRecognition(
        onResult: @escaping (String) -> Void,
        onError: @escaping (Error) -> Void,
        onAudioLevel: ((Float) -> Void)? = nil
    ) throws {
        // Cancel any ongoing recognition
        stopRecognition()

        guard let speechRecognizer = speechRecognizer, speechRecognizer.isAvailable else {
            throw SpeechRecognitionError.notAvailable
        }

        self.resultHandler = onResult
        self.errorHandler = onError
        self.audioLevelHandler = onAudioLevel
        self.currentTranscript = ""
        self.currentAudioLevel = 0

        // Configure audio session
        #if os(iOS)
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        #endif

        // Create recognition request
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()

        guard let recognitionRequest = recognitionRequest else {
            throw SpeechRecognitionError.recognitionFailed
        }

        // Configure for real-time results
        recognitionRequest.shouldReportPartialResults = true

        // Use on-device recognition if available (iOS 13+)
        if #available(iOS 13, *) {
            recognitionRequest.requiresOnDeviceRecognition = false // Set to true for offline-only
        }

        // Get audio input
        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)

        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            self?.recognitionRequest?.append(buffer)

            // Calculate audio level from buffer
            guard let channelData = buffer.floatChannelData?[0] else { return }
            let frameLength = Int(buffer.frameLength)

            var sum: Float = 0
            for i in 0..<frameLength {
                sum += channelData[i] * channelData[i]
            }

            let rms = sqrt(sum / Float(frameLength))
            let avgPower = 20 * log10(max(rms, 0.000001))

            // Normalize to 0-1 range (assuming -60dB to 0dB range)
            let normalizedLevel = max(0, min(1, (avgPower + 50) / 50))

            self?.currentAudioLevel = normalizedLevel
            self?.audioLevelHandler?(normalizedLevel)
        }

        // Start audio engine
        audioEngine.prepare()
        try audioEngine.start()

        // Start recognition task
        recognitionTask = speechRecognizer.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            guard let self = self else { return }

            if let result = result {
                self.currentTranscript = result.bestTranscription.formattedString
                self.resultHandler?(self.currentTranscript)
            }

            if let error = error {
                // Error 1101 means recognition timed out (usually ~60 sec limit)
                // Don't stop - user can still tap stop button to send what was recognized
                let nsError = error as NSError
                if nsError.domain == "kAFAssistantErrorDomain" && nsError.code == 1101 {
                    print("[SpeechRecognition] Recognition timed out, transcript preserved: \(self.currentTranscript.prefix(50))...")
                    // Don't call stopRecognition() - let user complete manually
                    // Just stop accepting new audio but keep transcript
                    self.recognitionRequest?.endAudio()
                } else {
                    self.errorHandler?(error)
                }
            }
        }
    }

    /// Stop recognition and return final transcript
    func stopRecognition() -> String {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)

        recognitionRequest?.endAudio()
        recognitionRequest = nil

        recognitionTask?.cancel()
        recognitionTask = nil

        resultHandler = nil
        errorHandler = nil
        audioLevelHandler = nil
        currentAudioLevel = 0

        #if os(iOS)
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        #endif

        return currentTranscript
    }

    /// Transcribe an audio file (fallback method, similar to Whisper flow)
    func transcribeFile(url: URL) async throws -> String {
        guard let speechRecognizer = speechRecognizer, speechRecognizer.isAvailable else {
            throw SpeechRecognitionError.notAvailable
        }

        let request = SFSpeechURLRecognitionRequest(url: url)

        if #available(iOS 13, *) {
            request.requiresOnDeviceRecognition = false
        }

        return try await withCheckedThrowingContinuation { continuation in
            speechRecognizer.recognitionTask(with: request) { result, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }

                if let result = result, result.isFinal {
                    continuation.resume(returning: result.bestTranscription.formattedString)
                }
            }
        }
    }
}

// MARK: - SFSpeechRecognizerDelegate

extension SpeechRecognitionService: SFSpeechRecognizerDelegate {
    func speechRecognizer(_ speechRecognizer: SFSpeechRecognizer, availabilityDidChange available: Bool) {
        if !available {
            stopRecognition()
        }
    }
}
