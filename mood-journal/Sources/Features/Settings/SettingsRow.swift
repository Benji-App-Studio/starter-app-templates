import SwiftUI

/// A tappable Settings line: the title, an optional value, and an optional symbol on the right (a
/// chevron for a sheet, an arrow for a link that leaves the app).
struct SettingsRow: View {
    let title: String
    let systemImage: String
    var value: String?
    var trailingImage: String?
    var isDestructive = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            SettingsLine(systemImage: systemImage, isDestructive: isDestructive) {
                HStack(spacing: Theme.Spacing.xs) {
                    Text(title)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: Theme.Spacing.xs)
                    if let value {
                        Text(value)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                            .monospacedDigit()
                            .lineLimit(1)
                    }
                    if let trailingImage {
                        Image(systemName: trailingImage)
                            .font(Theme.Typeface.caption.weight(.semibold))
                            .foregroundStyle(Theme.muted)
                            .accessibilityHidden(true)
                    }
                }
            }
        }
        .buttonStyle(PressStyle())
    }
}
