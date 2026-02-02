//
//  ExpensesViewModel.swift
//  Gotcha
//

import Combine
import Foundation

// MARK: - Expenses View Model

@MainActor
final class ExpensesViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published var expenses: [Expense] = []
    @Published var selectedCategory: ExpenseCategory?
    @Published var isLoading = false
    @Published var totalAmount: Int = 0
    @Published var currency: String = "KZT"

    // MARK: - Computed Properties

    var formattedTotal: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = " "
        let formatted = formatter.string(from: NSNumber(value: totalAmount)) ?? "\(totalAmount)"
        return "\(formatted) \(currency)"
    }

    var filteredExpenses: [Expense] {
        if let category = selectedCategory {
            return expenses.filter { $0.category == category }
        }
        return expenses
    }

    var currentMonthName: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "LLLL"
        return formatter.string(from: Date()).uppercased()
    }

    var currentMonth: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM"
        return formatter.string(from: Date())
    }

    var expensesByCategory: [ExpenseCategory: Int] {
        Dictionary(grouping: expenses, by: { $0.category })
            .mapValues { $0.reduce(0) { $0 + $1.amount } }
    }

    private var userId: String? {
        AuthViewModel.shared.currentUser?.id
    }

    // MARK: - Services

    private let apiService = APIService.shared

    // MARK: - Cancellables

    private var cancellables = Set<AnyCancellable>()

    // MARK: - Init

    init() {
        loadData()
        setupNotificationObservers()
    }

    // MARK: - Setup

    private func setupNotificationObservers() {
        NotificationCenter.default.publisher(for: .expensesDidChange)
            .merge(with: NotificationCenter.default.publisher(for: .dataDidChange))
            .debounce(for: .milliseconds(500), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                Task { await self?.refresh() }
            }
            .store(in: &cancellables)
    }

    // MARK: - Public Methods

    func loadData() {
        guard let userId = userId else {
            expenses = []
            return
        }

        isLoading = true

        Task {
            do {
                let response = try await apiService.getExpenses(userId: userId, month: currentMonth)
                expenses = response.transactions.map { Expense(from: $0) }
                totalAmount = response.total
                currency = response.currency
                isLoading = false
            } catch {
                print("Failed to load expenses: \(error)")
                isLoading = false
            }
        }
    }

    func addExpense(_ expense: Expense) {
        guard let userId = userId else { return }

        expenses.insert(expense, at: 0)
        totalAmount += expense.amount
        HapticService.success()

        Task {
            do {
                let response = try await apiService.createExpense(
                    userId: userId,
                    title: expense.title,
                    amount: expense.amount,
                    category: expense.category.rawValue
                )
                // Update with server response
                if let index = expenses.firstIndex(where: { $0.id == expense.id }) {
                    expenses[index] = Expense(from: response)
                }
            } catch {
                // Remove on error
                expenses.removeAll { $0.id == expense.id }
                totalAmount -= expense.amount
                print("Failed to create expense: \(error)")
            }
        }
    }

    func updateExpense(_ expense: Expense, title: String, amount: Int, category: ExpenseCategory) {
        guard let index = expenses.firstIndex(where: { $0.id == expense.id }) else { return }

        let oldExpense = expenses[index]
        let amountDiff = amount - oldExpense.amount

        // Optimistic update
        expenses[index].title = title
        expenses[index].amount = amount
        expenses[index].category = category
        totalAmount += amountDiff

        Task {
            do {
                let response = try await apiService.updateExpense(
                    id: expense.id,
                    title: title,
                    amount: amount,
                    category: category.rawValue
                )
                // Update with server response
                if let idx = self.expenses.firstIndex(where: { $0.id == expense.id }) {
                    self.expenses[idx] = Expense(from: response)
                }
            } catch {
                // Revert on error
                if let idx = self.expenses.firstIndex(where: { $0.id == expense.id }) {
                    self.expenses[idx] = oldExpense
                    self.totalAmount -= amountDiff
                }
                print("Failed to update expense: \(error)")
            }
        }
    }

    func deleteExpense(_ expense: Expense) {
        expenses.removeAll { $0.id == expense.id }
        totalAmount -= expense.amount
        HapticService.lightImpact()

        Task {
            do {
                try await apiService.deleteExpense(id: expense.id)
            } catch {
                // Re-add on error
                expenses.insert(expense, at: 0)
                totalAmount += expense.amount
                print("Failed to delete expense: \(error)")
            }
        }
    }

    func filterByCategory(_ category: ExpenseCategory?) {
        selectedCategory = category
        HapticService.selection()
    }

    func refresh() async {
        guard let userId = userId else { return }

        isLoading = true
        do {
            let response = try await apiService.getExpenses(userId: userId, month: currentMonth)
            expenses = response.transactions.map { Expense(from: $0) }
            totalAmount = response.total
            currency = response.currency
        } catch is CancellationError {
            // Ignore cancellation - view might be transitioning
        } catch let error as NSError where error.code == -999 {
            // Ignore cancelled URL requests
        } catch {
            print("Failed to refresh expenses: \(error)")
        }
        isLoading = false
    }
}

// MARK: - Expense Extension for API Response

extension Expense {
    init(from response: ExpenseResponse) {
        self.id = response.id
        self.title = response.title
        self.amount = response.amount
        self.currency = response.currency
        self.category = ExpenseCategory(rawValue: response.category) ?? .other
        self.status = .success
        self.createdAt = response.createdAt
    }
}
