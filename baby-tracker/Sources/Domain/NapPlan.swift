import Foundation

/// The nap times a nap reminder fires at, in minutes after midnight, kept inside the daytime hours.
enum NapPlan {
    /// Assumed nap length when planning wake windows ahead of time.
    static let assumedNapMinutes = 60

    static func times(for reminder: Reminder, lastWake: Date?) -> [Int] {
        let count = max(1, min(5, reminder.napsPerDay))
        if !reminder.usesWakeWindows {
            return Array(reminder.times.prefix(count)).filter { $0 >= reminder.wakeMinutes && $0 < reminder.bedMinutes }
        }
        var result: [Int] = []
        var awake = reminder.wakeMinutes
        for index in 0..<count {
            let window = index < reminder.wakeWindows.count ? reminder.wakeWindows[index] : (reminder.wakeWindows.last ?? 120)
            let nap = awake + window
            guard nap < reminder.bedMinutes else { break }
            result.append(nap)
            awake = nap + assumedNapMinutes
        }
        return result
    }

    /// Fixed nap times spread evenly across the day, used when the parent first picks a count.
    static func defaultTimes(wake: Int, bed: Int, count: Int) -> [Int] {
        let span = bed - wake
        return (1...count).map { wake + span * $0 / (count + 1) / 15 * 15 }
    }

    static func defaultWindows(count: Int) -> [Int] {
        Array([105, 135, 150, 165, 180].prefix(count))
    }

    /// "Next nap at 1:30 PM" or "Past naptime by 1h 46m", for the reminder row.
    static func status(for reminder: Reminder, lastWake: Date?, now: Date = .now) -> String {
        let minutesNow = Calendar.current.component(.hour, from: now) * 60 + Calendar.current.component(.minute, from: now)
        let planned = times(for: reminder, lastWake: lastWake)
        if reminder.usesWakeWindows, let wake = lastWake, Calendar.current.isDateInToday(wake) {
            let window = reminder.wakeWindows.first ?? 120
            let due = wake.addingTimeInterval(TimeInterval(window * 60))
            return due > now ? "Next nap at \(Format.time(due))" : "Past naptime by \(Format.duration(now.timeIntervalSince(due), showSeconds: false))"
        }
        if let next = planned.first(where: { $0 > minutesNow }) { return "Next nap at \(Format.minutesOfDay(next))" }
        return planned.isEmpty ? "No naps inside daytime hours" : "Naps done for today"
    }
}
