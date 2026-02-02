//
//  AIResponsePopup.swift
//  Gotcha
//

import SwiftUI

struct AIResponsePopup: View {
    let response: String
    let onDismiss: () -> Void

    @State private var offset: CGFloat = 1000
    @State private var opacity: Double = 0

    var body: some View {
        ZStack {
            // Dimmed background
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .opacity(opacity)
                .onTapGesture {
                    dismiss()
                }

            // Response card
            VStack(spacing: 0) {
                Spacer()

                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    // Header
                    HStack {
                        Image(systemName: "sparkles")
                            .font(.system(size: 20))
                            .foregroundColor(.appAccent)

                        Text("Gotcha!")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.textPrimary)

                        Spacer()

                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.textSecondary)
                                .frame(width: 32, height: 32)
                                .background(Color.cardBackground)
                                .clipShape(Circle())
                        }
                    }

                    // Divider
                    Rectangle()
                        .fill(Color.cardBorder)
                        .frame(height: 1)

                    // Response text (with markdown support)
                    ScrollView(showsIndicators: false) {
                        MarkdownText(response, font: AppTypography.body(), color: .textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(maxHeight: 300)
                }
                .padding(AppSpacing.lg)
                .background(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(Color.appBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Color.cardBorder, lineWidth: 1)
                )
                .padding(.horizontal, AppSpacing.lg)
                .padding(.bottom, 40)
                .offset(y: offset)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                offset = 0
                opacity = 1
            }
        }
    }

    private func dismiss() {
        HapticService.lightImpact()
        withAnimation(.easeOut(duration: 0.2)) {
            offset = 1000
            opacity = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            onDismiss()
        }
    }
}

#Preview {
    AIResponsePopup(
        response: "Россия — самая большая страна в мире по площади территории. Её площадь составляет около 17,1 миллиона квадратных километров, что делает её почти вдвое больше, чем вторая по величине страна — Канада.",
        onDismiss: {}
    )
}
