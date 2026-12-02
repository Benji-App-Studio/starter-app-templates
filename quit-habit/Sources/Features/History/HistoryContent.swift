import SwiftUI

struct HistoryContent: View {
    @Environment(AppModel.self) private var model
    let attempts: [Attempt]
    let cravings: [Craving]
    let now: Date
    @State private var showsCraving = false

    private var current: Attempt? { attempts.first(where: \.isCurrent) }

    /// The empty chart's action, only when there is a running counter to log a craving against.
    private var cravingAction: (() -> Void)? {
        guard current != nil else { return nil }
        return openCraving
    }

    var body: some View {
        let summary = HistorySummary(attempts: attempts, cravings: cravings, now: now)
        let profile = model.profile
        let habit = profile.habit.habit
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    Masthead(title: "History")
                    HistoryHero(totals: summary.totals, longest: summary.longest, attempts: attempts, now: now, habit: habit, currency: profile.currency)
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    SectionTitle(title: "Cravings, last \(HistorySummary.chartDays) days", accessory: "\(cravings.count) beaten in all")
                    if summary.peak > 0 {
                        CravingsChart(days: summary.days, peak: summary.peak, summary: summary.chartSummary)
                    } else {
                        CravingsEmpty(days: summary.days, onCraving: cravingAction)
                    }
                }

                if !cravings.isEmpty {
                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        SectionTitle(title: "What sets it off")
                        TriggerBreakdown(cravings: cravings)
                    }
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    SectionTitle(title: "Attempts", accessory: "\(attempts.count) so far")
                    VStack(spacing: 0) {
                        ForEach(attempts) { attempt in
                            AttemptRow(
                                attempt: attempt,
                                now: now,
                                habit: habit,
                                currency: profile.currency,
                                longest: summary.longest,
                                isFirst: attempt.id == attempts.first?.id
                            )
                        }
                    }
                }

                if !summary.recentCravings.isEmpty {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        SectionTitle(title: "Recent cravings")
                        VStack(spacing: 0) {
                            ForEach(summary.recentCravings.prefix(HistorySummary.recentLimit)) { craving in
                                CravingRow(craving: craving, isFirst: craving.id == summary.recentCravings.first?.id)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollEdgeEffectStyle(.hard, for: .top)
        .fullScreenCover(isPresented: $showsCraving) {
            CravingView(attempt: current)
        }
    }

    private func openCraving() {
        showsCraving = true
    }
}
