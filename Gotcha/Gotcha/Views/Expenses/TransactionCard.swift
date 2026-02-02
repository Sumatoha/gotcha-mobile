//
//  TransactionCard.swift
//  Gotcha
//

import SwiftUI

// MARK: - Transaction Card

struct TransactionCard: View {
    let expense: Expense
    var onTap: (() -> Void)?

    var body: some View {
        HStack(spacing: AppSpacing.md) {
            // Category Icon
            categoryIcon

            // Content
            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                Text(expense.title)
                    .font(AppTypography.body())
                    .foregroundColor(.textPrimary)
                    .lineLimit(1)

                Text(expense.category.displayName)
                    .font(.system(size: 10, weight: .bold))
                    .tracking(1)
                    .foregroundColor(.appAccent)
            }

            Spacer()

            // Amount
            VStack(alignment: .trailing, spacing: AppSpacing.xxs) {
                Text("-\(expense.formattedAmount)")
                    .font(AppTypography.bodyBold())
                    .foregroundColor(.textPrimary)

                Text(expense.createdAt.formatted(.dateTime.hour().minute()))
                    .font(.system(size: 10, weight: .medium))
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
        .contentShape(Rectangle())
        .onTapGesture {
            HapticService.lightImpact()
            onTap?()
        }
    }

    // MARK: - Category Icon

    private var categoryIcon: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.appAccent.opacity(0.15))
                .frame(width: 44, height: 44)

            Image(systemName: expense.category.iconName)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.appAccent)
        }
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()

        VStack(spacing: 12) {
            TransactionCard(expense: Expense.sampleExpenses[0])
            TransactionCard(expense: Expense.sampleExpenses[1])
            TransactionCard(expense: Expense.sampleExpenses[2])
        }
        .padding()
    }
}
