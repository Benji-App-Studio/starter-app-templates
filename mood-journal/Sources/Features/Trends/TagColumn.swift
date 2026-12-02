import SwiftUI

/// Up to three tags, each with the face of its average mood, how often it came up, and a thin bar
/// as long as that count (against the most-used tag in the range) in the colour of its average.
struct TagColumn: View {
    let title: String
    let stats: [TagStat]
    /// The highest count among the tags shown in either column, so both columns share one scale.
    let mostCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            ForEach(stats) { stat in
                let mood = Mood(average: stat.averageScore)
                HStack(alignment: .top, spacing: Theme.Spacing.xs) {
                    MoodFace(progress: mood.progress, size: Theme.Size.tinyFace)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xxs) {
                            Text(stat.tag)
                                .font(Theme.Typeface.body)
                                .foregroundStyle(Theme.ink)
                                .lineLimit(1)
                            Spacer(minLength: Theme.Spacing.xxs)
                            Text("\(stat.count)×")
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                                .monospacedDigit()
                        }
                        BarShape(fraction: Double(stat.count) / Double(max(1, mostCount)))
                            .fill(Theme.mood(mood))
                            .background(Theme.emptyDay, in: .capsule)
                            .frame(height: Theme.Size.tagBar)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(stat.tag), \(stat.count) days, mostly \(mood.label.lowercased())")
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }
}
