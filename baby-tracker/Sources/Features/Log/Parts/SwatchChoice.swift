import SwiftUI

/// A small round swatch with its name under it, ringed when chosen: diaper textures and colors.
struct SwatchChoice: View {
    let title: String
    let isOn: Bool
    var color: Color?
    var symbol: String?
    /// A hand-drawn icon from the asset catalog, preferred over `symbol`.
    var art: String?
    let action: () -> Void
    @ScaledMetric(relativeTo: .footnote) private var size: CGFloat = 40

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xxs) {
                ZStack {
                    if let color {
                        Circle().fill(color).padding(isOn ? 4 : 0)
                    } else if let art {
                        ArtIcon(name: art, size: size * 0.78)
                            .scaleEffect(isOn ? 0.9 : 1)
                    } else if let symbol {
                        Image(systemName: symbol)
                            .font(.system(size: size * 0.45))
                            .foregroundStyle(Theme.secondary)
                    }
                    Circle().strokeBorder(isOn ? Theme.ink : Theme.hairline, lineWidth: isOn ? 1.5 : 1)
                }
                .frame(width: size, height: size)
                Text(title)
                    .font(Theme.Typeface.micro)
                    .foregroundStyle(isOn ? Theme.ink : Theme.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, minHeight: Theme.Size.minTap)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isOn)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isOn ? [.isSelected, .isButton] : .isButton)
    }
}
