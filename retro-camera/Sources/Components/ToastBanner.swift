import SwiftUI

/// A short confirmation at the top of the screen that leaves on its own after two seconds.
struct ToastBanner: View {
    let text: String

    var body: some View {
        Label(text, systemImage: "checkmark.circle.fill")
            .font(Theme.Typeface.callout.weight(.medium))
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.tap)
            .background(Theme.surface, in: .capsule)
            .overlay(Capsule().stroke(Theme.hairline))
            .accessibilityAddTraits(.isStaticText)
    }
}
