import SwiftUI

/// An SF Symbol in a tinted circle: option rows, diary chips, benefits.
struct IconWell: View {
    let symbol: String
    var tint: Tint = .peach
    var size: CGFloat = Theme.Size.iconWell

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: size * 0.42, weight: .medium))
            .foregroundStyle(tint.ink)
            .frame(width: size, height: size)
            .background(tint.color, in: .circle)
            .accessibilityHidden(true)
    }
}
