import SwiftData
import SwiftUI

/// The end of a workout: a medal in confetti, what was done in one divided row, and the streak and
/// hearts it fed.
struct FinishView: View {
    let session: WorkoutSession
    let partner: Partner
    let onDone: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var sessions: [WorkoutSession]
    @State private var shown = false

    var body: some View {
        let streak = Streak.compute(workoutDates: sessions.map(\.startedAt), workoutDays: model.workoutDays)
        ZStack(alignment: .top) {
            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    VStack(spacing: Theme.Spacing.xs) {
                        Text("Workout complete")
                            .font(Theme.Typeface.display)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text("You finished \(session.title). \(partner.name) is proud of you, \(model.displayName).")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                    }
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                    Image(decorative: "badge-medal")
                        .resizable()
                        .scaledToFit()
                        .padding(Theme.Spacing.xl)
                        .background(Theme.accentSoft, in: .circle)
                        .frame(width: typeSize.isAccessibilitySize ? 140 : 210)
                        .scaleEffect(shown ? 1 : 0.85)
                        .opacity(shown ? 1 : 0)

                    stats

                    streakCard(streak)

                    if session.savedToHealth {
                        Label("Saved to Apple Health", systemImage: "heart.text.square")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.section)
                .padding(.bottom, Theme.Spacing.lg)
            }
            .scrollBounceBehavior(.basedOnSize)
            Confetti(isActive: true)
                .ignoresSafeArea()
                .allowsHitTesting(false)
        }
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Done", action: onDone)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.background)
        }
        .sensoryFeedback(.success, trigger: true)
        .onAppear {
            withAnimation(Motion.screen.delay(0.1)) { shown = true }
        }
    }

    /// Minutes, moves and calories side by side with hairlines between, stacked at large text.
    private var stats: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
                stat("\(session.minutes)", session.minutes == 1 ? "Minute" : "Minutes")
                Rectangle().fill(Theme.hairline).frame(width: 1, height: 44)
                stat("\(session.movesDone)", session.movesDone == 1 ? "Move" : "Moves")
                Rectangle().fill(Theme.hairline).frame(width: 1, height: 44)
                stat("\(session.calories)", "Calories, about")
            }
            VStack(spacing: Theme.Spacing.md) {
                stat("\(session.minutes)", session.minutes == 1 ? "Minute" : "Minutes")
                stat("\(session.movesDone)", session.movesDone == 1 ? "Move" : "Moves")
                stat("\(session.calories)", "Calories, about")
            }
        }
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(Theme.Typeface.stat)
                .foregroundStyle(Theme.ink)
                .monospacedDigit()
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func streakCard(_ streak: Streak) -> some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(decorative: "badge-streak")
                .resizable()
                .scaledToFit()
                .frame(width: 52, height: 52)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(streak.days == 1 ? "1 day streak" : "\(streak.days) day streak")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                HeartsView(hearts: streak.hearts)
            }
            Spacer(minLength: 0)
        }
        .card()
    }
}
