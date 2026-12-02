import SwiftUI

/// A settings row title with an optional second line and a value on the trailing side.
struct SettingsValueRow: View {
    let title: String
    var detail: String?
    var value: String?

    var body: some View {
        AdaptiveStack(columnSpacing: Theme.Spacing.xxs) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title)
                    .foregroundStyle(Theme.ink)
                if let detail {
                    Text(detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
            }
            if let value {
                Spacer(minLength: Theme.Spacing.xs)
                Text(value)
                    .foregroundStyle(Theme.secondary)
                    .monospacedDigit()
            }
        }
        .accessibilityElement(children: .combine)
    }
}
