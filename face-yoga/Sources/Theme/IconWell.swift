import SwiftUI

/// A small painted icon (or, failing that, an SF Symbol) in a tinted circle: option rows, diary
/// chips, benefits.
struct IconWell: View {
    var symbol: String = "circle"
    /// A bundled painted icon, drawn instead of the symbol when set.
    var art: String?
    var tint: Tint = .peach
    var size: CGFloat = Theme.Size.iconWell

    var body: some View {
        Group {
            if let art {
                Image(decorative: art)
                    .resizable()
                    .scaledToFit()
                    .padding(size * Theme.Size.iconInset)
            } else {
                Image(systemName: symbol)
                    .font(.system(size: size * 0.42, weight: .medium))
                    .foregroundStyle(tint.ink)
            }
        }
        .frame(width: size, height: size)
        .background(tint.color, in: .circle)
        .accessibilityHidden(true)
    }
}
