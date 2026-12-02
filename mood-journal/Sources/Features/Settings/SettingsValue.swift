import SwiftUI

/// A Settings line that only reads out a value (status, version), read as one element.
struct SettingsValue: View {
    let title: String
    let systemImage: String
    let value: String

    var body: some View {
        SettingsLine(systemImage: systemImage) {
            HStack(spacing: Theme.Spacing.xs) {
                Text(title)
                Spacer(minLength: Theme.Spacing.xs)
                Text(value)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .monospacedDigit()
                    .lineLimit(1)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
