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
        ZStack {
            if finished {
                NavigationStack {
                    TestResultView(test: test, record: record) { dismiss() }
                }
                .transition(IrisTransition(origin: .center))
                .zIndex(1)
            } else {
                questionPage
            }
        }
        .animation(Motion.respecting(reduceMotion, Motion.celebrate), value: finished)
        .onAppear { index = min(record.resumeIndex, test.questions.count - 1) }
    }

    private var questionPage: some View {
        let question = test.questions[index]
        let answer = record.answers.indices.contains(index) ? record.answers[index] : -1
        return VStack(spacing: 0) {
            HStack(spacing: Theme.Spacing.sm) {
                squareButton("flag", label: "Report a problem with this question") { reports = true }
                ProgressTrack(value: Double(record.answeredCount) / Double(max(test.questions.count, 1)))
                    .animation(Motion.quick, value: record.answeredCount)
                squareButton("xmark", label: "Stop test") { confirmsStop = true }
            }
            // Long answers at large text sizes scroll; everything else stays still.
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    Text(question.text)
                        .font(.system(.title2, weight: .bold))
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .ink(question.text)
                        .accessibilityAddTraits(.isHeader)
                    if index >= test.questions.count * 2 / 3 && index < test.questions.count - 1 && test.questions.count > 5 {
                        Text("Almost there, keep going")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.plum)
                            .frame(maxWidth: .infinity, minHeight: 26)
                            .background(Theme.Tint.sky, in: .capsule)
                            .transition(.opacity)
                    }
                    switch test.style {
                    case .likert:
                        LikertRow(selected: answer, choose: choose)
                            .padding(.top, Theme.Spacing.section)
                    case .choice: ChoiceList(options: question.options, selected: answer, choose: choose)
                    }
                }
                .padding(.top, Theme.Spacing.page + Theme.Spacing.xl)
                .padding(.bottom, Theme.Spacing.md)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollClipDisabled()
            .id(index)
            .transition(.asymmetric(insertion: .identity, removal: AnyTransition(LeaveTransition())))
            HStack {
                if index > 0 {
                    Button { if !advancing { index -= 1 } } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(.title3, weight: .semibold))
                            .foregroundStyle(Theme.ink)
                            .frame(width: Theme.Size.backCircle, height: Theme.Size.backCircle)
                            .background(Theme.card.shadow(Theme.Shadow.card), in: .circle)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel("Previous question")
                    .transition(.opacity.combined(with: .scale))
                }
                Spacer()
            }
            .frame(height: Theme.Size.backCircle)
        }
        .padding(Theme.Spacing.gutter)
        .background { decor }
        .paperBackground()
        .animation(Motion.respecting(reduceMotion, Motion.step), value: index)
        .sensoryFeedback(.selection, trigger: record.answeredCount)
        .centeredDialog(isPresented: $confirmsStop, title: "Stop here?",
                        message: "Your answers are saved. You can continue from the Tests tab.",
                        actions: [DialogAction(title: "Keep going", role: .cancel),
                                  DialogAction(title: "Stop") { dismiss() }])
        .sheet(isPresented: $reports) {
            ReportSheet(test: test, question: question.text)
        }
    }

    /// Large pale shapes behind the question, as soft as the paper.
    private var decor: some View {
        ZStack {
            Circle()
                .fill(Theme.Tint.sky.opacity(0.6))
                .frame(width: 260, height: 260)
                .offset(x: -150, y: -260)
            RoundedRectangle(cornerRadius: 60)
                .fill(Theme.plumTint.opacity(0.6))
                .frame(width: 240, height: 240)
                .rotationEffect(.degrees(28))
                .offset(x: 170, y: 300)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private func squareButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(.callout, weight: .semibold))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.headerButton, height: Theme.Size.headerButton)
                .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.small))
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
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
        try? context.save()
        model.recordActivity()
        finished = true
    }
}
