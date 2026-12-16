import SwiftUI

/// One account list line: serif label, an optional SF subtitle under it, an optional SF value on the
/// right, and a chevron when the row opens another screen.
struct AccountRowLabel: View {
    let title: String
    var subtitle: String?
    var value: String?
    var chevron = true

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Theme.Typeface.rowLabel)
                    .foregroundStyle(Theme.ink)
                if let subtitle {
                    Text(subtitle)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: Theme.Spacing.xs)
            if let value {
                Text(value)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.trailing)
                    .monospacedDigit()
            }
            if chevron {
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Theme.muted)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.vertical, Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.row)
        .contentShape(.rect)
    }
}
