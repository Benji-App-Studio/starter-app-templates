import SwiftUI

/// A small round swatch with its name under it, ringed when chosen: diaper textures and colors.
struct SwatchChoice: View {
    enum Face { case art(String), color(Color) }

    let title: String
    let isOn: Bool
    let face: Face
    let action: () -> Void
    @ScaledMetric(relativeTo: .footnote) private var size: CGFloat = 44

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xxs) {
                Group {
                    switch face {
                    case .art(let name): ArtIcon(name: name, size: size * 0.72)
                    case .color(let color): Circle().fill(color).padding(5)
                    }
                }
                .frame(width: size, height: size)
                .overlay { ChoiceRing(shape: Circle(), isOn: isOn) }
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
        .accessibilityLabel(title)
        .accessibilityAddTraits(isOn ? [.isSelected, .isButton] : .isButton)
    }
}
