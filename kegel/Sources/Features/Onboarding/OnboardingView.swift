import SwiftUI

/// The fifteen-step quiz. Owns which step shows; answers go straight into `AppModel` so a relaunch
/// keeps them. Single-choice answers stay lit for a moment, then the next step rises in.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step: OnboardingStep = .goal
    @State private var isAdvancing = false

    var body: some View {
        VStack(spacing: 0) {
            topBar
            ZStack {
                content
                    .id(step)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .frame(maxHeight: .infinity)
        }
        .background(Theme.background.ignoresSafeArea())
        .animation(Motion.screen, value: step)
    }

    private var topBar: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: back) {
                Image(systemName: "chevron.left")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .opacity(step.showsBack ? 1 : 0)
            .disabled(!step.showsBack)
            .accessibilityLabel("Back")
            .accessibilityHidden(!step.showsBack)
            OnboardingProgress(step: step)
                .padding(.trailing, Theme.Spacing.gutter)
                .opacity(step == .goal ? 0 : 1)
                .accessibilityHidden(step == .goal)
        }
        .padding(.leading, Theme.Spacing.xs)
        .frame(height: Theme.Size.tapTarget)
    }

    @ViewBuilder
    private var content: some View {
        switch step {
        case .goal:
            GoalStep(question: OnboardingConfig.goal, selection: selection(OnboardingConfig.goal),
                     onPick: { pick($0, in: OnboardingConfig.goal, advances: false) }, onContinue: advance)
        case .age, .body:
            if let question = step.question {
                ArtGridStep(question: question, selection: selection(question)) { pick($0, in: question) }
            }
        case .heard:
            YesNoStep(question: OnboardingConfig.heard, selection: selection(OnboardingConfig.heard)) {
                pick($0, in: OnboardingConfig.heard)
            }
        case .erection, .finish, .sleep, .habits, .stress, .bladder:
            if let question = step.question {
                QuestionStep(question: question, selection: selection(question),
                             onPick: { pick($0, in: question) }, onContinue: advance)
            }
        case .proof:
            ProofStep(onContinue: advance)
        case .reminder:
            ReminderStep(onContinue: advance)
        case .learn:
            LessonsStep(onContinue: advance)
        case .building:
            BuildingStep(onDone: advance)
        case .ready:
            ReadyStep(onContinue: finish)
        }
    }

    private func selection(_ question: OnboardingQuestion) -> Set<String> {
        guard let stored = model.answer(question.id), !stored.isEmpty else { return [] }
        return Set(stored.split(separator: ",").map(String.init))
    }

    private func pick(_ option: OnboardingOption, in question: OnboardingQuestion, advances: Bool = true) {
        guard !isAdvancing else { return }
        if question.allowsMultiple {
            var current = selection(question)
            if current.contains(option.id) {
                current.remove(option.id)
            } else if option.isExclusive {
                current = [option.id]
            } else {
                let exclusive = Set(question.options.filter(\.isExclusive).map(\.id))
                current.subtract(exclusive)
                current.insert(option.id)
            }
            let ordered = question.options.map(\.id).filter(current.contains)
            model.answers[question.id] = ordered.joined(separator: ",")
            return
        }
        model.answers[question.id] = option.id
        guard advances else { return }
        isAdvancing = true
        Task {
            try? await Task.sleep(for: Motion.answerHold)
            isAdvancing = false
            advance()
        }
    }

    private func advance() {
        guard let next = step.next else { return finish() }
        step = next
    }

    private func back() {
        guard step.showsBack, let previous = step.previous else { return }
        step = previous
    }

    private func finish() {
        model.onboardingDone = true
    }
}
