import SwiftUI

/// A Settings row: a symbol in its own colour, the title, and whatever sits on the right, over a
/// solid hairline.
struct SettingsRow<Trailing: View>: View {
    let symbol: String
    var tint: Color = Theme.accent
    let title: String
    var isDestructive = false
    @ViewBuilder let trailing: Trailing

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: symbol)
                    .font(.system(size: 17))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(isDestructive ? Theme.over : tint)
                    .frame(width: 24)
                    .accessibilityHidden(true)
                Text(title)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(isDestructive ? Theme.over : Theme.ink)
                Spacer(minLength: Theme.Spacing.xs)
                trailing
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
            .frame(minHeight: Theme.Size.row)
            .contentShape(.rect)
            HairlineRule()
        }
    }
}

extension SettingsRow where Trailing == SettingsChevron {
    init(symbol: String, tint: Color = Theme.accent, title: String, isDestructive: Bool = false) {
        self.init(symbol: symbol, tint: tint, title: title, isDestructive: isDestructive) { SettingsChevron() }
    }
}
