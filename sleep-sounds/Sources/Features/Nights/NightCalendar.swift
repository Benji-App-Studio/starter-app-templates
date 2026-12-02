import Foundation

/// Nights, not calendar days: anything before 6 am belongs to the evening before it.
enum NightCalendar {
    static let morningHour = 6

    /// The start of the calendar day of the evening `date` belongs to.
    static func night(of date: Date, calendar: Calendar = .current) -> Date {
        let shifted = date.addingTimeInterval(-Double(morningHour) * 3600)
        return calendar.startOfDay(for: shifted)
    }

    /// Where `date` falls on the clock of `night`, in hours after its midnight (24.5 is 12:30 am).
    static func hours(of date: Date, on night: Date) -> Double {
        date.timeIntervalSince(night) / 3600
    }

    /// The last seven nights, oldest first, tonight last: minutes listened and when.
    static func lastSevenNights(_ sessions: [NightSession], now: Date = .now, calendar: Calendar = .current) -> [NightBar] {
        let tonight = night(of: now, calendar: calendar)
        return (0..<7).map { index in
            let night = calendar.date(byAdding: .day, value: index - 6, to: tonight) ?? tonight
            let nightSessions = sessions
                .filter { self.night(of: $0.startedAt, calendar: calendar) == night }
                .sorted { $0.startedAt < $1.startedAt }
            let seconds = nightSessions.reduce(0) { $0 + $1.duration }
            let windows = nightSessions.map { session in
                NightWindow(
                    start: hours(of: session.startedAt, on: night),
                    end: hours(of: session.endedAt, on: night),
                    hues: session.sounds.map { SoundLibrary.sound($0.id).hue }
                )
            }
            return NightBar(night: night, minutes: Int((seconds / 60).rounded()), isTonight: night == tonight, windows: windows)
        }
    }

    /// The middle start time of the week's nights, so one late night does not drag it. Nil until
    /// at least two nights have played.
    static func usualStart(_ bars: [NightBar]) -> Double? {
        let starts = bars.compactMap { $0.windows.first?.start }.sorted()
        guard starts.count >= 2 else { return nil }
        let middle = starts.count / 2
        return starts.count.isMultiple(of: 2) ? (starts[middle - 1] + starts[middle]) / 2 : starts[middle]
    }

    /// The clock time `hours` stands for on `night`.
    static func date(at hours: Double, on night: Date) -> Date {
        night.addingTimeInterval(hours * 3600)
    }
}
