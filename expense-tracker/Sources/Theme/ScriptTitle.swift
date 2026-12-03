import SwiftUI

/// A section title in the signature script: Summary, Income, Expenses. The script's swashes reach
/// past the glyph box, so it gets breathing room on every side and never shrinks below legibility.
struct ScriptTitle: View {
    let text: String
    var font: Font = Theme.Typeface.script
    var color: Color = Theme.ink

    init(_ text: String, font: Font = Theme.Typeface.script, color: Color = Theme.ink) {
        self.text = text
        self.font = font
        self.color = color
    }

    var body: some View {
        Text(text)
            .font(font)
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, Theme.Spacing.xxs)
            .padding(.vertical, Theme.Spacing.xxs)
            .accessibilityAddTraits(.isHeader)
    }
}
