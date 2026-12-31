import SwiftUI

/// A bottle, pump or drink amount typed in place, in the person's unit, stored in millilitres.
struct AmountRow: View {
    var label = "Amount"
    @Binding var millilitres: Double?
    @Environment(AppModel.self) private var model

    var body: some View {
        let unit = model.units.volume
        InlineNumberRow(label: label, unit: unit.title, value: $millilitres[volume: unit],
                        fractionDigits: unit == .ml ? 0 : 1, switchesVolumeUnit: true)
    }
}
