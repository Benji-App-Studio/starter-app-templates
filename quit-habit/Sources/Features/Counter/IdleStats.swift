import SwiftUI

/// Before the counter starts: what the first month and the first year keep at the person's own
/// rates, so the screen shows the plan instead of zeros.
struct IdleStats: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let profile: QuitProfile

    var body: some View {
        let habit = profile.habit.habit
        let units = Double(profile.unitsPerDay)
        let cost = profile.costPerDay
        let month = Savings.projected(unitsPerDay: units, costPerDay: cost, days: Double(Savings.firstMonthDays))
        let year = Savings.projected(unitsPerDay: units, costPerDay: cost, days: Double(Savings.yearDays))
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.md))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Theme.Spacing.md))
        layout {
            StatFigure(
                value: profile.currency.format(month.money, fractionDigits: 0),
                caption: "Kept, first \(Savings.firstMonthDays) days",
                tick: month.money,
                detail: cost > 0 ? "+\(profile.currency.format(cost)) a day" : nil
            )
            StatFigure(
                value: Int(month.units.rounded(.down)).formatted(),
                caption: "\(habit.avoidedCaption), first \(Savings.firstMonthDays) days",
                tick: month.units,
                detail: "+\(profile.unitsPerDay.formatted()) a day"
            )
            if cost > 0 {
                StatFigure(value: profile.currency.format(year.money, fractionDigits: 0), caption: "Kept, first year", tick: year.money)
            } else {
                StatFigure(value: Int(year.units.rounded(.down)).formatted(), caption: "\(habit.avoidedCaption), first year", tick: year.units)
            }
        }
    }
}
