import SwiftUI

/// A full-width answer card. Multi-select cards carry a checkbox; selected cards take the section tint.
struct OptionCard: View {
    let label: String
    let isSelected: Bool
    var section: QuizSection = .profile
    var showsCheckbox = false
    var centered = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Text(label)
                    .font(isSelected ? Theme.Typeface.bodyBold : Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(centered ? .center : .leading)
                    .frame(maxWidth: .infinity, alignment: centered ? .center : .leading)
                if showsCheckbox {
                    Checkbox(isOn: isSelected)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.option)
            .background(isSelected ? section.selected : Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .strokeBorder(isSelected ? section.color : .clear, lineWidth: 2)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .animation(Motion.quick, value: isSelected)
    }
}
