import SwiftUI

/// A question with options. A single answer goes on by itself after a beat, so the bite is seen.
struct QuestionPage: View {
    let id: String
    let question: QuizQuestion
    @Binding var answers: QuizAnswers
    let onNext: () -> Void
    @State private var picked: Set<String>
    @State private var goesOn = false

    init(id: String, question: QuizQuestion, answers: Binding<QuizAnswers>, onNext: @escaping () -> Void) {
        self.id = id
        self.question = question
        _answers = answers
        self.onNext = onNext
        let known = Set(question.options.map(\.id))
        _picked = State(initialValue: answers.wrappedValue.selections(id).intersection(known))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                QuizTitle(title: question.title, detail: question.detail)
                VStack(spacing: Theme.Spacing.xs) {
                    ForEach(question.options) { option in
                        AnswerRow(option: option, isPicked: picked.contains(option.id)) { pick(option) }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .footBar {
            if question.allowsSeveral {
                Button("Next") {
                    answers.setSelections(id, picked)
                    onNext()
                }
                .buttonStyle(.primary)
                .disabled(picked.isEmpty)
            }
        }
        .sensoryFeedback(.selection, trigger: picked)
    }

    private func pick(_ option: QuizOption) {
        guard !goesOn else { return }
        guard question.allowsSeveral else {
            goesOn = true
            picked = [option.id]
            answers[id] = option.id
            Task {
                try? await Task.sleep(for: .seconds(0.3))
                onNext()
            }
            return
        }
        if picked.contains(option.id) {
            picked.remove(option.id)
        } else if option.id == question.exclusive {
            picked = [option.id]
        } else {
            picked.insert(option.id)
            if let exclusive = question.exclusive { picked.remove(exclusive) }
        }
    }
}
