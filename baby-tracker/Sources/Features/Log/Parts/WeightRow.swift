import SwiftUI

/// The weight in kilograms, or in pounds and ounces side by side. Stored in kilograms.
struct WeightRow: View {
    @Binding var kg: Double?
    @Environment(AppModel.self) private var model
    @FocusState private var poundsFocused: Bool
    @FocusState private var ouncesFocused: Bool

    var body: some View {
        if model.units.body == .metric {
            InlineNumberRow(label: "Weight", unit: "kg", value: $kg)
        } else {
            FormRow(label: "Weight") {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                    NumberField(label: "Pounds", unit: "lb", value: $kg.pounds, fractionDigits: 0, focused: $poundsFocused)
                    if kg != nil || poundsFocused || ouncesFocused {
                        NumberField(label: "Ounces", unit: "oz", value: $kg.ounces, fractionDigits: 1, isSecond: true, focused: $ouncesFocused)
                    }
                }
            }
            .contentShape(.rect)
            .onTapGesture { poundsFocused = true }
        }
    }
}
