//
//  DayPlanCard.swift
//  Gotcha
//

import SwiftUI

// MARK: - Day Plan Card

struct DayPlanCard: View {
    let event: CalendarEvent?
    var onTap: (() -> Void)? = nil

    var body: some View {
        Button {
            HapticService.lightImpact()
            onTap?()
        } label: {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                // Header
                HStack {
                    Image(systemName: "calendar")
                        .font(.system(size: 14))
                        .foregroundColor(.textSecondary)

                    Text("ПЛАН НА ДЕНЬ")
                        .font(AppTypography.small())
                        .foregroundColor(.textSecondary)
                        .tracking(1)

                    Spacer()

                    // Today Badge
                    Text("СЕГОДНЯ")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1)
                        .foregroundColor(.appAccent)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .stroke(Color.appAccent, lineWidth: 1)
                        )
                }

                // Event Content or Empty State
                if let event = event {
                    // Event Title
                    Text(event.title)
                        .font(AppTypography.bodyBold())
                        .foregroundColor(.textPrimary)
                        .lineLimit(2)

                    // Event Time
                    Text(event.formattedDate)
                        .font(AppTypography.small())
                        .foregroundColor(.textSecondary)
                } else {
                    Text("Нет встреч")
                        .font(AppTypography.body())
                        .foregroundColor(.textSecondary)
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
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()

        VStack(spacing: 16) {
            DayPlanCard(event: CalendarEvent.sampleEvents[0])
            DayPlanCard(event: nil)
        }
        .padding()
    }
}
