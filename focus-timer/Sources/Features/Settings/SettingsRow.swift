import SwiftUI

/// One Settings row: an icon in a fixed column so every title starts on one line, the title, and on
/// the trailing side a value or a small glyph (an arrow for links that leave the app).
struct SettingsRow: View {
    let title: String
    let systemImage: String
    var value: String?
    var trailingSymbol: String?
    var tint = Theme.ink

    var body: some View {
        AdaptiveStack(columnSpacing: Theme.Spacing.xxs) {
            Label {
                Text(title)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(tint)
            } icon: {
                Image(systemName: systemImage)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(tint == Theme.ink ? Theme.secondary : tint)
                    .frame(width: Theme.Size.rowIcon)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let value {
                Text(value)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                    .monospacedDigit()
            }
            if let trailingSymbol {
                Image(systemName: trailingSymbol)
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.muted)
                    .accessibilityHidden(true)
            }
        }
        .frame(minHeight: Theme.Size.row)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
