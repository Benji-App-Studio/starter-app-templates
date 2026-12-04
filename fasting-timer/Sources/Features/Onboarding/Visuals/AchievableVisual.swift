import SwiftUI

struct AchievableVisual: View {
    let profile: Profile

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Mascot(pose: .cheer, size: Theme.Size.heroArt)
            HStack(spacing: Theme.Spacing.xl) {
                stat(Units.weight(profile.startWeightKg, metric: profile.usesMetric), "Now")
                Image(systemName: "arrow.right").foregroundStyle(Theme.muted)
                stat(Units.weight(profile.targetKg, metric: profile.usesMetric), "Goal")
            }
            .card(padding: Theme.Spacing.lg)
        }
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(value).font(Theme.Typeface.stat).foregroundStyle(Theme.ink)
            Text(label).font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
