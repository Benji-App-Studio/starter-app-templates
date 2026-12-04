import SwiftData
import SwiftUI

/// For You: the header, Getting Started (the welcome quest and, while reminders are off, a reminders
/// card), the routine the plan puts next, and the Recovery Zone body map.
struct HomeView: View {
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(\.modelContext) private var context
    @Query(sort: [SortDescriptor(\Routine.order), SortDescriptor(\Routine.createdAt)]) private var routines: [Routine]
    @Query(sort: \Workout.startedAt) private var workouts: [Workout]
    @Query private var meals: [Meal]
    @Query private var customExercises: [CustomExercise]
    @State private var pending: PendingStart?
    @State private var showsReminders = false
    @State private var showsQuest = false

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

    private func claimWelcome() {
        model.claim(QuestMath.welcomeRewardID, coins: QuestMath.welcomeCoins, xp: QuestMath.welcomeXP)
    }
}
