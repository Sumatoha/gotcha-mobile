//
//  DayExpensesCard.swift
//  Gotcha
//

import SwiftUI

// MARK: - Day Expenses Card

struct DayExpensesCard: View {
    let amount: String
    let hasExpenses: Bool
    var onTap: (() -> Void)? = nil

    var body: some View {
        Button {
            HapticService.lightImpact()
            onTap?()
        } label: {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                // Header
                HStack {
                    Image(systemName: "creditcard")
                        .font(.system(size: 14))
                        .foregroundColor(.textSecondary)

                    Text("РАСХОДЫ ДНЯ")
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

                // Amount
                if hasExpenses {
                    Text(amount)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.textPrimary)
                } else {
                    Text("Нет расходов")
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
            DayExpensesCard(amount: "15 000 KZT", hasExpenses: true)
            DayExpensesCard(amount: "0 KZT", hasExpenses: false)
        }
        .padding()
    }
}
