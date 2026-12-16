import SwiftUI

/// A numeric field in the stacked body form: a large value, and the unit as an outlined capsule that
/// switches between metric and imperial when it can. Answered fields turn the section tint.
struct MeasureField: View {
    let label: String
    @Binding var text: String
    var unit: String?
    var isAnswered = false
    var section: QuizSection = .profile
    var focus: FocusState<Bool>.Binding
    var keyboard: UIKeyboardType = .decimalPad
    /// Switches the unit system; nil keeps the unit as a plain label.
    var onUnit: (() -> Void)?

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            TextField(label, text: $text)
                .keyboardType(keyboard)
                .font(Theme.Typeface.field)
                .foregroundStyle(Theme.ink)
                .focused(focus)
                .accessibilityLabel(label)
            if let unit, isAnswered {
                // A finished field reads as plain text, "152 cm"; the capsule is for the one being typed.
                Text(unit)
                    .font(Theme.Typeface.field)
                    .foregroundStyle(Theme.ink)
                    .accessibilityHidden(true)
                Spacer(minLength: 0)
            } else if let unit {
                if let onUnit {
                    Button(action: onUnit) { capsule(unit) }
                        .buttonStyle(PressStyle())
                        .accessibilityLabel("Unit, \(unit)")
                        .accessibilityHint("Switches between metric and imperial")
                } else {
                    capsule(unit)
                        .accessibilityHidden(true)
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: Theme.Size.option)
        .background(isAnswered ? section.selected : Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
        .contentShape(.rect)
        .onTapGesture { focus.wrappedValue = true }
    }

    private func capsule(_ unit: String) -> some View {
        Text(unit)
            .font(Theme.Typeface.callout.weight(.semibold))
            .foregroundStyle(section.color)
            .padding(.horizontal, Theme.Spacing.sm)
            .frame(minWidth: 52, minHeight: 26)
            .overlay(Capsule().strokeBorder(section.color, lineWidth: 1.5))
            .frame(minHeight: Theme.Size.target)
            .contentShape(.rect)
    }
}
