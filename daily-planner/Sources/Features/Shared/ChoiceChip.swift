import SwiftUI

/// A rounded chip that fills with `color` when selected.
struct ChoiceChip: View {
    let title: String
    let isSelected: Bool
    var color: Color = Theme.accent
    var locked = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xxs) {
                if locked {
                    Image(systemName: "lock.fill").font(.caption2)
                }
                Text(title)
                    .lineLimit(1)
            }
            .font(Theme.Typeface.subheadline.weight(.semibold))
            .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
            .padding(.horizontal, Theme.Spacing.sm)
            .frame(minWidth: Theme.Size.target, minHeight: Theme.Size.target)
            .background(isSelected ? color : Theme.sunk, in: .rect(cornerRadius: Theme.Radius.chip))
            .contentShape(.rect)
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle(scale: 0.95))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
