import Foundation

/// The days a reading report covers.
struct ReportRange: Hashable {
    let start: Date
    /// The last day, inclusive.
    let end: Date
    let isWeekly: Bool

    /// From the start of the first day to the start of the day after the last.
    var interval: DateInterval {
        let calendar = Calendar.current
        let from = calendar.startOfDay(for: start)
        let to = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: end)) ?? end
        return DateInterval(start: from, end: max(to, from))
    }

    var days: Int {
        max(Calendar.current.dateComponents([.day], from: interval.start, to: interval.end).day ?? 1, 1)
    }

    var title: String {
        "\(start.formatted(.dateTime.day().month(.abbreviated))) - \(end.formatted(.dateTime.day().month(.abbreviated).year()))"
    }

    /// The seven days before today.
    static var lastWeek: ReportRange {
        ReportRange(start: DayKey.date(daysFromToday: -7), end: DayKey.date(daysFromToday: -1), isWeekly: true)
    }
}
