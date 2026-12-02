import SwiftUI

/// The foot of the habit panel: what the current rates add up to over a year, set large.
struct HabitYear: View {
    let profile: QuitProfile

    var body: some View {
        let habit = profile.habit.habit
        let year = Savings.projected(
            unitsPerDay: Double(profile.unitsPerDay),
            costPerDay: profile.costPerDay,
            days: Double(Savings.yearDays)
        )
        let units = habit.units(year.units)
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text("A year at these rates")
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.accentInk)
            Text(profile.costPerDay > 0 ? "\(profile.currency.format(year.money, fractionDigits: 0)) and \(units)" : units)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .monospacedDigit()
                .lineLimit(2)
                .minimumScaleFactor(Theme.Scale.title)
            Text("What a year free keeps, counted from the two numbers above.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
