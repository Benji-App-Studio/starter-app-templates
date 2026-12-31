import Foundation

/// The parent's own nap plan, as clock times. Fixed times are used as they are; wake windows are counted
/// from the last logged wake-up, so the screens and the notifications always say the same.
enum NapPlan {
    /// Assumed nap length when planning the naps after the next one.
    static let assumedNapMinutes = 60
    /// A first wake-up this long before the set morning still counts as the start of the day.
    private static let earlyMorning: TimeInterval = 2 * 3600

    static func status(for reminder: Reminder, sleeps: [LogEntry], now: Date = .now) -> NapStatus {
        if sleeps.contains(where: \.isRunning) { return .sleeping }
        guard let due = remaining(reminder, sleeps: sleeps, now: now).first else { return .done }
        return due > now ? .next(due) : .overdue(due)
    }

    /// The naps still to come today, soonest first. With wake windows the first one can already be past.
    static func remaining(_ reminder: Reminder, sleeps: [LogEntry], now: Date) -> [Date] {
        let morning = clock(reminder.wakeMinutes, on: now), evening = clock(reminder.bedMinutes, on: now)
        guard reminder.usesWakeWindows else {
            return planned(reminder, on: now).filter { $0 > now }
        }
        let finished = sleeps.filter { !$0.isRunning && $0.finish(at: now) <= now }
        let naps = finished.filter { $0.start >= morning && $0.start < evening }.count
        let lastWake = finished.map { $0.finish(at: now) }.filter { $0 >= morning.addingTimeInterval(-earlyMorning) }.max()
        return chain(reminder, from: lastWake ?? morning, skipping: naps, evening: evening)
    }

    /// The plan for a day nothing is logged on yet.
    static func planned(_ reminder: Reminder, on day: Date) -> [Date] {
        let morning = clock(reminder.wakeMinutes, on: day), evening = clock(reminder.bedMinutes, on: day)
        guard reminder.usesWakeWindows else {
            return reminder.times.prefix(reminder.napsPerDay).map { clock($0, on: day) }
                .filter { $0 >= morning && $0 < evening }.sorted()
        }
        return chain(reminder, from: morning, skipping: 0, evening: evening)
    }

    private static func chain(_ reminder: Reminder, from wake: Date, skipping done: Int, evening: Date) -> [Date] {
        var result: [Date] = [], awake = wake
        for window in reminder.wakeWindows.prefix(reminder.napsPerDay).dropFirst(done) {
            let nap = awake.addingTimeInterval(TimeInterval(window * 60))
            guard nap < evening else { break }
            result.append(nap)
            awake = nap.addingTimeInterval(TimeInterval(assumedNapMinutes * 60))
        }
        return result
    }

    static func clock(_ minutes: Int, on day: Date) -> Date {
        Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: day) ?? day
    }

    /// Fixed nap times spread evenly across the day, used when the parent first picks a count.
    static func defaultTimes(wake: Int, bed: Int, count: Int) -> [Int] {
        let span = bed - wake
        return (1...count).map { wake + span * $0 / (count + 1) / 15 * 15 }
    }

    static func defaultWindows(count: Int) -> [Int] {
        Array([105, 135, 150, 165, 180].prefix(count))
    }
}
