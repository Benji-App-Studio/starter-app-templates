import SwiftUI

/// A settings row title with its symbol in the leading column, so every label starts on one line.
struct SettingsLabel: View {
    let title: String
    let symbol: String
    /// Destructive rows (delete, reset) are set in the over color, symbol included.
    var isDestructive = false

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .foregroundStyle(isDestructive ? Theme.over : Theme.secondary)
                .frame(width: Theme.Size.leadingColumn)
                .accessibilityHidden(true)
            Text(title)
                .foregroundStyle(isDestructive ? Theme.over : Theme.ink)
        }
        .font(Theme.Typeface.body)
    }
}
