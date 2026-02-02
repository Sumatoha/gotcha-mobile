//
//  TopFadeOverlay.swift
//  Gotcha
//

import SwiftUI

// MARK: - Top Fade Overlay

struct TopFadeOverlay: View {
    var height: CGFloat = 20

    var body: some View {
        VStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.appBackground,
                    Color.appBackground.opacity(0)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: height)

            Spacer()
        }
        .allowsHitTesting(false)
    }
}

// MARK: - View Extension

extension View {
    func topFadeEffect(height: CGFloat = 40) -> some View {
        self.overlay(TopFadeOverlay(height: height))
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()

        ScrollView {
            VStack(spacing: 16) {
                ForEach(0..<20) { i in
                    Text("Item \(i)")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.cardBackground)
                        .cornerRadius(12)
                }
            }
            .padding()
        }
        .topFadeEffect()
    }
}
