import SwiftUI

/// A figure, its label, and optionally the rate it grows at ("+$7.20 a day") in trail green. No
/// icon, no tile: the number is the content.
struct StatFigure: View {
    let value: String
    let caption: String
    /// The raw value, so the figure rolls when it changes.
    let tick: Double
    /// What VoiceOver reads instead of `value` when that changes every second (money kept).
    var spokenValue: String?
    /// The rate or recent count under the label.
    var detail: String?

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
            if let detail {
                Text(detail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.accentInk)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Scale.label)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(caption)
        .accessibilityValue([spokenValue ?? value, detail].compactMap(\.self).joined(separator: ", "))
    }
}
