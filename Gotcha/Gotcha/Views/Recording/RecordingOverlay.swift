//
//  RecordingOverlay.swift
//  Gotcha
//

import SwiftUI

struct RecordingOverlay: View {
    @Binding var isPresented: Bool
    @StateObject private var viewModel = RecordingViewModel()

    @State private var overlayOpacity: Double = 0
    @State private var timerProgress: CGFloat = 0
    @State private var buttonColor: Color = .cardBackground
    @State private var showTimer: Bool = true
    @State private var isDismissing: Bool = false
    @State private var gotchaScale: CGFloat = 0.5

    // Warm beige white color
    private let warmWhite = Color(red: 0.98, green: 0.95, blue: 0.90)

    var body: some View {
        ZStack {
            // Background with blur - covers everything except button
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea()
                .opacity(overlayOpacity)

            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .opacity(overlayOpacity)

            // Content matching HomeView structure exactly
            VStack(spacing: 0) {
                // Navigation bar space
                HStack {
                    Color.clear.frame(width: 32, height: 32)
                    Spacer()
                    Text("GOTCHA")
                        .font(.system(size: 13, weight: .semibold))
                        .tracking(3)
                        .foregroundColor(.clear) // Invisible, just for spacing
                    Spacer()
                    Color.clear.frame(width: 24, height: 24)
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.vertical, AppSpacing.md)

                // ScrollView content area
                VStack(spacing: AppSpacing.xl) {
                    // Status text (same position as greeting)
                    VStack(alignment: .leading, spacing: AppSpacing.xs) {
                        Text(" ")
                            .font(.system(size: 11, weight: .medium))
                            .opacity(0) // Invisible spacer

                        if viewModel.state == .completing {
                            // Animated "Gotcha!" text
                            Text("Gotcha!")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.appAccent)
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: .infinity)
                                .scaleEffect(gotchaScale)
                                .onAppear {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                                        gotchaScale = 1.0
                                    }
                                }
                        } else {
                            Text(statusText)
                                .font(.system(size: 24, weight: .medium))
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: .infinity)
                                .opacity(isDismissing ? 0 : 1)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, AppSpacing.lg)
                    .padding(.top, AppSpacing.xl + 22) // Lower to match HomeView button position

                    // Record button with timer - same position as HomeView
                    Button {
                        stopRecording()
                    } label: {
                        ZStack {
                            // Timer ring (clockwise from top) - use opacity to hide without layout change
                            Circle()
                                .trim(from: 0, to: timerProgress)
                                .stroke(Color.appAccent, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                                .frame(width: 200, height: 200)
                                .rotationEffect(.degrees(-90))
                                .opacity(showTimer ? 1 : 0)

                            // Accent outline circle
                            Circle()
                                .stroke(Color.appAccent.opacity(0.4), lineWidth: 1.5)
                                .frame(width: 186, height: 186)

                            // Main button - warm white
                            Circle()
                                .fill(buttonColor)
                                .frame(width: 180, height: 180)
                                .overlay(
                                    Circle()
                                        .stroke(Color.appAccent.opacity(0.2), lineWidth: 1)
                                )
                                .shadow(color: Color.black.opacity(0.15), radius: 20, y: 8)

                            // Stop icon or checkmark
                            if viewModel.state == .completing {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 40, weight: .bold))
                                    .foregroundColor(.appAccent)
                            } else {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(Color.appAccent)
                                    .frame(width: 50, height: 50)
                            }
                        }
                    }
                    .disabled(viewModel.state == .processing)
                    .padding(.vertical, AppSpacing.xxl)

                    // Waveform
                    WaveformView(audioLevel: viewModel.audioLevel, isRecording: true)
                        .frame(height: 60)
                        .padding(.horizontal, 40)
                }

                Spacer()

                // Cancel button
                Button {
                    dismiss()
                } label: {
                    Text("ОТМЕНИТЬ")
                        .font(.system(size: 13, weight: .semibold))
                        .tracking(2)
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(
                            Capsule()
                                .stroke(Color.white.opacity(0.3), lineWidth: 1)
                        )
                }
                .disabled(viewModel.state == .processing)

                Spacer()
                    .frame(height: 100)
            }
            .opacity(overlayOpacity)
        }
        .onAppear {
            // Animate in
            withAnimation(.easeOut(duration: 0.3)) {
                overlayOpacity = 1
                buttonColor = warmWhite
            }
            startRecording()
        }
        .onDisappear {
            // Don't cancel if completing - background request is in flight
            if viewModel.state != .completing {
                viewModel.cancelRecording()
            }
        }
    }

    private var statusText: String {
        switch viewModel.state {
        case .idle, .recording:
            if !viewModel.liveTranscript.isEmpty {
                return viewModel.liveTranscript
            }
            return "Слушаю..."
        case .processing:
            return "Обрабатываю..."
        case .completing:
            return "Gotcha!"
        case .success(let text):
            return text
        case .error(let message):
            return message
        }
    }

    private func startRecording() {
        withAnimation(.linear(duration: 60)) {
            timerProgress = 1
        }
        Task {
            await viewModel.startRecording()
        }
    }

    private func stopRecording() {
        showTimer = false
        Task {
            await viewModel.stopRecording()
            // State is now .completing - show "Gotcha!" briefly then dismiss
            try? await Task.sleep(nanoseconds: 600_000_000) // 0.6 sec for "Gotcha!" display
            dismiss()
        }
    }

    private func dismiss() {
        isDismissing = true
        showTimer = false
        // Only cancel if not completing (backend request is in flight)
        if viewModel.state != .completing {
            viewModel.cancelRecording()
        }
        withAnimation(.easeIn(duration: 0.25)) {
            overlayOpacity = 0
            buttonColor = .cardBackground
            gotchaScale = 0.5
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            isPresented = false
        }
    }
}

#Preview {
    RecordingOverlay(isPresented: .constant(true))
}
