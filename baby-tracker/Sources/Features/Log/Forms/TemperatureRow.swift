import SwiftUI

/// Temperature typed in the person's own unit, stored in °C.
struct TemperatureRow: View {
    @Binding var celsius: Double?
    @Environment(AppModel.self) private var model

    var body: some View {
        let unit = model.units.temperature
        InlineNumberRow(label: "Temperature", unit: unit.title, value: $celsius[temperature: unit], fractionDigits: 1)
    }
}
