//
//  HomeView.swift
//  Gotcha
//

import SwiftUI

// MARK: - Home View

struct HomeView: View {
    @ObservedObject var viewModel: HomeViewModel
    @ObservedObject var calendarViewModel: CalendarViewModel
    @EnvironmentObject var themeManager: ThemeManager
    var onRecordTap: () -> Void

    @State private var isPulsing = false
    @State private var showProfile = false
    @State private var selectedEvent: CalendarEvent?

    var body: some View {
        VStack(spacing: 0) {
            // Navigation Bar
            navigationBar

            // Content
            ScrollView(showsIndicators: false) {
                VStack(spacing: AppSpacing.xl) {
                    // Greeting Section
                    greetingSection
                        .padding(.top, 20)

                    // Record Button
                    recordButton
                        .padding(.vertical, AppSpacing.xxl)

                    // Widgets Section
                    widgetsSection
                        .padding(.horizontal, AppSpacing.md)
                }
                .padding(.bottom, 120) // Space for floating tab bar
            }
        }
        .background(Color.appBackground)
        .sheet(isPresented: $showProfile) {
            ProfileView(authViewModel: AuthViewModel.shared)
                .environmentObject(themeManager)
                .preferredColorScheme(themeManager.colorScheme)
        }
        .fullScreenCover(item: $selectedEvent) { event in
            EventDetailView(event: event, viewModel: calendarViewModel)
        }
    }

    // MARK: - Navigation Bar

    private var navigationBar: some View {
        HStack {
            // Empty space for balance
            Color.clear
                .frame(width: 32, height: 32)

            Spacer()

            // Title
            Text("GOTCHA")
                .font(.system(size: 13, weight: .semibold))
                .tracking(3)
                .foregroundColor(.textSecondary)

            Spacer()

            // Profile Button
            Button {
                HapticService.lightImpact()
                showProfile = true
            } label: {
                Image(systemName: "person.circle")
                    .font(.system(size: 24, weight: .light))
                    .foregroundColor(.textSecondary)
            }
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.vertical, AppSpacing.md)
    }

    // MARK: - Greeting Section

    private var greetingSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Text("ПРИВЕТ, \(viewModel.userName.uppercased())")
                .labelStyle()

            Text("Слушаю вас.")
                .font(AppTypography.greeting())
                .foregroundColor(.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, AppSpacing.lg)
    }

    // MARK: - Widgets Section

    private var widgetsSection: some View {
        VStack(spacing: AppSpacing.md) {
            // Day Plan Card (always visible)
            DayPlanCard(event: viewModel.nextEvent) {
                if let event = viewModel.nextEvent {
                    selectedEvent = event
                }
            }

            // Day Expenses Card (always visible)
            DayExpensesCard(
                amount: viewModel.formattedTodayExpenses,
                hasExpenses: viewModel.todayExpensesTotal > 0
            ) {
                // Switch to expenses tab
                NotificationCenter.default.post(
                    name: .switchToTab,
                    object: nil,
                    userInfo: ["tab": TabItem.expenses.rawValue]
                )
            }
        }
    }

    // MARK: - Record Button

    private var recordButton: some View {
        Button {
            onRecordTap()
        } label: {
            ZStack {
                // Pulse animation circles
                Circle()
                    .stroke(Color.appAccent.opacity(0.3), lineWidth: 2)
                    .frame(width: 200, height: 200)
                    .scaleEffect(isPulsing ? 1.15 : 1.0)
                    .opacity(isPulsing ? 0 : 0.6)

                Circle()
                    .stroke(Color.appAccent.opacity(0.2), lineWidth: 1)
                    .frame(width: 220, height: 220)
                    .scaleEffect(isPulsing ? 1.2 : 1.0)
                    .opacity(isPulsing ? 0 : 0.4)

                // Accent outline circle
                Circle()
                    .stroke(Color.appAccent.opacity(0.4), lineWidth: 1.5)
                    .frame(width: 186, height: 186)

                // Main button
                Circle()
                    .fill(Color.cardBackground)
                    .frame(width: 180, height: 180)
                    .overlay(
                        Circle()
                            .stroke(Color.appAccent.opacity(0.2), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.15), radius: 20, y: 8)

                // Waveform icon
                Image(systemName: "waveform")
                    .font(.system(size: 48, weight: .light))
                    .foregroundColor(.appAccent)
            }
        }
        .buttonStyle(ScaleButtonStyle())
        .onAppear {
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                isPulsing = true
            }
        }
    }
}

// MARK: - Scale Button Style

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - Preview

#Preview {
    HomeView(viewModel: HomeViewModel(), calendarViewModel: CalendarViewModel()) {
        print("Record tapped")
    }
    .environmentObject(ThemeManager.shared)
}
