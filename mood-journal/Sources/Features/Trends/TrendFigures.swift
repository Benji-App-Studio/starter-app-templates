import SwiftUI

/// The average mood and the streak, side by side as plain figures on the page (stacked at
/// accessibility text sizes). With nothing written yet the average waits as a blank dab.
struct TrendFigures: View {
    /// Nil when the range has no days written.
    let average: Double?
    let streak: Int
    let best: Int

    var body: some View {
        AdaptiveStack(verticalAlignment: .top, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                if let average {
                    let mood = Mood(average: average)
                    MoodFace(progress: mood.progress, size: Theme.Size.smallFace)
                    Text(mood.label)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                    Text("Average \(average.formatted(.number.precision(.fractionLength(1)))) of 5")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .monospacedDigit()
                } else {
                    DayDab(mood: nil, seed: streak + best)
                        .frame(width: Theme.Size.smallFace, height: Theme.Size.smallFace)
                    Text("No average yet")
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                    Text("It appears with the first day")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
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
