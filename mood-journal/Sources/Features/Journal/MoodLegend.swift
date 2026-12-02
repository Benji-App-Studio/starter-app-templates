import SwiftUI

/// Five swatches from awful to great, and how to open a day. On one line when it fits; at large
/// text sizes the hint drops under the scale.
struct MoodLegend: View {
    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Theme.Spacing.xs) {
                MoodScale()
                Spacer(minLength: Theme.Spacing.xs)
                hint
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                MoodScale()
                hint
            }
        }
        .font(Theme.Typeface.caption)
        .foregroundStyle(Theme.secondary)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Colors run from awful to great. Tap a day to open it")
    }

    private var hint: some View {
        Text("Tap a day to open it")
            .lineLimit(1)
    }
}
