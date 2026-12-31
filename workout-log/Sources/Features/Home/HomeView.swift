import SwiftData
import SwiftUI

/// For You: the header, Getting Started (the welcome quest and, while reminders are off, a reminders
/// card), the routine the plan puts next, the Recovery Zone body map, the weight goal and the
/// last 14 workouts.
struct HomeView: View {
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(\.modelContext) private var context
    @Query(sort: [SortDescriptor(\Routine.order), SortDescriptor(\Routine.createdAt)]) private var routines: [Routine]
    @Query(sort: \Workout.startedAt) private var workouts: [Workout]
    @Query private var meals: [Meal]
    @Query private var customExercises: [CustomExercise]
    @Query(sort: \BodyWeightEntry.date) private var weighIns: [BodyWeightEntry]
    @State private var pending: PendingStart?
    @State private var showsReminders = false
    @State private var showsQuest = false
    @State private var showsWeighIn = false

    private var welcomeClaimed: Bool { model.isClaimed(QuestMath.welcomeRewardID) }

    var body: some View {
        let index = ExerciseIndex(custom: customExercises)
        let active = workouts.last { $0.finishedAt == nil }
        let hasFinished = workouts.contains { $0.finishedAt != nil }
        let steps = QuestMath.welcome(workouts: workouts, meals: meals, remindersOn: model.remindersOn,
                                      avatarPicked: model.answer(ProfileKey.avatar) != nil)
        let cardCount = (welcomeClaimed ? 0 : 1) + (model.remindersOn ? 0 : 1)
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                if let active {
                    ResumeRow(workout: active) { navigator.showsWorkout = true }
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .transition(.opacity)
                }
                if cardCount > 0 {
                    section("Getting started") {
                        gettingStarted(steps: steps, cardCount: cardCount)
                    }
                    .transition(.opacity)
                }
                section("Your custom workout") {
                    customWorkout(index: index)
                        .padding(.horizontal, Theme.Spacing.gutter)
                }
                section("Recovery zone") {
                    RecoveryZoneCard(freshness: RecoveryMath.freshness(in: workouts, index: index), hasData: hasFinished)
                        .padding(.horizontal, Theme.Spacing.gutter)
                }
                if let goalTitle {
                    section(goalTitle) {
                        weightGoal
                            .padding(.horizontal, Theme.Spacing.gutter)
                    }
                }
                if hasFinished {
                    let recent = Array(workouts.filter { $0.finishedAt != nil }.suffix(Theme.Size.recentWorkouts))
                    section(recent.count == 1 ? "Last workout" : "Last \(recent.count) workouts") {
                        RecentWorkoutsCard(workouts: recent, units: model.units)
                            .padding(.horizontal, Theme.Spacing.gutter)
                    }
                }
            }
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.section)
            .containerRelativeFrame(.horizontal)
            .animation(Motion.step, value: cardCount)
            .animation(Motion.step, value: active?.id)
        }
        .scrollEdgeEffectStyle(.hard, for: .top)
        .background(Theme.background)
        .safeAreaInset(edge: .top, spacing: 0) {
            AppHeader { showsReminders = true }
                .background(Theme.background)
        }
        .sheet(isPresented: $showsReminders) { RemindersSheet() }
        .sheet(isPresented: $showsQuest) { WelcomeQuestSheet() }
        .sheet(isPresented: $showsWeighIn) {
            WeighInSheet(startKg: model.profile.weightKg, latestDate: weighIns.last?.date) {}
        }
        .sensoryFeedback(.success, trigger: welcomeClaimed) { _, claimed in claimed }
        .task { StarterSeeder.seedIfNeeded(model: model, in: context) }
        .startWorkoutAlert($pending)
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text(title)
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
                .padding(.horizontal, Theme.Spacing.gutter)
            content()
        }
    }

    private func gettingStarted(steps: [Quest], cardCount: Int) -> some View {
        ScrollView(.horizontal) {
            HStack(spacing: Theme.Spacing.sm) {
                if !welcomeClaimed {
                    WelcomeQuestCard(steps: steps, onContinue: { showsQuest = true }, onClaim: claimWelcome)
                        .containerRelativeFrame(.horizontal) { length, _ in width(length, cardCount: cardCount) }
                }
                if !model.remindersOn {
                    RemindersPromoCard { showsReminders = true }
                        .containerRelativeFrame(.horizontal) { length, _ in width(length, cardCount: cardCount) }
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned)
        .scrollIndicators(.hidden)
        .scrollDisabled(cardCount < 2)
        .contentMargins(.horizontal, Theme.Spacing.gutter, for: .scrollContent)
    }

    /// The container length already leaves out the content margins.
    private func width(_ length: CGFloat, cardCount: Int) -> CGFloat {
        cardCount > 1 ? length * Theme.Size.homeCarouselShare : length
    }

    @ViewBuilder
    private func customWorkout(index: ExerciseIndex) -> some View {
        if let next = UpNext.pick(routines) {
            CustomWorkoutCard(
                routine: next,
                splitName: model.starterPlan.splitName,
                index: index,
                minutes: next.minutes(rest: model.restSeconds),
                isLocked: !model.entitled,
                onStart: { pending = navigator.begin(next, in: context) },
                onUnlock: { navigator.showsPaywall = true }
            )
        } else {
            EmptyState(
                mark: .rack,
                title: "No routines yet",
                message: "Build a routine on the Workout tab and the next one shows up here, ready to start.",
                actionTitle: "Build a routine"
            ) {
                navigator.tab = .workout
            }
            .padding(Theme.Spacing.md)
            .cardBackground()
        }
    }

    /// Only goals with a weight to reach get the card: losing, or building muscle toward a higher weight.
    private var goalTitle: String? {
        let profile = model.profile
        guard abs(profile.targetKg - profile.weightKg) >= 0.5 || weighIns.count > 1 else { return nil }
        if profile.targetKg < (weighIns.first?.kg ?? profile.weightKg) { return "Weight loss goal" }
        if profile.targetKg > (weighIns.first?.kg ?? profile.weightKg) { return "Weight gain goal" }
        return nil
    }

    private var weightGoal: some View {
        let profile = model.profile
        let start = weighIns.first
        return WeightGoalCard(
            currentKg: profile.weightKg,
            startKg: start?.kg ?? profile.weightKg,
            targetKg: profile.targetKg,
            goalDate: NutritionMath.goalDate(profile, from: start?.date ?? .now),
            units: model.units
        ) { showsWeighIn = true }
    }

    private func claimWelcome() {
        model.claim(QuestMath.welcomeRewardID, coins: QuestMath.welcomeCoins, xp: QuestMath.welcomeXP)
    }
}
