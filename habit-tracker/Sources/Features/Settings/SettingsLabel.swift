import SwiftUI

/// A settings row title with its symbol and, optionally, a quieter line under it.
struct SettingsLabel: View {
    let title: String
    var detail: String?
    let symbol: String
    var isDestructive = false

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs / 2) {
                Text(title)
                    .foregroundStyle(isDestructive ? Theme.danger : Theme.ink)
                if let detail {
                    Text(detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
            }
        } icon: {
            Image(systemName: symbol)
                .foregroundStyle(isDestructive ? Theme.danger : Theme.accent)
        }
    }
}
