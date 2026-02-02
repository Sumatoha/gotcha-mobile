//
//  AddEventSheet.swift
//  Gotcha
//

import SwiftUI

struct AddEventSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: CalendarViewModel

    @State private var title = ""
    @State private var selectedDate = Date()
    @State private var selectedTime = Date()
    @State private var location = ""
    @State private var participantsText = ""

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
                            Text("НАЗВАНИЕ")
                                .labelStyle(color: .textSecondary)

                            TextField("Что планируете?", text: $title)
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

                        // Date picker
                        VStack(alignment: .leading, spacing: 8) {
                            Text("ДАТА")
                                .labelStyle(color: .textSecondary)

                            DatePicker(
                                "",
                                selection: $selectedDate,
                                displayedComponents: .date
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
                        }

                        // Time picker
                        VStack(alignment: .leading, spacing: 8) {
                            Text("ВРЕМЯ")
                                .labelStyle(color: .textSecondary)

                            DatePicker(
                                "",
                                selection: $selectedTime,
                                displayedComponents: .hourAndMinute
                            )
                            .datePickerStyle(.wheel)
                            .labelsHidden()
                            .frame(height: 100)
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
                        }

                        // Location field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("МЕСТО (ОПЦИОНАЛЬНО)")
                                .labelStyle(color: .textSecondary)

                            HStack {
                                Image(systemName: "mappin.circle.fill")
                                    .foregroundColor(.textSecondary)
                                TextField("Где будет событие?", text: $location)
                                    .font(AppTypography.body())
                                    .foregroundColor(.textPrimary)
                                    .tint(.appAccent)
                            }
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

                        // Participants field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("УЧАСТНИКИ (ОПЦИОНАЛЬНО)")
                                .labelStyle(color: .textSecondary)

                            HStack {
                                Image(systemName: "person.2.fill")
                                    .foregroundColor(.textSecondary)
                                TextField("Имена через запятую", text: $participantsText)
                                    .font(AppTypography.body())
                                    .foregroundColor(.textPrimary)
                                    .tint(.appAccent)
                            }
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
                    Text("Новое событие")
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

    // MARK: - Save Button

    private var saveButton: some View {
        Button {
            saveEvent()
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

    private func saveEvent() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespaces)
        guard !trimmedTitle.isEmpty else { return }

        // Combine date and time
        let calendar = Calendar.current
        let dateComponents = calendar.dateComponents([.year, .month, .day], from: selectedDate)
        let timeComponents = calendar.dateComponents([.hour, .minute], from: selectedTime)

        var combinedComponents = DateComponents()
        combinedComponents.year = dateComponents.year
        combinedComponents.month = dateComponents.month
        combinedComponents.day = dateComponents.day
        combinedComponents.hour = timeComponents.hour
        combinedComponents.minute = timeComponents.minute

        let eventDate = calendar.date(from: combinedComponents) ?? selectedDate

        // Parse participants
        let participants = participantsText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        let event = CalendarEvent(
            title: trimmedTitle,
            date: eventDate,
            location: location.isEmpty ? nil : location,
            participants: participants
        )

        viewModel.addEvent(event)
        dismiss()
    }
}

#Preview {
    AddEventSheet(viewModel: CalendarViewModel())
}
