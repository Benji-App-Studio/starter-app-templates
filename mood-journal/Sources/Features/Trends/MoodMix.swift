import SwiftUI

/// How many days of each mood, as thin bars in the mood's colour.
struct MoodMix: View {
    let counts: [Mood: Int]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .footnote) private var labelWidth = Theme.Size.mixLabel
    @ScaledMetric(relativeTo: .footnote) private var countWidth = Theme.Size.mixCount

    var body: some View {
        let most = max(1, counts.values.max() ?? 1)
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionLabel(title: "The mix")
            ForEach(Mood.allCases.reversed()) { mood in
                let count = counts[mood] ?? 0
                HStack(spacing: Theme.Spacing.sm) {
                    Text(mood.label)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(1)
                        .frame(width: labelWidth, alignment: .leading)
                    BarShape(fraction: max(0.04, Double(count) / Double(most)))
                        .fill(Theme.mood(mood).opacity(count == 0 ? Theme.Opacity.emptyBar : 1))
                        .frame(height: Theme.Size.mixBar)
                    Text(count, format: .number)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.ink)
                        .monospacedDigit()
                        .contentTransition(.numericText(value: Double(count)))
                        .frame(width: countWidth, alignment: .trailing)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(mood.label), \(count) \(count == 1 ? "day" : "days")")
            }
        }
        .animation(reduceMotion ? nil : Motion.step, value: counts)
    }
}
