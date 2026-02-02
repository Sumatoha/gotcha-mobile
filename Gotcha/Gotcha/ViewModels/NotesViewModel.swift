//
//  NotesViewModel.swift
//  Gotcha
//

import Combine
import Foundation

// MARK: - Notes View Model

@MainActor
final class NotesViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published var notes: [Note] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    // MARK: - Computed Properties

    var activeNotes: [Note] {
        notes.filter { !$0.allItemsCompleted && !$0.isCompleted }
    }

    var completedNotes: [Note] {
        notes.filter { $0.allItemsCompleted || $0.isCompleted }
    }

    private var userId: String? {
        AuthViewModel.shared.currentUser?.id
    }

    // MARK: - Services

    private let apiService = APIService.shared

    // MARK: - Cancellables

    private var cancellables = Set<AnyCancellable>()

    // MARK: - Init

    init() {
        loadData()
        setupNotificationObservers()
    }

    // MARK: - Setup

    private func setupNotificationObservers() {
        NotificationCenter.default.publisher(for: .notesDidChange)
            .merge(with: NotificationCenter.default.publisher(for: .dataDidChange))
            .debounce(for: .milliseconds(500), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                Task { await self?.refresh() }
            }
            .store(in: &cancellables)
    }

    // MARK: - Public Methods

    func loadData() {
        guard let userId = userId else {
            notes = []
            return
        }

        isLoading = true

        Task {
            do {
                let response = try await apiService.getNotes(userId: userId, type: nil)
                notes = response.map { Note(from: $0) }
                isLoading = false
            } catch {
                print("Failed to load notes: \(error)")
                isLoading = false
                errorMessage = "Не удалось загрузить заметки"
            }
        }
    }

    func toggleNoteCompletion(_ note: Note) {
        HapticService.lightImpact()

        guard let index = notes.firstIndex(where: { $0.id == note.id }) else { return }

        let newState = !notes[index].isCompleted
        notes[index].isCompleted = newState

        Task {
            do {
                _ = try await apiService.updateNote(id: note.id, isCompleted: newState)
            } catch {
                // Revert on error
                if let idx = notes.firstIndex(where: { $0.id == note.id }) {
                    notes[idx].isCompleted = !newState
                }
                print("Failed to update note: \(error)")
            }
        }
    }

    func addNote(title: String, subtitle: String? = nil, type: NoteType = .note) {
        guard let userId = userId else { return }

        let tempNote = Note(title: title, subtitle: subtitle, type: type)
        notes.insert(tempNote, at: 0)
        HapticService.success()

        Task {
            do {
                let response = try await apiService.createNote(
                    userId: userId,
                    title: title,
                    subtitle: subtitle,
                    type: type.rawValue
                )
                // Update with server response
                if let index = notes.firstIndex(where: { $0.id == tempNote.id }) {
                    notes[index] = Note(from: response)
                }
            } catch {
                // Remove temp note on error
                notes.removeAll { $0.id == tempNote.id }
                print("Failed to create note: \(error)")
            }
        }
    }

    func addNoteWithItems(title: String, items: [String]) {
        guard let userId = userId else { return }

        let noteItems = items.map { NoteItem(content: $0) }
        let tempNote = Note(title: title, items: noteItems, type: .note)
        notes.insert(tempNote, at: 0)
        HapticService.success()

        Task {
            do {
                // First create the note
                let response = try await apiService.createNote(
                    userId: userId,
                    title: title,
                    subtitle: nil,
                    type: NoteType.note.rawValue
                )

                // Then add items one by one
                var updatedNote = Note(from: response)
                for item in items {
                    let itemResponse = try await apiService.addNoteItem(noteId: response.id, content: item)
                    updatedNote = Note(from: itemResponse)
                }

                // Update with final response
                if let index = self.notes.firstIndex(where: { $0.id == tempNote.id }) {
                    self.notes[index] = updatedNote
                }
            } catch {
                // Remove temp note on error
                notes.removeAll { $0.id == tempNote.id }
                print("Failed to create note with items: \(error)")
            }
        }
    }

    func updateNote(_ note: Note, title: String, subtitle: String?) {
        guard let index = notes.firstIndex(where: { $0.id == note.id }) else { return }

        // Optimistic update
        notes[index].title = title
        notes[index].subtitle = subtitle

        Task {
            do {
                _ = try await apiService.updateNoteContent(id: note.id, title: title, subtitle: subtitle)
            } catch {
                // Revert on error
                if let idx = notes.firstIndex(where: { $0.id == note.id }) {
                    notes[idx].title = note.title
                    notes[idx].subtitle = note.subtitle
                }
                print("Failed to update note: \(error)")
            }
        }
    }

    func deleteNote(_ note: Note) {
        notes.removeAll { $0.id == note.id }
        HapticService.lightImpact()

        Task {
            do {
                try await apiService.deleteNote(id: note.id)
            } catch {
                // Re-add note on error
                notes.insert(note, at: 0)
                print("Failed to delete note: \(error)")
            }
        }
    }

    // MARK: - Item Methods

    func addItem(to note: Note, content: String) {
        guard let index = notes.firstIndex(where: { $0.id == note.id }) else { return }

        // Optimistic update
        let tempItem = NoteItem(content: content)
        notes[index].items.append(tempItem)
        HapticService.lightImpact()

        Task {
            do {
                let response = try await apiService.addNoteItem(noteId: note.id, content: content)
                // Update with server response
                if let idx = notes.firstIndex(where: { $0.id == note.id }) {
                    notes[idx] = Note(from: response)
                }
            } catch {
                // Revert on error
                if let idx = notes.firstIndex(where: { $0.id == note.id }) {
                    notes[idx].items.removeAll { $0.id == tempItem.id }
                }
                print("Failed to add item: \(error)")
            }
        }
    }

    func toggleItem(_ item: NoteItem, in note: Note) {
        guard let noteIndex = notes.firstIndex(where: { $0.id == note.id }),
              let itemIndex = notes[noteIndex].items.firstIndex(where: { $0.id == item.id }) else { return }

        // Optimistic update
        notes[noteIndex].items[itemIndex].completed.toggle()
        HapticService.selection()

        Task {
            do {
                let response = try await apiService.toggleNoteItem(noteId: note.id, itemId: item.id)
                // Update with server response
                if let idx = notes.firstIndex(where: { $0.id == note.id }) {
                    notes[idx] = Note(from: response)
                }
            } catch {
                // Revert on error
                if let nIdx = notes.firstIndex(where: { $0.id == note.id }),
                   let iIdx = notes[nIdx].items.firstIndex(where: { $0.id == item.id }) {
                    notes[nIdx].items[iIdx].completed.toggle()
                }
                print("Failed to toggle item: \(error)")
            }
        }
    }

    func deleteItem(_ item: NoteItem, from note: Note) {
        guard let noteIndex = notes.firstIndex(where: { $0.id == note.id }) else { return }

        // Store for potential revert
        let removedItem = notes[noteIndex].items.first { $0.id == item.id }
        let removedIndex = notes[noteIndex].items.firstIndex { $0.id == item.id }

        // Optimistic update
        notes[noteIndex].items.removeAll { $0.id == item.id }
        HapticService.lightImpact()

        Task {
            do {
                let response = try await apiService.deleteNoteItem(noteId: note.id, itemId: item.id)
                // Update with server response
                if let idx = notes.firstIndex(where: { $0.id == note.id }) {
                    notes[idx] = Note(from: response)
                }
            } catch {
                // Revert on error
                if let nIdx = notes.firstIndex(where: { $0.id == note.id }),
                   let item = removedItem,
                   let originalIndex = removedIndex {
                    notes[nIdx].items.insert(item, at: min(originalIndex, notes[nIdx].items.count))
                }
                print("Failed to delete item: \(error)")
            }
        }
    }

    func refresh() async {
        guard let userId = userId else { return }

        isLoading = true
        do {
            let response = try await apiService.getNotes(userId: userId, type: nil)
            notes = response.map { Note(from: $0) }
        } catch is CancellationError {
            // Ignore cancellation - view might be transitioning
        } catch let error as NSError where error.code == -999 {
            // Ignore cancelled URL requests
        } catch {
            print("Failed to refresh notes: \(error)")
        }
        isLoading = false
    }
}

// MARK: - Note Extension for API Response

extension Note {
    init(from response: NoteResponse) {
        self.id = response.id
        self.title = response.title
        self.subtitle = response.subtitle
        self.items = response.items?.map { NoteItem(from: $0) } ?? []
        self.isCompleted = response.isCompleted
        self.type = NoteType(rawValue: response.type) ?? .idea
        self.createdAt = response.createdAt
    }
}

// MARK: - NoteItem Extension for API Response

extension NoteItem {
    init(from response: NoteItemResponse) {
        self.id = response.id
        self.content = response.content
        self.completed = response.completed
        self.createdAt = response.createdAt
    }
}
