import SwiftUI

/// A short cream note that drops in at the top and leaves by itself.
struct Toast: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Theme.Typeface.label)
            .foregroundStyle(Theme.ink)
            .multilineTextAlignment(.center)
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.vertical, Theme.Spacing.sm)
            .background(RoundedRectangle(cornerRadius: Theme.Radius.tile, style: .continuous).fill(Theme.cream))
            .overlay(RoundedRectangle(cornerRadius: Theme.Radius.tile, style: .continuous).strokeBorder(Theme.ink, lineWidth: Theme.Stroke.thin))
            .padding(.horizontal, Theme.Spacing.gutter)
            .accessibilityAddTraits(.updatesFrequently)
    }
}
