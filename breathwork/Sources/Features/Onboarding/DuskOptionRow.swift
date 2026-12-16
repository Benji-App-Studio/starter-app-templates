import SwiftUI

/// An answer row on the dusk background. Selected: solid white with dark text; unselected: a quiet
/// translucent wash with a hairline. Leads with a glass icon when it has one, else an SF Symbol.
struct DuskOptionRow: View {
    let title: String
    var symbol = "circle"
    var icon: String?
    let isSelected: Bool
    var multiple = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Group {
                    if let icon {
                        IconImage(name: icon, size: 32)
                    } else {
                        Image(systemName: symbol)
                            .font(.body.weight(.semibold))
                            .accessibilityHidden(true)
                    }
                }
                .frame(width: 32)
                Text(title)
                    .font(Theme.Typeface.body.weight(.semibold))
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if multiple {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.title3)
                        .foregroundStyle(isSelected ? Theme.Dusk.coral : Theme.Dusk.cardStroke)
                        .contentTransition(.symbolEffect(.replace))
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: 60)
            .foregroundStyle(isSelected ? Theme.Dusk.onLight : Theme.Dusk.ink)
            .background(isSelected ? Color.white : Theme.Dusk.glass, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? .clear : Theme.Dusk.cardStroke, lineWidth: 1)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.control))
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
