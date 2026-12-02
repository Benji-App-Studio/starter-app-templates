import SwiftUI

/// One logged drink: its cup, the amount, the time, and a remove button.
struct DrinkRow: View {
    let drink: Drink
    let unit: VolumeUnit
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            CupGlyph(amountMl: drink.amountMl)
                .frame(width: Theme.Size.symbolColumn)
            Text(Volume.amount(drink.amountMl, in: unit))
                .font(Theme.Typeface.numeralRow)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
            Spacer(minLength: Theme.Spacing.xs)
            Text(drink.loggedAt, format: .dateTime.hour().minute())
                .font(Theme.Typeface.subheadline)
                .monospacedDigit()
                .foregroundStyle(Theme.secondary)
            Button("Remove \(Volume.amount(drink.amountMl, in: unit))", systemImage: "trash", action: onRemove)
                .labelStyle(.iconOnly)
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.secondary)
                .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                .contentShape(.rect)
                .buttonStyle(.borderless)
        }
        .frame(minHeight: Theme.Size.row)
    }
}
