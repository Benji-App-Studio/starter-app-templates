import SwiftUI

/// The shape every Settings line shares, set on the page like a journal's ruled line: a symbol in a
/// fixed column, the content, at least 44 pt tall, and a hairline under it. No card, no fill.
struct SettingsLine<Content: View>: View {
    let systemImage: String
    var isDestructive = false
    @ViewBuilder let content: Content

    @ScaledMetric(relativeTo: .body) private var symbolWidth = Theme.Size.settingsSymbol

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: systemImage)
                .font(Theme.Typeface.body)
                .foregroundStyle(isDestructive ? Theme.danger : Theme.secondary)
                .frame(width: symbolWidth)
                .accessibilityHidden(true)
            content
                .font(Theme.Typeface.body)
                .foregroundStyle(isDestructive ? Theme.danger : Theme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minHeight: Theme.Size.tapTarget)
        .padding(.vertical, Theme.Spacing.xxs)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Theme.hairline)
                .frame(height: Theme.Size.hairline)
        }
        .contentShape(.rect)
    }
}
