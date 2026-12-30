import SwiftUI

/// A multi-select chip: an outlined label that takes a 2 pt accent outline and bold accent text when
/// chosen. Tapping toggles it; at a maximum, unselected chips turn disabled.
struct ChoiceChip: View {
    let title: String
    let isSelected: Bool
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            // The bold width is reserved up front so picking a chip never reflows its neighbours.
            Text(title)
                .font(Theme.Typeface.optionSelected)
                .hidden()
                .overlay {
                    Text(title)
                        .font(isSelected ? Theme.Typeface.optionSelected : Theme.Typeface.option)
                        .foregroundStyle(isSelected ? Theme.accentInk : Theme.ink)
                }
                .multilineTextAlignment(.leading)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.xs)
                .frame(minHeight: Theme.Size.answerRow)
                .selectionOutline(isSelected, radius: Theme.Radius.chip)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : Theme.Fade.disabled)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
