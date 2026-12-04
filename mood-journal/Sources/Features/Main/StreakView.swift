import SwiftData
import SwiftUI

/// The first activity of the day: a golden flame screen with the streak count, then a card with
/// the week and a nudge to come back tomorrow.
struct StreakView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var checkIns: [CheckIn]
    @Query private var journals: [JournalEntry]
    @Query private var logs: [RoutineLog]
    @Query private var records: [TestRecord]
    @State private var showsCard = false
    @State private var arrived = false
    let close: () -> Void

    var body: some View {
        let streak = Streak(days: StreakSource.days(checkIns: checkIns, journals: journals, logs: logs, tests: records))
        ZStack(alignment: .bottom) {
            LinearGradient(colors: [Theme.gold, Theme.flame], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            VStack(spacing: Theme.Spacing.sm) {
                Image("pip-flame")
                    .resizable()
                    .scaledToFit()
                    .frame(height: Theme.Size.mascot)
                    .scaleEffect(arrived || reduceMotion ? 1 : 0.6)
                    .accessibilityHidden(true)
                Text("\(streak.current) day streak")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())
            }
            .frame(maxHeight: .infinity)
            .offset(y: showsCard ? -160 : 0)
            if showsCard {
                card(streak)
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom))
            }
        }
        .contentShape(.rect)
        .onTapGesture { showsCard = true }
        .animation(Motion.respecting(reduceMotion, Motion.celebrate), value: showsCard)
        .animation(Motion.respecting(reduceMotion, Motion.celebrate), value: arrived)
        .sensoryFeedback(.success, trigger: arrived)
        .task {
            arrived = true
            try? await Task.sleep(for: .seconds(1.4))
            showsCard = true
        }
        .accessibilityAddTraits(.isModal)
    }

    private func card(_ streak: Streak) -> some View {
        VStack(spacing: Theme.Spacing.md) {
            WeekStrip(selected: .now, activeDays: streak.activeDays, tint: Theme.flame) { _ in }
                .allowsHitTesting(false)
            Text("\(model.displayName), you've started a streak!")
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Text("Build a habit of self-acceptance by showing up daily. Skip a day, and your streak resets.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
            PrimaryButton(title: "I'll Show Up Tomorrow", color: Theme.flame, action: close)
        }
        .padding(Theme.Spacing.xl)
        .frame(maxWidth: .infinity)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.sheet))
        .padding(.horizontal, Theme.Spacing.xs)
    }
}
