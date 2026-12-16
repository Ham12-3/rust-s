import SwiftUI

/// Renders one block of lesson content.
struct LessonBlockView: View {
    let block: LessonBlock

    var body: some View {
        switch block {
        case .heading(let title):
            Text(title)
                .font(.title3.bold())
                .padding(.top, 8)
                .accessibilityAddTraits(.isHeader)

        case .text(let content):
            Text(Self.markdown(content))
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)

        case .code(let code, let caption):
            CodeBlockView(code: code, caption: caption)

        case .tip(let content):
            Callout(text: content, symbol: "lightbulb.fill", color: .green, title: "Tip")

        case .warning(let content):
            Callout(text: content, symbol: "exclamationmark.triangle.fill", color: .orange, title: "Watch out")
        }
    }

    /// Parses inline Markdown (**bold**, `code`) and keeps line breaks.
    static func markdown(_ string: String) -> AttributedString {
        let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        return (try? AttributedString(markdown: string, options: options)) ?? AttributedString(string)
    }
}

private struct Callout: View {
    let text: String
    let symbol: String
    let color: Color
    let title: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol)
                .foregroundStyle(color)
                .font(.headline)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.bold())
                    .foregroundStyle(color)
                Text(LessonBlockView.markdown(text))
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}
