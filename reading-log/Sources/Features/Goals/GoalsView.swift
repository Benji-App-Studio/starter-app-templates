import SwiftData
import SwiftUI

/// The Goals tab: a ring for the daily, monthly or yearly goal, the streak, the reminders and a
/// way into last week's report.
struct GoalsView: View {
    @Environment(AppModel.self) private var model
    @Query private var sessions: [ReadingSession]
    @Query private var books: [Book]
    @State private var kind: GoalKind = .daily
    @State private var showsEdit = false
    @State private var showsRange = false
    @State private var path = NavigationPath()

    private var stats: ReadingStats { ReadingStats(sessions: sessions, frozenDays: model.frozenDays) }
    private var interval: DateInterval { kind.interval(start: model.goalsStart) }

    private var finishedInPeriod: [Book] {
        books.filter { $0.status == .finished && $0.finishedAt.map(interval.contains) == true }
            .sorted { ($0.finishedAt ?? .distantPast) < ($1.finishedAt ?? .distantPast) }
    }

    private var progress: Int {
        switch kind {
        case .daily: model.dailyUnit == .minutes ? stats.seconds(in: interval) / 60 : stats.pages(in: interval)
        case .monthly: stats.seconds(in: interval) / 3600
        case .yearly: finishedInPeriod.count
        }
    }

    private var target: Int {
        switch kind {
        case .daily: model.dailyGoal
        case .monthly: model.monthlyHours
        case .yearly: model.yearlyBooks
        }
    }

    private var unit: String {
        switch kind {
        case .daily: model.dailyUnit.noun
        case .monthly: "hours"
        case .yearly: "books"
        }
    }

    private var isMet: Bool { progress >= target }

    private var remindersLine: String {
        let set = model.reminders.filter(\.isSet)
        switch set.count {
        case 0: return "Remember to read every day!"
        case 1: return "Reminder set \(set[0].daysText) at \(set[0].timeText)"
        case 2: return "Two reading reminders set."
        default: return "Three reading reminders set."
        }
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: Theme.Spacing.md) {
                    SegmentBar(options: GoalKind.allCases, title: \.title, selection: $kind)

                    VStack(spacing: Theme.Spacing.md) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(periodLine)
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.muted)
                            Spacer()
                            Button("Edit") { showsEdit = true }
                                .font(Theme.Typeface.callout.weight(.semibold))
                                .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                        }
                        GoalRing(progress: progress, target: target, unit: unit, isMet: isMet)
                        Text(message)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                            .multilineTextAlignment(.center)
                    }
                    .card(padding: Theme.Spacing.lg)

                    switch kind {
                    case .daily: StreakCard(stats: stats)
                    case .monthly: WeekMinutesChart(stats: stats)
                    case .yearly: YearSlots(finished: finishedInPeriod, target: target)
                    }

                    Button {
                        path.append(GoalsRoute.reminders)
                    } label: {
                        HStack(spacing: Theme.Spacing.sm) {
                            Image(systemName: model.reminders.contains(where: \.isSet) ? "bell.badge.fill" : "bell")
                                .font(.title3)
                                .foregroundStyle(Theme.accent)
                            Text(remindersLine)
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.ink)
                                .multilineTextAlignment(.leading)
                            Spacer(minLength: Theme.Spacing.xs)
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.bold))
                                .foregroundStyle(Theme.muted)
                        }
                        .frame(minHeight: Theme.Size.tapTarget)
                        .card()
                        .contentShape(.rect(cornerRadius: Theme.Radius.card))
                    }
                    .buttonStyle(PressStyle())

                    ReportCard(
                        onOpen: { path.append(GoalsRoute.report(ReportRange.lastWeek)) },
                        onCustom: { showsRange = true }
                    )
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .scrollIndicators(.hidden)
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Goals")
            .navigationDestination(for: GoalsRoute.self) { route in
                switch route {
                case .reminders: RemindersView()
                case let .report(range): ReportView(range: range)
                }
            }
            .sheet(isPresented: $showsEdit) { EditGoalSheet(kind: kind) }
            .sheet(isPresented: $showsRange) {
                DateRangeSheet { range in path.append(GoalsRoute.report(range)) }
            }
        }
    }

    private var periodLine: String {
        switch kind {
        case .daily:
            "Ends at midnight"
        case .monthly, .yearly:
            "\(interval.start.formatted(date: .abbreviated, time: .omitted)) to \(interval.end.formatted(date: .abbreviated, time: .omitted))"
        }
    }

    private var message: String {
        if isMet { return "Goal reached. Well read!" }
        return kind == .yearly
            ? "This goal is currently in progress. Finish some more books to complete it!"
            : "This goal is currently in progress. Read some more to complete it!"
    }
}
