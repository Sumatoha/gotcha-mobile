//
//  HomeViewModel.swift
//  Gotcha
//

import Combine
import Foundation

// MARK: - Home View Model

@MainActor
final class HomeViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published var nextEvent: CalendarEvent?
    @Published var todayExpensesTotal: Int = 0
    @Published var todayExpensesCurrency: String = "KZT"
    @Published var isLoading = false

    var userName: String {
        AuthViewModel.shared.currentUser?.name ?? "Гость"
    }

    var formattedTodayExpenses: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = " "
        let formatted = formatter.string(from: NSNumber(value: todayExpensesTotal)) ?? "\(todayExpensesTotal)"
        return "\(formatted) \(todayExpensesCurrency)"
    }

    private var userId: String? {
        AuthViewModel.shared.currentUser?.id
    }

    // MARK: - Services

    private let apiService: APIServiceProtocol

    // MARK: - Cancellables

    private var cancellables = Set<AnyCancellable>()
    private var refreshTimer: Timer?

    // MARK: - Init

    init(apiService: APIServiceProtocol = APIService.shared) {
        self.apiService = apiService
        loadData()
        setupNotificationObservers()
        setupRefreshTimer()
    }

    deinit {
        refreshTimer?.invalidate()
    }

    // MARK: - Setup

    private func setupNotificationObservers() {
        NotificationCenter.default.publisher(for: .calendarDidChange)
            .merge(with: NotificationCenter.default.publisher(for: .dataDidChange))
            .merge(with: NotificationCenter.default.publisher(for: .expensesDidChange))
            .debounce(for: .milliseconds(500), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                Task { await self?.refresh() }
            }
            .store(in: &cancellables)
    }

    private func setupRefreshTimer() {
        // Refresh every 5 minutes to update next event display
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateNextEvent()
            }
        }
    }

    // MARK: - Public Methods

    func loadData() {
        guard let userId = userId else {
            nextEvent = nil
            todayExpensesTotal = 0
            return
        }

        Task {
            isLoading = true
            await loadCalendarEvents(userId: userId)
            await loadTodayExpenses(userId: userId)
            isLoading = false
        }
    }

    func refresh() async {
        guard let userId = userId else { return }

        isLoading = true
        await loadCalendarEvents(userId: userId)
        await loadTodayExpenses(userId: userId)
        isLoading = false
    }

    // MARK: - Private Data Loading

    private func loadCalendarEvents(userId: String) async {
        do {
            let response = try await apiService.getCalendarEvents(userId: userId, date: nil)
            cachedEvents = response.map { CalendarEvent(from: $0) }
            updateNextEvent()
        } catch is CancellationError {
            // Ignore
        } catch let error as NSError where error.code == -999 {
            // Ignore cancelled
        } catch {
            print("Failed to load calendar events: \(error)")
            nextEvent = nil
        }
    }

    private func loadTodayExpenses(userId: String) async {
        do {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM"
            let currentMonth = formatter.string(from: Date())

            let response = try await apiService.getExpenses(userId: userId, month: currentMonth)
            let allExpenses = response.transactions.map { Expense(from: $0) }

            // Filter for today's expenses
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: Date())
            let todayExpenses = allExpenses.filter { calendar.isDate($0.createdAt, inSameDayAs: today) }

            todayExpensesTotal = todayExpenses.reduce(0) { $0 + $1.amount }
            todayExpensesCurrency = response.currency
        } catch is CancellationError {
            // Ignore
        } catch let error as NSError where error.code == -999 {
            // Ignore cancelled
        } catch {
            print("Failed to load today's expenses: \(error)")
        }
    }

    // MARK: - Private Methods

    /// Cached events to avoid API calls on timer refresh
    private var cachedEvents: [CalendarEvent] = []

    /// Updates nextEvent based on current time (called by timer)
    private func updateNextEvent() {
        let now = Date()
        // Find next event that hasn't started yet (or started less than 5 min ago)
        let buffer = TimeInterval(-5 * 60) // 5 min grace period after event starts
        nextEvent = cachedEvents
            .filter { $0.date > now.addingTimeInterval(buffer) }
            .sorted { $0.date < $1.date }
            .first
    }
}
