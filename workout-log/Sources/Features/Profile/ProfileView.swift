import SwiftData
import SwiftUI

/// Profile: the avatar, name and level; a grid of tiles (Pro, Quests, Medals, Body weight, Routines,
/// Exercises, History, Settings); the last seven days; streaks and levels.
struct ProfileView: View {
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Query(sort: \Workout.startedAt) private var workouts: [Workout]
    @Query private var meals: [Meal]
    @Query private var customExercises: [CustomExercise]
    @State private var path: [ProfileRoute] = []
    @State private var showsAvatar = false
    @State private var showsHistory = false
    @State private var showsProInfo = false
    @State private var showsManage = false
    @State private var editsName = false
    @State private var draftName = ""

    var body: some View {
        let finished = workouts.filter { $0.finishedAt != nil }
        let xp = ProgressMath.totalXP(finished, bonus: model.bonusXP)
        let days = ProgressMath.lastSevenDays(finished)
        let profile = model.profile
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    ProfileHeader(
                        name: profile.displayName, avatarAsset: profile.avatarAsset, isPro: model.entitled,
                        showsRing: model.proBorder && model.entitled, xp: xp,
                        onAvatar: { showsAvatar = true },
                        onName: { draftName = profile.name; editsName = true }
                    )
                    tiles(claimable: claimableQuests)
                    LastSevenDaysCard(trained: trainedMuscles(finished), days: days)
                    StreakCard(current: ProgressMath.streakDays(finished), best: MedalMath.longestStreak(finished), days: days)
                    LevelCard(xp: xp)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            // Keeps the page out of the status bar: nothing scrolls behind the clock.
            .padding(.top, Theme.Line.hairline)
            .background(Theme.background)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: ProfileRoute.self) { route in
                switch route {
                case .quests: QuestsView()
                case .medals: MedalsView()
                case .bodyWeight: BodyWeightView()
                case .exercises: ExerciseLibraryView()
                case .settings: SettingsView()
                }
            }
        }
        .sheet(isPresented: $showsAvatar) { AvatarPicker() }
        .sheet(isPresented: $showsHistory) { HistorySheet() }
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .confirmationDialog("You're Pro", isPresented: $showsProInfo, titleVisibility: .visible) {
            Button("Manage subscription") { showsManage = true }
            Button("Close", role: .cancel) {}
        } message: {
            Text("The bodygraph and your next workout on Home are unlocked. Thanks for backing \(AppConfig.name).")
        }
        .alert("Your name", isPresented: $editsName) {
            TextField("Name", text: $draftName)
                .textInputAutocapitalization(.words)
            Button("Save", action: saveName)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Shown on your profile and in reminders.")
        }
        .onChange(of: model.dataGeneration) { path = [] }
    }

    private var claimableQuests: Int {
        let quests = QuestMath.daily(workouts: workouts, meals: meals) + QuestMath.weekly(workouts: workouts, weeklyGoal: model.weeklyGoal)
        return quests.count { $0.isComplete && !model.isClaimed($0.id) }
    }

    private func tiles(claimable: Int) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: dynamicTypeSize.isAccessibilitySize ? 2 : 4), spacing: Theme.Spacing.md) {
            ProfileTile(title: "Pro", symbol: "crown.fill", tint: Theme.gold) {
                if model.entitled { showsProInfo = true } else { navigator.showsPaywall = true }
            }
            ProfileTile(title: "Quests", symbol: "flag.fill", tint: Theme.select, badge: claimable) { path.append(.quests) }
            ProfileTile(title: "Medals", symbol: "medal.fill", tint: Theme.fat) { path.append(.medals) }
            ProfileTile(title: "Weight", symbol: "scalemass.fill", tint: Theme.record) { path.append(.bodyWeight) }
            ProfileTile(title: "Routines", symbol: "list.bullet.clipboard.fill", tint: Theme.carbs) { navigator.tab = .workout }
            ProfileTile(title: "Exercises", symbol: "dumbbell.fill", tint: Theme.protein) { path.append(.exercises) }
            ProfileTile(title: "History", symbol: "clock.arrow.circlepath", tint: Theme.success) { showsHistory = true }
            ProfileTile(title: "Settings", symbol: "gearshape.fill", tint: Theme.muted) { path.append(.settings) }
        }
        .padding(.vertical, Theme.Spacing.sm)
        .cardBackground()
    }

    private func trainedMuscles(_ finished: [Workout]) -> Set<MuscleGroup> {
        let index = ExerciseIndex(custom: customExercises)
        let since = DateMath.adding(days: -6, to: DateMath.startOfDay(.now))
        let recent = finished.filter { $0.startedAt >= since }
        return Set(recent.flatMap(\.completedSets).map { index.info($0.exerciseID).muscle })
    }

    private func saveName() {
        let trimmed = draftName.trimmingCharacters(in: .whitespacesAndNewlines)
        model.setAnswer(trimmed.isEmpty ? nil : String(trimmed.prefix(40)), for: ProfileKey.name)
    }
}
