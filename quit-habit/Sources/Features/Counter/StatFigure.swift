import SwiftUI

/// A label and a figure. No icon, no tile: the number is the content.
struct StatFigure: View {
    let value: String
    let caption: String
    /// The raw value, so the figure rolls when it changes.
    let tick: Double
    /// What VoiceOver reads instead of `value` when that changes every second (money kept).
    var spokenValue: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(value)
                .font(Theme.Typeface.figure)
                .foregroundStyle(Theme.ink)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(Theme.Scale.figure)
                .animation(Motion.tick, value: tick)
            Text(caption)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(caption)
        .accessibilityValue(spokenValue ?? value)
    }
}
