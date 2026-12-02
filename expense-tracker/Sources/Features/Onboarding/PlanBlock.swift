import SwiftUI

/// The closing step. The plan's lines are written in one after another from the real answers, and
/// the daily number is set last, under a double rule, like the total at the foot of a page. The whole
/// build takes about 1.4 s; under Reduce Motion everything is there at once.
struct PlanBlock: View {
    let step: OnboardingStep
    let onReady: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = 0

    private var lines: [PlanLine] {
        let plan = model.plan
        let days = BudgetPeriod.containing(.now, startDay: plan.startDay).days
        let budgets = plan.biggestLimits.map { limit in
            PlanLine(
                label: SpendingCategory.byID(limit.categoryID).label,
                value: Money.format(limit.limitCents, currency: model.currency)
            )
        }
        return [PlanLine(label: "Days in this month", value: "\(days)")] + budgets
    }

    var body: some View {
        let lines = lines

        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            StepTitle(title: step.title, detail: step.body)

            VStack(alignment: .leading, spacing: 0) {
                ForEach(lines.prefix(shown)) { line in
                    VStack(spacing: 0) {
                        LeaderRow(label: line.label) {
                            Text(line.value)
                                .font(Theme.Typeface.money)
                                .foregroundStyle(Theme.ink)
                                .monospacedDigit()
                        }
                        .padding(.vertical, Theme.Spacing.sm)
                        Rule()
                    }
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                }

                if shown > lines.count {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Rule(double: true)
                            .padding(.bottom, Theme.Spacing.md)
                        Text("Your daily number")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                        MoneyText(
                            cents: LedgerEntry.dailyCents(answers: model.answers),
                            currency: model.currency,
                            font: Theme.Typeface.numeralCompact,
                            color: Theme.ink
                        )
                        Text("What you can spend today, before anything is logged")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                    .accessibilityElement(children: .combine)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                }
            }
        }
        .task { await build(lineCount: lines.count) }
    }

    /// Writes the lines in, then the total, then enables Get started.
    private func build(lineCount: Int) async {
        let beats = lineCount + 1
        if reduceMotion {
            shown = beats
        } else {
            while shown < beats {
                try? await Task.sleep(for: Motion.planLineDelay)
                if Task.isCancelled { return }
                withAnimation(Motion.step) { shown += 1 }
            }
        }
        onReady()
    }
}
