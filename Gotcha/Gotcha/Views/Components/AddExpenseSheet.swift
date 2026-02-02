//
//  AddExpenseSheet.swift
//  Gotcha
//

import SwiftUI

struct AddExpenseSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: ExpensesViewModel

    @State private var title = ""
    @State private var amountText = ""
    @State private var selectedCategory: ExpenseCategory = .other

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

                            TextField("На что потратили?", text: $title)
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

                        // Amount field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("СУММА")
                                .labelStyle(color: .textSecondary)

                            HStack {
                                TextField("0", text: $amountText)
                                    .font(.system(size: 32, weight: .bold))
                                    .foregroundColor(.textPrimary)
                                    .tint(.appAccent)
                                    .keyboardType(.numberPad)

                                Text("KZT")
                                    .font(.system(size: 18, weight: .medium))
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

                        // Category selection
                        VStack(alignment: .leading, spacing: 8) {
                            Text("КАТЕГОРИЯ")
                                .labelStyle(color: .textSecondary)

                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 12) {
                                ForEach(ExpenseCategory.allCases, id: \.self) { category in
                                    categoryButton(category)
                                }
                            }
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
                    Text("Новый расход")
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

    // MARK: - Category Button

    private func categoryButton(_ category: ExpenseCategory) -> some View {
        let isSelected = selectedCategory == category

        return Button {
            HapticService.selection()
            selectedCategory = category
        } label: {
            VStack(spacing: 8) {
                Image(systemName: category.iconName)
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? .black : .textSecondary)

                Text(category.displayName)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(isSelected ? .black : .textSecondary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 80)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isSelected ? Color.appAccent : Color.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(isSelected ? Color.clear : Color.cardBorder, lineWidth: 1)
            )
        }
    }

    // MARK: - Save Button

    private var saveButton: some View {
        let isValid = !title.isEmpty && (Int(amountText) ?? 0) > 0

        return Button {
            saveExpense()
        } label: {
            Text("Сохранить")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(isValid ? Color.appAccent : Color.appAccent.opacity(0.5))
                )
        }
        .disabled(!isValid)
    }

    // MARK: - Actions

    private func saveExpense() {
        guard let amount = Int(amountText), amount > 0 else { return }
        let trimmedTitle = title.trimmingCharacters(in: .whitespaces)
        guard !trimmedTitle.isEmpty else { return }

        let expense = Expense(
            title: trimmedTitle,
            amount: amount,
            category: selectedCategory
        )

        viewModel.addExpense(expense)
        dismiss()
    }
}

#Preview {
    AddExpenseSheet(viewModel: ExpensesViewModel())
}
