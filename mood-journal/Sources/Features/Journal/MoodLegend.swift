import SwiftUI

/// Five swatches from awful to great, and how to open a day.
struct MoodLegend: View {
    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Text(Mood.awful.label)
            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(Mood.allCases) { mood in
                    RoundedRectangle(cornerRadius: PixelMetrics.legendSwatch * PixelMetrics.cornerShare)
                        .fill(Theme.mood(mood))
                        .frame(width: PixelMetrics.legendSwatch, height: PixelMetrics.legendSwatch)
                }
            }
            Text(Mood.great.label)
            Spacer(minLength: Theme.Spacing.xs)
            Text("Tap a day to open it")
                .lineLimit(1)
        }
        .font(Theme.Typeface.caption)
        .foregroundStyle(Theme.secondary)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Colors run from awful to great")
    }
}
