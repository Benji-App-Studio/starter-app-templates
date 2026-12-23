import Foundation

/// Everything the report pages print, worked out once.
struct ReportContent {
    let stats: DiaryStats
    let name: String
    let includeNotes: Bool
    let rows: [ReportRow]
    let made = Date.now

    init(attacks: [Attack], options: ReportOptions) {
        let window = options.window(earliest: attacks.map(\.start).min())
        stats = DiaryStats(attacks: attacks, from: window.start, to: window.end)
        name = options.name.trimmingCharacters(in: .whitespacesAndNewlines)
        includeNotes = options.includeNotes
        rows = stats.attacks.reversed().map { ReportRow($0, includeNotes: options.includeNotes) }
    }

    var rangeText: String {
        let interval = stats.start.formatted(.dateTime.day().month(.abbreviated).year())
            + " – " + stats.end.formatted(.dateTime.day().month(.abbreviated).year())
        return "\(interval) (\(stats.dayCount) days)"
    }

    /// Weekly bars for up to half a year, monthly beyond.
    var frequency: [BucketCount] {
        stats.dayCount > 182 ? stats.monthly : stats.weekly
    }

    var frequencyTitle: String {
        stats.dayCount > 182 ? "Attacks per month" : "Attacks per week"
    }

    /// The listing split into pages.
    var rowPages: [[ReportRow]] {
        stride(from: 0, to: rows.count, by: Theme.Print.rowsPerPage).map {
            Array(rows[$0..<min($0 + Theme.Print.rowsPerPage, rows.count)])
        }
    }

    var pageCount: Int { 1 + rowPages.count }
}
