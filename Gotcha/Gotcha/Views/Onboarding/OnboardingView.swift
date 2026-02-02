//
//  OnboardingView.swift
//  Gotcha
//

import SwiftUI

// MARK: - Onboarding Page Model

struct OnboardingPage: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let subtitle: String
    let examples: [String]
    let color: Color
}

// MARK: - Onboarding View

struct OnboardingView: View {
    @Binding var isPresented: Bool
    @State private var currentPage = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "waveform",
            title: "Голосовой помощник",
            subtitle: "Gotcha понимает естественную речь.\nПросто скажи что нужно сделать.",
            examples: [
                "Нажми на кнопку микрофона",
                "Говори как обычно",
                "Gotcha сделает остальное"
            ],
            color: .appAccent
        ),
        OnboardingPage(
            icon: "list.bullet.rectangle",
            title: "Заметки и списки",
            subtitle: "Создавай заметки, списки покупок,\nидеи — всё голосом.",
            examples: [
                "«Создай список продуктов: молоко, хлеб, яйца»",
                "«Запиши идею: сделать приложение»",
                "«Добавь в список продуктов сыр»"
            ],
            color: .blue
        ),
        OnboardingPage(
            icon: "calendar",
            title: "Календарь",
            subtitle: "Планируй встречи и события.\nСинхронизация с Google Calendar.",
            examples: [
                "«Встреча завтра в 10 утра в офисе»",
                "«Созвон с Арманом в пятницу в 15:00»",
                "«Удали встречу сегодня в 6 вечера»"
            ],
            color: .orange
        ),
        OnboardingPage(
            icon: "creditcard",
            title: "Расходы",
            subtitle: "Отслеживай траты простым голосом.\nВсё автоматически категоризируется.",
            examples: [
                "«Потратил 5000 на продукты»",
                "«Такси 1500 тенге»",
                "«Обед в кафе 3200»"
            ],
            color: .green
        ),
        OnboardingPage(
            icon: "sparkles",
            title: "AI генерация",
            subtitle: "Gotcha может генерировать контент:\nрецепты, инструкции, тексты.",
            examples: [
                "«Запиши рецепт борща»",
                "«Напиши план тренировки на неделю»",
                "«Составь чек-лист для путешествия»"
            ],
            color: .purple
        ),
        OnboardingPage(
            icon: "questionmark.circle",
            title: "Вопросы",
            subtitle: "Спрашивай что угодно —\nGotcha ответит.",
            examples: [
                "«Какая погода в Алматы?»",
                "«Сколько километров до Луны?»",
                "«Что приготовить на ужин?»"
            ],
            color: .pink
        )
    ]

    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    Button {
                        completeOnboarding()
                    } label: {
                        Text("Пропустить")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.textSecondary)
                    }
                    .padding(.trailing, 20)
                    .padding(.top, 16)
                }

                // Page content
                TabView(selection: $currentPage) {
                    ForEach(Array(pages.enumerated()), id: \.element.id) { index, page in
                        OnboardingPageView(page: page)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                // Page indicator
                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Circle()
                            .fill(currentPage == index ? Color.appAccent : Color.textSecondary.opacity(0.3))
                            .frame(width: 8, height: 8)
                            .animation(.easeInOut(duration: 0.2), value: currentPage)
                    }
                }
                .padding(.bottom, 24)

                // Action button
                Button {
                    if currentPage < pages.count - 1 {
                        withAnimation {
                            currentPage += 1
                        }
                    } else {
                        completeOnboarding()
                    }
                } label: {
                    Text(currentPage < pages.count - 1 ? "Далее" : "Начать")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.appAccent)
                        .cornerRadius(16)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
    }

    private func completeOnboarding() {
        HapticService.mediumImpact()
        UserDefaults.standard.set(true, forKey: "hasSeenOnboarding")
        isPresented = false
    }
}

// MARK: - Onboarding Page View

struct OnboardingPageView: View {
    let page: OnboardingPage

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            // Icon
            ZStack {
                Circle()
                    .fill(page.color.opacity(0.15))
                    .frame(width: 100, height: 100)

                Image(systemName: page.icon)
                    .font(.system(size: 40, weight: .light))
                    .foregroundColor(page.color)
            }

            // Title
            Text(page.title)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.textPrimary)
                .multilineTextAlignment(.center)

            // Subtitle
            Text(page.subtitle)
                .font(.system(size: 16))
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            // Examples
            VStack(alignment: .leading, spacing: 12) {
                ForEach(page.examples, id: \.self) { example in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "mic.fill")
                            .font(.system(size: 14))
                            .foregroundColor(page.color)
                            .frame(width: 24, height: 24)
                            .background(page.color.opacity(0.15))
                            .clipShape(Circle())

                        Text(example)
                            .font(.system(size: 15))
                            .foregroundColor(.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.cardBorder, lineWidth: 1)
                    )
            )
            .padding(.horizontal, 24)
            .padding(.top, 16)

            Spacer()
            Spacer()
        }
    }
}

// MARK: - Preview

#Preview {
    OnboardingView(isPresented: .constant(true))
}
