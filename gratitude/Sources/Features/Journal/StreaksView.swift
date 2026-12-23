import SwiftData
import SwiftUI

/// My Streaks: four tiles worked out from entry dates, and a month calendar with journaled days marked.
struct StreaksView: View {
    @Query(sort: \JournalEntry.date) private var entries: [JournalEntry]
    @State private var month = Calendar.current.dateInterval(of: .month, for: .now)?.start ?? .now

    var body: some View {
        let streaks = Streaks(dates: entries.map(\.date))
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Grid(horizontalSpacing: Theme.Spacing.sm, verticalSpacing: Theme.Spacing.sm) {
                    GridRow {
                        StatTile(value: streaks.current, label: "Current streak", symbol: "flame.fill", tint: Theme.Pastel.peach)
                        StatTile(value: streaks.best, label: "Best streak", symbol: "crown.fill", tint: Theme.Pastel.butter)
                    }
                    GridRow {
                        StatTile(value: streaks.totalEntries, label: "Total entries", symbol: "book.closed.fill", tint: Theme.Pastel.mint)
                        StatTile(value: streaks.totalDays, label: "Days journaled", symbol: "calendar", tint: Theme.Pastel.sky)
                    }
                }
                StreakCalendar(month: $month, days: streaks.days)
                Text("A streak keeps going as long as you write on consecutive days. Today still counts until midnight.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Backdrop())
        .navigationTitle("My Streaks")
        .navigationBarTitleDisplayMode(.inline)
    }
}
