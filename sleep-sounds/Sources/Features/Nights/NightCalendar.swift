import Foundation

/// Nights, not calendar days: anything before 6 am belongs to the evening before it.
enum NightCalendar {
    static let morningHour = 6

    /// The start of the calendar day of the evening `date` belongs to.
    static func night(of date: Date, calendar: Calendar = .current) -> Date {
        let shifted = date.addingTimeInterval(-Double(morningHour) * 3600)
        return calendar.startOfDay(for: shifted)
    }

    /// Minutes listened on each of the last seven nights, oldest first, tonight last.
    static func lastSevenNights(_ sessions: [NightSession], now: Date = .now, calendar: Calendar = .current) -> [NightBar] {
        let tonight = night(of: now, calendar: calendar)
        return (0..<7).map { index in
            let night = calendar.date(byAdding: .day, value: index - 6, to: tonight) ?? tonight
            let seconds = sessions
                .filter { self.night(of: $0.startedAt, calendar: calendar) == night }
                .reduce(0) { $0 + $1.duration }
            return NightBar(night: night, minutes: Int((seconds / 60).rounded()), isTonight: night == tonight)
        }
    }
}
