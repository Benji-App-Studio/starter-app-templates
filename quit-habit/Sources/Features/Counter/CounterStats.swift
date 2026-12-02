import SwiftUI

/// Money kept, units not had and cravings beaten: three figures in one row, a column each at
/// accessibility sizes. Under each, what keeps it growing: the daily rate, or this week's cravings.
struct CounterStats: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let savings: Savings
    let unitsPerDay: Double
    let costPerDay: Double
    let cravings: Int
    let cravingsThisWeek: Int
    let habit: Habit
    let currency: QuitCurrency

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.md))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Theme.Spacing.md))
        let units = Int(savings.units.rounded(.down))
        layout {
            StatFigure(
                value: currency.format(savings.money),
                caption: "Kept",
                tick: savings.money,
                spokenValue: currency.format(savings.money, fractionDigits: 0),
                detail: costPerDay > 0 ? "+\(currency.format(costPerDay)) a day" : nil
            )
            StatFigure(
                value: units.formatted(),
                caption: habit.unitsAvoidedCaption,
                tick: Double(units),
                detail: "+\(Int(unitsPerDay.rounded()).formatted()) a day"
            )
            StatFigure(
                value: cravings.formatted(),
                caption: "Cravings beaten",
                tick: Double(cravings),
                detail: cravingsThisWeek > 0 ? "\(cravingsThisWeek.formatted()) this week" : nil
            )
        }
        .contentTransition(reduceMotion ? .opacity : .numericText())
    }
}
