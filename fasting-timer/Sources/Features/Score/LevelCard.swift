import SwiftUI

/// Level and the XP bar toward the next one.
struct LevelCard: View {
    let achievements: Achievements

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                Text("Level \(achievements.level)").font(Theme.Typeface.title2).foregroundStyle(Theme.ink)
                Spacer()
                Text("\(achievements.starsToNextLevel) stars to level \(achievements.level + 1)")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.track)
                    Capsule().fill(Theme.star).frame(width: max(8, proxy.size.width * achievements.levelProgress))
                }
            }
            .frame(height: 10)
            .animation(Motion.value, value: achievements.levelProgress)
        }
        .card(padding: Theme.Spacing.lg)
        .accessibilityElement(children: .combine)
    }
}
