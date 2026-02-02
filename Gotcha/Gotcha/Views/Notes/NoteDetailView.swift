//
//  NoteDetailView.swift
//  Gotcha
//

import SwiftUI

// MARK: - Note Detail View

struct NoteDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: NotesViewModel

    let note: Note

    @State private var title: String
    @State private var subtitle: String
    @State private var isEditing = false
    @State private var showDeleteAlert = false
    @State private var newItemText = ""
    @State private var showAddItem = false

    // Get current note from viewModel to reflect updates
    private var currentNote: Note {
        viewModel.notes.first { $0.id == note.id } ?? note
    }

    init(note: Note, viewModel: NotesViewModel) {
        self.note = note
        self.viewModel = viewModel
        self._title = State(initialValue: note.title)
        self._subtitle = State(initialValue: note.subtitle ?? "")
    }

    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                header
                    .padding(.horizontal, 20)
                    .padding(.top, 16)

                // Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 24) {
                        // Spacer for fade effect
                        Color.clear.frame(height: 8)

                        // Type badge
                        typeBadge
                            .padding(.top, 16)

                        // Title
                        if isEditing {
                            titleEditor
                        } else {
                            titleDisplay
                        }

                        // Subtitle / Content
                        if isEditing {
                            subtitleEditor
                        } else if !subtitle.isEmpty {
                            subtitleDisplay
                        }

                        // Items section
                        if !currentNote.items.isEmpty || showAddItem {
                            itemsSection
                        }

                        // Add item button (when not editing)
                        if !isEditing && !showAddItem {
                            addItemButton
                        }

                        // Meta info
                        metaInfo
                            .padding(.top, 16)

                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 20)
                }
                .topFadeEffect()

                // Bottom actions
                if isEditing {
                    saveButton
                        .padding(.horizontal, 20)
                        .padding(.bottom, 32)
                }
            }
        }
        .swipeToDismiss()
        .alert("Удалить заметку?", isPresented: $showDeleteAlert) {
            Button("Отмена", role: .cancel) {}
            Button("Удалить", role: .destructive) {
                viewModel.deleteNote(note)
                dismiss()
            }
        } message: {
            Text("Это действие нельзя отменить")
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            // Back button
            Button {
                HapticService.lightImpact()
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.textPrimary)
                    .frame(width: 40, height: 40)
                    .background(Color.cardBackground)
                    .clipShape(Circle())
            }

            Spacer()

            // Edit / Done button
            Button {
                HapticService.lightImpact()
                if isEditing {
                    saveChanges()
                }
                withAnimation(.easeInOut(duration: 0.2)) {
                    isEditing.toggle()
                }
            } label: {
                Text(isEditing ? "Готово" : "Изменить")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.appAccent)
            }

            // Delete button
            Button {
                HapticService.mediumImpact()
                showDeleteAlert = true
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 16))
                    .foregroundColor(.red)
                    .frame(width: 40, height: 40)
                    .background(Color.red.opacity(0.15))
                    .clipShape(Circle())
            }
            .padding(.leading, 8)
        }
    }

    // MARK: - Type Badge

    private var typeBadge: some View {
        HStack(spacing: 8) {
            Image(systemName: currentNote.items.isEmpty ? "note.text" : "checklist")
                .font(.system(size: 14))

            Text(currentNote.items.isEmpty ? "ЗАМЕТКА" : "СПИСОК")
                .font(.system(size: 12, weight: .semibold))
                .tracking(2)
        }
        .foregroundColor(.appAccent)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color.appAccent.opacity(0.15))
        )
    }

    // MARK: - Title Display

    private var titleDisplay: some View {
        Text(title)
            .font(.system(size: 28, weight: .bold))
            .foregroundColor(.textPrimary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Title Editor

    private var titleEditor: some View {
        TextField("Заголовок", text: $title)
            .font(.system(size: 28, weight: .bold))
            .foregroundColor(.textPrimary)
            .tint(.appAccent)
    }

    // MARK: - Subtitle Display

    private var subtitleDisplay: some View {
        MarkdownText(subtitle, font: AppTypography.body(), color: .textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Subtitle Editor

    private var subtitleEditor: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ОПИСАНИЕ")
                .labelStyle(color: .textSecondary)

            TextEditor(text: $subtitle)
                .font(AppTypography.body())
                .foregroundColor(.textPrimary)
                .tint(.appAccent)
                .frame(minHeight: 120)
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

    // MARK: - Meta Info

    private var metaInfo: some View {
        VStack(alignment: .leading, spacing: 12) {
            Divider()
                .background(Color.cardBorder)

            HStack {
                Image(systemName: "calendar")
                    .font(.system(size: 14))
                    .foregroundColor(.textSecondary)

                Text("Создано: \(note.createdAt.formatted(.dateTime.day().month(.wide).year().hour().minute()))")
                    .font(AppTypography.small())
                    .foregroundColor(.textSecondary)
            }

            if note.isCompleted {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.green)

                    Text("Выполнено")
                        .font(AppTypography.small())
                        .foregroundColor(.green)
                }
            }
        }
    }

    // MARK: - Save Button

    private var saveButton: some View {
        Button {
            HapticService.success()
            saveChanges()
            withAnimation {
                isEditing = false
            }
        } label: {
            Text("Сохранить")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color.appAccent)
                .cornerRadius(16)
        }
    }

    // MARK: - Save Changes

    private func saveChanges() {
        let newTitle = title.trimmingCharacters(in: .whitespaces)
        let newSubtitle = subtitle.trimmingCharacters(in: .whitespaces)

        guard !newTitle.isEmpty else { return }

        // Only update if something changed
        if newTitle != note.title || newSubtitle != (note.subtitle ?? "") {
            viewModel.updateNote(note, title: newTitle, subtitle: newSubtitle.isEmpty ? nil : newSubtitle)
        }
    }

    // MARK: - Items Section

    private var itemsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("ЭЛЕМЕНТЫ")
                    .labelStyle(color: .textSecondary)

                Spacer()

                if !currentNote.items.isEmpty {
                    Text("\(currentNote.completedItemsCount)/\(currentNote.items.count)")
                        .font(AppTypography.small())
                        .foregroundColor(.textSecondary)
                }
            }

            VStack(spacing: 0) {
                // Existing items
                ForEach(currentNote.items) { item in
                    itemRow(item)

                    if item.id != currentNote.items.last?.id || showAddItem {
                        Divider()
                            .background(Color.cardBorder)
                            .padding(.leading, 44)
                    }
                }

                // Add new item field
                if showAddItem {
                    newItemRow
                }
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

    // MARK: - Item Row

    private func itemRow(_ item: NoteItem) -> some View {
        HStack(spacing: 12) {
            // Checkbox
            Button {
                viewModel.toggleItem(item, in: currentNote)
            } label: {
                ZStack {
                    Circle()
                        .stroke(item.completed ? Color.appAccent : Color.textSecondary.opacity(0.5), lineWidth: 2)
                        .frame(width: 22, height: 22)

                    if item.completed {
                        Circle()
                            .fill(Color.appAccent)
                            .frame(width: 22, height: 22)

                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.black)
                    }
                }
            }

            // Content
            Text(item.content)
                .font(AppTypography.body())
                .foregroundColor(item.completed ? .textSecondary : .textPrimary)
                .strikethrough(item.completed, color: .textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            // Delete button
            Button {
                viewModel.deleteItem(item, from: currentNote)
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.textSecondary)
                    .frame(width: 24, height: 24)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
    }

    // MARK: - New Item Row

    private var newItemRow: some View {
        HStack(spacing: 12) {
            Circle()
                .stroke(Color.textSecondary.opacity(0.3), lineWidth: 2)
                .frame(width: 22, height: 22)

            TextField("Новый элемент", text: $newItemText)
                .font(AppTypography.body())
                .foregroundColor(.textPrimary)
                .tint(.appAccent)
                .submitLabel(.done)
                .onSubmit {
                    addNewItem()
                }

            // Cancel button
            Button {
                withAnimation {
                    newItemText = ""
                    showAddItem = false
                }
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.textSecondary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
    }

    // MARK: - Add Item Button

    private var addItemButton: some View {
        Button {
            HapticService.lightImpact()
            withAnimation {
                showAddItem = true
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.appAccent)

                Text("Добавить элемент")
                    .font(AppTypography.body())
                    .foregroundColor(.appAccent)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.appAccent.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Color.appAccent.opacity(0.3), lineWidth: 1)
                    )
            )
        }
    }

    // MARK: - Add New Item

    private func addNewItem() {
        guard !newItemText.trimmingCharacters(in: .whitespaces).isEmpty else { return }

        viewModel.addItem(to: currentNote, content: newItemText.trimmingCharacters(in: .whitespaces))
        newItemText = ""

        // Keep add item field open for quick entry
    }
}

// MARK: - Preview

#Preview {
    NoteDetailView(
        note: Note(
            title: "Список покупок",
            items: [
                NoteItem(content: "Молоко", completed: false),
                NoteItem(content: "Хлеб", completed: true),
                NoteItem(content: "Яйца", completed: false)
            ],
            type: .list
        ),
        viewModel: NotesViewModel()
    )
}
