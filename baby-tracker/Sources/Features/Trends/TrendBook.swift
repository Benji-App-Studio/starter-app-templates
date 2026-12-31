import Foundation

/// A profile's entries sorted into days once, so every metric on the page reads from the same pages.
/// A sleep that crosses midnight stands on both days.
struct TrendBook {
    /// The time awake after one sleep, filed under the moment of waking.
    struct Wake {
        let at: Date
        let awake: TimeInterval
    }

    /// A gap longer than this means a sleep was not logged, not that the baby stayed awake.
    private static let longestWake: TimeInterval = 14 * 3600

    let now: Date
    let today: Date
    let wakes: [Wake]
    private let firstDay: Date?
    private let days: [Date: [LogEntry]]
    private let dayStart: Int
    private let dayEnd: Int

    init(entries: [LogEntry], today: Date, dayStart: Int, dayEnd: Int, now: Date = .now) {
        let calendar = Calendar.current
        var days: [Date: [LogEntry]] = [:]
        for entry in entries {
            var day = calendar.startOfDay(for: entry.start)
            days[day, default: []].append(entry)
            guard entry.kind.isSleep else { continue }
            let finish = entry.finish(at: now)
            while let next = calendar.date(byAdding: .day, value: 1, to: day), next < finish {
                days[next, default: []].append(entry)
                day = next
            }
        }
        let sleeps = entries.filter { $0.kind == .sleep }.sorted { $0.start < $1.start }
        wakes = zip(sleeps, sleeps.dropFirst()).compactMap { sleep, next in
            guard !sleep.isRunning else { return nil }
            let end = sleep.finish(at: now), awake = next.start.timeIntervalSince(end)
            return awake > 0 && awake < Self.longestWake ? Wake(at: end, awake: awake) : nil
        }
        firstDay = entries.map(\.start).min().map(calendar.startOfDay)
        self.days = days
        self.today = today
        self.now = now
        self.dayStart = dayStart
        self.dayEnd = dayEnd
    }

    var isEmpty: Bool { days.isEmpty }

    func entries(in span: DateInterval) -> [LogEntry] {
        (days[Calendar.current.startOfDay(for: span.start)] ?? []).filter { $0.falls(in: span, now: now) }
    }

    func isDaytime(_ date: Date) -> Bool {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
        let minutes = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        return minutes >= dayStart && minutes < dayEnd
    }

    /// The days that count toward an average: from the first entry on, and without today, which is not
    /// over yet. A quiet day counts as zero. While today is all there is, it stands alone.
    func counted(_ range: TrendRange, offset: Int = 0) -> [DateInterval] {
        let started = range.days(endingAt: today, offset: offset).filter { day in firstDay.map { day >= $0 } ?? false }
        if range == .day, offset > 0, let day = started.first {
            // One day so far against the day before up to the same time.
            let past = now.timeIntervalSince(today)
            return [DateInterval(start: day, duration: max(0, past))]
        }
        let full = started.filter { $0 != today }
        return (full.isEmpty ? started : full).map(DayStats.span)
    }
}
