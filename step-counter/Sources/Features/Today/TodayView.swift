import SwiftData
import SwiftUI

/// Today at a glance: the ring, the day's numbers, the week, goals, challenges, weight and workouts.
struct TodayView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(Profile.self) private var profile
    @Environment(ActivitySync.self) private var sync
    @Environment(\.modelContext) private var context
    @Query(sort: \DayActivity.day) private var days: [DayActivity]
    @Query(sort: \WorkoutRecord.start, order: .reverse) private var workouts: [WorkoutRecord]
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]
    @Query(sort: \ChallengeRun.startDay, order: .reverse) private var runs: [ChallengeRun]
    @State private var showsSettings = false
    @State private var showsWorkout = false
    @State private var showsWeightLog = false
    @State private var showsGoals = false

    private var index: ActivityIndex { ActivityIndex(days: days) }
    private var today: DayActivity? { index.activity(on: .now) }
    private var steps: Int { today?.steps ?? 0 }
    private var goalReached: Bool { steps >= profile.stepGoal }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    TodayHeader(showsSettings: $showsSettings, startWorkout: { showsWorkout = true },
                                logWeight: { showsWeightLog = true })
                    StepRing(steps: steps, goal: profile.stepGoal)
                        .padding(.vertical, Theme.Spacing.xs)
                    if goalReached {
                        GoalReachedBanner()
                    }
                    chips
                    if index.isEmpty {
                        EmptyTodayCard(canCount: sync.motion.isAvailable) { showsSettings = true }
                    }
                    WeekStrip(index: index, goal: profile.stepGoal)
                    GoalsCard(today: today) { showsGoals = true }
                    ChallengeCard(runs: runs, index: index)
                    WeightCard(entries: weights) { showsWeightLog = true }
                    LastWorkoutCard(workout: workouts.first) { showsWorkout = true }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
                .animation(Motion.gated(Motion.step, reduceMotion: reduceMotion), value: goalReached)
            }
            .background(Theme.background)
            .refreshable { await sync.refresh(context: context, profile: profile) }
            .toolbarVisibility(.hidden, for: .navigationBar)
            .sensoryFeedback(.success, trigger: goalReached) { old, new in !old && new }
            .sheet(isPresented: $showsSettings) { SettingsView() }
            .sheet(isPresented: $showsWeightLog) { LogWeightSheet() }
            .sheet(isPresented: $showsGoals) { GoalsSheet() }
            .workoutLauncher(isPresented: $showsWorkout)
        }
    }

    private var chips: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Theme.Spacing.xs) {
                MetricChip(symbol: "flame", tint: Theme.accent, value: "\(index.streak(goal: profile.stepGoal))",
                           caption: "day streak")
                ForEach([MetricKind.calories, .distance, .minutes, .floors]) { metric in
                    let value = today.map { metric.value(of: $0, profile: profile) } ?? 0
                    MetricChip(symbol: metric.symbol, tint: metric.color, value: metric.format(value),
                               caption: metric == .minutes ? "active" : metric.unit(profile))
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .scrollIndicators(.hidden)
        .padding(.horizontal, -Theme.Spacing.gutter)
    }
}
