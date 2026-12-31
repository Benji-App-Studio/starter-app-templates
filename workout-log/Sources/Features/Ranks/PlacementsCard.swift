import SwiftUI

/// Placements: how many more exercises to rank before the overall rank shows, one slot per exercise, inside a
/// border that runs through every tier colour.
struct PlacementsCard: View {
    let ranked: Int
    let onRank: () -> Void

    private var left: Int { max(RankMath.placementCount - ranked, 0) }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("Placements")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("Log \(Formats.count(left, "more exercise", "more exercises")) in a workout to earn your overall rank. An exercise is ranked from its best set.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
                    .contentTransition(.numericText())
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(0..<RankMath.placementCount, id: \.self) { slot in
                    Image(systemName: slot < ranked ? "hexagon.fill" : "hexagon")
                        .font(Theme.Icon.row)
                        .foregroundStyle(slot < ranked ? Theme.select : Theme.chartQuiet)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.ranksPlacementSlot)
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(ranked) of \(RankMath.placementCount) placements done")
            FillBar(value: Double(min(ranked, RankMath.placementCount)) / Double(RankMath.placementCount), tint: Theme.select)
                .accessibilityHidden(true)
            PrimaryButton(title: "Go to workouts", systemImage: "dumbbell.fill", action: onRank)
        }
        .padding(Theme.Spacing.md)
        .cardBackground(radius: Theme.Radius.hero)
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.hero)
                .strokeBorder(
                    AngularGradient(colors: [Theme.accent, Theme.gold, Theme.select, Theme.carbs, Theme.heroLilac, Theme.accent],
                                    center: .center),
                    lineWidth: Theme.Size.selectBorder
                )
        }
    }
}
