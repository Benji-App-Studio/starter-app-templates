import SwiftUI

/// The average mood and the streak, side by side as plain figures on the page (stacked at
/// accessibility text sizes).
struct TrendFigures: View {
    let average: Double
    let streak: Int
    let best: Int

    var body: some View {
        let mood = Mood(average: average)
        AdaptiveStack(verticalAlignment: .top, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                MoodFace(progress: mood.progress, size: Theme.Size.smallFace)
                Text(mood.label)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                Text("Average \(average.formatted(.number.precision(.fractionLength(1)))) of 5")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .monospacedDigit()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)

            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(streak, format: .number)
                    .font(Theme.Typeface.stat)
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .contentTransition(.numericText(value: Double(streak)))
                    .frame(height: Theme.Size.smallFace, alignment: .bottom)
                Text(streak == 1 ? "day in a row" : "days in a row")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                Text("Best \(best)")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .monospacedDigit()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
        }
    }
}
