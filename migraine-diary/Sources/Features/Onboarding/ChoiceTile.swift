import SwiftUI

/// A tile with a small illustration and a label, used in the 2×2 grids. Picked, it takes the accent
/// border, a soft wash and a filled check; dimmed tiles stay tappable but recede.
struct ChoiceTile: View {
    let title: String
    let art: String
    let isSelected: Bool
    var isDimmed = false
    let action: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.sm) {
                Image(decorative: art)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.tileArt, height: Theme.Size.tileArt)
                    .scaleEffect(isSelected && !reduceMotion ? 1.06 : 1)
                    .frame(maxWidth: .infinity)
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(3, reservesSpace: false)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tile * 1.6, alignment: .top)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline,
                                  lineWidth: isSelected ? Theme.Stroke.selected : Theme.Stroke.hairline)
            }
            .overlay(alignment: .topTrailing) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(isSelected ? Theme.accent : Theme.faint)
                    .contentTransition(.symbolEffect(.replace))
                    .padding(Theme.Spacing.sm)
                    .accessibilityHidden(true)
            }
            .opacity(isDimmed ? Theme.dimmedOpacity : 1)
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .motion(Motion.quick, value: isSelected)
        .motion(Motion.quick, value: isDimmed)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}
