import SwiftUI

/// One answer to a survey question. Selected rows fill with marigold and show a check.
struct OptionRow: View {
    let option: SurveyOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: option.symbol)
                    .font(.system(size: 18, weight: .semibold))
                    .frame(width: 28)
                    .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                    .accessibilityHidden(true)
                Text(option.label)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundStyle(isSelected ? Theme.onAccent : Theme.muted)
                    .contentTransition(.symbolEffect(.replace))
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: 58)
            .background(isSelected ? Theme.accent : Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? .clear : Theme.hairline)
            }
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}
