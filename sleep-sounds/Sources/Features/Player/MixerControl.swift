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
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .background(Theme.onSky.opacity(0.12), in: .circle)
                    .overlay { Circle().strokeBorder(Theme.onSky.opacity(0.18), lineWidth: Theme.Stroke.hairline) }
                Text(title)
                    .font(Theme.Typeface.caption.weight(.medium))
                Text(value ?? " ")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.onSky.opacity(0.7))
                    .monospacedDigit()
                    .opacity(value == nil ? 0 : 1)
                    .accessibilityHidden(value == nil)
            }
            .foregroundStyle(Theme.onSky)
            // Wraps rather than truncating at the largest text sizes.
            .lineLimit(2)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
