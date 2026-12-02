import SwiftUI

/// One screen for the whole flow. The header, the counter preview and the button never move; each
/// question appears in place under the preview, and every answer fills in a line of what the person
/// will keep. Nothing is pushed and nothing slides across. At accessibility text sizes the preview
/// scrolls with the question, so it can never crowd the options off the screen.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var index = 0
    /// The plan step has run the preview to 30 days.
    @State private var isBuilt = false
    /// The build has finished and the button can finish onboarding.
    @State private var isReady = false

    private let steps = OnboardingConfig.steps
    private var step: OnboardingStep { steps[index] }
    private var isLast: Bool { index == steps.count - 1 }
    private var isPlan: Bool { step.id == OnboardingConfig.planStepID }

    private var canContinue: Bool {
        if let question = step.question { return model.answer(question.id) != nil }
        return isPlan ? isReady : true
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            OnboardingHeader(count: steps.count, index: index, onBack: back)
                .padding(.horizontal, Theme.Spacing.xs)
            if typeSize.isAccessibilitySize {
                // The new question scrolls into view, so it never starts below the fold.
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                            CounterPreview(answers: model.answers, isBuilt: isBuilt)
                            ZStack {
                                OnboardingStepBody(step: step, isReady: isReady)
                                    .id(step.id)
                                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                            }
                        }
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.bottom, Theme.Spacing.xl)
                    }
                    .scrollBounceBehavior(.basedOnSize)
                    .onChange(of: index) {
                        proxy.scrollTo(step.id, anchor: .top)
                    }
                }
            } else {
                CounterPreview(answers: model.answers, isBuilt: isBuilt)
                    .padding(.horizontal, Theme.Spacing.gutter)
                ZStack {
                    OnboardingStepContent(step: step, isReady: isReady)
                        .id(step.id)
                        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(Theme.background)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            ActionDock(title: isLast ? "Get started" : "Continue", isEnabled: canContinue, action: advance) {
                Color.clear
            }
        }
        .task(id: index) { await buildPlanIfShown() }
        .sensoryFeedback(.impact(weight: .light), trigger: index)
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
        withAnimation(Motion.step) { index -= 1 }
    }

    /// On the plan step the preview runs to 30 days with the real numbers from the answers, then the
    /// button wakes up. Under Reduce Motion the result shows at once.
    private func buildPlanIfShown() async {
        guard isPlan else {
            withAnimation(Motion.step) {
                isBuilt = false
                isReady = false
            }
            return
        }
        guard !reduceMotion else {
            isBuilt = true
            isReady = true
            return
        }
        withAnimation(Motion.build) { isBuilt = true }
        try? await Task.sleep(for: Motion.buildDuration)
        guard !Task.isCancelled else { return }
        withAnimation(Motion.step) { isReady = true }
    }
}
