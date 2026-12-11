import SwiftUI

/// A square-ish tile with a symbol and a label, used in the 2×2 grids. Selected gets the accent
/// border, wash and a check; dimmed tiles stay tappable but recede.
struct ChoiceTile: View {
    let title: String
    let symbol: String
    let isSelected: Bool
    var isDimmed = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                HStack(alignment: .top) {
                    Image(systemName: symbol)
                        .font(Theme.Typeface.title2)
                        .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                    Spacer(minLength: 0)
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(isSelected ? Theme.accent : Theme.faint)
                        .contentTransition(.symbolEffect(.replace))
                }
                Spacer(minLength: 0)
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tile * 1.3, alignment: .leading)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline,
                                  lineWidth: isSelected ? Theme.Stroke.selected : Theme.Stroke.hairline)
            }
            .opacity(isDimmed ? Theme.dimmedOpacity : 1)
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .motion(Motion.quick, value: isSelected)
        .motion(Motion.quick, value: isDimmed)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}
