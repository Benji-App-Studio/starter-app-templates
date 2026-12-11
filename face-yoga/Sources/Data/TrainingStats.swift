import Foundation

/// Numbers worked out from the finished routines: days, streak, time, and time per area.
struct TrainingStats {
    struct DayTotal: Identifiable {
        var id: Date { day }
        let day: Date
        let minutes: Double
    }

    let totalDays: Int
    let streak: Int
    /// The longest run of consecutive training days ever.
    let bestStreak: Int
    let totalSeconds: Int
    let secondsByArea: [FaceArea: Int]
    /// The last `chartDays` days, oldest first.
    let recentDays: [DayTotal]
    let monthSeconds: Int

    static let chartDays = 14

    init(sessions: [WorkoutSession], now: Date = .now, calendar: Calendar = .current) {
        let today = calendar.startOfDay(for: now)
        let byDay = Dictionary(grouping: sessions) { calendar.startOfDay(for: $0.date) }
        totalDays = byDay.count
        totalSeconds = sessions.reduce(0) { $0 + $1.seconds }

        // The streak counts back from today, or from yesterday if today has not been trained yet.
        var cursor = byDay[today] != nil ? today : calendar.date(byAdding: .day, value: -1, to: today) ?? today
        var count = 0
        while byDay[cursor] != nil {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = previous
        }
        streak = count

        var best = 0
        var run = 0
        var last: Date?
        for day in byDay.keys.sorted() {
            if let last, calendar.date(byAdding: .day, value: 1, to: last) == day { run += 1 } else { run = 1 }
            best = max(best, run)
            last = day
        }
        bestStreak = best

        var areas: [FaceArea: Int] = [:]
        for session in sessions {
            let covered = session.areas
            guard !covered.isEmpty else { continue }
            for area in covered { areas[area, default: 0] += session.seconds / covered.count }
        }
        secondsByArea = areas

        recentDays = (0..<Self.chartDays).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let seconds = (byDay[day] ?? []).reduce(0) { $0 + $1.seconds }
            return DayTotal(day: day, minutes: Double(Self.minutes(seconds)))
        }
        monthSeconds = sessions.filter { calendar.isDate($0.date, equalTo: now, toGranularity: .month) }.reduce(0) { $0 + $1.seconds }
    }

    func minutes(for area: FaceArea) -> Int {
        Self.minutes(secondsByArea[area] ?? 0)
    }

    /// Whole minutes for display: rounded, but never 0 for time that was really trained.
    static func minutes(_ seconds: Int) -> Int {
        seconds <= 0 ? 0 : max(1, Int((Double(seconds) / 60).rounded()))
    }

    /// "1 h 5 min".
    static func hoursAndMinutes(_ seconds: Int) -> String {
        let minutes = minutes(seconds)
        return "\(minutes / 60) h \(minutes % 60) min"
    }

    /// "07:42".
    static func clock(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}
