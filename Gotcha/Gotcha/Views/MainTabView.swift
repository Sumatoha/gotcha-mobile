//
//  MainTabView.swift
//  Gotcha
//

import SwiftUI

// MARK: - Main Tab View

struct MainTabView: View {
    @State private var selectedTab: TabItem = .home
    @State private var showRecordingOverlay = false
    @State private var aiResponse: String?
    @State private var showErrorAlert = false
    @State private var errorMessage = ""

    @StateObject private var homeViewModel = HomeViewModel()
    @StateObject private var notesViewModel = NotesViewModel()
    @StateObject private var calendarViewModel = CalendarViewModel()
    @StateObject private var expensesViewModel = ExpensesViewModel()

    var body: some View {
        ZStack {
            // Background
            Color.appBackground
                .ignoresSafeArea()

            // Tab Content (full screen, scrolls under tab bar)
            tabContent
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Custom Tab Bar (floating overlay)
            VStack {
                Spacer()
                CustomTabBar(selectedTab: $selectedTab) {
                    showRecordingOverlay = true
                }
            }

            // Recording Overlay
            if showRecordingOverlay {
                RecordingOverlay(isPresented: $showRecordingOverlay)
            }

            // AI Response Popup
            if let response = aiResponse {
                AIResponsePopup(response: response) {
                    aiResponse = nil
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .aiResponseReceived)) { notification in
            if let response = notification.userInfo?["response"] as? String {
                // Small delay to let recording overlay dismiss
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    aiResponse = response
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .apiErrorReceived)) { notification in
            if let error = notification.userInfo?["error"] as? String {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    errorMessage = error
                    showErrorAlert = true
                    HapticService.error()
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .switchToTab)) { notification in
            if let tabIndex = notification.userInfo?["tab"] as? Int,
               let tab = TabItem(rawValue: tabIndex) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedTab = tab
                }
            }
        }
        .alert("Ошибка", isPresented: $showErrorAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }

    // MARK: - Tab Content

    @ViewBuilder
    private var tabContent: some View {
        switch selectedTab {
        case .home:
            HomeView(viewModel: homeViewModel, calendarViewModel: calendarViewModel, onRecordTap: {
                showRecordingOverlay = true
            })
            .transition(.opacity)

        case .notes:
            NotesView(viewModel: notesViewModel)
                .transition(.opacity)

        case .microphone:
            // Microphone tab shows recording overlay instead
            HomeView(viewModel: homeViewModel, calendarViewModel: calendarViewModel, onRecordTap: {
                showRecordingOverlay = true
            })

        case .calendar:
            CalendarView(viewModel: calendarViewModel)
                .transition(.opacity)

        case .expenses:
            ExpensesView(viewModel: expensesViewModel)
                .transition(.opacity)
        }
    }
}

// MARK: - Preview

#Preview {
    MainTabView()
}
