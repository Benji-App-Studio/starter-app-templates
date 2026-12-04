import SwiftData
import SwiftUI

/// Home: the routine for this week, test and quiz shelves, a check-in card and today's affirmation.
struct HomeView: View {
    @Environment(AppModel.self) private var model
    @Environment(ToastCenter.self) private var toasts
    @Environment(\.modelContext) private var context
    @Query(sort: \RoutineTask.createdAt) private var tasks: [RoutineTask]
    @Query private var logs: [RoutineLog]
    @Query private var checkIns: [CheckIn]
    @Query private var journals: [JournalEntry]
    @Query private var records: [TestRecord]
    @Query private var inbox: [InboxItem]
    @State private var sheet: ActivitySheet?
    @State private var addsTask = false
    @State private var path: [HomeRoute] = []

    var body: some View {
        let streak = Streak(days: StreakSource.days(checkIns: checkIns, journals: journals, logs: logs, tests: records))
        let today = RoutineDay(day: .now, tasks: tasks, logs: logs, checkIns: checkIns, journals: journals, records: records)
        let completed = Set(records.filter(\.isComplete).map(\.testID))
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    header(streak: streak)
                    RoutineCard(today: today, activeDays: streak.activeDays, run: run, addTask: { addsTask = true },
                                openDay: { path.append(.routine($0)) })
                        .padding(.horizontal, Theme.Spacing.gutter)
                    if !model.routineTipSeen {
                        RoutineTip { model.routineTipSeen = true }
                            .padding(.horizontal, Theme.Spacing.gutter)
                            .transition(.opacity)
                    }
                    TestShelf(title: "Test Results", tests: TestCatalog.tests, completed: completed, open: model.open)
                    TestShelf(title: "Uplifting Quizzes", tests: TestCatalog.quizzes, completed: completed,
                              showsSummary: false, open: model.open)
                    CheckInCard()
                        .padding(.horizontal, Theme.Spacing.gutter)
                    AffirmationCard()
                        .padding(.horizontal, Theme.Spacing.gutter)
                }
                .padding(.vertical, Theme.Spacing.md)
            }
            .paperBackground()
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(for: HomeRoute.self) { route in
                switch route {
                case .routine(let day): RoutineView(initialDay: day)
                case .inbox: InboxView()
                }
            }
        }
        .animation(Motion.quick, value: model.routineTipSeen)
        .activitySheet($sheet)
        .sheet(isPresented: $addsTask) {
            AddTaskView()
                .toastHost()
        }
    }

    private func header(streak: Streak) -> some View {
        HStack {
            Button { path.append(.inbox) } label: {
                Image(systemName: inbox.isEmpty ? "bell" : "bell.badge")
                    .font(.system(.body, weight: .semibold))
                    .foregroundStyle(Theme.ink, Theme.accent)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .background(Theme.card, in: .circle)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(inbox.isEmpty ? "Notifications" : "Notifications, \(inbox.count) new")
            Spacer()
            Text("Home")
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Label("\(streak.current)", systemImage: "flame.fill")
                .font(Theme.Typeface.label)
                .foregroundStyle(streak.isActive(.now) ? Theme.flame : Theme.secondary)
                .padding(.horizontal, Theme.Spacing.sm)
                .frame(minHeight: Theme.Size.tapTarget - 8)
                .background(Theme.card, in: .capsule)
                .contentTransition(.numericText())
                .accessibilityLabel("\(streak.current) day streak")
        }
        .padding(.horizontal, Theme.Spacing.gutter)
    }

    private func run(_ entry: RoutineEntry) {
        sheet = RoutineRunner.run(entry, on: .now, model: model, context: context, toasts: toasts)
    }
}
