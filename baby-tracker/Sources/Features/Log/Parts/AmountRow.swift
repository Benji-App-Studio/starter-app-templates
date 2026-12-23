import SwiftUI

/// A bottle, pump or drink amount typed in place, in the person's unit, stored in millilitres.
struct AmountRow: View {
    var label = "Amount"
    @Binding var millilitres: Double?
    @Environment(AppModel.self) private var model

    var body: some View {
        let unit = model.volumeUnit
        InlineNumberRow(
            label: label,
            unit: unit.title,
            value: Binding(
                get: { millilitres.map(unit.display) },
                set: { millilitres = $0.map(unit.millilitres) }
            ),
            fractionDigits: unit == .ml ? 0 : 1,
            switchesVolumeUnit: true
        )
    }
}
