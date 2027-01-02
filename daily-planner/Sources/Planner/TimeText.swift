import Foundation

/// Clock text for minutes of a planning day. Minutes past 1440 are the next morning.
nonisolated enum TimeText {
    /// A fixed winter day, so that no clock time is missing on the day summer time starts.
    private static var plainDay: Date { PlanDay.date(key: "2026-01-15") ?? .now }

    static func clock(_ minute: Int) -> String {
        date(minute).formatted(date: .omitted, time: .shortened)
    }

    /// For a time picker: a date that shows `minute` on the clock.
    static func date(_ minute: Int) -> Date {
        PlanDay.date(day: plainDay, minute: ((minute % 1440) + 1440) % 1440)
    }

    /// "Today", "Tomorrow", "Yesterday", or "Sat, Jan 9".
    static func day(_ date: Date, today: Date) -> String {
        switch PlanDay.distance(from: today, to: date) {
        case 0: "Today"
        case 1: "Tomorrow"
        case -1: "Yesterday"
        default: date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
        }
    }

    /// "1:00–1:30 PM": the first AM/PM is dropped when both ends share it.
    static func span(_ start: Int, _ end: Int) -> String {
        var first = clock(start)
        let last = clock(end)
        if start / 720 == end / 720, start != end {
            let calendar = Calendar.current
            for symbol in [calendar.amSymbol, calendar.pmSymbol] where first.hasSuffix(symbol) && last.hasSuffix(symbol) {
                first = String(first.dropLast(symbol.count)).trimmingCharacters(in: .whitespaces)
            }
        }
        return "\(first)–\(last)"
    }
}
