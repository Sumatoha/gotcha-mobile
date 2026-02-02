//
//  NotesView.swift
//  Gotcha
//

import SwiftUI

// MARK: - Notes View

struct NotesView: View {
    @ObservedObject var viewModel: NotesViewModel
    @State private var showAddNote = false
    @State private var selectedNote: Note?

    private let screenPadding: CGFloat = 20

    var body: some View {
        VStack(spacing: 0) {
            // Header
            header
                .padding(.horizontal, screenPadding)
                .padding(.top, AppSpacing.md)

            // Content
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: AppSpacing.md) {
                    // Spacer for fade effect
                    Color.clear.frame(height: 8)
                    // Active Notes
                    if !viewModel.activeNotes.isEmpty {
                        HStack {
                            Text("АКТИВНЫЕ")
                                .labelStyle()
                            Spacer()
                        }
                        .padding(.top, AppSpacing.lg)

                        ForEach(viewModel.activeNotes) { note in
                            SwipeToDelete(content: {
                                NoteCard(
                                    note: note,
                                    onToggle: { viewModel.toggleNoteCompletion(note) },
                                    onDelete: { viewModel.deleteNote(note) },
                                    onTap: { selectedNote = note }
                                )
                            }, onDelete: {
                                viewModel.deleteNote(note)
                            })
                            .transition(.asymmetric(
                                insertion: .scale(scale: 0.95).combined(with: .opacity),
                                removal: .scale(scale: 0.95).combined(with: .opacity)
                            ))
                        }
                    }

                    // Completed Notes
                    if !viewModel.completedNotes.isEmpty {
                        completedSection
                    }

                    // Empty state
                    if viewModel.activeNotes.isEmpty && viewModel.completedNotes.isEmpty {
                        emptyState
                    }
                }
                .padding(.horizontal, screenPadding)
                .padding(.bottom, 120) // Space for floating tab bar
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.notes)
            }
            .refreshable {
                await viewModel.refresh()
            }
            .topFadeEffect()
        }
        .background(Color.appBackground)
        .fullScreenCover(item: $selectedNote) { note in
            NoteDetailView(note: note, viewModel: viewModel)
        }
        .sheet(isPresented: $showAddNote) {
            AddNoteSheet(viewModel: viewModel)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("Заметки")
                .screenTitleStyle()

            Spacer()

            // Add Button
            Button {
                HapticService.lightImpact()
                showAddNote = true
            } label: {
                ZStack {
                    Circle()
                        .stroke(Color.appAccent, lineWidth: 2)
                        .frame(width: 36, height: 36)

                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.appAccent)
                }
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: AppSpacing.md) {
            Image(systemName: "note.text")
                .font(.system(size: 48))
                .foregroundColor(.textSecondary.opacity(0.5))

            Text("Нет заметок")
                .font(AppTypography.body())
                .foregroundColor(.textSecondary)

            Text("Скажите \"Создай заметку\" или \"Добавь в список\"")
                .font(AppTypography.small())
                .foregroundColor(.textSecondary.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }

    // MARK: - Completed Section

    private var completedSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HStack {
                Text("ВЫПОЛНЕНО")
                    .labelStyle(color: .textSecondary)

                Spacer()
            }
            .padding(.top, AppSpacing.lg)

            ForEach(viewModel.completedNotes) { note in
                SwipeToDelete(content: {
                    NoteCard(
                        note: note,
                        onToggle: { viewModel.toggleNoteCompletion(note) },
                        onDelete: { viewModel.deleteNote(note) },
                        onTap: { selectedNote = note }
                    )
                }, onDelete: {
                    viewModel.deleteNote(note)
                })
            }
        }
    }
}

// MARK: - Preview

#Preview {
    NotesView(viewModel: NotesViewModel())
}
