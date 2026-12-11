import SwiftData
import SwiftUI

/// The knowledge check: one question at a time. Picking an answer shows right or wrong with a short
/// explanation; the last page shows the score.
struct QuizView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    @State private var picked: Int?
    @State private var score = 0

    private let questions = QuizLibrary.questions
    private var isFinished: Bool { index >= questions.count }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: PlanStep.quiz.title) { dismiss() }
            ZStack {
                if isFinished { result } else { question(questions[index]) }
            }
            .id(index)
            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
        }
        .background(Theme.background)
        .animation(Motion.screen, value: index)
        .sensoryFeedback(trigger: picked) { _, new in
            guard let new, !isFinished else { return nil }
            return new == questions[index].correct ? .success : .error
        }
    }

    private func question(_ item: QuizQuestion) -> some View {
        StepScaffold(buttonTitle: index == questions.count - 1 ? "See result" : "Next",
                     isEnabled: picked != nil, onButton: next) {
            Text("Question \(index + 1) of \(questions.count)")
                .font(Theme.Typeface.caption.weight(.semibold))
                .foregroundStyle(Theme.accent)
            StepHeader(title: item.prompt)
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(Array(item.options.enumerated()), id: \.offset) { offset, label in
                    answerRow(label: label, offset: offset, correct: item.correct)
                }
            }
            if picked != nil {
                InfoNote(text: item.explanation, symbol: picked == item.correct ? "checkmark.circle" : "lightbulb")
                    .transition(.opacity)
            }
        }
        .motion(Motion.quick, value: picked)
    }

    private func answerRow(label: String, offset: Int, correct: Int) -> some View {
        let revealed = picked != nil
        let tint: Color = offset == correct ? Theme.positive : Theme.negative
        let lit = revealed && (offset == correct || offset == picked)
        return Button { if picked == nil { pick(offset, correct: correct) } } label: {
            HStack {
                Text(label)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(lit ? Theme.onAccent : Theme.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if lit {
                    Image(systemName: offset == correct ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundStyle(Theme.onAccent)
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.optionHeight)
            .background(lit ? tint : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .accessibilityValue(lit ? (offset == correct ? "Correct" : "Wrong") : "")
    }

    private var result: some View {
        StepScaffold(buttonTitle: "Done", onButton: { dismiss() }) {
            ArtPlate(name: "artAfter", height: Theme.Size.stepArt)
            StepHeader(title: "\(score) of \(questions.count) correct",
                       subtitle: score == questions.count
                           ? "Perfect. You know exactly what to do."
                           : "Good start. The Learn tab covers the rest.")
        }
        .onAppear { StepMarker.mark(.quiz, in: context) }
    }

    private func pick(_ offset: Int, correct: Int) {
        picked = offset
        if offset == correct { score += 1 }
    }

    private func next() {
        picked = nil
        index += 1
    }
}
