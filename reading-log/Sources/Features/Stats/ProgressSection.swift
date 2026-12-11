import Charts
import SwiftData
import SwiftUI

/// The numbers and charts for one span: stat tiles, minutes read over time, the daily record,
/// genres and formats.
struct ProgressSection: View {
    let range: StatsRange
    let sessions: [ReadingSession]
    let books: [Book]
    let frozenDays: Set<Int>

    private var interval: DateInterval { range.interval(earliest: sessions.map(\.date).min()) }
    private var inRange: [ReadingSession] { sessions.filter { interval.contains($0.date) } }
    private var stats: ReadingStats { ReadingStats(sessions: inRange, frozenDays: frozenDays) }
    private var allStats: ReadingStats { ReadingStats(sessions: sessions, frozenDays: frozenDays) }

    private var finished: [Book] {
        books.filter { $0.status == .finished && $0.finishedAt.map(interval.contains) == true }
    }

    private var averageRating: Double? {
        let rated = finished.filter { $0.rating > 0 }
        guard !rated.isEmpty else { return nil }
        return rated.reduce(0) { $0 + $1.rating } / Double(rated.count)
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Grid(horizontalSpacing: Theme.Spacing.sm, verticalSpacing: Theme.Spacing.sm) {
                GridRow {
                    StatTile(symbol: "clock", label: "Time read", value: ReadingFormat.hoursMinutes(stats.totalSeconds))
                    StatTile(symbol: "book.pages", label: "Pages read", value: "\(stats.totalPages)")
                }
                GridRow {
                    StatTile(symbol: "checkmark.seal", label: "Books read", value: "\(finished.count)", tint: Theme.forest)
                    StatTile(symbol: "calendar", label: "Reading days", value: "\(stats.readingDays)", tint: Theme.forest)
                }
                GridRow {
                    StatTile(symbol: "flame", label: "Longest streak", value: "\(allStats.longestStreak)", tint: Theme.gold)
                    StatTile(symbol: "speedometer", label: "Pages / hour", value: ReadingFormat.decimal(stats.pagesPerHour))
                }
                GridRow {
                    StatTile(symbol: "star", label: "Average rating", value: ReadingFormat.decimal(averageRating), tint: Theme.star)
                    StatTile(symbol: "hourglass", label: "Days since last", value: allStats.daysSinceLastSession.map(String.init) ?? "–")
                }
            }
            MinutesChart(range: range, interval: interval, sessions: inRange)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                SectionLabel(title: "Daily record")
                HStack(spacing: Theme.Spacing.md) {
                    record("\(stats.mostPagesInDay)", "Most pages in a day")
                    record("\(stats.mostMinutesInDay)", "Most minutes in a day")
                }
            }
            .card()
            GenreChart(books: books.filter { $0.status != .toRead })
            FormatChart(books: books)
        }
    }

    private func record(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(value)
                .font(Theme.Typeface.stat)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
