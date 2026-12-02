import SwiftUI

/// The filled History: the week summary, today and streak, then sessions grouped by day.
struct HistoryList: View {
    let sessions: [FocusSession]
    let goal: Int
    let onDelete: (FocusSession) -> Void
    let onSetDial: () -> Void

    var body: some View {
        let today = Date.now
        let stats = FocusStats(sessions: sessions)
        let sections = DaySection.group(sessions)
        List {
            Group {
                WeekSummary(stats: stats, today: today, onSetDial: onSetDial)
                    .padding(.bottom, Theme.Spacing.xl)
                TodayAndStreak(today: stats.total(on: today), goal: goal, streak: stats.streak(endingOn: today))
                    .padding(.bottom, Theme.Spacing.xs)
            }
            .listRowInsets(EdgeInsets(top: 0, leading: Theme.Spacing.gutter, bottom: 0, trailing: Theme.Spacing.gutter))
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)

            ForEach(sections) { section in
                Section {
                    ForEach(section.sessions) { session in
                        SessionRow(session: session, onDelete: onDelete)
                    }
                } header: {
                    DayHeader(title: TimeFormat.day(section.day, today: today), minutes: section.minutes)
                }
                .listSectionSeparator(.hidden)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .environment(\.defaultMinListRowHeight, Theme.Size.hit)
    }
}
