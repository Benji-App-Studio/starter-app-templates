import Foundation
import SwiftData

/// Five months of plausible logs for App Store screenshots and demos: five periods with slightly
/// different cycle lengths, symptoms around each period, moods, water, weight and two routines.
/// Settings shows the row in debug builds only.
enum SampleData {
    /// Days ago each period started, and its length. The latest started 12 days ago.
    private static let periods: [(daysAgo: Int, length: Int)] = [
        (12, 5), (41, 5), (69, 6), (99, 5), (127, 4),
    ]

    static func load(into context: ModelContext, now: Date = .now) {
        DayLogs.deleteAll(in: context)
        let today = DayKey.of(now)
        for (index, period) in periods.enumerated() {
            let start = DayKey.add(-period.daysAgo, to: today)
            for offset in 0..<period.length {
                let log = DayLogs.log(for: DayKey.add(offset, to: start), in: context)
                log.isPeriod = true
                log.flow = offset == 0 ? 2 : (offset == 1 ? 3 : (offset >= period.length - 1 ? 1 : 2))
                if offset == 0 {
                    log.setLevel(3, for: "cramps")
                    log.setLevel(2, for: "fatigue")
                    log.moods = ["tired"]
                }
                if offset == 1 {
                    log.setLevel(2, for: "backache")
                    log.moods = index % 2 == 0 ? ["emotional"] : ["calm"]
                }
            }
            // Two days of PMS before each period.
            for offset in [-2, -1] {
                let log = DayLogs.log(for: DayKey.add(offset, to: start), in: context)
                log.setLevel(2, for: "bloating")
                log.setLevel(index % 2 == 0 ? 2 : 1, for: "tender")
                log.moods = ["irritable"]
            }
        }
        // Daily water, a weigh-in each week and a few notes over the last two weeks.
        for daysAgo in 0...13 {
            let log = DayLogs.log(for: DayKey.add(-daysAgo, to: today), in: context)
            log.waterGlasses = daysAgo == 0 ? 4 : 6 + daysAgo % 3
            if daysAgo % 7 == 0 {
                log.weightKg = 58.4 - Double(daysAgo) * 0.05
            }
        }
        let yesterday = DayLogs.log(for: DayKey.add(-1, to: today), in: context)
        yesterday.moods = ["happy", "energetic"]
        yesterday.workouts = ["energy-flow"]
        yesterday.note = "Long walk by the river, felt great."
        DayLogs.log(for: DayKey.add(-12, to: today), in: context).workouts = ["cramp-relief"]
        try? context.save()
    }
}
