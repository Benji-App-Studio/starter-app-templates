import SwiftUI

/// A tappable option with an icon and a check that shows when selected.
struct ChoiceRow: View {
    let title: String
    let symbol: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: symbol)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(isSelected ? Theme.accent : Theme.secondary)
                    .frame(width: Theme.Size.iconTile, height: Theme.Size.iconTile)
                    .background(isSelected ? Theme.accentSoft : Theme.raised, in: .rect(cornerRadius: Theme.Radius.chip))
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: Theme.Spacing.xs)
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                    .contentTransition(.symbolEffect(.replace))
            }
            .padding(Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.choiceRow)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? 2 : 1)
            }
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
