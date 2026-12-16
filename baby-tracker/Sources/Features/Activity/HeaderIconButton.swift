import SwiftUI

/// The small outlined buttons at the right of the profile header (Summary, More). A 44pt tap area around
/// a 44x28 outlined rounded rectangle.
struct HeaderIconButton: View {
    let symbol: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HeaderIconLabel(symbol: symbol)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
