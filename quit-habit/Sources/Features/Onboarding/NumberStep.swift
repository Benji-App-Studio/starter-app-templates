import SwiftUI

/// A question answered with a whole number on the number pad. Continue unlocks inside `range`;
/// outside it, a line says what is allowed.
struct NumberStep: View {
    let question: String
    let placeholder: String
    let range: ClosedRange<Int>
    let save: (Int) -> Void
    @State private var value: Int?
    @FocusState private var focused: Bool

    init(question: String, placeholder: String, initial: Int?, range: ClosedRange<Int>, save: @escaping (Int) -> Void) {
        self.question = question
        self.placeholder = placeholder
        self.range = range
        self.save = save
        _value = State(initialValue: initial)
    }

    private var isValid: Bool { value.map(range.contains) ?? false }

    var body: some View {
        QuizPage(question: question, canContinue: isValid, onContinue: submit) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                TextField(placeholder, value: $value, format: .number.grouping(.never))
                    .keyboardType(.numberPad)
                    .focused($focused)
                    .font(Theme.Typeface.numeral)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .padding(Theme.Spacing.md)
                    .selectionOutline(focused)
                    .accessibilityLabel(question)
                if let value, !range.contains(value) {
                    FieldMessage(text: "Enter a number from \(range.lowerBound) to \(range.upperBound).", isProblem: true)
                }
            }
        }
        .onAppear { focused = true }
    }

    private func submit() {
        guard let value, isValid else { return }
        save(value)
    }
}
