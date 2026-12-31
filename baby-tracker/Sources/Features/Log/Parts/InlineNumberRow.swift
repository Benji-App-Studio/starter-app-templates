import SwiftUI

/// A row that takes a number in place. Tapping anywhere on it brings up the decimal pad; the log sheet's
/// keyboard bar adds Done, and the fl oz / mL switch for amounts.
struct InlineNumberRow: View {
    let label: String
    let unit: String
    @Binding var value: Double?
    var fractionDigits = 2
    /// True for amounts: the keyboard bar offers fl oz / mL while this row is focused.
    var switchesVolumeUnit = false
    @Environment(KeypadModel.self) private var keypad: KeypadModel?
    @FocusState private var focused: Bool

    var body: some View {
        FormRow(label: label) {
            NumberField(label: label, unit: unit, value: $value, fractionDigits: fractionDigits, focused: $focused)
        }
        .contentShape(.rect)
        .onTapGesture { focused = true }
        .onChange(of: focused) { _, isFocused in
            keypad?.showsVolumeUnit = isFocused && switchesVolumeUnit
        }
    }
}
