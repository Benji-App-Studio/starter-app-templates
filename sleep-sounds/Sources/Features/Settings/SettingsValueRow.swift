import SwiftUI

/// A settings row that shows its current value on the right: a title, one line under it, the value.
struct SettingsValueRow: View {
    let title: String
    let detail: String
    let value: String

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                Text(detail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(value)
                .font(Theme.Typeface.callout)
                .monospacedDigit()
                .foregroundStyle(Theme.muted)
                .contentTransition(.numericText())
        }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
