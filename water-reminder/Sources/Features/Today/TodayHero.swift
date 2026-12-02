import SwiftUI

/// The glass filled to today's share of the goal, with the total under it and one line of where
/// the day stands.
struct TodayHero: View {
    let totalMl: Int
    let goalMl: Int
    let unit: VolumeUnit
    let lastPour: Date?

    private var level: Double { goalMl > 0 ? Double(totalMl) / Double(goalMl) : 0 }
    private var reached: Bool { totalMl >= goalMl }
    private var percent: Int { Int((level * 100).rounded()) }

    private var summary: String {
        let goal = Volume.amount(goalMl, in: unit)
        if reached { return "Goal of \(goal) reached" }
        let left = Volume.amount(goalMl - totalMl, in: unit)
        return "\(percent)% of \(goal), \(left) to go"
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            WaterGlass(level: level, lastPour: lastPour, showsMarks: true)
                .frame(width: Theme.Size.todayGlass)
                .accessibilityElement()
                .accessibilityLabel("Today's glass")
                .accessibilityValue("\(Volume.spoken(totalMl, of: goalMl, in: unit)), \(percent) percent")

            VStack(spacing: Theme.Spacing.xs) {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                    Text(Volume.value(totalMl, in: unit), format: .number)
                        .font(Theme.Typeface.numeralHero)
                        .monospacedDigit()
                        .foregroundStyle(reached ? Theme.accentInk : Theme.ink)
                        .contentTransition(.numericText(value: Double(totalMl)))
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Scale.hero)
                    Text(unit.symbol)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.secondary)
                }
                // The glass above already says the total, so VoiceOver does not hear it twice.
                .accessibilityHidden(true)

                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xxs) {
                    if reached {
                        Image(systemName: "checkmark.circle.fill")
                            .accessibilityHidden(true)
                    }
                    Text(summary)
                        .contentTransition(.opacity)
                }
                .font(Theme.Typeface.subheadline.weight(.medium))
                .foregroundStyle(reached ? Theme.accentInk : Theme.secondary)
                .multilineTextAlignment(.center)
            }
            .animation(Motion.pour, value: totalMl)
        }
        .frame(maxWidth: .infinity)
        // A firmer tap when the pour that fills the glass lands.
        .sensoryFeedback(.success, trigger: reached) { old, new in !old && new }
    }
}
