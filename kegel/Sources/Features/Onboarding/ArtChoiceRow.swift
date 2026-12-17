import SwiftUI

/// A picture answer as a list row: the bronze figure in a square plinth on the left, the label, and
/// a radio on the right. Selected turns into the ember slab like the other answers.
struct ArtChoiceRow: View {
    let option: OnboardingOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                if let art = option.art {
                    Theme.stage
                        .overlay {
                            Image(decorative: art)
                                .resizable()
                                .scaledToFill()
                        }
                        .frame(width: Theme.Size.thumb, height: Theme.Size.thumb)
                        .clipShape(.rect(cornerRadius: Theme.Radius.small))
                        .accessibilityHidden(true)
                }
                Text(option.label)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(isSelected ? Theme.onAccent : Theme.faint)
                    .contentTransition(.symbolEffect(.replace))
                    .accessibilityHidden(true)
            }
            .padding(Theme.Spacing.xs)
            .padding(.trailing, Theme.Spacing.sm)
            .background(isSelected ? Theme.accent : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .motion(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
