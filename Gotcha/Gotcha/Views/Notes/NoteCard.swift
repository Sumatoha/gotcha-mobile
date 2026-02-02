//
//  NoteCard.swift
//  Gotcha
//

import SwiftUI

// MARK: - Note Card

struct NoteCard: View {
    let note: Note
    var onToggle: () -> Void
    var onDelete: () -> Void
    var onTap: (() -> Void)?

    @State private var isChecked = false

    var body: some View {
        HStack(spacing: AppSpacing.md) {
            // Checkbox (only show if no items, otherwise use items for completion)
            if note.items.isEmpty {
                checkboxButton
            } else {
                progressIndicator
            }

            // Content
            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                Text(note.title)
                    .font(AppTypography.body())
                    .foregroundColor(note.allItemsCompleted ? .textSecondary : .textPrimary)
                    .strikethrough(note.allItemsCompleted, color: .textSecondary)
                    .lineLimit(1)

                if !note.items.isEmpty {
                    // Show items count
                    Text("\(note.completedItemsCount) из \(note.items.count)")
                        .font(AppTypography.small())
                        .foregroundColor(.textSecondary)
                } else if let subtitle = note.subtitle {
                    Text(stripMarkdown(subtitle))
                        .font(AppTypography.small())
                        .foregroundColor(.textSecondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            // Arrow indicator for notes with items
            if !note.items.isEmpty {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.textSecondary)
            }

            // More Button
            Menu {
                Button(role: .destructive) {
                    onDelete()
                } label: {
                    Label("Удалить", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.textSecondary)
                    .frame(width: 32, height: 32)
            }
        }
        .padding(AppSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AppSpacing.cardRadius, style: .continuous)
                .fill(Color.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: AppSpacing.cardRadius, style: .continuous)
                        .stroke(Color.cardBorder, lineWidth: 1)
                )
        )
        .contentShape(Rectangle())
        .onTapGesture {
            HapticService.lightImpact()
            onTap?()
        }
        .onAppear {
            isChecked = note.isCompleted
        }
        .onChange(of: note.isCompleted) { _, newValue in
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isChecked = newValue
            }
        }
    }

    // MARK: - Checkbox Button

    private var checkboxButton: some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                onToggle()
            }
        } label: {
            ZStack {
                Circle()
                    .stroke(note.isCompleted ? Color.appAccent : Color.textSecondary.opacity(0.5), lineWidth: 2)
                    .frame(width: 24, height: 24)

                if note.isCompleted {
                    Circle()
                        .fill(Color.appAccent)
                        .frame(width: 24, height: 24)

                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.black)
                }
            }
            .scaleEffect(isChecked ? 1.0 : 0.95)
        }
    }

    // MARK: - Strip Markdown

    private func stripMarkdown(_ text: String) -> String {
        var result = text
        // Remove headers (### ## #)
        result = result.replacingOccurrences(of: "^#{1,6}\\s*", with: "", options: .regularExpression)
        // Remove bold (**text** or __text__)
        result = result.replacingOccurrences(of: "\\*\\*([^*]+)\\*\\*", with: "$1", options: .regularExpression)
        result = result.replacingOccurrences(of: "__([^_]+)__", with: "$1", options: .regularExpression)
        // Remove italic (*text* or _text_)
        result = result.replacingOccurrences(of: "\\*([^*]+)\\*", with: "$1", options: .regularExpression)
        result = result.replacingOccurrences(of: "(?<![a-zA-Z])_([^_]+)_(?![a-zA-Z])", with: "$1", options: .regularExpression)
        // Remove strikethrough (~~text~~)
        result = result.replacingOccurrences(of: "~~([^~]+)~~", with: "$1", options: .regularExpression)
        // Remove code blocks (`code`)
        result = result.replacingOccurrences(of: "`([^`]+)`", with: "$1", options: .regularExpression)
        // Remove list markers (- or * at start)
        result = result.replacingOccurrences(of: "^[\\-\\*]\\s+", with: "", options: .regularExpression)
        // Remove numbered list markers (1. 2. etc)
        result = result.replacingOccurrences(of: "^\\d+\\.\\s+", with: "", options: .regularExpression)
        // Remove links [text](url) -> text
        result = result.replacingOccurrences(of: "\\[([^\\]]+)\\]\\([^)]+\\)", with: "$1", options: .regularExpression)
        // Remove extra whitespace
        result = result.trimmingCharacters(in: .whitespacesAndNewlines)
        return result
    }

    // MARK: - Progress Indicator

    private var progressIndicator: some View {
        ZStack {
            Circle()
                .stroke(Color.textSecondary.opacity(0.2), lineWidth: 3)
                .frame(width: 24, height: 24)

            Circle()
                .trim(from: 0, to: note.completionProgress)
                .stroke(Color.appAccent, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .frame(width: 24, height: 24)
                .rotationEffect(.degrees(-90))

            if note.allItemsCompleted {
                Image(systemName: "checkmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.appAccent)
            }
        }
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()

        VStack(spacing: 16) {
            // Note with items
            NoteCard(
                note: Note(
                    title: "Продукты",
                    items: [
                        NoteItem(content: "Молоко", completed: true),
                        NoteItem(content: "Хлеб", completed: false),
                        NoteItem(content: "Яйца", completed: false)
                    ]
                ),
                onToggle: {},
                onDelete: {}
            )

            // Note without items (old style)
            NoteCard(
                note: Note(title: "Свежее молоко", subtitle: "2Л", isCompleted: false),
                onToggle: {},
                onDelete: {}
            )

            // Completed note
            NoteCard(
                note: Note(title: "Хлеб белый", subtitle: "1 буханка", isCompleted: true),
                onToggle: {},
                onDelete: {}
            )
        }
        .padding()
    }
}
