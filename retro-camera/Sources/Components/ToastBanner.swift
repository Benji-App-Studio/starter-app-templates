import SwiftUI

/// A short confirmation at the top of the screen.
struct ToastBanner: View {
    let text: String

    var body: some View {
        Label(text, systemImage: "checkmark.circle.fill")
            .font(Theme.Typeface.callout.weight(.medium))
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.tap)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Size.tap / 2))
            .overlay(RoundedRectangle(cornerRadius: Theme.Size.tap / 2).stroke(Theme.hairline))
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.horizontal, Theme.Spacing.gutter)
            .accessibilityAddTraits(.isStaticText)
    }
}
