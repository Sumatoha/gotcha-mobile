//
//  Expense.swift
//  Gotcha
//

import Foundation

// MARK: - Expense Category

enum ExpenseCategory: String, Codable, CaseIterable {
    case food = "food"
    case transport = "transport"
    case entertainment = "entertainment"
    case shopping = "shopping"
    case utilities = "utilities"
    case health = "health"
    case other = "other"

    var iconName: String {
        switch self {
        case .food: return "fork.knife"
        case .transport: return "car.fill"
        case .entertainment: return "gamecontroller.fill"
        case .shopping: return "bag.fill"
        case .utilities: return "bolt.fill"
        case .health: return "heart.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }

    var displayName: String {
        switch self {
        case .food: return "Еда"
        case .transport: return "Транспорт"
        case .entertainment: return "Развлечения"
        case .shopping: return "Покупки"
        case .utilities: return "Коммуналка"
        case .health: return "Здоровье"
        case .other: return "Другое"
        }
    }
}

// MARK: - Transaction Status

enum TransactionStatus: String, Codable {
    case success = "success"
    case pending = "pending"
    case failed = "failed"
}

// MARK: - Expense Model

struct Expense: Identifiable, Codable, Equatable {
    let id: String
    var title: String
    var amount: Int
    var currency: String
    var category: ExpenseCategory
    var status: TransactionStatus
    let createdAt: Date

    init(
        id: String = UUID().uuidString,
        title: String,
        amount: Int,
        currency: String = "KZT",
        category: ExpenseCategory,
        status: TransactionStatus = .success,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.amount = amount
        self.currency = currency
        self.category = category
        self.status = status
        self.createdAt = createdAt
    }

    var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = " "
        let formatted = formatter.string(from: NSNumber(value: amount)) ?? "\(amount)"
        return "\(formatted) \(currency)"
    }
}

// MARK: - Sample Data

extension Expense {
    static let sampleExpenses: [Expense] = [
        Expense(title: "Ужин в ресторане", amount: 4500, category: .food),
        Expense(title: "Uber до офиса", amount: 1250, category: .transport),
        Expense(title: "Netflix подписка", amount: 4500, category: .entertainment),
        Expense(title: "Продукты в супермаркете", amount: 15000, category: .food),
        Expense(title: "Кофе в Starbucks", amount: 2800, category: .food),
    ]

    static var totalForMonth: Int {
        sampleExpenses.reduce(0) { $0 + $1.amount }
    }
}
