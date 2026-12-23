import Foundation

/// Clock text for minutes of a planning day, with "+1" for times past midnight.
nonisolated enum TimeText {
    static func clock(_ minute: Int, nextDayMark: Bool = true) -> String {
        let wrapped = ((minute % 1440) + 1440) % 1440
        let date = PlanDay.date(day: PlanDay.today, minute: wrapped)
        let text = date.formatted(date: .omitted, time: .shortened)
        return minute >= 1440 && nextDayMark ? "\(text)⁺¹" : text
    }

    /// "6:00–7:00 AM (1 hr)".
    static func range(start: Int, duration: Int) -> String {
        guard duration > 0 else { return clock(start) }
        return "\(span(start, start + duration)) (\(DurationText.long(duration)))"
    }

    /// "1:00–1:30 PM": the first AM/PM is dropped when both ends share it.
    static func span(_ start: Int, _ end: Int) -> String {
        var first = clock(start)
        let last = clock(end)
        if start / 720 == end / 720 {
            let calendar = Calendar.current
            for symbol in [calendar.amSymbol, calendar.pmSymbol] where first.hasSuffix(symbol) && last.hasSuffix(symbol) {
                first = String(first.dropLast(symbol.count)).trimmingCharacters(in: .whitespaces)
            }
        }
        return "\(first)–\(last)"
    }

    /// The small hour label in the timeline's left column: "6:00".
    static func compact(_ minute: Int) -> String {
        let wrapped = ((minute % 1440) + 1440) % 1440
        let date = PlanDay.date(day: PlanDay.today, minute: wrapped)
        return date.formatted(.dateTime.hour(.defaultDigits(amPM: .omitted)).minute())
    }

    /// "4/21/26".
    static func shortDate(_ date: Date) -> String {
        date.formatted(.dateTime.month(.defaultDigits).day().year(.twoDigits))
    }
}
