import SwiftUI

/// A labelled control in the mixer's bottom panel: Set timer, Save mix.
struct MixerControl: View {
    let title: String
    /// The current setting under the title. Nil keeps the line's height so both controls line up.
    var value: String?
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xxs) {
                Image(systemName: systemImage)
                    .font(Theme.Typeface.headline)
                Text(title)
                    .font(Theme.Typeface.caption.weight(.medium))
                Text(value ?? " ")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .monospacedDigit()
                    .opacity(value == nil ? 0 : 1)
                    .accessibilityHidden(value == nil)
            }
            .foregroundStyle(Theme.ink)
            // Wraps rather than truncating at the largest text sizes.
            .lineLimit(2)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
