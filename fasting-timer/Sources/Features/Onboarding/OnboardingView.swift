import SwiftUI

/// One screen for the whole flow. The header, the ring and the button never move; each answer
/// moves the ring (picking 16:8 sweeps the arc to a 16-hour window) and the question beneath it
/// fades out while the next one fades in, rising a few points. Nothing is pushed onto a stack.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    @State private var builtPlan = false

    private let steps = OnboardingConfig.steps
    private var step: OnboardingStep { steps[index] }
    private var isLast: Bool { index == steps.count - 1 }

    private var canContinue: Bool {
        if isLast { return builtPlan }
        guard let question = step.question else { return true }
        return model.answer(question.id) != nil
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            OnboardingHeader(count: steps.count, index: index, onBack: back)
                .padding(.horizontal, Theme.Spacing.gutter)

            OnboardingDial(stepID: step.id, answers: model.answers, isBuilt: builtPlan)
                .frame(width: Theme.Size.onboardingRing, height: Theme.Size.onboardingRing)

            ZStack {
                OnboardingStepContent(step: step, onBuilt: planBuilt)
                    .id(step.id)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

            ActionFooter(title: isLast ? "Get started" : "Continue", isEnabled: canContinue, action: advance) {
                EmptyView()
            } links: {
                EmptyView()
            }
        }
        .padding(.top, Theme.Spacing.xs)
        .background(NightSky(dawn: Double(index) / Double(steps.count - 1)))
        .sensoryFeedback(.selection, trigger: model.answers)
    }

    private func advance() {
        guard canContinue else { return }
        if isLast {
            model.onboardingDone = true
        } else {
            withAnimation(Motion.step) { index += 1 }
        }
    }

    private func back() {
        guard index > 0 else { return }
        builtPlan = false
        withAnimation(Motion.step) { index -= 1 }
    }

    private func planBuilt() {
        withAnimation(Motion.ring) { builtPlan = true }
    }
}
