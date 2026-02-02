//
//  AddNoteSheet.swift
//  Gotcha
//

import SwiftUI

struct AddNoteSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: NotesViewModel

    @State private var title = ""
    @State private var content = ""
    @State private var items: [String] = []
    @State private var newItemText = ""
    @State private var isListMode = false

    @FocusState private var isTitleFocused: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: AppSpacing.lg) {
                        // Title field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("ЗАГОЛОВОК")
                                .labelStyle(color: .textSecondary)

                            TextField("Название заметки", text: $title)
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.textPrimary)
                                .tint(.appAccent)
                                .focused($isTitleFocused)
                                .padding(16)
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(Color.cardBackground)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                .stroke(Color.cardBorder, lineWidth: 1)
                                        )
                                )
                        }

                        // Type toggle
                        HStack(spacing: 12) {
                            typeButton(title: "Заметка", icon: "note.text", isSelected: !isListMode) {
                                isListMode = false
                            }
                            typeButton(title: "Список", icon: "checklist", isSelected: isListMode) {
                                isListMode = true
                            }
                        }

                        // Content or items
                        if isListMode {
                            itemsSection
                        } else {
                            contentSection
                        }

                        Spacer(minLength: 100)
                    }
                    .padding(AppSpacing.lg)
                }

                // Save button
                VStack {
                    Spacer()
                    saveButton
                        .padding(.horizontal, AppSpacing.lg)
                        .padding(.bottom, 32)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Новая заметка")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.textPrimary)
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.textSecondary)
                    }
                }
            }
            .onAppear {
                isTitleFocused = true
            }
        }
    }

    // MARK: - Type Button

    private func typeButton(title: String, icon: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: {
            HapticService.selection()
            action()
        }) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                Text(title)
                    .font(.system(size: 15, weight: .medium))
            }
            .foregroundColor(isSelected ? .black : .textSecondary)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(isSelected ? Color.appAccent : Color.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(isSelected ? Color.clear : Color.cardBorder, lineWidth: 1)
            )
        }
    }

    // MARK: - Content Section

    private var contentSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("СОДЕРЖИМОЕ")
                .labelStyle(color: .textSecondary)

            TextEditor(text: $content)
                .font(AppTypography.body())
                .foregroundColor(.textPrimary)
                .tint(.appAccent)
                .frame(minHeight: 150)
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.cardBackground)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(Color.cardBorder, lineWidth: 1)
                        )
                )
                .scrollContentBackground(.hidden)
        }
    }

    // MARK: - Items Section

    private var itemsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ЭЛЕМЕНТЫ")
                .labelStyle(color: .textSecondary)

            VStack(spacing: 0) {
                ForEach(items.indices, id: \.self) { index in
                    HStack(spacing: 12) {
                        Circle()
                            .stroke(Color.textSecondary.opacity(0.5), lineWidth: 2)
                            .frame(width: 22, height: 22)

                        Text(items[index])
                            .font(AppTypography.body())
                            .foregroundColor(.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        Button {
                            items.remove(at: index)
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.textSecondary)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 12)

                    if index < items.count - 1 {
                        Divider()
                            .background(Color.cardBorder)
                            .padding(.leading, 44)
                    }
                }

                // Add new item field
                HStack(spacing: 12) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.appAccent)

                    TextField("Добавить элемент", text: $newItemText)
                        .font(AppTypography.body())
                        .foregroundColor(.textPrimary)
                        .tint(.appAccent)
                        .submitLabel(.done)
                        .onSubmit {
                            addItem()
                        }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 12)
            }
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Color.cardBorder, lineWidth: 1)
                    )
            )
        }
    }

    // MARK: - Save Button

    private var saveButton: some View {
        Button {
            saveNote()
        } label: {
            Text("Сохранить")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(title.isEmpty ? Color.appAccent.opacity(0.5) : Color.appAccent)
                )
        }
        .disabled(title.isEmpty)
    }

    // MARK: - Actions

    private func addItem() {
        let trimmed = newItemText.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        items.append(trimmed)
        newItemText = ""
        HapticService.lightImpact()
    }

    private func saveNote() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespaces)
        guard !trimmedTitle.isEmpty else { return }

        HapticService.success()

        if isListMode {
            // Create note with items
            viewModel.addNoteWithItems(title: trimmedTitle, items: items)
        } else {
            // Create note with content
            let trimmedContent = content.trimmingCharacters(in: .whitespaces)
            viewModel.addNote(title: trimmedTitle, subtitle: trimmedContent.isEmpty ? nil : trimmedContent)
        }

        dismiss()
    }
}

#Preview {
    AddNoteSheet(viewModel: NotesViewModel())
}
