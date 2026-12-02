import SwiftData
import SwiftUI

/// One screen for the whole flow. The header (back and four set numbers), the plan table under it and
/// the button never move; only the question below the table changes: the old one fades out in place
/// and the next rises in by a few points. Nothing is pushed and nothing slides sideways.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    /// Plan rows checked by the build moment (0…2): the routines, then the rest timer.
    @State private var built = 0
    @State private var buildDone = 0

    private let steps = OnboardingConfig.steps
    private var step: OnboardingStep { steps[index] }
    private var isLast: Bool { index == steps.count - 1 }
    private var plan: StarterPlan { model.starterPlan }

    private var canContinue: Bool {
        switch step.kind {
        case .welcome: true
        case .question: step.question.map { model.answer($0.id) != nil } ?? true
        case .plan: built >= 2
        }
    }

    private var lines: [PlanLine] {
        let experience = model.answer(OnboardingConfig.experienceID)
        let days = model.answer(OnboardingConfig.daysID)
        return [
            PlanLine(id: 1, label: "Split", value: experience.map { _ in plan.splitName }, isSet: experience != nil),
            PlanLine(id: 2, label: "Week", value: days.map { Formats.count(AppModel.goal(fromAnswer: $0), "session") + " a week" }, isSet: days != nil),
            PlanLine(id: 3, label: "Routines", value: experience == nil ? nil : plan.routines.map(\.name).joined(separator: ", "), isSet: built >= 1),
            PlanLine(id: 4, label: "Rest", value: "\(model.restSeconds) s after each set", isSet: built >= 2),
        ]
    }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(count: steps.count, index: index, onBack: back)
                .padding(.horizontal, Theme.Spacing.gutter)
            PlanTable(lines: lines)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
            ZStack {
                OnboardingStepView(step: step, plan: plan, isBuilt: built >= 2)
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
        .sensoryFeedback(.success, trigger: buildDone)
    }

    /// The plan's build moment: the routines are written to SwiftData, then the two rows check off
    /// over 1.2 s and the button wakes.
    private func buildPlanIfNeeded() async {
        guard step.kind == .plan else {
            built = 0
            return
        }
        guard built < 2 else { return }
        StarterSeeder.writeForOnboarding(plan, model: model, in: context)
        for count in 1...2 {
            try? await Task.sleep(for: Motion.planBuildInterval)
            if Task.isCancelled { return }
            withAnimation(Motion.step) { built = count }
        }
        buildDone += 1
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
}
