//
//  ExpenseSummaryCard.swift
//  Gotcha
//

import SwiftUI

// MARK: - Expense Summary Card

struct ExpenseSummaryCard: View {
    let monthName: String
    let total: String

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            // Month Label
            Text("ВСЕГО В \(monthName)")
                .font(.system(size: 11, weight: .semibold))
                .tracking(1)
                .foregroundColor(.textSecondary)

            // Total Amount
            Text(total)
                .font(AppTypography.largeNumber())
                .foregroundColor(.textPrimary)
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, AppSpacing.lg)
        .padding(.vertical, AppSpacing.xl)
        .background(
            RoundedRectangle(cornerRadius: AppSpacing.buttonRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.expenseGradientStart, Color.expenseGradientEnd],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: AppSpacing.buttonRadius, style: .continuous)
                        .stroke(Color.cardBorder, lineWidth: 1)
                )
        )
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()

        ExpenseSummaryCard(monthName: "ОКТЯБРЕ", total: "$165.00")
            .padding()
    }
}
