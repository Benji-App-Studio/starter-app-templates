import SwiftUI

/// A big square answer card (Yes / No, Male / Female): a large glyph over an uppercase label.
/// `glyph` is an SF Symbol name, or a plain character like ♂ when `isSymbol` is false.
struct SquareChoiceCard: View {
    let title: String
    let glyph: String
    var isSymbol = true
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.sm) {
                Group {
                    if isSymbol {
                        Image(systemName: glyph)
                    } else {
                        Text(glyph)
                    }
                }
                .font(Theme.Typeface.numeralMedium)
                .foregroundStyle(isSelected ? Theme.select : Theme.muted)
                .accessibilityHidden(true)
                Text(title.uppercased())
                    .font(Theme.Typeface.button)
                    .foregroundStyle(isSelected ? Theme.select : Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Fit.button)
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.squareCard)
            .tileBackground(isSelected: isSelected, radius: Theme.Radius.hero)
            .contentShape(.rect(cornerRadius: Theme.Radius.hero))
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(CardPressStyle())
        .accessibilityLabel(title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
