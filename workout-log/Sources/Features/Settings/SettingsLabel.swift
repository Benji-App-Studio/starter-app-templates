import SwiftUI

/// A settings row title with an optional quiet line under it and an SF Symbol in a fixed column.
struct SettingsLabel: View {
    let title: String
    var detail: String?
    let symbol: String
    var isDestructive = false

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .font(Theme.Icon.row)
                .foregroundStyle(isDestructive ? Theme.danger : Theme.muted)
                .frame(width: Theme.Size.iconCell)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                Text(title)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(isDestructive ? Theme.danger : Theme.ink)
                if let detail {
                    Text(detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
            }
        }
    }
}
