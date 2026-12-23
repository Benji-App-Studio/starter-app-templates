import SwiftData
import SwiftUI

/// After the last workout game: Pip cheers, the streak, and today's scores.
struct WorkoutCompleteView: View {
    let games: [GameKind]
    let onDone: () -> Void

    @Query private var results: [GameResult]
    @Query private var workouts: [WorkoutDay]
    @Environment(\.dynamicTypeSize) private var typeSize

    private var facts: ProgressFacts { ProgressFacts(results: results, workouts: workouts, tests: []) }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                Mascot(pose: .trophy, size: typeSize.isAccessibilitySize ? Theme.Size.compactArt : Theme.Size.heroArt)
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
                        scoreRow(game)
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

    /// One game and today's score: side by side, or stacked at accessibility sizes so the
    /// game's name keeps whole words.
    @ViewBuilder
    private func scoreRow(_ game: GameKind) -> some View {
        let title = Text(game.title)
            .font(Theme.Typeface.callout.weight(.semibold))
            .foregroundStyle(Theme.ink)
        let score = Text(todayScore(game), format: .number)
            .font(Theme.Typeface.headline)
            .monospacedDigit()
            .foregroundStyle(Theme.ink)
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                GameArt(game: game, size: Theme.Size.iconWell)
                title
                score
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
        } else {
            HStack(spacing: Theme.Spacing.sm) {
                GameArt(game: game, size: Theme.Size.iconWell)
                title
                Spacer()
                score
            }
            .accessibilityElement(children: .combine)
        }
    }

    private func todayScore(_ game: GameKind) -> Int {
        results.filter { $0.gameID == game.rawValue && $0.inWorkout && Calendar.current.isDateInToday($0.playedAt) }
            .map(\.score).max() ?? 0
    }
}
