import SwiftUI

/// A secondary choice under the primary button ("Not now"): quiet text, 44 pt tall, no fill.
struct QuietButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.linksRow)
                .padding(.horizontal, Theme.Spacing.md)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
