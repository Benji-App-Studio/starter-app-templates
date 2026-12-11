import SwiftData
import SwiftUI

/// The first tab: a greeting, the streak and hearts, today's workout, this week, and the plan.
struct TodayView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \WorkoutSession.startedAt, order: .reverse) private var sessions: [WorkoutSession]

    var body: some View {
        let trainer = Trainer(model: model, sessions: sessions)
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    greeting(trainer)
                    TodayCard(trainer: trainer)
                    WeekStrip(sessions: sessions, workoutDays: model.workoutDays)
                    if model.entitled {
                        PlanProgressCard(trainer: trainer)
                    } else {
                        UpsellCard(planTitle: trainer.plan.title) { model.requestPro() }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(Theme.background)
            .navigationTitle("Today")
            .navigationDestination(for: String.self) { id in
                if let workout = Workout.with(id: id) {
                    WorkoutDetailView(workout: workout)
                }
            }
        }
    }

    private func greeting(_ trainer: Trainer) -> some View {
        let streak = trainer.streak
        return Button { model.tab = .progress } label: {
            HStack(alignment: .center, spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("Hi \(model.displayName)")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                    Text(streak.days == 1 ? "1 day streak" : "\(streak.days) day streak")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .contentTransition(.numericText())
                }
                Spacer(minLength: Theme.Spacing.sm)
                HeartsView(hearts: streak.hearts)
            }
            .card()
        }
        .buttonStyle(PressStyle())
        .accessibilityHint("Opens Progress")
    }
}
