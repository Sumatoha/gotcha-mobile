//
//  EventCard.swift
//  Gotcha
//

import SwiftUI

// MARK: - Event Card

struct EventCard: View {
    let event: CalendarEvent
    var onTap: (() -> Void)?

    // Design constants
    private let cardPadding: CGFloat = 16
    private let cardCornerRadius: CGFloat = 16
    private let titleSize: CGFloat = 17
    private let detailSize: CGFloat = 15
    private let iconSize: CGFloat = 14
    private let iconSpacing: CGFloat = 8
    private let detailSpacing: CGFloat = 4
    private let firstDetailTopSpacing: CGFloat = 8

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Title
            Text(event.title)
                .font(.system(size: titleSize, weight: .semibold))
                .foregroundColor(.textPrimary)
                .lineLimit(2)

            // Location
            if let location = event.location {
                HStack(spacing: iconSpacing) {
                    Image(systemName: "location.fill")
                        .font(.system(size: iconSize))
                        .foregroundColor(.textSecondary)

                    Text(location)
                        .font(.system(size: detailSize))
                        .foregroundColor(.textSecondary)
                        .lineLimit(1)
                }
                .padding(.top, firstDetailTopSpacing)
            }

            // Participants
            if !event.participants.isEmpty {
                HStack(spacing: iconSpacing) {
                    Image(systemName: "person.2.fill")
                        .font(.system(size: iconSize))
                        .foregroundColor(.textSecondary)

                    Text(event.participantsString)
                        .font(.system(size: detailSize))
                        .foregroundColor(.textSecondary)
                        .lineLimit(1)
                }
                .padding(.top, event.location != nil ? detailSpacing : firstDetailTopSpacing)
            }

            // Date (only for non-today events in upcoming section)
            if !event.isToday {
                HStack(spacing: iconSpacing) {
                    Image(systemName: "clock.fill")
                        .font(.system(size: iconSize))
                        .foregroundColor(.textSecondary)

                    Text(event.formattedDate)
                        .font(.system(size: detailSize))
                        .foregroundColor(.textSecondary)
                }
                .padding(.top, (event.location != nil || !event.participants.isEmpty) ? detailSpacing : firstDetailTopSpacing)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(cardPadding)
        .background(
            RoundedRectangle(cornerRadius: cardCornerRadius, style: .continuous)
                .fill(Color.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: cardCornerRadius, style: .continuous)
                        .stroke(Color.cardBorder, lineWidth: 1)
                )
        )
        .contentShape(Rectangle())
        .onTapGesture {
            HapticService.lightImpact()
            onTap?()
        }
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()

        VStack(spacing: 24) {
            EventCard(event: CalendarEvent.sampleEvents[0])
            EventCard(event: CalendarEvent.sampleEvents[1])
        }
        .padding(20)
    }
}
