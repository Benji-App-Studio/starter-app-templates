import SwiftUI

struct CounterContent: View {
    @Environment(AppModel.self) private var model
    let attempt: Attempt
    let onRestart: (RestartUndo) -> Void
    @State private var showsCraving = false
    @State private var showsSlip = false

    var body: some View {
        let habit = model.profile.habit.habit
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                Masthead(
                    title: habit.freeLabel,
                    subtitle: "Since \(attempt.startedAt.formatted(.dateTime.month(.abbreviated).day().hour().minute()))"
                )
                // One clock for the whole screen, aligned to the run's start so digits turn on whole seconds.
                TimelineView(.periodic(from: attempt.startedAt, by: 1)) { context in
                    let savings = attempt.savings(at: context.date)
                    let weekAgo = context.date.addingTimeInterval(-Double(HistorySummary.chartDays) * DurationParts.day)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                        CounterPanel(startedAt: attempt.startedAt, elapsed: savings.elapsed, habit: habit)
                        CounterStats(
                            savings: savings,
                            unitsPerDay: attempt.unitsPerDay,
                            costPerDay: attempt.costPerDay,
                            cravings: attempt.cravings.count,
                            cravingsThisWeek: attempt.cravings.count { $0.createdAt >= weekAgo },
                            habit: habit,
                            currency: model.profile.currency
                        )
                    }
                }
                CravingCard(onCraving: openCraving, onSlip: openSlip)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollEdgeEffectStyle(.hard, for: .top)
        .background(Theme.background)
        .fullScreenCover(isPresented: $showsCraving) {
            CravingView(attempt: attempt)
        }
        .sheet(isPresented: $showsSlip) {
            SlipView(attempt: attempt, onRestart: onRestart)
        }
    }

    private func openCraving() {
        showsCraving = true
    }

    private func openSlip() {
        showsSlip = true
    }
}
