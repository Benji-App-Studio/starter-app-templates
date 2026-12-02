import SwiftUI

/// One screen for the whole flow. The header (back, and the glass that is the progress), and the
/// button never move. Each answered step pours a quarter of a glass; only the question beneath
/// changes, fading out while the next one rises in. Nothing is pushed onto a stack.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    /// When the glass last rose, so its surface swells with each step.
    @State private var lastPour: Date?
    /// True during the plan step's build moment, before the plan is ready.
    @State private var isBuilding = false

    private let steps = OnboardingConfig.steps
    private var step: OnboardingStep { steps[index] }
    private var isLast: Bool { index == steps.count - 1 }
    private var level: Double { Double(index) / Double(steps.count - 1) }

    private var canContinue: Bool {
        if isBuilding { return false }
        guard let question = step.question else { return true }
        return model.answer(question.id) != nil
    }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(canGoBack: index > 0, onBack: back)
                .padding(.horizontal, Theme.Spacing.xs)

            GoalPreview(
                step: step,
                stepNumber: index + 1,
                stepCount: steps.count,
                level: level,
                lastPour: lastPour,
                isBuilding: isBuilding
            )
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.md)

            ZStack {
                OnboardingStepView(step: step, isBuilding: isBuilding)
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
        .sensoryFeedback(.impact(flexibility: .soft), trigger: index)
        .task(id: step.isPlan) {
            guard step.isPlan else {
                isBuilding = false
                return
            }
            await build()
        }
    }

    private func advance() {
        guard canContinue else { return }
        if isLast {
            model.onboardingDone = true
            return
        }
        if steps[index + 1].isPlan {
            isBuilding = true
        }
        lastPour = .now
        withAnimation(Motion.step) { index += 1 }
    }

    private func back() {
        guard index > 0 else { return }
        withAnimation(Motion.step) { index -= 1 }
    }

    /// The plan step's one build moment: the glass pours full while the goal is worked out line by
    /// line, then the plan and the reminder choice appear.
    private func build() async {
        isBuilding = true
        try? await Task.sleep(for: Motion.buildPause)
        guard !Task.isCancelled else { return }
        withAnimation(Motion.step) { isBuilding = false }
    }
}
