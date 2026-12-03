import SwiftUI

/// A Settings row: symbol, title, and whatever sits on the right, over a dashed rule.
struct SettingsRow<Trailing: View>: View {
    let symbol: String
    let title: String
    var isDestructive = false
    @ViewBuilder let trailing: Trailing

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: symbol)
                    .font(.system(size: 16))
                    .foregroundStyle(isDestructive ? Theme.over : Theme.accent)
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
            DashedRule()
        }
    }
}

extension SettingsRow where Trailing == SettingsChevron {
    init(symbol: String, title: String, isDestructive: Bool = false) {
        self.init(symbol: symbol, title: title, isDestructive: isDestructive) { SettingsChevron() }
    }
}
