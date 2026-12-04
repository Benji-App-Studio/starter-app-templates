import SwiftUI

/// A single-choice answer card (onboarding questions, context lists). Tapping a selected row keeps
/// it selected, like a radio button; VoiceOver hears "selected".
struct AnswerRow: View {
    let title: String
    var symbol: String?
    let isSelected: Bool
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                if let symbol {
                    Image(systemName: symbol)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(isSelected ? Theme.accentInk : Theme.secondary)
                        .frame(width: Theme.Size.symbol)
                        .accessibilityHidden(true)
                }
                Text(title)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? Theme.accent : Theme.unselected)
                    .contentTransition(.symbolEffect(.replace))
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.answerRow)
            .selectionOutline(isSelected)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : Theme.Fade.disabled)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
