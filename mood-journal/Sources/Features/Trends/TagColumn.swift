import SwiftUI

/// Up to three tags with the face of their average mood and how often they came up.
struct TagColumn: View {
    let title: String
    let stats: [TagStat]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            ForEach(stats) { stat in
                HStack(spacing: Theme.Spacing.xs) {
                    MoodFace(progress: Mood(average: stat.averageScore).progress, size: Theme.Size.tinyFace)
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
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(stat.tag), \(stat.count) days, mostly \(Mood(average: stat.averageScore).label.lowercased())")
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }
}
