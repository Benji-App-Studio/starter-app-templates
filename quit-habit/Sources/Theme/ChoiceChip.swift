import SwiftUI

/// A multi-select chip. Tapping toggles it; at a maximum, unselected chips turn disabled.
struct ChoiceChip: View {
    let title: String
    let isSelected: Bool
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xs) {
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.footnote.weight(.bold))
                        .transition(.opacity)
                        .accessibilityHidden(true)
                }
                Text(title)
                    .font(Theme.Typeface.label)
                    .multilineTextAlignment(.leading)
            }
            .foregroundStyle(isSelected ? Theme.accentInk : Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.tapTarget)
            .selectionOutline(isSelected, radius: Theme.Radius.chip)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : Theme.Fade.disabled)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
