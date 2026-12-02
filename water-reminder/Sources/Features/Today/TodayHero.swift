import SwiftUI

/// The glass filled to today's share of the goal, with its measuring scale printed beside it (so
/// even an empty glass shows the goal and its quarters), the total under it and one line of where
/// the day stands. At accessibility text sizes the scale steps aside; the line says the same.
struct TodayHero: View {
    let totalMl: Int
    let goalMl: Int
    let unit: VolumeUnit
    let lastPour: Date?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var level: Double { goalMl > 0 ? Double(totalMl) / Double(goalMl) : 0 }
    private var reached: Bool { totalMl >= goalMl }
    private var percent: Int { Int((level * 100).rounded()) }

    private var summary: String {
        let goal = Volume.amount(goalMl, in: unit)
        let plan = GlassPlan(totalMl: totalMl, goalMl: goalMl)
        if reached {
            // Under 50 ml past the goal is just the goal; more is said, not only coloured.
            return plan.overMl >= Volume.overNoticeMl
                ? "Goal reached, \(Volume.amount(plan.overMl, in: unit)) over"
                : "Goal of \(goal) reached"
        }
        if totalMl == 0 { return "\(goal) to go, about \(plan.count) glasses" }
        let left = Volume.amount(goalMl - totalMl, in: unit)
        return "\(percent)% of \(goal), \(left) to go"
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            HStack(alignment: .top, spacing: Theme.Spacing.xs) {
                WaterGlass(level: level, lastPour: lastPour, showsMarks: true)
                    // The scale is drawn in an overlay sized by the glass itself, so its lines
                    // meet the glass's marks at whatever size the glass is given, with no layout
                    // feedback. It sits just past the glass's trailing edge.
                    .overlay(alignment: .topLeading) {
                        if !dynamicTypeSize.isAccessibilitySize {
                            GeometryReader { proxy in
                                GlassScale(goalMl: goalMl, unit: unit, glassSize: proxy.size)
                                    .offset(x: proxy.size.width + Theme.Spacing.xs)
                            }
                        }
                    }
                    .frame(width: Theme.Size.todayGlass)
                    .accessibilityElement()
                    .accessibilityLabel("Today's glass")
                    .accessibilityValue("\(Volume.spoken(totalMl, of: goalMl, in: unit)), \(percent) percent")
                if !dynamicTypeSize.isAccessibilitySize {
                    // Holds the scale's place in the row; the scale itself is the overlay above.
                    Color.clear
                        .frame(width: Theme.Size.scaleWidth, height: 1)
                        .accessibilityHidden(true)
                }
            }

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
