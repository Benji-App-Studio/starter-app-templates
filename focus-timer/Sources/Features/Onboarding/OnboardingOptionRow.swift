import SwiftUI

/// One answer. It leads with what the answer does to the dial: a wedge for a length, dots for a
/// daily goal, a symbol for anything else.
struct OnboardingOptionRow: View {
    let option: OnboardingOption
    let questionID: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                OptionGlyph(option: option, questionID: questionID, isSelected: isSelected)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(option.label)
                        .font(Theme.Typeface.body.weight(.medium))
                        .foregroundStyle(Theme.ink)
                    if let detail = option.detail {
                        Text(detail)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .multilineTextAlignment(.leading)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.field)
            .background(isSelected ? Theme.raised : .clear, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? Theme.Stroke.selected : Theme.Stroke.hairline)
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
