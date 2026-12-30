import SwiftData
import SwiftUI

/// The third tab: the streak and hearts, awards, the month, totals, and every workout. All but the
/// awards is worked out from the saved sessions each time.
struct ProgressScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(sort: \WorkoutSession.startedAt, order: .reverse) private var sessions: [WorkoutSession]
    @Query private var earned: [EarnedAward]
    @State private var showsRule = false
    @State private var showsAwards = false

    var body: some View {
        let streak = Trainer(model: model, sessions: sessions).streak
        NavigationStack {
            List {
                Section {
                    StreakCard(streak: streak) { showsRule = true }
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                } header: {
                    header("Streak", "Hearts cover the workout days you miss.")
                }
                if sessions.isEmpty {
                    Section {
                        EmptyProgress(partner: model.partner) { model.tab = .today }
                            .listRowBackground(Color.clear)
                    }
                } else {
                    Section {
                        Button { showsAwards = true } label: {
                            AwardsCard(earned: earned, sessions: sessions, bestStreak: streak.best)
                        }
                        .buttonStyle(PressStyle())
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                    } header: {
                        header("Awards", "\(earned.count) of \(Award.allCases.count) earned.")
                    }
                    Section {
                        MonthCalendar(sessions: sessions, workoutDays: model.workoutDays, missed: streak.missedThisMonth, today: model.today)
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                    } header: {
                        header("Calendar", "Every workout this month, and the days a heart covered.")
                    }
                    Section {
                        Totals(sessions: sessions, today: model.today)
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                    } header: {
                        header("Stats", "What you have put in, by range.")
                    }
                    Section {
                        ForEach(sessions) { session in
                            SessionRow(session: session)
                        }
                        .onDelete { offsets in
                            for index in offsets { context.delete(sessions[index]) }
                            try? context.save()
                        }
                    } header: {
                        header("History", "Swipe a workout to delete it.")
                    }
                    .listRowBackground(Theme.surface)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Progress")
            .navigationDestination(isPresented: $showsAwards) { AwardsView() }
            .sheet(isPresented: $showsRule) { HeartsRuleSheet() }
        }
    }

    /// A section's title with one quiet line under it.
    private func header(_ title: String, _ caption: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.title3.weight(.bold))
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Text(caption)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
        .textCase(nil)
        .padding(.bottom, Theme.Spacing.xxs)
        .listRowInsets(EdgeInsets(top: Theme.Spacing.md, leading: 0, bottom: Theme.Spacing.xs, trailing: 0))
    }
}
