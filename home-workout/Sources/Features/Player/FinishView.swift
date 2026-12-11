import SwiftData
import SwiftUI

/// The end of a workout: the partner cheering, what was done, and the streak it fed.
struct FinishView: View {
    let session: WorkoutSession
    let partner: Partner
    let onDone: () -> Void
    @Environment(AppModel.self) private var model
    @Query private var sessions: [WorkoutSession]

    var body: some View {
        let streak = Streak.compute(workoutDates: sessions.map(\.startedAt), workoutDays: model.workoutDays)
        ZStack(alignment: .top) {
            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    PartnerArt(partner: partner, pose: "cheer")
                        .frame(height: 240)
                    VStack(spacing: Theme.Spacing.xs) {
                        Text("Workout complete")
                            .font(Theme.Typeface.display)
                            .foregroundStyle(Theme.ink)
                        Text("\(partner.name) is proud of you, \(model.displayName).")
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.secondary)
                    }
                    .multilineTextAlignment(.center)
                    HStack(spacing: Theme.Spacing.sm) {
                        stat("\(session.minutes)", "min")
                        stat("\(session.movesDone)", "moves")
                        stat("\(session.calories)", "kcal, about")
                    }
                    VStack(spacing: Theme.Spacing.sm) {
                        Text(streak.days == 1 ? "1 day streak" : "\(streak.days) day streak")
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.accent)
                            .contentTransition(.numericText())
                        HeartsView(hearts: streak.hearts)
                    }
                    .card()
                    if model.healthOn {
                        Label("Saved to Apple Health", systemImage: "heart.text.square")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.section)
            }
            .scrollBounceBehavior(.basedOnSize)
            Confetti(isActive: true)
                .ignoresSafeArea()
        }
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Done", action: onDone)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
        }
        .sensoryFeedback(.success, trigger: true)
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(value)
                .font(Theme.Typeface.stat)
                .foregroundStyle(Theme.ink)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
        .frame(maxWidth: .infinity)
        .card(padding: Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
    }
}
