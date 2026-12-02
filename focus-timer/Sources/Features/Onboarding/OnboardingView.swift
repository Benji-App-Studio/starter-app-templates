import SwiftUI

/// One screen for the whole flow. The header, the dial and the button never move. The dial turns
/// to whatever the answers mean; only the question under it changes, fading out while the next one
/// rises in. Nothing is pushed onto a stack.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    /// True during the plan step's build moment, while the dial winds up from zero.
    @State private var isBuilding = false
    /// Turns the plan dial from zero to the plan's length; set one frame after the step appears.
    @State private var isWound = false

    private let steps = OnboardingConfig.steps
    private var step: OnboardingStep { steps[index] }
    private var isLast: Bool { index == steps.count - 1 }
    private var plan: FocusSettings { FocusSettings(answers: model.answers) }

    private var canContinue: Bool {
        if isBuilding { return false }
        guard let question = step.question else { return true }
        return model.answer(question.id) != nil
    }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(count: steps.count, index: index, onBack: back)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)

            OnboardingDial(step: step, plan: plan, isBuilding: isBuilding, isWound: isWound)
                .padding(.top, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.xl)

            ZStack {
                OnboardingStepView(step: step, plan: plan, isBuilding: isBuilding)
                    .id(step.id)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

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
        .background(Theme.background)
        .sensoryFeedback(.impact(weight: .light), trigger: index)
        .task(id: step.isPlan) {
            if step.isPlan {
                await build()
            } else {
                isBuilding = false
                isWound = false
            }
        }
    }

    private func advance() {
        guard canContinue else { return }
        if isLast {
            model.onboardingDone = true
        } else {
            if steps[index + 1].isPlan {
                // The plan dial starts at zero; `build()` winds it up once it is on screen.
                isBuilding = true
                isWound = false
            }
            withAnimation(Motion.step) { index += 1 }
        }
    }

    private func back() {
        guard index > 0 else { return }
        withAnimation(Motion.step) { index -= 1 }
    }

    /// The plan step's one build moment: the dial winds from zero to the plan's length while the
    /// real numbers are shown, then the plan appears.
    private func build() async {
        isBuilding = true
        isWound = true
        try? await Task.sleep(for: Motion.buildPause)
        guard !Task.isCancelled else { return }
        withAnimation(Motion.step) { isBuilding = false }
    }
}
