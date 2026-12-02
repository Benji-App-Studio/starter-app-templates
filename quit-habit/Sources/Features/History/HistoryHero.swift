import SwiftUI

/// Time free across every attempt as the big number, then the three totals.
struct HistoryHero: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let totals: Savings
    let longest: TimeInterval
    let attemptCount: Int
    let habit: Habit
    let currency: QuitCurrency

    var body: some View {
        let big = DurationText.big(totals.elapsed)
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.md))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Theme.Spacing.md))
        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("Time free in all")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.accentInk)
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                    Text(big.value, format: .number)
                        .font(Theme.Typeface.numeral)
                        .foregroundStyle(Theme.ink)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Scale.hero)
                    Text(big.unit)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.secondary)
                }
                Text("Across ^[\(attemptCount) attempt](inflect: true), slips included.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .accessibilityElement(children: .combine)
            layout {
                StatFigure(value: DurationText.short(longest), caption: "Longest run", tick: longest)
                StatFigure(value: currency.format(totals.money, fractionDigits: 0), caption: "Kept in all", tick: totals.money)
                StatFigure(value: Int(totals.units.rounded(.down)).formatted(), caption: habit.unitsAvoidedCaption, tick: totals.units)
            }
        }
    }
}
