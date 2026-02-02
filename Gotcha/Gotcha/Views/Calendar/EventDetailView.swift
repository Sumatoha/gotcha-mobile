//
//  EventDetailView.swift
//  Gotcha
//

import SwiftUI

// MARK: - Event Detail View

struct EventDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: CalendarViewModel

    let event: CalendarEvent

    @State private var title: String
    @State private var location: String
    @State private var date: Date
    @State private var participantsText: String
    @State private var isEditing = false
    @State private var showDeleteAlert = false

    init(event: CalendarEvent, viewModel: CalendarViewModel) {
        self.event = event
        self.viewModel = viewModel
        self._title = State(initialValue: event.title)
        self._location = State(initialValue: event.location ?? "")
        self._date = State(initialValue: event.date)
        self._participantsText = State(initialValue: event.participants.joined(separator: ", "))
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

                        // Date badge
                        dateBadge
                            .padding(.top, 16)

                        // Title
                        if isEditing {
                            titleEditor
                        } else {
                            titleDisplay
                        }

                        // Date & Time
                        if isEditing {
                            dateEditor
                        } else {
                            dateDisplay
                        }

                        // Location
                        if isEditing {
                            locationEditor
                        } else if !location.isEmpty {
                            locationDisplay
                        }

                        // Participants
                        if isEditing {
                            participantsEditor
                        } else if !event.participants.isEmpty {
                            participantsDisplay
                        }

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
        .alert("Удалить событие?", isPresented: $showDeleteAlert) {
            Button("Отмена", role: .cancel) {}
            Button("Удалить", role: .destructive) {
                viewModel.deleteEvent(event)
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

    // MARK: - Date Badge

    private var dateBadge: some View {
        HStack(spacing: 8) {
            Image(systemName: "calendar")
                .font(.system(size: 14))

            Text(event.isToday ? "СЕГОДНЯ" : "СОБЫТИЕ")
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

    // MARK: - Title

    private var titleDisplay: some View {
        Text(title)
            .font(.system(size: 28, weight: .bold))
            .foregroundColor(.textPrimary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var titleEditor: some View {
        TextField("Название", text: $title)
            .font(.system(size: 28, weight: .bold))
            .foregroundColor(.textPrimary)
            .tint(.appAccent)
    }

    // MARK: - Date Display

    private var dateDisplay: some View {
        HStack(spacing: 12) {
            Image(systemName: "clock")
                .font(.system(size: 20))
                .foregroundColor(.appAccent)
                .frame(width: 40, height: 40)
                .background(Color.appAccent.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(date.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                    .font(AppTypography.body())
                    .foregroundColor(.textPrimary)

                Text(date.formatted(.dateTime.hour().minute()))
                    .font(AppTypography.small())
                    .foregroundColor(.textSecondary)
            }

            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.cardBorder, lineWidth: 1)
                )
        )
    }

    // MARK: - Date Editor

    private var dateEditor: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ДАТА И ВРЕМЯ")
                .labelStyle(color: .textSecondary)

            DatePicker(
                "",
                selection: $date,
                displayedComponents: [.date, .hourAndMinute]
            )
            .datePickerStyle(.graphical)
            .tint(.appAccent)
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Color.cardBorder, lineWidth: 1)
                    )
            )
            .colorScheme(.dark)
        }
    }

    // MARK: - Location

    private var locationDisplay: some View {
        HStack(spacing: 12) {
            Image(systemName: "location")
                .font(.system(size: 20))
                .foregroundColor(.appAccent)
                .frame(width: 40, height: 40)
                .background(Color.appAccent.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            Text(location)
                .font(AppTypography.body())
                .foregroundColor(.textPrimary)

            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.cardBorder, lineWidth: 1)
                )
        )
    }

    private var locationEditor: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("МЕСТО")
                .labelStyle(color: .textSecondary)

            TextField("Где будет событие?", text: $location)
                .font(AppTypography.body())
                .foregroundColor(.textPrimary)
                .tint(.appAccent)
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
    }

    // MARK: - Participants

    private var participantsDisplay: some View {
        HStack(spacing: 12) {
            Image(systemName: "person.2")
                .font(.system(size: 20))
                .foregroundColor(.appAccent)
                .frame(width: 40, height: 40)
                .background(Color.appAccent.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            Text(event.participantsString)
                .font(AppTypography.body())
                .foregroundColor(.textPrimary)

            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.cardBorder, lineWidth: 1)
                )
        )
    }

    private var participantsEditor: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("УЧАСТНИКИ")
                .labelStyle(color: .textSecondary)

            TextField("Имена через запятую", text: $participantsText)
                .font(AppTypography.body())
                .foregroundColor(.textPrimary)
                .tint(.appAccent)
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
        let newLocation = location.trimmingCharacters(in: .whitespaces)
        let newParticipants = participantsText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        guard !newTitle.isEmpty else { return }

        // Only update if something changed
        let hasChanges = newTitle != event.title ||
                         date != event.date ||
                         newLocation != (event.location ?? "") ||
                         newParticipants != event.participants

        if hasChanges {
            viewModel.updateEvent(
                event,
                title: newTitle,
                date: date,
                location: newLocation.isEmpty ? nil : newLocation,
                participants: newParticipants
            )
        }
    }
}

// MARK: - Preview

#Preview {
    EventDetailView(
        event: CalendarEvent(
            title: "Встреча с командой",
            date: Date(),
            location: "Конференц-зал",
            participants: ["Алексей", "Мария"]
        ),
        viewModel: CalendarViewModel()
    )
}
