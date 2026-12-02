import SwiftUI

/// One screen for the whole flow. The mesh fills it and takes the colors of the mix your answers
/// are building, even before you press Continue. The header and the button never move; only the
/// question between them changes, the old one fading out while the next rises in slowly.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    /// The answer being considered on this step. Committed to `AppModel` by Continue.
    @State private var selection: String?
    @State private var isBuilding = false

    private let steps = OnboardingConfig.steps
    private var step: OnboardingStep { steps[index] }
    private var isLast: Bool { index == steps.count - 1 }

    private var previewAnswers: [String: String] {
        var answers = model.answers
        if let question = step.question, let selection {
            answers[question.id] = selection
        }
        return answers
    }

    private var plan: NightPlan { NightPlanner.plan(for: previewAnswers) }

    private var meshHues: [UInt32] {
        step.kind == .welcome ? [] : plan.sounds.map { SoundLibrary.sound($0.id).hue }
    }

    private var canContinue: Bool {
        if isBuilding { return false }
        return step.question == nil || selection != nil
    }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(count: steps.count, index: index, onBack: back)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)

            ZStack {
                OnboardingStepView(step: step, plan: plan, selection: $selection, onBuilt: finishBuilding)
                    .id(step.id)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            VStack(spacing: 0) {
                PrimaryButton(title: isLast ? "Get started" : "Continue", isEnabled: canContinue, action: advance)
                // The paywall's links row sits here; kept empty so the button lands in the same place.
                Color.clear
                    .frame(height: Theme.Size.linksRow)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
        }
        .background {
            NightMesh(hues: meshHues)
                .ignoresSafeArea()
        }
        .background(Theme.background)
        .sensoryFeedback(.impact(weight: .light), trigger: index)
        .sensoryFeedback(.success, trigger: isBuilding) { old, new in old && !new }
    }

    private func advance() {
        guard canContinue else { return }
        if let question = step.question, let selection {
            model.answers[question.id] = selection
        }
        if isLast {
            model.timerMinutes = plan.timerMinutes
            model.onboardingDone = true
            return
        }
        move(to: index + 1)
    }

    private func back() {
        guard index > 0 else { return }
        move(to: index - 1)
    }

    private func move(to newIndex: Int) {
        withAnimation(Motion.step) {
            index = newIndex
            selection = steps[newIndex].question.flatMap { model.answer($0.id) }
            isBuilding = steps[newIndex].kind == .plan
        }
    }

    private func finishBuilding() {
        withAnimation(Motion.step) { isBuilding = false }
    }
}
