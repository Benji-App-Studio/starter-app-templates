import SwiftData
import SwiftUI

/// Taking a self-check: one question at a time with a progress bar and back, a short "working it
/// out" pause, then the report. The result is saved when the report appears.
struct TestRunView: View {
    let test: SelfTest
    let onClose: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var index = 0
    @State private var answers: [Int: Int] = [:]
    @State private var stage: Stage = .questions
    @State private var score = 0

    private enum Stage: Hashable { case questions, analysing, report }

    private var question: TestQuestion { test.questions[index] }

    var body: some View {
        ZStack {
            PageBackground()
            switch stage {
            case .questions:
                questions
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            case .analysing:
                AnalysingView()
                    .transition(.opacity)
                    .task {
                        try? await Task.sleep(for: .seconds(2.4))
                        finish()
                    }
            case .report:
                TestReportView(test: test, score: score, onDone: onClose)
                    .transition(.opacity)
            }
        }
        .motion(Motion.screen, value: stage)
        .overlay(alignment: .top) { AchievementToastHost() }
    }

    private var questions: some View {
        VStack(spacing: Theme.Spacing.lg) {
            HStack(spacing: Theme.Spacing.sm) {
                Button {
                    if index > 0 { index -= 1 }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(index > 0 ? Theme.ink : Theme.muted.opacity(Theme.disabledOpacity))
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .disabled(index == 0)
                .accessibilityLabel("Previous question")
                ProgressView(value: Double(index + 1), total: Double(test.questions.count))
                    .tint(Theme.accent)
                    .accessibilityLabel("Question \(index + 1) of \(test.questions.count)")
                CloseButton(action: onClose)
                    .accessibilityIdentifier("test-close")
            }
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    Text("Question \(index + 1) of \(test.questions.count)")
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(test.category.color)
                    // Decorative glyph in a fixed tile: it stops growing at the default size so
                    // wide symbols such as "Abc" still fit.
                    Image(systemName: question.symbol)
                        .font(.title.weight(.semibold))
                        .foregroundStyle(test.category.color)
                        .frame(width: Theme.Size.thumb, height: Theme.Size.thumb)
                        .dynamicTypeSize(...DynamicTypeSize.large)
                        .background(test.category.soft, in: .rect(cornerRadius: Theme.Radius.row))
                        .accessibilityHidden(true)
                    Text(question.text)
                        .font(Theme.Typeface.title2)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    VStack(spacing: Theme.Spacing.xs) {
                        ForEach(Array(options.enumerated()), id: \.offset) { offset, title in
                            optionRow(title, value: offset)
                        }
                    }
                }
                .id(index)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xs)
        .motion(Motion.screen, value: index)
    }

    private var options: [String] { question.isQuiz ? question.options : SelfTest.scale }

    private func optionRow(_ title: String, value: Int) -> some View {
        let isOn = answers[question.id] == value
        return Button { pick(value) } label: {
            HStack {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: Theme.Spacing.xs)
                CheckMark(isOn: isOn)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.optionHeight)
            .background(isOn ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(isOn ? Theme.accent : Theme.hairline, lineWidth: Theme.Stroke.selected)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .accessibilityIdentifier("option-\(value)")
        .motion(Motion.quick, value: isOn)
    }

    /// Records the answer, then moves on after a beat so the selection is seen.
    private func pick(_ value: Int) {
        let current = index
        answers[question.id] = value
        Task {
            try? await Task.sleep(for: .milliseconds(250))
            guard index == current, stage == .questions else { return }
            if index < test.questions.count - 1 {
                index += 1
            } else {
                stage = .analysing
            }
        }
    }

    private func finish() {
        score = test.questions.reduce(0) { total, question in
            guard let answer = answers[question.id] else { return total }
            if question.isQuiz { return total + (answer == question.answer ? 1 : 0) }
            return total + answer
        }
        context.insert(TestResult(testID: test.id, score: score, maxScore: test.maxScore))
        try? context.save()
        model.announce(AchievementCenter.evaluate(in: context))
        stage = .report
    }
}
