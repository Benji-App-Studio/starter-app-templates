import SwiftUI

/// Days as the hero number once the first day is done, hours before that, with hh:mm:ss under it.
/// Every digit rolls to its next value as the second turns.
struct TimeFreeCounter: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let elapsed: TimeInterval
    let label: String

    var body: some View {
        let parts = DurationParts(elapsed)
        let showsDays = parts.days >= 1
        let hero = showsDays ? parts.days : parts.hours
        let unit = showsDays ? (parts.days == 1 ? "day" : "days") : (parts.hours == 1 ? "hour" : "hours")
        let tick = DurationParts.wholeSeconds(elapsed)
        let clock = parts.clock(showsHours: showsDays)

        VStack(spacing: Theme.Spacing.xs) {
            Text(label)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.accentInk)
                .lineLimit(1)
            VStack(spacing: 0) {
                Text(hero, format: .number)
                    .font(Theme.Typeface.numeral)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(reduceMotion ? .opacity : .numericText(value: Double(hero)))
                Text(unit)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.secondary)
            }
            Text(clock)
                .font(Theme.Typeface.numeralSmall)
                .foregroundStyle(Theme.muted)
                .contentTransition(reduceMotion ? .opacity : .numericText(value: Double(tick)))
        }
        .monospacedDigit()
        .lineLimit(1)
        .minimumScaleFactor(Theme.Scale.hero)
        .animation(Motion.tick, value: tick)
    }
}
