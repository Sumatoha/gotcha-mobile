//
//  WaveformView.swift
//  Gotcha
//

import SwiftUI

// MARK: - Waveform View

struct WaveformView: View {
    let audioLevel: Float
    let isRecording: Bool

    private let barCount = 20
    private let minBarHeight: CGFloat = 4
    private let maxBarHeight: CGFloat = 40
    private let barWidth: CGFloat = 3
    private let barSpacing: CGFloat = 4

    @State private var animatedLevels: [CGFloat] = []

    var body: some View {
        HStack(spacing: barSpacing) {
            ForEach(0..<barCount, id: \.self) { index in
                WaveformBar(
                    height: barHeight(for: index),
                    isRecording: isRecording
                )
            }
        }
        .onAppear {
            animatedLevels = Array(repeating: minBarHeight, count: barCount)
        }
        .onChange(of: audioLevel) { _, newValue in
            updateLevels(with: newValue)
        }
    }

    // MARK: - Bar Height

    private func barHeight(for index: Int) -> CGFloat {
        guard index < animatedLevels.count else { return minBarHeight }

        if !isRecording {
            return minBarHeight
        }

        return animatedLevels[index]
    }

    // MARK: - Update Levels

    private func updateLevels(with level: Float) {
        let normalizedLevel = CGFloat(level)

        // Shift levels to the left
        var newLevels = animatedLevels
        for i in 0..<(barCount - 1) {
            newLevels[i] = animatedLevels[i + 1]
        }

        // Add new level with some randomization
        let centerIndex = barCount / 2
        for i in 0..<barCount {
            let distance = abs(i - centerIndex)
            let falloff = 1.0 - (CGFloat(distance) / CGFloat(centerIndex)) * 0.5
            let randomFactor = CGFloat.random(in: 0.7...1.3)
            let height = minBarHeight + (maxBarHeight - minBarHeight) * normalizedLevel * falloff * randomFactor
            newLevels[i] = max(minBarHeight, min(maxBarHeight, height))
        }

        withAnimation(.easeOut(duration: 0.05)) {
            animatedLevels = newLevels
        }
    }
}

// MARK: - Waveform Bar

struct WaveformBar: View {
    let height: CGFloat
    let isRecording: Bool

    var body: some View {
        RoundedRectangle(cornerRadius: 2, style: .continuous)
            .fill(Color.appAccent)
            .frame(width: 3, height: height)
            .animation(.spring(response: 0.15, dampingFraction: 0.6), value: height)
    }
}

// MARK: - Static Waveform (for idle state)

struct StaticWaveform: View {
    private let barCount = 20
    private let barWidth: CGFloat = 3
    private let barSpacing: CGFloat = 4

    var body: some View {
        HStack(spacing: barSpacing) {
            ForEach(0..<barCount, id: \.self) { index in
                let height = staticBarHeight(for: index)
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(Color.appAccent.opacity(0.3))
                    .frame(width: barWidth, height: height)
            }
        }
    }

    private func staticBarHeight(for index: Int) -> CGFloat {
        // Create a wave-like pattern
        let centerIndex = barCount / 2
        let distance = abs(index - centerIndex)
        let maxHeight: CGFloat = 30
        let minHeight: CGFloat = 8

        // Cosine wave pattern
        let normalizedDistance = CGFloat(distance) / CGFloat(centerIndex)
        let waveValue = cos(normalizedDistance * .pi * 0.5)
        return minHeight + (maxHeight - minHeight) * waveValue
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()

        VStack(spacing: 40) {
            Text("Recording")
                .foregroundColor(.white)
            WaveformView(audioLevel: 0.5, isRecording: true)
                .frame(height: 60)

            Text("Idle")
                .foregroundColor(.white)
            StaticWaveform()
                .frame(height: 60)
        }
        .padding()
    }
}
