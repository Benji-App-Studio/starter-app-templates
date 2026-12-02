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
                // One clock for the whole screen, aligned to the run's start so digits turn on whole seconds.
                TimelineView(.periodic(from: attempt.startedAt, by: 1)) { context in
                    let savings = attempt.savings(at: context.date)
                    let milestone = MilestoneProgress(startedAt: attempt.startedAt, now: context.date)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                        CounterPanel(startedAt: attempt.startedAt, elapsed: savings.elapsed, progress: milestone.progress, habit: habit)
                        CounterStats(savings: savings, cravings: attempt.cravings.count, habit: habit, currency: model.profile.currency)
                        NextMilestoneRow(progress: milestone)
                    }
                }
                CravingCard(onCraving: openCraving, onSlip: openSlip)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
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
