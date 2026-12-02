import SwiftUI

/// The streak and the plant that grows with it, with how far it is to the next stage.
struct StreakPanel: View {
    let streak: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let stage = GrowthStage.forStreak(streak)
        HStack(alignment: .center, spacing: Theme.Spacing.md) {
            StreakPlant(stage: stage)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                AdaptiveStack(verticalAlignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                    Text(streak, format: .number)
                        .font(Theme.Typeface.stat)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .contentTransition(.numericText(value: Double(streak)))
                        .foregroundStyle(Theme.ink)
                    Text(streak == 1 ? "day in a row" : "days in a row")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(1)
                }
                Text(hint(for: stage))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                BarShape(fraction: max(0.06, stage.fraction(streak: streak)))
                    .fill(Theme.leaf)
                    .background(Theme.emptyDay, in: .capsule)
                    .frame(height: Theme.Size.streakBar)
                    .animation(reduceMotion ? nil : Motion.grow, value: streak)
                    .padding(.top, Theme.Spacing.xxs)
            }
        }
        .animation(reduceMotion ? nil : Motion.grow, value: streak)
        .accessibilityElement(children: .combine)
    }

    private func hint(for stage: GrowthStage) -> String {
        guard let next = stage.next else { return "\(stage.name), in full bloom" }
        let left = next.from - streak
        return "\(stage.name), \(left) more \(left == 1 ? "day" : "days") to \(next.name.lowercased())"
    }
}
