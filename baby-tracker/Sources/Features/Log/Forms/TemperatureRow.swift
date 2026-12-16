import SwiftUI

/// Temperature typed in the person's own unit (°F in the US, °C elsewhere), stored in °C.
struct TemperatureRow: View {
    @Binding var celsius: Double?

    private var usesFahrenheit: Bool { Locale.current.measurementSystem == .us }

    var body: some View {
        InlineNumberRow(label: "Temperature", unit: usesFahrenheit ? "°F" : "°C",
                        value: $celsius[converting: usesFahrenheit], fractionDigits: 1)
    }
}
