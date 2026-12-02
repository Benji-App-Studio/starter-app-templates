import SwiftUI

/// History, filled or not: the title, this week's blocks, sessions and streak, then the days. Today
/// is always printed first, with its open slot as the last row, so a new install already shows the
/// week's frame, the goal and the one thing to do.
struct HistoryList: View {
    let sessions: [FocusSession]
    let goal: Int
    let focusMinutes: Int
    let onDelete: (FocusSession) -> Void
    let onSetDial: () -> Void

    var body: some View {
        let today = Date.now
        let stats = FocusStats(sessions: sessions)
        let goalMinutes = goal * focusMinutes
        let todayTotal = stats.total(on: today)
        let sections = Self.sections(sessions, today: today)
        List {
            Group {
                ScreenTitle(title: "History", detail: TimeFormat.week(stats.weekDays(containing: today)))
                    .padding(.bottom, Theme.Spacing.xl)
                WeekSummary(stats: stats, today: today, goalMinutes: goalMinutes, goalSessions: goal)
                    .padding(.bottom, Theme.Spacing.xl)
                WeekFigures(sessions: stats.weekSessions(containing: today), streak: stats.streak(endingOn: today))
                    .padding(.bottom, Theme.Spacing.xs)
            }
            .listRowInsets(EdgeInsets(top: 0, leading: Theme.Spacing.gutter, bottom: 0, trailing: Theme.Spacing.gutter))
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)

            ForEach(sections) { section in
                let isToday = section.day == todayTotal.day
                Section {
                    ForEach(section.sessions) { session in
                        SessionRow(session: session, onDelete: onDelete)
                    }
                    if isToday {
                        NextSessionRow(done: todayTotal.sessions, goal: goal, focusMinutes: focusMinutes, onSetDial: onSetDial)
                    }
                } header: {
                    DayHeader(
                        title: TimeFormat.day(section.day, today: today),
                        minutes: section.minutes,
                        sessions: section.sessions.count,
                        goal: goal,
                        isToday: isToday
                    )
                }
                .listSectionSeparator(.hidden)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .scrollEdgeEffectStyle(.hard, for: .top)
        .environment(\.defaultMinListRowHeight, Theme.Size.hit)
    }

    /// Days with sessions, newest first, with today always at the top even before its first session.
    private static func sections(_ sessions: [FocusSession], today: Date, calendar: Calendar = .current) -> [DaySection] {
        let grouped = DaySection.group(sessions, calendar: calendar)
        let start = calendar.startOfDay(for: today)
        if grouped.first?.day == start { return grouped }
        return [DaySection(day: start, sessions: [])] + grouped
    }
}
