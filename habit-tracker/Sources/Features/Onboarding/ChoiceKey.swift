import SwiftUI

/// One answer on the board: a symbol at the top, the label and an optional detail at the bottom.
struct ChoiceKey: View {
    let option: OnboardingOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Image(systemName: option.symbol)
                    .font(.title2)
                    .foregroundStyle(isSelected ? Theme.onAccent : Theme.accent)
                    .accessibilityHidden(true)
                Spacer(minLength: Theme.Spacing.md)
                Text(option.label)
                    .font(Theme.Typeface.label)
                    .multilineTextAlignment(.leading)
                if let detail = option.detail {
                    Text(detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(isSelected ? Theme.onAccentSecondary : Theme.secondary)
                        .monospacedDigit()
                }
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.choiceKey, alignment: .topLeading)
        }
        .buttonStyle(KeyButtonStyle(isSelected: isSelected))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
