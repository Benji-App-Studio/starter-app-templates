import SwiftData
import SwiftUI

/// One screen for the whole flow, laid out as a ledger page. The header and the button never move.
/// Each answered question collapses into one ruled line under the page heading, and the next question
/// is written in below it: the old question fades where it stood, the new one fades in rising a few
/// points. Nothing is pushed and nothing slides across.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    @State private var planReady = false

    private let steps = OnboardingConfig.steps
    private var step: OnboardingStep { steps[index] }
    private var isLast: Bool { index == steps.count - 1 }

    /// Questions already answered, in order; each one is a ruled line at the top of the page.
    private var answered: [OnboardingStep] {
        steps.prefix(index).filter { $0.question != nil }
    }

    private var canContinue: Bool {
        if step.isPlan { return planReady }
        guard let question = step.question else { return true }
        return model.answer(question.id) != nil
    }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(count: steps.count, index: index, onBack: back)
                .padding(.horizontal, Theme.Spacing.xs)
                .padding(.top, Theme.Spacing.xs)

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    LedgerHeading()
                        .padding(.bottom, Theme.Spacing.xs)

                    ForEach(answered) { answeredStep in
                        if let question = answeredStep.question {
                            AnswerLine(
                                label: question.ledgerLabel,
                                value: LedgerEntry.value(for: question, answers: model.answers, currency: model.currency),
                                isAmount: question.id == "budget"
                            )
                            .transition(.opacity)
                        }
                    }

                    if step.question != nil {
                        DailyNumberLine(cents: LedgerEntry.dailyCents(answers: model.answers), currency: model.currency)
                            .transition(.opacity)
                    }

                    ZStack(alignment: .topLeading) {
                        StepContent(step: step, currency: model.currency, onPlanReady: markPlanReady)
                            .id(step.id)
                            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                    }
                    .padding(.top, Theme.Spacing.section)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)

            VStack(spacing: 0) {
                PrimaryButton(title: isLast ? "Get started" : "Continue", isEnabled: canContinue, action: advance)
                // The paywall's links row sits here; kept empty so the button lands in the same place.
                Color.clear
                    .frame(height: Theme.Size.hit)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
        }
        .background(Theme.paper)
        .sensoryFeedback(.impact(weight: .light), trigger: index)
    }

    private func advance() {
        guard canContinue else { return }
        if isLast {
            // Seeded here, before the app's first frame, so Today opens on the daily number.
            LedgerStore.seedBudgetsIfNeeded(context, plan: model.plan)
            model.startedAt = .now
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

    private func markPlanReady() {
        planReady = true
    }
}
