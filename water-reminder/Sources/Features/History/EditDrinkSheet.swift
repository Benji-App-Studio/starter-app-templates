import SwiftUI

/// Change a logged drink's amount, or delete it.
struct EditDrinkSheet: View {
    let drink: Drink
    let unit: VolumeUnit
    let onSave: (Int) -> Void
    let onDelete: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var amountMl: Int

    init(drink: Drink, unit: VolumeUnit, onSave: @escaping (Int) -> Void, onDelete: @escaping () -> Void) {
        self.drink = drink
        self.unit = unit
        self.onSave = onSave
        self.onDelete = onDelete
        _amountMl = State(initialValue: drink.amountMl)
    }

    private var step: Int { unit == .ml ? 50 : Volume.fromOz(1) }

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Text(drink.name)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .padding(.top, Theme.Spacing.xl)
            CupLevel(style: drink.cup, color: drink.hex, level: min(1, Double(amountMl) / Double(max(drink.cup.capacityMl(forSize: drink.amountMl), amountMl))))
                .frame(width: 110, height: 140)
                .animation(Motion.quick, value: amountMl)
            HStack(spacing: Theme.Spacing.xl) {
                RoundIconButton(systemImage: "minus", label: "Less") { amountMl = max(unit.step == 50 ? 10 : Volume.fromOz(1), amountMl - step) }
                Text(Volume.amount(amountMl, in: unit))
                    .font(Theme.Typeface.numeral)
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(amountMl)))
                    .frame(minWidth: 120)
                RoundIconButton(systemImage: "plus", label: "More") { amountMl = min(5000, amountMl + step) }
            }
            .animation(Motion.quick, value: amountMl)
            PillButton(title: "SAVE", expands: true) {
                onSave(amountMl)
                dismiss()
            }
            TextAction(title: "DELETE DRINK", color: Theme.destructive) {
                onDelete()
                dismiss()
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.md)
        .background(Theme.background)
        .presentationDetents([.medium])
        .presentationCornerRadius(Theme.Radius.sheet)
    }
}
