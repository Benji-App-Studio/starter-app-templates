import SwiftUI

/// A Settings row with a title, a line under it, the current value and a stepper.
struct SettingsStepperRow: View {
    let title: String
    let subtitle: String
    let symbol: String
    let value: String
    /// The raw value, so the figure rolls when it changes.
    let tick: Double
    let canIncrement: Bool
    let canDecrement: Bool
    /// Called with +1 or -1.
    let onStep: (Int) -> Void

    var body: some View {
        Stepper(
            onIncrement: canIncrement ? { onStep(1) } : nil,
            onDecrement: canDecrement ? { onStep(-1) } : nil
        ) {
            LabeledContent {
                Text(value)
                    .monospacedDigit()
                    .contentTransition(.numericText(value: tick))
            } label: {
                Label {
                    Text(title)
                    Text(subtitle)
                } icon: {
                    Image(systemName: symbol)
                }
            }
        }
    }
}
