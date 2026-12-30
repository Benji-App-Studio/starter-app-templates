import SwiftUI

/// A quiet filled capsule text field with a leading symbol.
struct FilledField: View {
    let symbol: String
    let placeholder: String
    @Binding var text: String

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .font(.system(.subheadline, weight: .semibold))
                .foregroundStyle(Theme.plum)
                .frame(width: Theme.Spacing.lg)
                .accessibilityHidden(true)
            TextField(placeholder, text: $text)
                .accessibilityLabel(placeholder)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: Theme.Size.field)
        .background(Theme.fill, in: .capsule)
    }
}
