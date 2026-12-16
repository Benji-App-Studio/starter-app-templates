import SwiftUI

/// A field that opens something when tapped, such as a wheel under the form.
struct FieldButton: View {
    let label: String
    let value: String?
    var symbol: String?
    var isActive = false
    var background: Color = Theme.background
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            OutlinedField(label: label, value: value, symbol: symbol, isActive: isActive, background: background)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(.isButton)
    }
}
