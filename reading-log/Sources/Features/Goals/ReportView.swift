import SwiftData
import SwiftUI

/// The reading report for a week or a custom range: time, pages, speed, best days, the fastest
/// and slowest book, and how many of the days had reading.
struct ReportView: View {
    let range: ReportRange
    @Query private var allSessions: [ReadingSession]

    private var sessions: [ReadingSession] { allSessions.filter { range.interval.contains($0.date) } }
    private var stats: ReadingStats { ReadingStats(sessions: sessions) }

    /// Each book read in the range with its pace, fastest first.
    private var paces: [(book: Book, pace: Double)] {
        var byBook: [PersistentIdentifier: (book: Book, pages: Int, seconds: Int)] = [:]
        for session in sessions where session.seconds >= 60 && session.pages > 0 {
            guard let book = session.book else { continue }
            let entry = byBook[book.persistentModelID] ?? (book, 0, 0)
            byBook[book.persistentModelID] = (book, entry.pages + session.pages, entry.seconds + session.seconds)
        }
        return byBook.values
            .map { ($0.book, Double($0.pages) / (Double($0.seconds) / 3600)) }
            .sorted { $0.1 > $1.1 }
    }

    private var summary: String {
        "My reading, \(range.title): \(ReadingFormat.hoursMinutes(stats.totalSeconds)) read, \(stats.totalPages) pages, \(stats.readingDays) of \(range.days) days. Tracked with \(AppConfig.name)."
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.sm) {
                VStack(spacing: Theme.Spacing.xxs) {
                    Text(range.isWeekly ? "WEEKLY READING REPORT" : "READING REPORT")
                        .font(Theme.Typeface.title3)
                        .kerning(0.8)
                        .foregroundStyle(Theme.onAccent)
                    Text(range.title.uppercased())
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.onAccent.opacity(0.85))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.lg)
                .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.card))
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)
                HStack(spacing: Theme.Spacing.sm) {
                    StatTile(symbol: "clock", label: "Total read time", value: ReadingFormat.hoursMinutes(stats.totalSeconds))
                    StatTile(symbol: "book.pages", label: "Pages read", value: "\(stats.totalPages)")
                }
                StatTile(symbol: "speedometer", label: "Read speed in pages / h", value: ReadingFormat.decimal(stats.pagesPerHour ?? 0))
                HStack(spacing: Theme.Spacing.sm) {
                    StatTile(symbol: "trophy", label: "Most pages in a day", value: "\(stats.mostPagesInDay)", tint: Theme.gold)
                    StatTile(symbol: "trophy", label: "Most minutes in a day", value: "\(stats.mostMinutesInDay)", tint: Theme.gold)
                }
                if let fastest = paces.first {
                    paceRow("Fastest pace", entry: fastest)
                }
                if let slowest = paces.last, paces.count > 1 {
                    paceRow("Slowest pace", entry: slowest)
                }
                StatTile(symbol: "calendar", label: "Reading days", value: "\(stats.readingDays) of \(range.days)", tint: Theme.forest)
                if sessions.isEmpty {
                    Text("No reading was logged in these days.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                        .padding(.top, Theme.Spacing.xs)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollIndicators(.hidden)
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle("Report")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: summary) { Label("Share", systemImage: "square.and.arrow.up") }
            }
        }
    }

    private func paceRow(_ title: String, entry: (book: Book, pace: Double)) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            BookCover(book: entry.book, width: Theme.Size.thumbCoverWidth)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                SectionLabel(title: "\(title): \(ReadingFormat.decimal(entry.pace)) pages / h")
                Text(entry.book.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                Text(entry.book.author)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        .accessibilityElement(children: .combine)
    }
}
