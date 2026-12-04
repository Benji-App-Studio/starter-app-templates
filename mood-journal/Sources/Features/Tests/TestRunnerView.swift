import SwiftData
import SwiftUI

/// Takes a test one question at a time. Every answer is saved as it is given, so closing keeps your
/// place. The last answer shows the result.
struct TestRunnerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(AppModel.self) private var model
    let test: TestDefinition
    let record: TestRecord

    @State private var index = 0
    @State private var finished = false
    @State private var confirmsStop = false
    @State private var reports = false
    @State private var advancing = false

    var body: some View {
        Group {
            if finished {
                NavigationStack {
                    TestResultView(test: test, record: record) { dismiss() }
                }
                .transition(.opacity)
            } else {
                questionPage
            }
        }
        .animation(Motion.respecting(reduceMotion, Motion.step), value: finished)
        .onAppear { index = min(record.resumeIndex, test.questions.count - 1) }
    }

    private var questionPage: some View {
        let question = test.questions[index]
        let answer = record.answers.indices.contains(index) ? record.answers[index] : -1
        return VStack(spacing: Theme.Spacing.lg) {
            HStack(spacing: Theme.Spacing.sm) {
                CircleIconButton(symbol: "flag", label: "Report a problem with this question") { reports = true }
                ProgressView(value: Double(record.answeredCount), total: Double(test.questions.count))
                    .tint(Theme.accent)
                    .animation(Motion.quick, value: record.answeredCount)
                CircleIconButton(symbol: "xmark", label: "Stop test") { confirmsStop = true }
            }
            Text("\(index + 1) of \(test.questions.count)")
                .font(Theme.Typeface.captionBold)
                .foregroundStyle(Theme.secondary)
                .monospacedDigit()
            if index >= test.questions.count * 2 / 3 && index < test.questions.count - 1 && test.questions.count > 5 {
                Label("You're one step closer, don't stop", systemImage: "sparkles")
                    .font(Theme.Typeface.captionBold)
                    .foregroundStyle(Theme.Tint.sunInk)
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(Theme.Tint.sun, in: .capsule)
                    .transition(.opacity)
            }
            Spacer(minLength: 0)
            VStack(spacing: Theme.Spacing.xl) {
                Text(question.text)
                    .font(Theme.Typeface.statement)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                switch test.style {
                case .likert: LikertRow(selected: answer, choose: choose)
                case .choice: ChoiceList(options: question.options, selected: answer, choose: choose)
                }
            }
            .id(index)
            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            Spacer(minLength: 0)
            HStack {
                CircleIconButton(symbol: "chevron.left", label: "Previous question") { index -= 1 }
                    .disabled(index == 0)
                    .opacity(index == 0 ? Theme.Opacity.disabled : 1)
                Spacer()
                if answer >= 0 && index + 1 < test.questions.count {
                    CircleIconButton(symbol: "chevron.right", label: "Next question") { index += 1 }
                }
            }
        }
        .padding(Theme.Spacing.gutter)
        .paperBackground()
        .animation(Motion.respecting(reduceMotion, Motion.step), value: index)
        .sensoryFeedback(.selection, trigger: record.answeredCount)
        .confirmationDialog("Are you sure?", isPresented: $confirmsStop, titleVisibility: .visible) {
            Button("Yes, stop", role: .destructive) { dismiss() }
            Button("No", role: .cancel) {}
        } message: {
            Text("You want to stop this test? Your answers so far are saved.")
        }
        .sheet(isPresented: $reports) {
            ReportSheet(test: test, question: question.text)
        }
    }

    private func choose(_ option: Int) {
        guard !advancing else { return }
        var answers = record.answers
        answers[index] = option
        record.answers = answers
        advancing = true
        Task {
            try? await Task.sleep(for: .milliseconds(300))
            advancing = false
            let answers = record.answers
            if let next = answers.indices.first(where: { $0 > index && answers[$0] < 0 }) ?? answers.firstIndex(of: -1) {
                index = next
            } else {
                complete()
            }
        }
    }

    private func complete() {
        record.completedAt = .now
        record.outcomeID = test.outcome(for: record.answers).id
        context.insert(InboxItem(title: "\(test.title) result saved",
                                 body: test.outcome(for: record.answers).headline, symbol: "checkmark.seal.fill"))
        model.recordActivity()
        finished = true
    }
}
