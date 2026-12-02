import SwiftUI

/// What a Settings row shows: the symbol, the title, an optional value on the right and an
/// optional trailing symbol (an arrow for a link that leaves the app). Destructive rows are red.
struct SettingsRowContent: View {
    let title: String
    let symbol: String
    var value: String?
    var accessory: String?
    var isDestructive = false

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            SettingsIcon(symbol: symbol, tint: isDestructive ? Theme.danger : Theme.muted)
            Text(title)
                .font(Theme.Typeface.body)
                .foregroundStyle(isDestructive ? Theme.danger : Theme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let value {
                Text(value)
                    .font(Theme.Typeface.body)
                    .monospacedDigit()
                    .foregroundStyle(Theme.muted)
                    .lineLimit(1)
            }
            if let accessory {
                Image(systemName: accessory)
                    .font(Theme.Typeface.caption.weight(.semibold))
                    .foregroundStyle(Theme.muted)
                    .accessibilityHidden(true)
            }
        }
        .settingsRow()
        .contentShape(.rect)
    }
}
