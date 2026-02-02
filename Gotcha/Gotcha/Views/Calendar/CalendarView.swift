//
//  CalendarView.swift
//  Gotcha
//

import SwiftUI

// MARK: - Calendar View

struct CalendarView: View {
    @ObservedObject var viewModel: CalendarViewModel
    @State private var selectedEvent: CalendarEvent?
    @State private var showAddEvent = false

    // Design constants
    private let screenPadding: CGFloat = 20
    private let timelineLeftPadding: CGFloat = 24
    private let dotSize: CGFloat = 8
    private let dotToTextSpacing: CGFloat = 12
    private let cardLeftOffset: CGFloat = 44
    private let timeToCardSpacing: CGFloat = 12
    private let cardSpacing: CGFloat = 24
    private let sectionTopSpacing: CGFloat = 32

    var body: some View {
        VStack(spacing: 0) {
            // Header
            header
                .padding(.horizontal, screenPadding)
                .padding(.top, AppSpacing.md)

            // Content
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Spacer for fade effect
                    Color.clear.frame(height: 20)

                    // Today Section
                    if !viewModel.todayEvents.isEmpty {
                        timelineSection(
                            title: "СЕГОДНЯ",
                            events: viewModel.todayEvents
                        )
                        .padding(.top, AppSpacing.md)
                    }

                    // Upcoming Section
                    if !viewModel.upcomingEvents.isEmpty {
                        VStack(alignment: .leading, spacing: AppSpacing.md) {
                            Text("ПРЕДСТОЯЩИЕ")
                                .labelStyle(color: .textSecondary)
                                .padding(.leading, screenPadding)
                                .padding(.top, sectionTopSpacing)

                            ForEach(viewModel.upcomingEvents) { event in
                                SwipeToDelete(content: {
                                    EventCard(event: event, onTap: { selectedEvent = event })
                                }, onDelete: {
                                    viewModel.deleteEvent(event)
                                })
                                .padding(.horizontal, screenPadding)
                            }
                        }
                    }

                    // Empty State
                    if viewModel.todayEvents.isEmpty && viewModel.upcomingEvents.isEmpty {
                        emptyState
                            .padding(.top, 100)
                    }
                }
                .padding(.bottom, 120) // Space for floating tab bar
            }
            .refreshable {
                await viewModel.refresh()
            }
            .topFadeEffect()
        }
        .background(Color.appBackground)
        .fullScreenCover(item: $selectedEvent) { event in
            EventDetailView(event: event, viewModel: viewModel)
        }
        .sheet(isPresented: $showAddEvent) {
            AddEventSheet(viewModel: viewModel)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text("Календарь")
                    .screenTitleStyle()

                Text(viewModel.currentMonthYear)
                    .labelStyle()
            }

            Spacer()

            // Add Button
            Button {
                HapticService.lightImpact()
                showAddEvent = true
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

    // MARK: - Timeline Section

    private func timelineSection(title: String, events: [CalendarEvent]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(events.enumerated()), id: \.element.id) { index, event in
                VStack(alignment: .leading, spacing: 0) {
                    // Time label with dot
                    HStack(alignment: .center, spacing: dotToTextSpacing) {
                        // Timeline with dot
                        ZStack {
                            // Vertical line
                            if events.count > 1 {
                                Rectangle()
                                    .fill(Color.cardBorder)
                                    .frame(width: 1)
                                    .frame(maxHeight: .infinity)
                            }

                            // Dot
                            Circle()
                                .fill(Color.appAccent)
                                .frame(width: dotSize, height: dotSize)
                        }
                        .frame(width: dotSize)

                        // Time text
                        Text("\(title), \(event.formattedTime)")
                            .font(.system(size: 13, weight: .semibold))
                            .tracking(2)
                            .textCase(.uppercase)
                            .foregroundColor(.appAccent)
                    }
                    .padding(.leading, timelineLeftPadding)
                    .padding(.top, index == 0 ? 0 : sectionTopSpacing)

                    // Event card
                    SwipeToDelete(content: {
                        EventCard(event: event, onTap: { selectedEvent = event })
                    }, onDelete: {
                        viewModel.deleteEvent(event)
                    })
                    .padding(.leading, cardLeftOffset)
                    .padding(.trailing, screenPadding)
                    .padding(.top, timeToCardSpacing)
                }
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: AppSpacing.md) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 48, weight: .light))
                .foregroundColor(.textSecondary)

            Text("Нет событий")
                .font(AppTypography.body())
                .foregroundColor(.textSecondary)

            Text("Скажите что-нибудь вроде:\n\"Напомни о встрече завтра в 10\"")
                .font(AppTypography.small())
                .foregroundColor(.textSecondary.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, screenPadding)
    }
}

// MARK: - Preview

#Preview {
    CalendarView(viewModel: CalendarViewModel())
}
