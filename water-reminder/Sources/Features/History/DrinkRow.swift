import SwiftUI

/// A logged drink in History: its cup on a soft disc in its colour, name, time and amount.
struct DrinkRow: View {
    let drink: Drink
    let unit: VolumeUnit

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            CupIcon(style: drink.cup, color: drink.hex)
                .frame(width: Theme.Size.rowCup + 6, height: Theme.Size.rowCup + 10)
                .frame(width: Theme.Size.rowIcon + Theme.Spacing.sm, height: Theme.Size.rowIcon + Theme.Spacing.sm)
                .background(Color(light: drink.hex, dark: drink.hex).opacity(0.12), in: .circle)
            VStack(alignment: .leading, spacing: 2) {
                Text(drink.name).font(Theme.Typeface.body.weight(.semibold)).foregroundStyle(Theme.ink)
                Text(drink.loggedAt.formatted(date: .omitted, time: .shortened))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Spacer()
            Text(Volume.amount(drink.amountMl, in: unit))
                .font(Theme.Typeface.headline)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
        }
        .accessibilityElement(children: .combine)
    }
}
