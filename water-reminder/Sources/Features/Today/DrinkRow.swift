import SwiftUI

/// One logged drink: its cup, the amount, the time, and a remove button. VoiceOver hears one row
/// ("250 ml, 9:41") and offers the list's swipe Delete as its action; at accessibility text sizes the
/// time goes under the amount.
struct DrinkRow: View {
    let drink: Drink
    let unit: VolumeUnit
    let onRemove: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            CupGlyph(amountMl: drink.amountMl)
                .frame(width: Theme.Size.symbolColumn)
            let layout = dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
                : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
            layout {
                Text(Volume.amount(drink.amountMl, in: unit))
                    .font(Theme.Typeface.numeralRow)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                if !dynamicTypeSize.isAccessibilitySize {
                    Spacer(minLength: Theme.Spacing.xs)
                }
                Text(drink.loggedAt, format: .dateTime.hour().minute())
                    .font(Theme.Typeface.subheadline)
                    .monospacedDigit()
                    .foregroundStyle(Theme.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button("Remove \(Volume.amount(drink.amountMl, in: unit))", systemImage: "trash", action: onRemove)
                .labelStyle(.iconOnly)
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.secondary)
                .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                .contentShape(.rect)
                .buttonStyle(.borderless)
        }
        .frame(minHeight: Theme.Size.row)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(Volume.amount(drink.amountMl, in: unit)), \(drink.loggedAt.formatted(date: .omitted, time: .shortened))")
    }
}
