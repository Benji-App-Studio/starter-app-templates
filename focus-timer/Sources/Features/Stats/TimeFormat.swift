import Foundation

/// Text for durations and days, matching the original template's wording.
enum TimeFormat {
    /// "45 min", "1h", "1h 20m".
    static func minutes(_ minutes: Int) -> String {
        let total = max(0, minutes)
        if total < 60 { return "\(total) min" }
        let hours = total / 60
        let rest = total % 60
        return rest == 0 ? "\(hours)h" : "\(hours)h \(rest)m"
    }

    /// "24:59", rounding up so a running dial never shows 00:00.
    static func clock(_ interval: TimeInterval) -> String {
        let seconds = Int(max(0, interval).rounded(.up))
        return "\(twoDigits(seconds / 60)):\(twoDigits(seconds % 60))"
    }

    /// For VoiceOver: "12 minutes left" rather than "12 colon 04".
    static func spokenRemaining(_ interval: TimeInterval) -> String {
        let minutes = Int((max(0, interval) / 60).rounded(.up))
        return minutes == 1 ? "1 minute left" : "\(minutes) minutes left"
    }

    /// For VoiceOver: "1 minute", "25 minutes".
    static func spokenMinutes(_ minutes: Int) -> String {
        minutes == 1 ? "1 minute" : "\(minutes) minutes"
    }

    static func time(_ date: Date) -> String {
        date.formatted(date: .omitted, time: .shortened)
    }

    /// "Today", "Yesterday", or a short weekday and date.
    static func day(_ day: Date, today: Date, calendar: Calendar = .current) -> String {
        if calendar.isDate(day, inSameDayAs: today) { return "Today" }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: today),
           calendar.isDate(day, inSameDayAs: yesterday) {
            return "Yesterday"
        }
        return day.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
    }

    /// "Nov 30 to Dec 6", for the week under History's title.
    static func week(_ days: [Date]) -> String? {
        guard let first = days.first, let last = days.last else { return nil }
        let style = Date.FormatStyle.dateTime.month(.abbreviated).day()
        return "\(first.formatted(style)) to \(last.formatted(style))"
    }

    private static func twoDigits(_ value: Int) -> String {
        value < 10 ? "0\(value)" : "\(value)"
    }
}
