//
//  LogsView.swift
//  Gotcha
//

import SwiftUI

// MARK: - Logs View

struct LogsView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: LogsViewModel
    @State private var selectedLog: LogDisplayItem?

    init(userId: String) {
        _viewModel = StateObject(wrappedValue: LogsViewModel(userId: userId))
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

                // Period Selector
                periodSelector
                    .padding(.horizontal, 20)
                    .padding(.top, 16)

                // Content
                if viewModel.isLoading {
                    loadingView
                } else if viewModel.logs.isEmpty {
                    emptyView
                } else {
                    logsList
                }
            }
        }
        .task {
            await viewModel.loadLogs()
        }
        .sheet(item: $selectedLog) { log in
            LogDetailView(log: log)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("История")
                .screenTitleStyle()

            Spacer()

            Button {
                HapticService.lightImpact()
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.textSecondary)
                    .frame(width: 32, height: 32)
                    .background(Color.cardBackground)
                    .clipShape(Circle())
            }
        }
    }

    // MARK: - Period Selector

    private var periodSelector: some View {
        HStack(spacing: 12) {
            ForEach(LogPeriod.allCases, id: \.self) { period in
                Button {
                    HapticService.selection()
                    viewModel.changePeriod(period)
                } label: {
                    Text(period.displayName)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(viewModel.selectedPeriod == period ? .black : .textSecondary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(viewModel.selectedPeriod == period ? Color.appAccent : Color.cardBackground)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(viewModel.selectedPeriod == period ? Color.clear : Color.cardBorder, lineWidth: 1)
                        )
                }
            }
            Spacer()
        }
    }

    // MARK: - Loading View

    private var loadingView: some View {
        VStack {
            Spacer()
            ProgressView()
                .scaleEffect(1.2)
                .tint(.appAccent)
            Text("Загрузка...")
                .font(AppTypography.body())
                .foregroundColor(.textSecondary)
                .padding(.top, 12)
            Spacer()
        }
    }

    // MARK: - Empty View

    private var emptyView: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 48, weight: .light))
                .foregroundColor(.textSecondary.opacity(0.5))

            Text("Нет записей")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.textPrimary)

            Text("История ваших голосовых команд\nпоявится здесь")
                .font(AppTypography.body())
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)

            Spacer()
        }
        .padding(.horizontal, 40)
    }

    // MARK: - Logs List

    private var logsList: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 16, pinnedViews: [.sectionHeaders]) {
                ForEach(viewModel.groupedLogs, id: \.date) { group in
                    Section {
                        ForEach(group.logs) { log in
                            LogItemCard(log: log)
                                .onTapGesture {
                                    HapticService.lightImpact()
                                    selectedLog = log
                                }
                        }
                    } header: {
                        dateHeader(for: group.date)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 40)
        }
        .topFadeEffect()
    }

    // MARK: - Date Header

    private func dateHeader(for date: Date) -> some View {
        HStack {
            Text(formatDateHeader(date))
                .font(.system(size: 13, weight: .semibold))
                .tracking(1)
                .foregroundColor(.textSecondary)
                .textCase(.uppercase)

            Spacer()
        }
        .padding(.vertical, 8)
        .background(Color.appBackground)
    }

    private func formatDateHeader(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Сегодня"
        } else if calendar.isDateInYesterday(date) {
            return "Вчера"
        } else {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "ru_RU")
            formatter.dateFormat = "d MMMM"
            return formatter.string(from: date)
        }
    }
}

// MARK: - Log Item Card

struct LogItemCard: View {
    let log: LogDisplayItem

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Icon
            iconView

            // Content
            VStack(alignment: .leading, spacing: 6) {
                // Time and Intent
                HStack {
                    Text(formatTime(log.timestamp))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.textSecondary)

                    Text("•")
                        .foregroundColor(.textSecondary.opacity(0.5))

                    Text(log.intentDisplayName)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(intentColor)
                }

                // Transcript
                Text("\"\(log.transcript)\"")
                    .font(AppTypography.body())
                    .foregroundColor(.textPrimary)
                    .lineLimit(3)

                // Action
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.green.opacity(0.8))

                    Text(log.actionDisplayName)
                        .font(.system(size: 12))
                        .foregroundColor(.textSecondary)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color.cardBorder, lineWidth: 1)
                )
        )
    }

    private var iconView: some View {
        Image(systemName: log.intentIcon)
            .font(.system(size: 16))
            .foregroundColor(intentColor)
            .frame(width: 36, height: 36)
            .background(intentColor.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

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

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}

// MARK: - Preview

#Preview {
    LogsView(userId: "test")
}
