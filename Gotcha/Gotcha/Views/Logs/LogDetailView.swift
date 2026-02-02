//
//  LogDetailView.swift
//  Gotcha
//

import SwiftUI

// MARK: - Log Detail View

struct LogDetailView: View {
    @Environment(\.dismiss) private var dismiss
    let log: LogDisplayItem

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
                        // Spacer for visual balance
                        Color.clear.frame(height: 8)

                        // Intent Badge
                        intentBadge

                        // Transcript Section
                        transcriptSection

                        // Action Section
                        actionSection

                        // Time Section
                        timeSection

                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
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

            Text("Детали")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.textPrimary)

            Spacer()

            // Placeholder for balance
            Color.clear
                .frame(width: 40, height: 40)
        }
    }

    // MARK: - Intent Badge

    private var intentBadge: some View {
        HStack(spacing: 8) {
            Image(systemName: log.intentIcon)
                .font(.system(size: 14))

            Text(log.intentDisplayName.uppercased())
                .font(.system(size: 12, weight: .semibold))
                .tracking(2)
        }
        .foregroundColor(intentColor)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(intentColor.opacity(0.15))
        )
    }

    // MARK: - Transcript Section

    private var transcriptSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("ВЫ СКАЗАЛИ")
                .font(.system(size: 12, weight: .semibold))
                .tracking(1)
                .foregroundColor(.textSecondary)

            Text("\"\(log.transcript)\"")
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.cardBackground)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(Color.cardBorder, lineWidth: 1)
                        )
                )
        }
    }

    // MARK: - Action Section

    private var actionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("ВЫПОЛНЕНО")
                .font(.system(size: 12, weight: .semibold))
                .tracking(1)
                .foregroundColor(.textSecondary)

            HStack(spacing: 12) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.green)

                Text(log.actionDisplayName)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(.textPrimary)

                Spacer()
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(Color.cardBorder, lineWidth: 1)
                    )
            )
        }
    }

    // MARK: - Time Section

    private var timeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("ВРЕМЯ")
                .font(.system(size: 12, weight: .semibold))
                .tracking(1)
                .foregroundColor(.textSecondary)

            HStack(spacing: 12) {
                Image(systemName: "clock")
                    .font(.system(size: 20))
                    .foregroundColor(.appAccent)

                VStack(alignment: .leading, spacing: 2) {
                    Text(formatDate(log.timestamp))
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.textPrimary)

                    Text(formatTime(log.timestamp))
                        .font(.system(size: 14))
                        .foregroundColor(.textSecondary)
                }

                Spacer()
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(Color.cardBorder, lineWidth: 1)
                    )
            )
        }
    }

    // MARK: - Helpers

    private var intentColor: Color {
        switch log.intentColorName {
        case "blue": return .blue
        case "green": return .green
        case "orange": return .orange
        case "purple": return .purple
        case "red": return .red
        default: return .textSecondary
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "d MMMM yyyy"
        return formatter.string(from: date)
    }

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}

// MARK: - Preview

#Preview {
    LogDetailView(log: LogDisplayItem(
        id: "1",
        transcript: "Добавь встречу на завтра в 10 утра в кафе",
        intent: "calendar",
        actionTaken: "created_calendar_event",
        timestamp: Date(),
        wasEdited: false
    ))
}
