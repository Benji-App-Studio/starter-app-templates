import SwiftData
import SwiftUI

/// Today: the header row, the next-fast card, the four tracker rings, the reward card while the offer
/// runs, "This is your plan for today" and the healthy habits.
struct TodayView: View {
    @Environment(AppModel.self) private var model
    @Environment(FastingPreferences.self) private var preferences
    @Environment(\.modelContext) private var context
    @Query(sort: \Fast.startedAt, order: .reverse) private var fasts: [Fast]
    @Query private var logs: [DayLog]
    @Query(sort: \MealEntry.date, order: .reverse) private var meals: [MealEntry]
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]

    @State private var tracker: TrackerSheet?
    @State private var showsStats = false
    @State private var starts = 0
    @Environment(\.dynamicTypeSize) private var typeSize

    private var profile: Profile { model.profile }
    private var running: Fast? { fasts.first(where: \.isRunning) }
    private var today: DayLog? { logs.first { $0.day == FastCalendar.dayNumber(.now) } }
    private var mealsToday: [MealEntry] { meals.filter { Calendar.current.isDateInToday($0.date) } }
    private var achievements: Achievements { Achievements(fasts: fasts, logs: logs, meals: meals, profile: profile) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    AppHeader(achievements: achievements) { showsStats = true }
                    Text("Hi, \(profile.name)")
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)

                    TimelineView(.periodic(from: .now, by: 30)) { timeline in
                        NextFastCard(fast: running, plan: preferences.plan, startHour: preferences.startHour,
                                     startMinute: preferences.startMinute, now: timeline.date,
                                     onStart: start, onOpen: { model.tab = .fast })
                    }

                    let trackers = typeSize.isAccessibilitySize
                        ? AnyLayout(VStackLayout(spacing: Theme.Spacing.sm))
                        : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))
                    trackers {
                        TrackerTile(title: "Water", symbol: "drop.fill", tint: Theme.water,
                                    value: liters(today?.waterMilliliters ?? 0), goal: "of \(liters(profile.waterGoalMl))",
                                    progress: Double(today?.waterMilliliters ?? 0) / Double(profile.waterGoalMl)) { tracker = .water }
                        TrackerTile(title: "Steps", symbol: "figure.walk", tint: Theme.success,
                                    value: (today?.steps ?? 0).formatted(), goal: "of \(profile.stepGoal.formatted())",
                                    progress: Double(today?.steps ?? 0) / Double(profile.stepGoal)) { tracker = .steps }
                        TrackerTile(title: "Weight", symbol: "scalemass.fill", tint: Theme.accent,
                                    value: weightChange, goal: "since start",
                                    progress: weightProgress) { tracker = .weight }
                        TrackerTile(title: "Meals", symbol: "fork.knife", tint: Theme.apricot,
                                    value: "\(mealsToday.count)/\(profile.mealsPerDay)", goal: "meals logged",
                                    progress: Double(mealsToday.count) / Double(max(profile.mealsPerDay, 1))) { model.tab = .meals }
                    }
                    .padding(.vertical, Theme.Spacing.xs)
                    .card(padding: Theme.Spacing.sm)

                    if model.offerIsLive, let deadline = model.offerDeadline {
                        RewardCard(deadline: deadline) { model.presentPaywall(.offer) }
                    }

                    DailyPlanCard(tasks: tasks)

                    HabitsCard(done: Set(today?.habits ?? [])) { id in
                        DayLogs.toggleHabit(id, in: context)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .scrollIndicators(.hidden)
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .statusBarScrim()
            .sheet(item: $tracker) { sheet in
                switch sheet {
                case .water: WaterSheet()
                case .steps: StepsSheet()
                case .weight: LogWeightSheet()
                }
            }
            .sheet(isPresented: $showsStats) { StatsSheet() }
            .sensoryFeedback(.impact(weight: .medium), trigger: starts)
        }
    }

    private var tasks: [DailyTask] {
        let fastDone = fasts.contains { fast in
            guard let ended = fast.endedAt else { return false }
            return Calendar.current.isDateInToday(ended) && fast.isGoalReached(at: ended)
        }
        return [
            DailyTask(id: "fast", title: "Complete a \(preferences.plan.id) fast", symbol: "timer", isDone: fastDone || (running?.isGoalReached(at: .now) ?? false)) { model.tab = .fast },
            DailyTask(id: "water", title: "Drink \(liters(profile.waterGoalMl)) of water", symbol: "drop.fill",
                      isDone: (today?.waterMilliliters ?? 0) >= profile.waterGoalMl) { tracker = .water },
            DailyTask(id: "meals", title: "Log your \(profile.mealsPerDay) meals", symbol: "fork.knife",
                      isDone: mealsToday.count >= profile.mealsPerDay) { model.tab = .meals },
        ]
    }

    private var weightChange: String {
        guard let latest = weights.first else { return "–" }
        let change = latest.kilograms - profile.startWeightKg
        let sign = change > 0 ? "+" : change < 0 ? "−" : ""
        return sign + Units.weight(abs(change), metric: profile.usesMetric)
    }

    private var weightProgress: Double {
        guard let latest = weights.first else { return 0 }
        let total = profile.startWeightKg - profile.targetKg
        guard total != 0 else { return 1 }
        return (profile.startWeightKg - latest.kilograms) / total
    }

    private func liters(_ milliliters: Int) -> String {
        "\((Double(milliliters) / 1000).formatted(.number.precision(.fractionLength(1)))) L"
    }

    private func start() {
        let plan = preferences.plan
        guard plan.isFree || model.entitled else {
            model.presentPaywall()
            return
        }
        Task {
            await FastActions.start(plan: plan, context: context, preferences: preferences)
            starts += 1
        }
    }
}
