import SwiftUI

/// A numeric field in the stacked body form. Answered fields turn the section tint.
struct MeasureField: View {
    let label: String
    @Binding var text: String
    var unit: String?
    var isAnswered = false
    var section: QuizSection = .profile
    var focus: FocusState<Bool>.Binding
    var keyboard: UIKeyboardType = .decimalPad

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            TextField(label, text: $text)
                .keyboardType(keyboard)
                .font(Theme.Typeface.lead)
                .foregroundStyle(Theme.ink)
                .focused(focus)
            if let unit {
                Text(unit)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: Theme.Size.option)
        .background(isAnswered ? section.selected : Theme.card, in: .rect(cornerRadius: Theme.Radius.field))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(label)
    }
}
