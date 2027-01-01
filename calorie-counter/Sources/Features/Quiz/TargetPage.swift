import SwiftUI

/// The weight to reach and how fast. The lowest weight is the lowest healthy one for the height, and each
/// speed says what it means in calories and in weight a week.
struct TargetPage: View {
    private enum Field: Hashable { case weight }

    @Binding var answers: QuizAnswers
    @Binding var isTyping: Bool
    let onNext: () -> Void
    @State private var weight: String
    @State private var pace: Int
    @State private var problem: String?
    @FocusState private var focus: Field?

    init(answers: Binding<QuizAnswers>, isTyping: Binding<Bool>, onNext: @escaping () -> Void) {
        _answers = answers
        _isTyping = isTyping
        self.onNext = onNext
        let saved = answers.wrappedValue
        _weight = State(initialValue: saved.targetKg.map { Units.number(saved.imperial ? $0 * Units.poundsPerKilo : $0) } ?? "")
        _pace = State(initialValue: saved.pace)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                QuizTitle(title: "Which weight feels right?", detail: now)
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    NumberField(title: "My goal", unit: answers.imperial ? "lb" : "kg", text: $weight, field: Field.weight, focus: $focus, allowsDecimals: true)
                        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.tile, style: .continuous))
                    if let problem {
                        Text(problem)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.alert)
                    }
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("How fast?")
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(0..<3) { index in
                        AnswerRow(option: QuizOption(String(index), ["Slowly", "In between", "Faster"][index], speed(index)), isPicked: pace == index) {
                            pace = index
                            focus = nil
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .footBar {
            Button("Next", action: next)
                .buttonStyle(.primary)
                .disabled(weight.isEmpty)
        }
        .onChange(of: focus) { _, field in isTyping = field != nil }
        .sensoryFeedback(.selection, trigger: pace)
    }

    private var now: String? { answers.weightKg.map { "You are at \(answers.weightText($0)) now." } }

    /// "1,540 calories a day, about 0.3 kg a week", from the plan this speed really gives.
    private func speed(_ index: Int) -> String {
        var trial = answers
        trial["pace"] = String(index)
        let target = TargetMath.suggestedTarget(trial)
        let weekly = abs(Double(target - TargetMath.maintenance(trial))) * 7 / 7700
        return "\(target.formatted()) calories a day, about \(Units.weight((weekly * 10).rounded() / 10, imperial: answers.imperial)) a week"
    }

    private func next() {
        problem = nil
        guard let typed = Units.parse(weight), let current = answers.weightKg else { return }
        let kg = answers.imperial ? typed / Units.poundsPerKilo : typed
        let lowest = TargetMath.lowestHealthyWeight(heightCm: answers.heightCm ?? 170)
        if kg < lowest {
            problem = "For your height, a healthy weight starts at \(answers.weightText((lowest * 2).rounded(.up) / 2))."
        } else if kg > 300 {
            problem = "Type a weight up to \(answers.weightText(300))."
        } else if answers.goal == .lose, kg >= current {
            problem = "To lose weight, type less than \(answers.weightText(current))."
        } else if answers.goal == .muscle, kg <= current {
            problem = "To gain muscle, type more than \(answers.weightText(current))."
        }
        guard problem == nil else { return focus = .weight }
        var saved = answers
        saved["target"] = String(kg)
        saved["pace"] = String(pace)
        answers = saved
        focus = nil
        onNext()
    }
}
