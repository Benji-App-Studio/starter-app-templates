import SwiftData
import SwiftUI

/// Streak, totals, the last week, this month and every session so far. Always laid out, with zeros
/// before the first session, so the page shows what it will track.
struct ProgressTab: View {
    @Binding var selectedTab: AppTab
    @Query(sort: \SessionRecord.date, order: .reverse) private var sessions: [SessionRecord]

    private var stats: ProgressStats { ProgressStats(sessions: sessions) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    StreakCard(streak: stats.streak, hasSessions: !sessions.isEmpty) { selectedTab = .plan }
                    tiles
                    WeeklyChart(days: stats.lastWeek)
                    MonthCalendar(activeDays: stats.activeDays)
                    if !sessions.isEmpty {
                        history
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
            .background(Theme.background)
            .navigationTitle("Progress")
        }
    }

    private var tiles: some View {
        let columns = [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible(), spacing: Theme.Spacing.sm)]
        return LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
            StatTile(value: "\(stats.kegelDays.count)", label: stats.kegelDays.count == 1 ? "Training day" : "Training days", symbol: "calendar", tint: Theme.accent)
            StatTile(value: "\(stats.level)", label: "Level of \(Program.maxLevel)", symbol: "chart.bar.fill", tint: Theme.gold)
            StatTile(value: "\(sessions.count)", label: "Sessions", symbol: "checkmark.seal.fill", tint: Theme.positive)
            StatTile(value: "\(stats.totalMinutes)", label: "Minutes trained", symbol: "clock.fill", tint: Theme.steel)
        }
    }

    private var history: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("History")
                .font(Theme.Typeface.title2)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: 0) {
                ForEach(sessions.prefix(30)) { record in
                    HistoryRow(record: record)
                    if record.id != sessions.prefix(30).last?.id {
                        Divider().overlay(Theme.hairline)
                    }
                }
            }
            .card(padding: Theme.Spacing.md)
        }
    }
}
