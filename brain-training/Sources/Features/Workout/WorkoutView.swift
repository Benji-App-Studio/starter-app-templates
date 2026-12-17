import SwiftData
import SwiftUI

/// The Workout tab: the streak, this week, and today's games as a path. Start or continue plays
/// them back to back.
struct WorkoutView: View {
    @Environment(AppModel.self) private var model
    @Query private var results: [GameResult]
    @Query private var workouts: [WorkoutDay]
    @State private var session: WorkoutLaunch?
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Streak and best side by side; stacked at accessibility sizes so "streak" stays one word.
    private var streakLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
            : AnyLayout(HStackLayout())
    }

    private var facts: ProgressFacts { ProgressFacts(results: results, workouts: workouts, tests: []) }

    private var games: [GameKind] {
        WorkoutPlan.games(on: .now, picked: model.choices(OnboardingConfig.areasID), length: model.workoutLength,
                          canPlay: { model.canPlay($0) })
    }

    private var doneToday: Set<String> {
        Set(results.filter { $0.inWorkout && Calendar.current.isDateInToday($0.playedAt) }.map(\.gameID))
    }

    private var nextIndex: Int { games.firstIndex { !doneToday.contains($0.rawValue) } ?? games.count }
    private var isComplete: Bool { facts.workoutDone() }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text("\(Text("Daily").foregroundStyle(Theme.accent)) workout")
                            .font(Theme.Typeface.display)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text("\(games.count) games, about \(games.count * 2) minutes")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                    }
                    streakCard
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        SectionHeader(title: isComplete ? "Done for today" : "Today's games")
                        WorkoutPath(total: games.count, done: games.filter { doneToday.contains($0.rawValue) }.count)
                            .padding(.vertical, Theme.Spacing.xs)
                        VStack(spacing: Theme.Spacing.xs) {
                            ForEach(Array(games.enumerated()), id: \.element) { index, game in
                                WorkoutRow(game: game, number: index + 1, isDone: doneToday.contains(game.rawValue),
                                           isNext: index == nextIndex && !isComplete)
                            }
                        }
                    }
                    if isComplete {
                        HStack(spacing: Theme.Spacing.md) {
                            Mascot(pose: .sleep, size: Theme.Size.thumb + Theme.Spacing.md)
                            Text("Brilliant work. Come back tomorrow to grow your streak, or keep playing in Games.")
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .card()
                    }
                }
                .padding(Theme.Spacing.gutter)
            }
            .pageBackground()
            .statusBarScrim()
            .toolbar(.hidden, for: .navigationBar)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if !isComplete, !games.isEmpty {
                    PrimaryButton(title: nextIndex == 0 ? "Start workout" : "Continue workout") {
                        session = WorkoutLaunch(games: games, start: min(nextIndex, games.count - 1))
                    }
                    .accessibilityIdentifier("workout-start")
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.sm)
                    .dynamicTypeSize(...Theme.denseTypeLimit)
                    .bottomBarBackground()
                }
            }
            .fullScreenCover(item: $session) { launch in
                WorkoutSessionView(games: launch.games, startIndex: launch.start) { session = nil }
            }
        }
    }

    private var streakCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            streakLayout {
                Label {
                    Text("\(facts.streak()) day streak")
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.ink)
                } icon: {
                    Image(systemName: "flame.fill").foregroundStyle(Theme.gold)
                }
                if !typeSize.isAccessibilitySize {
                    Spacer()
                }
                Text("Best \(facts.longestStreak)")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            WeekStrip(doneDays: Set(workouts.map { Calendar.current.startOfDay(for: $0.day) }))
        }
        .card()
        .accessibilityElement(children: .contain)
    }
}
