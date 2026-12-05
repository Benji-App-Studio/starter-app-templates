import SwiftUI

/// What follows a saved session, as the reference does it: the summary with confetti, a card to
/// share, any badge that was just earned, a level-up, the daily goal, the streak and, the first
/// time, picking a streak to aim for. With the detailed flow off in Settings it is the summary only.
struct WrapUpFlow: View {
    let outcome: SessionOutcome
    let onDone: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var steps: [WrapUpStep] = [.summary]
    @State private var index = 0

    private var step: WrapUpStep { steps[min(index, steps.count - 1)] }

    var body: some View {
        ZStack {
            Group {
                switch step {
                case .summary:
                    SessionSummaryStep(outcome: outcome, onNext: next, onSkip: onDone)
                case .share:
                    ShareSessionStep(outcome: outcome, onNext: next)
                case let .achievement(achievement):
                    AchievementUnlockedStep(achievement: achievement, onNext: next)
                case .levelUp:
                    LevelUpStep(level: outcome.levelAfter, totalSeconds: outcome.totalSecondsAfter, onNext: next)
                case .dailyGoal:
                    DailyGoalStep(progress: outcome.dailyProgress, onNext: next)
                case .streak:
                    StreakStep(streak: outcome.streak, onNext: next)
                case .streakGoal:
                    StreakGoalStep(onNext: next)
                }
            }
            .id(index)
            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background.ignoresSafeArea())
        .dynamicTypeSize(...Theme.typeLimit)
        .animation(Motion.animation(Motion.screen, reduceMotion: reduceMotion), value: index)
        .onAppear(perform: build)
    }

    private func build() {
        var list: [WrapUpStep] = [.summary]
        if model.usesDetailedWrapUp {
            if model.showsShareAfterSession { list.append(.share) }
            list += outcome.achievements.map { .achievement($0) }
            if outcome.levelAfter > outcome.levelBefore { list.append(.levelUp) }
            list.append(.dailyGoal)
            list.append(.streak)
            if model.streakGoal == nil { list.append(.streakGoal) }
        }
        steps = list
    }

    private func next() {
        if index < steps.count - 1 {
            index += 1
        } else {
            onDone()
        }
    }
}
