import SwiftUI

/// A category's symbol on a watercolour blot of its colour.
struct CategoryDisc: View {
    let symbol: String
    let colorIndex: Int
    var size: CGFloat = Theme.Size.disc

    var body: some View {
        let color = Theme.color(colorIndex)
        Image(systemName: symbol)
            .font(.system(size: size * 0.42, weight: .semibold))
            .foregroundStyle(Theme.onDisc)
            .frame(width: size, height: size)
            .background {
                Circle().fill(color)
                    .overlay {
                        Image(decorative: "WashBlot")
                            .resizable()
                            .scaledToFill()
                            .foregroundStyle(.white.opacity(0.22))
                            .blendMode(.softLight)
                    }
                    .clipShape(.circle)
            }
            .accessibilityHidden(true)
    }
}
