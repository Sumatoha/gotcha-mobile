//
//  AudioService.swift
//  Gotcha
//

import AVFoundation
import Combine
import Foundation

// MARK: - Audio Service Protocol

protocol AudioServiceProtocol {
    var isRecording: Bool { get }
    var audioLevel: AnyPublisher<Float, Never> { get }

    func startRecording() throws
    func stopRecording() -> URL?
    func requestPermission() async -> Bool
}

// MARK: - Audio Service Errors

enum AudioServiceError: LocalizedError {
    case permissionDenied
    case recordingFailed
    case noRecordingFound
    case notSupported

    var errorDescription: String? {
        switch self {
        case .permissionDenied:
            return "Микрофон недоступен. Пожалуйста, разрешите доступ в настройках."
        case .recordingFailed:
            return "Не удалось начать запись."
        case .noRecordingFound:
            return "Запись не найдена."
        case .notSupported:
            return "Запись не поддерживается на этой платформе."
        }
    }
}

// MARK: - Audio Service Implementation

final class AudioService: NSObject, AudioServiceProtocol, ObservableObject {
    // MARK: - Properties

    @Published private(set) var isRecording = false

    private var audioRecorder: AVAudioRecorder?
    private var recordingURL: URL?
    private var levelTimer: Timer?
    private var recordingStartTime: Date?

    private let audioLevelSubject = PassthroughSubject<Float, Never>()
    var audioLevel: AnyPublisher<Float, Never> {
        audioLevelSubject.eraseToAnyPublisher()
    }

    // MARK: - Singleton

    static let shared = AudioService()

    private override init() {
        super.init()
        setupAudioSession()
    }

    // MARK: - Setup

    private func setupAudioSession() {
        #if os(iOS)
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try session.setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
        #endif
    }

    // MARK: - Permission

    func requestPermission() async -> Bool {
        #if os(iOS)
        return await withCheckedContinuation { continuation in
            AVAudioApplication.requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
        #else
        // On macOS, check system permissions differently
        return AVCaptureDevice.authorizationStatus(for: .audio) == .authorized
        #endif
    }

    // MARK: - Recording

    func startRecording() throws {
        guard !isRecording else { return }

        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let audioFilename = documentsPath.appendingPathComponent("recording_\(Date().timeIntervalSince1970).m4a")
        recordingURL = audioFilename

        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        do {
            audioRecorder = try AVAudioRecorder(url: audioFilename, settings: settings)
            audioRecorder?.delegate = self
            audioRecorder?.isMeteringEnabled = true
            audioRecorder?.record()

            isRecording = true
            recordingStartTime = Date()
            startLevelMonitoring()
        } catch {
            throw AudioServiceError.recordingFailed
        }
    }

    func stopRecording() -> URL? {
        guard isRecording else { return nil }

        // Ensure minimum recording duration (0.5 seconds) for valid AAC encoding
        if let startTime = recordingStartTime {
            let elapsed = Date().timeIntervalSince(startTime)
            if elapsed < 0.5 {
                // Wait for minimum duration
                Thread.sleep(forTimeInterval: 0.5 - elapsed)
            }
        }

        stopLevelMonitoring()
        audioRecorder?.stop()
        isRecording = false
        recordingStartTime = nil

        return recordingURL
    }

    // MARK: - Level Monitoring

    private func startLevelMonitoring() {
        levelTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            guard let self, let recorder = self.audioRecorder else { return }
            recorder.updateMeters()

            let level = recorder.averagePower(forChannel: 0)
            // Normalize from -160...0 to 0...1
            let normalizedLevel = max(0, (level + 50) / 50)
            self.audioLevelSubject.send(normalizedLevel)
        }
    }

    private func stopLevelMonitoring() {
        levelTimer?.invalidate()
        levelTimer = nil
    }
}

// MARK: - AVAudioRecorderDelegate

extension AudioService: AVAudioRecorderDelegate {
    func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        if !flag {
            print("Recording finished unsuccessfully")
        }
    }

    func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        if let error = error {
            print("Recording encode error: \(error)")
        }
    }
}
