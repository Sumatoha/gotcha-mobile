//
//  SwipeToDelete.swift
//  Gotcha
//

import SwiftUI

struct SwipeToDelete<Content: View>: View {
    let content: Content
    let onDelete: () -> Void

    @State private var offset: CGFloat = 0
    @State private var contentHeight: CGFloat = 0
    @State private var isSwipeActive: Bool = false

    private let deleteButtonWidth: CGFloat = 80
    private let threshold: CGFloat = -60

    init(@ViewBuilder content: () -> Content, onDelete: @escaping () -> Void) {
        self.content = content()
        self.onDelete = onDelete
    }

    var body: some View {
        ZStack(alignment: .trailing) {
            // Delete background - stretches with swipe
            GeometryReader { geo in
                HStack(spacing: 0) {
                    Spacer()

                    ZStack(alignment: .trailing) {
                        // Red background that stretches
                        Color.red
                            .frame(width: max(0, -offset))
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                        // Trash icon stays at fixed position from right edge
                        Image(systemName: "trash.fill")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                            .frame(width: deleteButtonWidth)
                            .offset(x: offset < -deleteButtonWidth ? 0 : deleteButtonWidth + offset)
                    }
                }
            }
            .frame(height: contentHeight)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .onTapGesture {
                if offset == -deleteButtonWidth {
                    deleteWithAnimation()
                }
            }

            // Main content
            content
                .background(
                    GeometryReader { geo in
                        Color.clear.onAppear {
                            contentHeight = geo.size.height
                        }
                    }
                )
                .offset(x: offset)
                .simultaneousGesture(
                    DragGesture(minimumDistance: 30, coordinateSpace: .local)
                        .onChanged { value in
                            let horizontal = abs(value.translation.width)
                            let vertical = abs(value.translation.height)

                            // Only activate swipe if gesture is predominantly horizontal (at least 2x more horizontal than vertical)
                            if !isSwipeActive {
                                if horizontal > 30 && horizontal > vertical * 2.5 {
                                    isSwipeActive = true
                                } else if vertical > horizontal * 0.5 {
                                    // Likely vertical scroll - don't activate
                                    return
                                }
                            }

                            guard isSwipeActive else { return }

                            let translation = value.translation.width
                            if translation < 0 {
                                // Add resistance when pulling past the button
                                if translation < -deleteButtonWidth {
                                    let extra = translation + deleteButtonWidth
                                    offset = -deleteButtonWidth + extra * 0.3
                                } else {
                                    offset = translation
                                }
                            }
                        }
                        .onEnded { value in
                            defer { isSwipeActive = false }

                            guard isSwipeActive else {
                                // Reset if swipe wasn't active
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    offset = 0
                                }
                                return
                            }

                            let translation = value.translation.width
                            let velocity = value.predictedEndTranslation.width

                            if translation < -150 || velocity < -500 {
                                // Full swipe - delete
                                deleteWithAnimation()
                            } else if translation < threshold {
                                // Show delete button
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    offset = -deleteButtonWidth
                                }
                            } else {
                                // Reset
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    offset = 0
                                }
                            }
                        }
                )
        }
    }

    private func deleteWithAnimation() {
        HapticService.mediumImpact()
        withAnimation(.easeOut(duration: 0.25)) {
            offset = -500
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            onDelete()
        }
    }
}
