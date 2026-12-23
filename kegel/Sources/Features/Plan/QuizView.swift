import SwiftData
import SwiftUI

/// The knowledge check: one question at a time. Pick an answer, then Check: a green or red panel
/// says whether it was right and why. The last page shows the score.
struct QuizView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    @State private var chosen: Int?
    @State private var checked = false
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
        .sensoryFeedback(.selection, trigger: chosen)
        .sensoryFeedback(trigger: checked) { _, new in
            guard new, !isFinished, let chosen else { return nil }
            return chosen == questions[index].correct ? .success : .error
        }
    }

    private func question(_ item: QuizQuestion) -> some View {
        StepScaffold(buttonTitle: checked ? (index == questions.count - 1 ? "See result" : "Next") : "Check",
                     isEnabled: chosen != nil, onButton: checked ? next : check) {
            progress
            StepHeader(title: item.prompt)
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(Array(item.options.enumerated()), id: \.offset) { offset, label in
                    answerRow(label: label, offset: offset, correct: item.correct)
                }
            }
            if checked, let chosen {
                verdict(item, isRight: chosen == item.correct)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
        .motion(Motion.quick, value: checked)
        .motion(Motion.quick, value: chosen)
    }

    private var progress: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(questions.indices, id: \.self) { item in
                Capsule()
                    .fill(item <= index ? Theme.accent : Theme.track)
                    .frame(height: Theme.Spacing.xxs)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Question \(index + 1) of \(questions.count)")
    }

    private func verdict(_ item: QuizQuestion, isRight: Bool) -> some View {
        let tint = isRight ? Theme.positive : Theme.negative
        return VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Label(isRight ? "Correct" : "Not quite", systemImage: isRight ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(Theme.Typeface.headline)
                .foregroundStyle(tint)
            if !isRight {
                Text("The answer is: \(item.options[item.correct])")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(item.explanation)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.md)
        .background(tint.opacity(0.12), in: .rect(cornerRadius: Theme.Radius.row))
        .overlay { RoundedRectangle(cornerRadius: Theme.Radius.row).stroke(tint.opacity(0.4), lineWidth: Theme.Stroke.hairline) }
        .accessibilityElement(children: .combine)
    }

    private func answerRow(label: String, offset: Int, correct: Int) -> some View {
        let isChosen = chosen == offset
        let tint: Color? = checked ? (offset == correct ? Theme.positive : (isChosen ? Theme.negative : nil)) : nil
        let filled = tint != nil || (isChosen && !checked)
        return Button { if !checked { chosen = offset } } label: {
            HStack(spacing: Theme.Spacing.sm) {
                Text(label)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(filled ? Theme.onAccent : Theme.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                Image(systemName: checked ? (offset == correct ? "checkmark.circle.fill" : (isChosen ? "xmark.circle.fill" : "circle"))
                                          : (isChosen ? "largecircle.fill.circle" : "circle"))
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(filled ? Theme.onAccent : Theme.faint)
                    .contentTransition(.symbolEffect(.replace))
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.optionHeight)
            .background(tint ?? (isChosen ? Theme.accent : Theme.surface), in: .rect(cornerRadius: Theme.Radius.row))
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .disabled(checked && !isChosen && offset != correct)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
        .accessibilityValue(checked ? (offset == correct ? "Correct answer" : (isChosen ? "Wrong" : "")) : "")
    }

    private var result: some View {
        StepScaffold(buttonTitle: "Done", onButton: { dismiss() }) {
            Theme.stage
                .frame(height: Theme.Size.stepArt)
                .overlay {
                    Image(decorative: score == questions.count ? "artMedal" : "artBook")
                        .resizable()
                        .scaledToFit()
                        .padding(Theme.Spacing.lg)
                }
                .clipShape(.rect(cornerRadius: Theme.Radius.card))
                .accessibilityHidden(true)
            StepHeader(title: "\(score) of \(questions.count) correct",
                       subtitle: score == questions.count
                           ? "Perfect. You know exactly what to do."
                           : "Good start. The Learn tab covers the rest.")
        }
        .onAppear { StepMarker.mark(.quiz, in: context) }
    }

    private func check() {
        guard let chosen else { return }
        if chosen == questions[index].correct { score += 1 }
        checked = true
    }

    private func next() {
        chosen = nil
        checked = false
        index += 1
    }
}
