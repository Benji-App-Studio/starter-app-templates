import SwiftUI

/// A question answered with a whole number on the number pad. Continue unlocks inside `range`;
/// outside it, a line says what is allowed.
struct NumberStep: View {
    let question: String
    let placeholder: String
    let range: ClosedRange<Int>
    /// Usual answers, one tap away.
    let quickPicks: [Int]
    let save: (Int) -> Void
    @State private var value: Int?
    @FocusState private var focused: Bool

    init(question: String, placeholder: String, initial: Int?, range: ClosedRange<Int>, quickPicks: [Int] = [], save: @escaping (Int) -> Void) {
        self.question = question
        self.placeholder = placeholder
        self.range = range
        self.quickPicks = quickPicks
        self.save = save
        _value = State(initialValue: initial)
    }

    private var isValid: Bool { value.map(range.contains) ?? false }

    var body: some View {
        QuizPage(question: question, canContinue: isValid, onContinue: submit) {
            GustStack(spacing: Theme.Spacing.sm) {
                TextField(placeholder, value: $value, format: .number.grouping(.never))
                    .keyboardType(.numberPad)
                    .focused($focused)
                    .entryField(isFocused: focused)
                    .accessibilityLabel(question)
                if let value, !range.contains(value) {
                    FieldMessage(text: "Enter a number from \(range.lowerBound) to \(range.upperBound).", isProblem: true)
                }
                if !quickPicks.isEmpty {
                    WrapLayout(spacing: Theme.Spacing.xs) {
                        ForEach(quickPicks, id: \.self) { pick in
                            ChoiceChip(title: "\(pick)", isSelected: value == pick) { value = pick }
                        }
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: value) { _, new in new.map(quickPicks.contains) ?? false }
        .focusAfterArrival($focused)
    }

    private func submit() {
        guard let value, isValid else { return }
        save(value)
    }
}
