//
//  CustomTabBar.swift
//  Gotcha
//

import SwiftUI

// MARK: - Tab Item

enum TabItem: Int, CaseIterable {
    case home = 0
    case notes = 1
    case microphone = 2
    case calendar = 3
    case expenses = 4

    var iconName: String {
        switch self {
        case .home: return "house"
        case .notes: return "doc.text"
        case .microphone: return "mic"
        case .calendar: return "calendar"
        case .expenses: return "creditcard"
        }
    }

    var title: String {
        switch self {
        case .home: return "Главная"
        case .notes: return "Заметки"
        case .microphone: return "Запись"
        case .calendar: return "Календарь"
        case .expenses: return "Расходы"
        }
    }
}

// MARK: - Custom Tab Bar

struct CustomTabBar: View {
    @Binding var selectedTab: TabItem
    var onMicrophoneTap: () -> Void

    // Design constants
    private let tabBarHeight: CGFloat = 70
    private let tabBarCornerRadius: CGFloat = 35
    private let horizontalPadding: CGFloat = 20
    private let bottomPadding: CGFloat = 8
    private let iconSize: CGFloat = 24
    private let microphoneCircleSize: CGFloat = 56

    var body: some View {
        HStack(spacing: 0) {
            ForEach(TabItem.allCases, id: \.self) { tab in
                if tab == .microphone {
                    microphoneButton
                } else {
                    tabButton(for: tab)
                }
            }
        }
        .frame(height: tabBarHeight)
        .background(
            RoundedRectangle(cornerRadius: tabBarCornerRadius, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.5), radius: 30, y: 20)
        )
        .padding(.horizontal, horizontalPadding)
        .padding(.bottom, bottomPadding)
    }

    // MARK: - Tab Button

    private func tabButton(for tab: TabItem) -> some View {
        Button {
            HapticService.selection()
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedTab = tab
            }
        } label: {
            Image(systemName: tab.iconName)
                .font(.system(size: iconSize, weight: .regular))
                .foregroundColor(selectedTab == tab ? .appAccent : .tabInactive)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Microphone Button

    private var microphoneButton: some View {
        Button {
            HapticService.mediumImpact()
            onMicrophoneTap()
        } label: {
            ZStack {
                // Thin orange circle (stroke only, 1pt)
                Circle()
                    .stroke(Color.appAccent, lineWidth: 1)
                    .frame(width: microphoneCircleSize, height: microphoneCircleSize)

                // Mic icon - gray like other inactive icons
                Image(systemName: TabItem.microphone.iconName)
                    .font(.system(size: iconSize, weight: .regular))
                    .foregroundColor(.tabInactive)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()

        // Sample content to show blur effect
        VStack {
            ForEach(0..<10) { i in
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.appAccent.opacity(0.3))
                    .frame(height: 60)
                    .padding(.horizontal, 20)
            }
            Spacer()
        }
        .padding(.top, 100)

        VStack {
            Spacer()
            CustomTabBar(selectedTab: .constant(.home)) {
                print("Microphone tapped")
            }
        }
    }
}
