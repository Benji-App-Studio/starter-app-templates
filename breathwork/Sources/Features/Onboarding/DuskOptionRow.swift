import SwiftUI

/// An answer row on the dusk background. Selected: white with dark text; unselected: translucent.
struct DuskOptionRow: View {
    let title: String
    let symbol: String
    let isSelected: Bool
    var multiple = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: symbol)
                    .font(.body.weight(.semibold))
                    .frame(width: 28)
                    .accessibilityHidden(true)
                Text(title)
                    .font(Theme.Typeface.headline)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                if multiple {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.title3)
                        .foregroundStyle(isSelected ? Theme.Dusk.coral : Theme.Dusk.secondary)
                        .contentTransition(.symbolEffect(.replace))
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: 56)
            .foregroundStyle(isSelected ? Theme.Dusk.onLight : Theme.Dusk.ink)
            .background(isSelected ? Color.white : Theme.Dusk.card, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? .clear : Theme.Dusk.cardStroke, lineWidth: 1)
            }
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
