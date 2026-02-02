//
//  ExpenseDetailView.swift
//  Gotcha
//

import SwiftUI

// MARK: - Expense Detail View

struct ExpenseDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: ExpensesViewModel

    let expense: Expense

    @State private var title: String
    @State private var amountText: String
    @State private var category: ExpenseCategory
    @State private var isEditing = false
    @State private var showDeleteAlert = false

    init(expense: Expense, viewModel: ExpensesViewModel) {
        self.expense = expense
        self.viewModel = viewModel
        self._title = State(initialValue: expense.title)
        self._amountText = State(initialValue: String(expense.amount))
        self._category = State(initialValue: expense.category)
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

                        // Category badge
                        categoryBadge
                            .padding(.top, 16)

                        // Amount
                        amountDisplay

                        // Title
                        if isEditing {
                            titleEditor
                        } else {
                            titleDisplay
                        }

                        // Amount editor
                        if isEditing {
                            amountEditor
                        }

                        // Category selector
                        if isEditing {
                            categorySelector
                        }

                        // Meta info
                        metaInfo
                            .padding(.top, 16)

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
        .alert("Удалить расход?", isPresented: $showDeleteAlert) {
            Button("Отмена", role: .cancel) {}
            Button("Удалить", role: .destructive) {
                viewModel.deleteExpense(expense)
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

    // MARK: - Category Badge

    private var categoryBadge: some View {
        HStack(spacing: 8) {
            Image(systemName: category.iconName)
                .font(.system(size: 14))

            Text(category.displayName.uppercased())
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

    // MARK: - Amount Display

    private var amountDisplay: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(formattedAmount)
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .foregroundColor(.textPrimary)

            Text(expense.currency)
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var formattedAmount: String {
        let amount = Int(amountText) ?? expense.amount
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = " "
        return formatter.string(from: NSNumber(value: amount)) ?? amountText
    }

    // MARK: - Title

    private var titleDisplay: some View {
        Text(title)
            .font(.system(size: 20, weight: .semibold))
            .foregroundColor(.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var titleEditor: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ОПИСАНИЕ")
                .labelStyle(color: .textSecondary)

            TextField("На что потрачено?", text: $title)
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

    // MARK: - Amount Editor

    private var amountEditor: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("СУММА")
                .labelStyle(color: .textSecondary)

            HStack {
                TextField("0", text: $amountText)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.textPrimary)
                    .keyboardType(.numberPad)
                    .tint(.appAccent)

                Text(expense.currency)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.textSecondary)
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
    }

    // MARK: - Category Selector

    private var categorySelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("КАТЕГОРИЯ")
                .labelStyle(color: .textSecondary)

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(ExpenseCategory.allCases, id: \.self) { cat in
                    Button {
                        HapticService.selection()
                        category = cat
                    } label: {
                        VStack(spacing: 8) {
                            Image(systemName: cat.iconName)
                                .font(.system(size: 24))

                            Text(cat.displayName)
                                .font(.system(size: 11, weight: .medium))
                                .lineLimit(1)
                        }
                        .foregroundColor(category == cat ? .black : .textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(category == cat ? Color.appAccent : Color.cardBackground)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(category == cat ? Color.clear : Color.cardBorder, lineWidth: 1)
                                )
                        )
                    }
                }
            }
        }
    }

    // MARK: - Meta Info

    private var metaInfo: some View {
        VStack(alignment: .leading, spacing: 12) {
            Divider()
                .background(Color.cardBorder)

            HStack {
                Image(systemName: "calendar")
                    .font(.system(size: 14))
                    .foregroundColor(.textSecondary)

                Text(expense.createdAt.formatted(.dateTime.day().month(.wide).year().hour().minute()))
                    .font(AppTypography.small())
                    .foregroundColor(.textSecondary)
            }

            HStack {
                Image(systemName: statusIcon)
                    .font(.system(size: 14))
                    .foregroundColor(statusColor)

                Text(statusText)
                    .font(AppTypography.small())
                    .foregroundColor(statusColor)
            }
        }
    }

    private var statusIcon: String {
        switch expense.status {
        case .success: return "checkmark.circle.fill"
        case .pending: return "clock.fill"
        case .failed: return "xmark.circle.fill"
        }
    }

    private var statusColor: Color {
        switch expense.status {
        case .success: return .green
        case .pending: return .orange
        case .failed: return .red
        }
    }

    private var statusText: String {
        switch expense.status {
        case .success: return "Проведено"
        case .pending: return "В обработке"
        case .failed: return "Ошибка"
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
        let newAmount = Int(amountText) ?? expense.amount

        guard !newTitle.isEmpty, newAmount > 0 else { return }

        // Only update if something changed
        if newTitle != expense.title || newAmount != expense.amount || category != expense.category {
            viewModel.updateExpense(expense, title: newTitle, amount: newAmount, category: category)
        }
    }
}

// MARK: - Preview

#Preview {
    ExpenseDetailView(
        expense: Expense(title: "Ужин в ресторане", amount: 4500, category: .food),
        viewModel: ExpensesViewModel()
    )
}
