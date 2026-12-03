import SwiftUI

/// A category's symbol in its colour on a pale disc of the same colour.
struct CategoryDisc: View {
    let symbol: String
    let colorIndex: Int
    var size: CGFloat = Theme.Size.disc

    var body: some View {
        let color = Theme.color(colorIndex)
        Image(systemName: symbol)
            .font(.system(size: size * 0.45, weight: .semibold))
            .foregroundStyle(color)
            .frame(width: size, height: size)
            .background(color.opacity(0.16), in: .circle)
            .accessibilityHidden(true)
    }
}
