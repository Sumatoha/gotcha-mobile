//
//  MarkdownText.swift
//  Gotcha
//

import SwiftUI

struct MarkdownText: View {
    let text: String
    let baseFont: Font
    let textColor: Color

    init(_ text: String, font: Font = AppTypography.body(), color: Color = .textSecondary) {
        self.text = text
        self.baseFont = font
        self.textColor = color
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(parseLines(), id: \.id) { line in
                lineView(line)
            }
        }
    }

    // MARK: - Line Parsing

    private struct ParsedLine: Identifiable {
        let id = UUID()
        let type: LineType
        let content: String
        let level: Int // For headers (1-3) or list indent
    }

    private enum LineType {
        case header
        case bulletItem
        case numberedItem
        case paragraph
    }

    private func parseLines() -> [ParsedLine] {
        let lines = text.components(separatedBy: "\n")
        var result: [ParsedLine] = []

        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)

            if trimmed.isEmpty {
                continue
            }

            // Check for headers (### Header)
            if trimmed.hasPrefix("###") {
                let content = trimmed.dropFirst(3).trimmingCharacters(in: .whitespaces)
                result.append(ParsedLine(type: .header, content: content, level: 3))
            } else if trimmed.hasPrefix("##") {
                let content = trimmed.dropFirst(2).trimmingCharacters(in: .whitespaces)
                result.append(ParsedLine(type: .header, content: content, level: 2))
            } else if trimmed.hasPrefix("#") {
                let content = trimmed.dropFirst(1).trimmingCharacters(in: .whitespaces)
                result.append(ParsedLine(type: .header, content: content, level: 1))
            }
            // Check for bullet items (- item or * item)
            else if trimmed.hasPrefix("- ") || trimmed.hasPrefix("* ") || trimmed.hasPrefix("• ") {
                let content = String(trimmed.dropFirst(2))
                result.append(ParsedLine(type: .bulletItem, content: content, level: 0))
            }
            // Check for numbered items (1. item)
            else if let range = trimmed.range(of: #"^(\d+)\.\s+"#, options: .regularExpression) {
                let prefix = trimmed[range]
                let content = String(trimmed[range.upperBound...])
                // Extract number from prefix
                let numberStr = prefix.filter { $0.isNumber }
                let number = Int(numberStr) ?? 1
                result.append(ParsedLine(type: .numberedItem, content: content, level: number))
            }
            // Regular paragraph
            else {
                result.append(ParsedLine(type: .paragraph, content: trimmed, level: 0))
            }
        }

        return result
    }

    // MARK: - Line Views

    @ViewBuilder
    private func lineView(_ line: ParsedLine) -> some View {
        switch line.type {
        case .header:
            headerView(line.content, level: line.level)
        case .bulletItem:
            bulletItemView(line.content)
        case .numberedItem:
            numberedItemView(line.content, number: line.level)
        case .paragraph:
            paragraphView(line.content)
        }
    }

    private func headerView(_ content: String, level: Int) -> some View {
        let fontSize: CGFloat = switch level {
        case 1: 22
        case 2: 18
        default: 16
        }

        return inlineMarkdownText(content)
            .font(.system(size: fontSize, weight: .bold))
            .foregroundColor(.textPrimary)
            .padding(.top, level == 1 ? 8 : 4)
    }

    private func bulletItemView(_ content: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text("•")
                .font(baseFont)
                .foregroundColor(.textSecondary)

            inlineMarkdownText(content)
                .font(baseFont)
                .foregroundColor(textColor)
        }
    }

    private func numberedItemView(_ content: String, number: Int) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text("\(number).")
                .font(baseFont)
                .foregroundColor(.textSecondary)
                .frame(minWidth: 20, alignment: .trailing)

            inlineMarkdownText(content)
                .font(baseFont)
                .foregroundColor(textColor)
        }
    }

    private func paragraphView(_ content: String) -> some View {
        inlineMarkdownText(content)
            .font(baseFont)
            .foregroundColor(textColor)
    }

    // MARK: - Inline Markdown

    private func inlineMarkdownText(_ text: String) -> Text {
        // Try to parse inline markdown (**bold**, *italic*)
        if let attributed = try? AttributedString(markdown: text, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)) {
            return Text(attributed)
        }
        return Text(text)
    }
}

// MARK: - Preview

#Preview {
    ScrollView {
        VStack(alignment: .leading, spacing: 20) {
            MarkdownText("""
            # Рецепт Пасты Карбонара

            ## Ингредиенты
            - 400г спагетти
            - 200г гуанчале или бекона
            - 4 яичных желтка
            - 100г пармезана
            - Черный перец

            ## Приготовление
            1. Отварите пасту в подсоленной воде
            2. Обжарьте гуанчале до хрустящей корочки
            3. Смешайте желтки с тертым пармезаном
            4. Соедините пасту с гуанчале
            5. Добавьте яичную смесь **вне огня**

            Подавайте сразу, посыпав *свежим перцем*.
            """)
        }
        .padding()
    }
    .background(Color.appBackground)
}
