//
//  ExpensesView.swift
//  Gotcha
//

import SwiftUI

// MARK: - Expenses View

struct ExpensesView: View {
    @ObservedObject var viewModel: ExpensesViewModel
    @State private var selectedExpense: Expense?
    @State private var showAddExpense = false

    var body: some View {
        VStack(spacing: 0) {
            // Header
            header
                .padding(.horizontal, AppSpacing.lg)
                .padding(.top, AppSpacing.md)

            // Content
            ScrollView(showsIndicators: false) {
                VStack(spacing: AppSpacing.lg) {
                    // Spacer for fade effect
                    Color.clear.frame(height: 8)

                    // Summary Card
                    ExpenseSummaryCard(
                        monthName: viewModel.currentMonthName,
                        total: viewModel.formattedTotal
                    )
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.top, AppSpacing.lg)

                    // Transactions Section
                    transactionsSection
                }
            }
            .refreshable {
                await viewModel.refresh()
            }
            .topFadeEffect()
        }
        .background(Color.appBackground)
        .fullScreenCover(item: $selectedExpense) { expense in
            ExpenseDetailView(expense: expense, viewModel: viewModel)
        }
        .sheet(isPresented: $showAddExpense) {
            AddExpenseSheet(viewModel: viewModel)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("Расходы")
                .screenTitleStyle()

            Spacer()

            // Add Button
            Button {
                HapticService.lightImpact()
                showAddExpense = true
            } label: {
                ZStack {
                    Circle()
                        .stroke(Color.appAccent, lineWidth: 2)
                        .frame(width: 36, height: 36)

                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.appAccent)
                }
            }
        }
    }

    // MARK: - Transactions Section

    private var transactionsSection: some View {
        VStack(spacing: AppSpacing.md) {
            // Section Header
            HStack {
                Text("ТРАНЗАКЦИИ")
                    .labelStyle(color: .textSecondary)

                Spacer()

                // Filter Button
                Menu {
                    Button {
                        viewModel.filterByCategory(nil)
                    } label: {
                        Label("Все", systemImage: "list.bullet")
                    }

                    ForEach(ExpenseCategory.allCases, id: \.self) { category in
                        Button {
                            viewModel.filterByCategory(category)
                        } label: {
                            Label(category.displayName, systemImage: category.iconName)
                        }
                    }
                } label: {
                    Image(systemName: "line.3.horizontal.decrease")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.textSecondary)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
            }
            .padding(.horizontal, AppSpacing.md)

            // Transaction Cards
            LazyVStack(spacing: AppSpacing.sm) {
                ForEach(viewModel.filteredExpenses) { expense in
                    SwipeToDelete(content: {
                        TransactionCard(expense: expense, onTap: { selectedExpense = expense })
                    }, onDelete: {
                        viewModel.deleteExpense(expense)
                    })
                    .transition(.asymmetric(
                        insertion: .scale(scale: 0.95).combined(with: .opacity),
                        removal: .scale(scale: 0.95).combined(with: .opacity)
                    ))
                }
            }
            .padding(.horizontal, AppSpacing.md)
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.filteredExpenses)

            // Empty State
            if viewModel.filteredExpenses.isEmpty {
                emptyState
                    .padding(.top, AppSpacing.xl)
            }

        }
        .padding(.bottom, 120) // Space for floating tab bar
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: AppSpacing.md) {
            Image(systemName: "creditcard")
                .font(.system(size: 48, weight: .light))
                .foregroundColor(.textSecondary)

            Text("Нет транзакций")
                .font(AppTypography.body())
                .foregroundColor(.textSecondary)

            Text("Скажите что-нибудь вроде:\n\"Потратил 50 долларов на обед\"")
                .font(AppTypography.small())
                .foregroundColor(.textSecondary.opacity(0.7))
                .multilineTextAlignment(.center)
        }
    }
}

// MARK: - Preview

#Preview {
    ExpensesView(viewModel: ExpensesViewModel())
}
