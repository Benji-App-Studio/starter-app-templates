import SwiftUI

/// An outlined Yes / No answer, half the width of the row. The chosen one darkens its border and shows a check.
struct AnswerCard: View {
    let title: String
    let isOn: Bool
    let action: () -> Void

    private let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: Theme.Spacing.xs)
                if isOn {
                    Image(systemName: "checkmark")
                        .font(.body.weight(.regular))
                        .foregroundStyle(Theme.ink)
                        .transition(.opacity.combined(with: .scale(scale: 0.8)))
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(Theme.surface, in: shape)
            .overlay { shape.strokeBorder(isOn ? Theme.ink : Theme.hairline, lineWidth: isOn ? 1.5 : 1) }
            .contentShape(shape)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isOn)
        .accessibilityAddTraits(isOn ? [.isSelected, .isButton] : .isButton)
    }
}
