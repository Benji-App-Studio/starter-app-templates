import SwiftUI

/// One screen for the whole flow. The header and the button never move; each step is a new label
/// section that fades in where the last one was (rising 8 pt), and its heavy rule draws across once.
/// Nothing is pushed or slid.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    @State private var planReady = false

    private let steps = OnboardingConfig.steps
    private var step: OnboardingStep { steps[index] }
    private var isLast: Bool { index == steps.count - 1 }

    private var canContinue: Bool {
        switch step.kind {
        case .welcome: true
        case .question(let question): model.answer(question.id) != nil
        case .plan: planReady
        }
    }

    var body: some View {
        ScrollView {
            ZStack(alignment: .top) {
                OnboardingStepContent(step: step, planReady: $planReady)
                    .id(step.id)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.paper)
        .safeAreaInset(edge: .top, spacing: 0) {
            OnboardingHeader(count: steps.count, index: index, onBack: back)
                .padding(.horizontal, Theme.Spacing.gutter - Theme.Spacing.sm)
                .background(Theme.paper)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomBar(button: PrimaryButton(title: isLast ? "Get started" : "Continue", isEnabled: canContinue, action: advance)) {
                // Reserved, so the button sits exactly where the paywall's does.
            }
        }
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
        planReady = false
        withAnimation(Motion.step) { index -= 1 }
    }
}
