import SwiftUI

/// The reader's level (one for every hour read) and the minutes to the next one.
struct LevelBar: View {
    let stats: ReadingStats
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack {
                Label("Level \(stats.level)", systemImage: "star.fill")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text("\(stats.minutesToNextLevel)m to level \(stats.level + 1)")
                    .font(Theme.Typeface.caption)
                    .monospacedDigit()
                    .foregroundStyle(Theme.muted)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.track)
                    Capsule().fill(Theme.gold)
                        .frame(width: max(Theme.Size.progressBar, proxy.size.width * stats.levelProgress))
                }
            }
            .frame(height: Theme.Size.progressBar)
            .animation(Motion.animation(Motion.value, reduceMotion: reduceMotion), value: stats.levelProgress)
        }
        .card()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Level \(stats.level), \(stats.minutesToNextLevel) minutes to level \(stats.level + 1)")
    }
}
