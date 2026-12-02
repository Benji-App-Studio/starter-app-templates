import SwiftData
import SwiftUI

/// One screen for the whole flow. The header (back and four dots) and the button never move; only the
/// question between them changes: the old one fades out in place and the next rises in by a few points.
/// Nothing is pushed and nothing slides sideways.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    /// Which of the four starters stay in the plan.
    @State private var kept: Set<Int> = [0, 1, 2, 3]
    /// How many plan keys have been built so far (0…4).
    @State private var built = 0

    private let steps = OnboardingConfig.steps
    private var step: OnboardingStep { steps[index] }
    private var isLast: Bool { index == steps.count - 1 }
    private var starters: [Starter] { HabitStarters.starters(focus: model.answer("focus")) }

    private var canContinue: Bool {
        switch step.kind {
        case .welcome: true
        case .question: step.question.map { model.answer($0.id) != nil } ?? true
        case .plan: built >= starters.count
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(count: steps.count, index: index, onBack: back)
                .padding(.horizontal, Theme.Spacing.gutter)

            ZStack {
                OnboardingStepView(step: step, starters: starters, kept: $kept, built: built)
                    .id(step.id)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Theme.background)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            ActionDock(title: isLast ? "Get started" : "Continue", isEnabled: canContinue, action: advance)
        }
        .task(id: index) { await buildPlanIfNeeded() }
        .onChange(of: model.answers["focus"]) {
            kept = Set(starters.indices)
        }
    }

    /// The plan's build moment: one key every 0.3 s, about 1.2 s in all, then the button wakes.
    private func buildPlanIfNeeded() async {
        guard step.kind == .plan else {
            built = 0
            return
        }
        guard built < starters.count else { return }
        for count in 1...starters.count {
            try? await Task.sleep(for: Motion.planBuildInterval)
            if Task.isCancelled { return }
            withAnimation(Motion.step) { built = count }
        }
    }

    private func advance() {
        guard canContinue else { return }
        if isLast {
            finish()
        } else {
            withAnimation(Motion.step) { index += 1 }
        }
    }

    private func back() {
        guard index > 0 else { return }
        withAnimation(Motion.step) { index -= 1 }
    }

    /// Creates the kept starter habits at the check-in time and leaves onboarding.
    private func finish() {
        guard !model.onboardingDone else { return }
        let reminder = model.checkin.time
        for (position, starter) in starters.enumerated() where kept.contains(position) {
            context.insert(Habit(name: starter.name, symbol: starter.symbol, days: Weekdays.everyDay, reminder: reminder))
        }
        try? context.save()
        model.onboardingDone = true
    }
}
