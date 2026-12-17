import SwiftData
import SwiftUI

/// After the last workout game: Pip cheers, the streak, and today's scores.
struct WorkoutCompleteView: View {
    let games: [GameKind]
    let onDone: () -> Void

    @Query private var results: [GameResult]
    @Query private var workouts: [WorkoutDay]

    private var facts: ProgressFacts { ProgressFacts(results: results, workouts: workouts, tests: []) }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                Mascot(pose: .trophy, size: Theme.Size.heroArt)
                    .background {
                        Circle()
                            .fill(Theme.gold.opacity(0.2))
                            .blur(radius: 44)
                    }
                VStack(spacing: Theme.Spacing.xs) {
                    AccentHeadline(lead: "Workout ", accent: "complete", tail: "!", font: Theme.Typeface.display)
                    Label("\(facts.streak()) day streak", systemImage: "flame.fill")
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.gold)
                        .accessibilityIdentifier("workout-streak")
                }
                WorkoutPath(total: games.count, done: games.count)
                VStack(spacing: 0) {
                    ForEach(games) { game in
                        HStack(spacing: Theme.Spacing.sm) {
                            GameArt(game: game, size: Theme.Size.iconWell)
                            Text(game.title)
                                .font(Theme.Typeface.callout.weight(.semibold))
                                .foregroundStyle(Theme.ink)
                            Spacer()
                            Text(todayScore(game), format: .number)
                                .font(Theme.Typeface.headline)
                                .monospacedDigit()
                                .foregroundStyle(Theme.ink)
                        }
                        .padding(Theme.Spacing.sm)
                    }
                }
                .card(padding: Theme.Spacing.xs)
            }
            .padding(Theme.Spacing.gutter)
        }
        .pageBackground()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "Done", action: onDone)
                .accessibilityIdentifier("workout-done")
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .bottomBarBackground()
        }
        .overlay { ConfettiView() }
        .overlay(alignment: .top) { AchievementToastHost() }
    }

    private func todayScore(_ game: GameKind) -> Int {
        results.filter { $0.gameID == game.rawValue && $0.inWorkout && Calendar.current.isDateInToday($0.playedAt) }
            .map(\.score).max() ?? 0
    }
}
