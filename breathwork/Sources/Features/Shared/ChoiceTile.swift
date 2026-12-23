import SwiftUI

/// A small selectable tile with a symbol and label. Selected: filled and outlined; unselected: quiet.
/// Used in the session sound sheet on the dusk background.
struct ChoiceTile: View {
    let title: String
    let symbol: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                Image(systemName: symbol)
                    .font(.title3)
                    .frame(height: 28)
                Text(title)
                    .font(Theme.Typeface.label)
            }
            .frame(maxWidth: .infinity, minHeight: 76)
            .foregroundStyle(isSelected ? Theme.Dusk.onLight : Theme.Dusk.ink)
            .background(isSelected ? Color.white : Theme.Dusk.card, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? Color.white : Theme.Dusk.cardStroke, lineWidth: 1)
            }
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .animation(Motion.quick, value: isSelected)
    }
}
