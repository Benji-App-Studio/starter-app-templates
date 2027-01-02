import Foundation

/// One day of the calendar on the wall, the same day in every time zone. It is a plain number (days since January 1, 1970),
/// so nothing moves when the phone travels or the clock changes. In the store it stands as noon GMT of that day.
nonisolated struct Day: Hashable, Comparable, Strideable, Sendable, Codable {
    let number: Int

    init(number: Int) { self.number = number }

    init(year: Int, month: Int, day: Int) {
        let y = month <= 2 ? year - 1 : year
        let era = (y >= 0 ? y : y - 399) / 400, yearOfEra = y - era * 400
        let dayOfYear = (153 * (month + (month > 2 ? -3 : 9)) + 2) / 5 + day - 1
        number = era * 146_097 + yearOfEra * 365 + yearOfEra / 4 - yearOfEra / 100 + dayOfYear - 719_468
    }

    /// The day that the clock on the wall shows at `date`.
    init(at date: Date, in zone: TimeZone = .current) {
        number = Int(((date.timeIntervalSince1970 + Double(zone.secondsFromGMT(for: date))) / 86_400).rounded(.down))
    }

    /// From the store.
    init(stamp: Date) { number = Int((stamp.timeIntervalSince1970 / 86_400).rounded(.down)) }
    var stamp: Date { Date(timeIntervalSince1970: Double(number) * 86_400 + 43_200) }

    static func < (a: Day, b: Day) -> Bool { a.number < b.number }
    func distance(to other: Day) -> Int { other.number - number }
    func advanced(by days: Int) -> Day { Day(number: number + days) }
    static func + (day: Day, count: Int) -> Day { Day(number: day.number + count) }
    static func - (day: Day, count: Int) -> Day { Day(number: day.number - count) }
    static func - (a: Day, b: Day) -> Int { a.number - b.number }

    var parts: (year: Int, month: Int, day: Int) {
        let z = number + 719_468, era = (z >= 0 ? z : z - 146_096) / 146_097, dayOfEra = z - era * 146_097
        let yearOfEra = (dayOfEra - dayOfEra / 1_460 + dayOfEra / 36_524 - dayOfEra / 146_096) / 365
        let dayOfYear = dayOfEra - (365 * yearOfEra + yearOfEra / 4 - yearOfEra / 100), m = (5 * dayOfYear + 2) / 153
        let month = m < 10 ? m + 3 : m - 9
        return (yearOfEra + era * 400 + (month <= 2 ? 1 : 0), month, dayOfYear - (153 * m + 2) / 5 + 1)
    }

    /// 1 is Sunday, as in `Calendar`.
    var weekday: Int { ((number + 4) % 7 + 7) % 7 + 1 }

    var monthStart: Day { let p = parts; return Day(year: p.year, month: p.month, day: 1) }
    func addingMonths(_ count: Int) -> Day {
        let p = parts, all = p.year * 12 + p.month - 1 + count
        return Day(year: all.quotientAndRemainder(dividingBy: 12).quotient, month: all % 12 + 1, day: 1)
    }
    var daysInMonth: Int { addingMonths(1) - monthStart }

    /// The moment when the clock on the wall shows this day and hour.
    func components(hour: Int) -> DateComponents {
        let p = parts
        return DateComponents(calendar: Calendar(identifier: .gregorian), year: p.year, month: p.month, day: p.day, hour: hour, minute: 0)
    }
}

/// Every way a day is written.
nonisolated extension Day {
    private static func style(_ base: Date.FormatStyle) -> Date.FormatStyle {
        var style = base
        style.timeZone = .gmt
        style.calendar = Calendar(identifier: .gregorian)
        return style
    }
    func text(_ base: Date.FormatStyle) -> String { stamp.formatted(Self.style(base)) }

    /// "January 2"
    var long: String { text(.dateTime.month(.wide).day()) }
    /// "Jan 2"
    var short: String { text(.dateTime.month(.abbreviated).day()) }
    /// "Jan 2, 2027"
    var full: String { text(.dateTime.month(.abbreviated).day().year()) }
    /// "Saturday, January 2"
    var spoken: String { text(.dateTime.weekday(.wide).month(.wide).day()) }
    /// "Sat, Jan 2"
    var named: String { text(.dateTime.weekday(.abbreviated).month(.abbreviated).day()) }
    /// "January 2027"
    var monthName: String { text(.dateTime.month(.wide).year()) }

    /// "Dec 31 to Jan 6", or "Jan 2 to 6" inside one month.
    static func span(_ range: ClosedRange<Day>) -> String {
        if range.lowerBound == range.upperBound { return range.lowerBound.short }
        return "\(range.lowerBound.short) to \(range.upperBound.short)"
    }

    /// The days of a month in rows of seven, with empty places before the first one.
    static func grid(month: Day, firstWeekday: Int = Calendar.current.firstWeekday) -> [Day?] {
        let first = month.monthStart, empty = (first.weekday - firstWeekday + 7) % 7
        return Array(repeating: nil, count: empty) + (0..<first.daysInMonth).map { first + $0 }
    }

    static var weekdayLetters: [String] {
        let letters = Calendar.current.veryShortStandaloneWeekdaySymbols, first = Calendar.current.firstWeekday - 1
        return Array(letters[first...] + letters[..<first])
    }
}
