import SwiftUI

/// Money kept, units not had and cravings beaten: three figures in one row, a column each at
/// accessibility sizes.
struct CounterStats: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let savings: Savings
    let cravings: Int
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
                spokenValue: currency.format(savings.money, fractionDigits: 0)
            )
            StatFigure(value: units.formatted(), caption: habit.unitsAvoidedCaption, tick: Double(units))
            StatFigure(value: cravings.formatted(), caption: "Cravings beaten", tick: Double(cravings))
        }
        .contentTransition(reduceMotion ? .opacity : .numericText())
    }
}
