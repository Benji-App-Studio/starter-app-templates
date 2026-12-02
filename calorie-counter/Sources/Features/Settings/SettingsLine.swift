import SwiftUI

/// The layout every Settings line shares: a 28 pt symbol column, the title, something on the
/// right, at least 44 pt tall, with a hairline under it.
struct SettingsLine<Title: View, Trailing: View>: View {
    let systemImage: String
    var isDestructive = false
    @ViewBuilder let title: Title
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: systemImage)
                .font(Theme.Typeface.body.weight(.semibold))
                .frame(width: Theme.Size.addSquare)
                .accessibilityHidden(true)
            title
                .font(Theme.Typeface.body)
                .frame(maxWidth: .infinity, alignment: .leading)
            trailing
        }
        .foregroundStyle(isDestructive ? Theme.over : Theme.ink)
        .frame(minHeight: Theme.Size.tapTarget)
        .padding(.vertical, Theme.Spacing.xxs)
        .contentShape(.rect)
        .overlay(alignment: .bottom) {
            LabelRule(color: Theme.hairline)
        }
    }
}
