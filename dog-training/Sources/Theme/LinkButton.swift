import SwiftUI

/// A quiet text action ("Have a subscription? Restore", "Not now"). 44 pt tall.
struct LinkButton: View {
    let title: String
    var color: Color = Theme.muted
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.callout.weight(.medium))
                .foregroundStyle(color)
                .frame(minHeight: Theme.Size.tapTarget)
                .padding(.horizontal, Theme.Spacing.xs)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
