import SwiftData
import SwiftUI

/// Home: a quick mood check-in, the routine for this week, test and quiz shelves, a check-in card and today's affirmation.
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
        let completed = Set(records.filter(\.isComplete).map(\.testID))
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    header(streak: streak)
                        .padding(.bottom, -Theme.Spacing.lg)
                    MoodNowCard(latest: latestToday) { sheet = ActivitySheet(page: .newMood(day: .now, level: $0), source: ActivitySheet.face($0)) }
                        .padding(.horizontal, Theme.Spacing.gutter)
                    RoutineCard(today: model.today,
                                routine: { RoutineDay(day: $0, tasks: tasks, logs: logs, checkIns: checkIns,
                                                      journals: journals, records: records) },
                                run: run, addTask: { addsTask = true }, openDay: { path.append(.routine($0)) })
                    if !model.routineTipSeen {
                        RoutineTip { model.routineTipSeen = true }
                            .padding(.horizontal, Theme.Spacing.gutter)
                            .transition(MeltTransition())
                    }
                    TestShelf(title: "Test Results", symbol: "rosette", color: Theme.Tint.skyInk, style: .tile,
                              tests: TestCatalog.tests, completed: completed) { test, _ in model.open(test) }
                    TestShelf(title: "Uplifting Quizzes", symbol: "sparkles", color: Theme.Tint.roseInk, style: .quiz,
                              tests: TestCatalog.quizzes, completed: completed) { test, _ in model.open(test) }
                    // A breathing task in today's routine is ticked by this card too.
                    BreatheCard {
                        let task = tasks.first { $0.action == .breathing && $0.isScheduled(on: model.today) }
                        sheet = ActivitySheet(page: .breathing(task, day: .now), source: ActivitySheet.breatheCard)
                    }
                    CheckInCard()
                        .padding(.horizontal, Theme.Spacing.gutter)
                    AffirmationCard()
                        .padding(.horizontal, Theme.Spacing.gutter)
                }
                .padding(.vertical, Theme.Spacing.md)
            }
            .paperBackground()
            .statusBarStrip()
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
                Image(systemName: unseen == 0 ? "bell.fill" : "bell.badge.fill")
                    .font(.system(.callout, weight: .semibold))
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                    .foregroundStyle(Theme.accent)
                    .frame(width: Theme.Size.headerPill.width, height: Theme.Size.headerPill.height)
                    .background(Theme.accent.opacity(0.12), in: .rect(cornerRadius: Theme.Radius.small))
                    .frame(minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(unseen == 0 ? "Notifications" : "Notifications, \(unseen) new")
            Spacer()
            TabTitle("Home")
            Spacer()
            HStack(spacing: Theme.Spacing.xxs) {
                Image(systemName: "flame.fill")
                    .foregroundStyle(streak.isActive(model.today) ? Theme.flame : Theme.secondary.opacity(0.6))
                Text("\(streak.current)")
                    .foregroundStyle(Theme.ink)
            }
                .font(Theme.Typeface.label)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .frame(minWidth: Theme.Size.headerPill.width, minHeight: Theme.Size.headerPill.height)
                .padding(.horizontal, Theme.Spacing.xxs)
                .background(Theme.fill, in: .rect(cornerRadius: Theme.Radius.small))
                .contentTransition(.numericText())
                .accessibilityLabel("\(streak.current) day streak")
        }
        .padding(.horizontal, Theme.Spacing.gutter)
    }

    private var latestToday: CheckIn? {
        checkIns.filter { DayMath.isSameDay($0.date, model.today) }.max { $0.date < $1.date }
    }

    /// Notifications that came after the list was last opened.
    private var unseen: Int { inbox.count { $0.date > model.inboxSeenAt ?? .distantPast } }

    private func run(_ entry: RoutineEntry) {
        sheet = RoutineRunner.run(entry, on: .now, model: model, context: context, toasts: toasts)
    }
}
