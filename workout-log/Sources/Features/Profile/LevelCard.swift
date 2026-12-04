import SwiftUI

/// Levels: the level in a hexagon, XP through it, the next level, and total XP.
struct LevelCard: View {
    let xp: Int

    var body: some View {
        let level = ProgressMath.level(forXP: xp)
        let floor = (1..<level).reduce(0) { $0 + ProgressMath.xpToNext($1) }
        let need = ProgressMath.xpToNext(level)
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Label("Levels", systemImage: "sparkle")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            HStack(spacing: Theme.Spacing.md) {
                ZStack {
                    Image(systemName: "hexagon.fill")
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(Theme.selectTint)
                    Text("\(level)")
                        .font(Theme.Typeface.numeralSmall)
                        .foregroundStyle(Theme.select)
                        .contentTransition(.numericText())
                }
                .frame(width: Theme.Size.profileLevelBadge, height: Theme.Size.profileLevelBadge)
                .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    HStack {
                        Text("\((xp - floor).formatted()) / \(need.formatted()) XP")
                            .font(Theme.Typeface.heading)
                            .foregroundStyle(Theme.ink)
                            .contentTransition(.numericText())
                        Spacer()
                        Text("Level \(level + 1)")
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.muted)
                    }
                    FillBar(value: ProgressMath.levelProgress(forXP: xp), tint: Theme.select, height: Theme.Size.xpBar)
                    Text("\(xp.formatted()) XP in total. Workouts, sets, records and quests all count.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(Theme.Spacing.md)
        .cardBackground()
        .accessibilityElement(children: .combine)
    }
}
