import StoreKit
import SwiftData
import SwiftUI

/// The Me tab: who you are, your points and daily check-in, recent training, badges, and the
/// menu (what face yoga is, membership, goals, reminder, rating, help, feedback, settings).
struct ProfileView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Query(sort: \WorkoutSession.date, order: .reverse) private var sessions: [WorkoutSession]
    @Query private var entries: [DiaryEntry]
    @Query private var points: [PointsEvent]
    @State private var path = NavigationPath()
    @State private var checkIns = 0

    private var total: Int { points.reduce(0) { $0 + $1.points } }
    private var checkedIn: Bool {
        points.contains { $0.kind == .checkIn && Calendar.current.isDateInToday($0.date) }
    }
    private var earned: Set<String> {
        let stats = TrainingStats(sessions: sessions)
        var ids: Set<String> = []
        if !sessions.isEmpty { ids.formUnion([BadgesConfig.firstWorkout.id, BadgesConfig.firstDay.id]) }
        if stats.bestStreak >= 3 { ids.insert(BadgesConfig.streak3.id) }
        if stats.bestStreak >= 7 { ids.insert(BadgesConfig.streak7.id) }
        if entries.contains(where: { $0.selfieFile != nil }) { ids.insert(BadgesConfig.firstPhoto.id) }
        if sessions.count >= 10 { ids.insert(BadgesConfig.tenWorkouts.id) }
        return ids
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    HStack {
                        Text("Profile")
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Spacer()
                        Button { path.append(ProfileRoute.settings) } label: {
                            Image(systemName: "gearshape")
                                .font(.title3)
                                .foregroundStyle(Theme.ink)
                                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                                .contentShape(.rect)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityLabel("Settings")
                    }
                    ProfileHeader(name: model.profile.displayName, avatar: model.avatar, isPro: model.entitled) {
                        path.append(ProfileRoute.edit)
                    }
                    PointsCard(total: total, checkedIn: checkedIn, onTotal: { path.append(ProfileRoute.points) }, onCheckIn: checkIn)
                    RecentTraining(sessions: Array(sessions.prefix(6))) { workout in
                        if model.isLocked(workout) { model.presentPaywall() } else { path.append(workout) }
                    }
                    BadgesCard(earned: earned)
                    menu
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .scrollIndicators(.hidden)
            .background(Theme.background)
            .statusBarScrim()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: ProfileRoute.self) { route in
                switch route {
                case .edit: EditProfileView(path: $path)
                case .points: PointsView()
                case .goals: TrainingGoalsView(path: $path)
                case .goalPicker: GoalPickerView()
                case .areaPicker: FocusAreasView()
                case .reminder: ReminderSettingsView()
                case .support: SupportView()
                case .settings: SettingsView()
                }
            }
            .navigationDestination(for: Workout.self) { WorkoutDetailView(workout: $0) }
            .navigationDestination(for: Article.self) { ArticleView(article: $0) }
        }
        .sensoryFeedback(.success, trigger: checkIns)
    }

    private var menu: some View {
        VStack(spacing: Theme.Spacing.sm) {
            MenuGroup {
                MenuRow(title: ArticlesConfig.intro.title, symbol: "book") { path.append(ArticlesConfig.intro) }
                MenuRow(title: "Membership", symbol: "crown", value: model.entitled ? "PRO" : "Upgrade") {
                    if model.entitled { path.append(ProfileRoute.settings) } else { model.presentPaywall() }
                }
                MenuRow(title: "Training Goals", symbol: "target") { path.append(ProfileRoute.goals) }
                MenuRow(title: "Training Reminder", symbol: "bell", value: model.reminderOn ? "On" : "Off") { path.append(ProfileRoute.reminder) }
            }
            MenuGroup {
                MenuRow(title: "Rate Us", symbol: "star") { requestReview() }
                MenuRow(title: "Support and Help", symbol: "questionmark.circle") { path.append(ProfileRoute.support) }
                MenuRow(title: "Feedback", symbol: "square.and.pencil") { if let url = AppConfig.contactURL { openURL(url) } }
                MenuRow(title: "Settings", symbol: "gearshape") { path.append(ProfileRoute.settings) }
            }
        }
    }

    private func checkIn() {
        if Journal.award(.checkIn, in: context) > 0 { checkIns += 1 }
    }
}
