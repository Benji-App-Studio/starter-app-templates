import SwiftData
import SwiftUI

/// The end of a workout: the partner cheers in confetti, then what was done in one divided row, any
/// new award, and the streak and hearts it fed. Share sends a picture of it.
struct FinishView: View {
    let session: WorkoutSession
    let partner: Partner
    let awards: [Award]
    /// False when the workout was ended early.
    let reachedEnd: Bool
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
                        Text(reachedEnd ? "Workout complete" : "Workout saved")
                            .font(Theme.Typeface.display)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text("\(whatYouDid). \(model.addressing("\(partner.name) is proud of you")).")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                    }
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                    PartnerMotion(partner: partner, pose: "cheer", isPlaying: true)
                        .padding(Theme.Spacing.xs)
                        .frame(width: typeSize.isAccessibilitySize ? 140 : 210, height: typeSize.isAccessibilitySize ? 140 : 210)
                        .background(Theme.accentSoft, in: .circle)
                        .scaleEffect(shown ? 1 : 0.85)
                        .opacity(shown ? 1 : 0)

                    stats

                    if !awards.isEmpty { awardsCard }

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
            VStack(spacing: Theme.Spacing.xs) {
                PrimaryButton(title: "Done", action: onDone)
                ShareCardButton(card: ShareCard(session: session, partner: partner, streak: streak.days))
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .padding(.bottom, Theme.Spacing.xs)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .background(Theme.background)
        }
        .sensoryFeedback(.success, trigger: shown)
        .onAppear {
            withAnimation(Motion.screen.delay(0.1)) { shown = true }
        }
    }

    private var whatYouDid: String {
        session.movesDone < session.movesTotal
            ? "You did \(session.movesDone) of \(session.movesTotal) moves of \(session.title)"
            : "You finished \(session.title)"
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

    /// The awards this workout earned, one under the other.
    private var awardsCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            ForEach(awards) { award in
                HStack(spacing: Theme.Spacing.md) {
                    AwardBadge(award: award, isEarned: true)
                        .frame(width: 64)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("New award")
                            .font(Theme.Typeface.caption.weight(.semibold))
                            .foregroundStyle(Theme.accent)
                        Text(award.title)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                    }
                    Spacer(minLength: 0)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .card()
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
