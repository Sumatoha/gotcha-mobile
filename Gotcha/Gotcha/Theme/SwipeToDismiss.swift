//
//  SwipeToDismiss.swift
//  Gotcha
//

import SwiftUI

// MARK: - Swipe to Dismiss Modifier

struct SwipeToDismissModifier: ViewModifier {
    @Environment(\.dismiss) private var dismiss
    @State private var offset: CGFloat = 0
    @State private var isDragging = false

    private let threshold: CGFloat = 100
    private let maxOffset: CGFloat = 300

    func body(content: Content) -> some View {
        content
            .offset(y: max(0, offset))
            .animation(.interactiveSpring(response: 0.3, dampingFraction: 0.8), value: offset)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        // Only allow downward swipe
                        if value.translation.height > 0 {
                            isDragging = true
                            // Apply resistance as user drags further
                            let resistance: CGFloat = 0.6
                            offset = min(value.translation.height * resistance, maxOffset)
                        }
                    }
                    .onEnded { value in
                        isDragging = false
                        if offset > threshold || value.predictedEndTranslation.height > threshold * 2 {
                            // Dismiss
                            HapticService.lightImpact()
                            dismiss()
                        } else {
                            // Snap back
                            offset = 0
                        }
                    }
            )
            .overlay(alignment: .top) {
                // Drag indicator
                dragIndicator
                    .opacity(isDragging ? 1 : 0.6)
            }
    }

    private var dragIndicator: some View {
        RoundedRectangle(cornerRadius: 2.5)
            .fill(Color.textSecondary.opacity(0.4))
            .frame(width: 36, height: 5)
            .padding(.top, 8)
    }
}

extension View {
    func swipeToDismiss() -> some View {
        modifier(SwipeToDismissModifier())
    }
}
