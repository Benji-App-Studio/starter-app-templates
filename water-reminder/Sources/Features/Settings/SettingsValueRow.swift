import SwiftUI

/// A tappable settings row: a symbol and title, an optional line under it, and its value on the right.
struct SettingsValueRow: View {
    let title: String
    let systemImage: String
    var subtitle: String?
    let value: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Label {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(title)
                            .foregroundStyle(Theme.ink)
                        if let subtitle {
                            Text(subtitle)
                                .font(Theme.Typeface.subheadline)
                                .foregroundStyle(Theme.secondary)
                        }
                    }
                } icon: {
                    Image(systemName: systemImage)
                        .foregroundStyle(Theme.secondary)
                }
                Spacer(minLength: Theme.Spacing.xs)
                Text(value)
                    .monospacedDigit()
                    .foregroundStyle(Theme.secondary)
            }
            .contentShape(.rect)
        }
        .accessibilityElement(children: .combine)
    }
}
