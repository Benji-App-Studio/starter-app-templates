import SwiftUI

/// "Awful", the five mood swatches, "Great".
struct MoodScale: View {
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
        }
        .lineLimit(1)
        .fixedSize()
    }
}
