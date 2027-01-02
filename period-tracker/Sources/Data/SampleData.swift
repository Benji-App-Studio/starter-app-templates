import Foundation
import SwiftData

/// Half a year of days for pictures and tests: six periods, what came with them, water, weight and temperature. Me shows the row
/// in test builds only.
enum SampleData {
    /// Days ago each period started, and its length.
    private static let periods: [(daysAgo: Int, length: Int)] = [(12, 5), (41, 5), (69, 6), (99, 5), (127, 4), (156, 5)]

    static func load(into context: ModelContext, today: Day = Day(at: .now)) {
        DayLogs.deleteAll(in: context)
        func write(_ daysAgo: Int, _ edit: (DayLog) -> Void) { DayLogs.change(today - daysAgo, in: context, edit) }
        for (index, period) in periods.enumerated() {
            for offset in 0..<period.length {
                write(period.daysAgo - offset) { log in
                    log.isPeriod = true
                    log.flow = offset == 0 ? 2 : offset == 1 ? 3 : offset >= period.length - 1 ? 1 : 2
                    if offset == 0 { log.setLevel(3, for: "cramps"); log.setLevel(2, for: "fatigue"); log.moods = ["tired"] }
                    if offset == 1 { log.setLevel(2, for: "backache"); log.moods = [index % 2 == 0 ? "emotional" : "calm"] }
                }
            }
            for offset in 1...2 {
                write(period.daysAgo + offset) { log in
                    log.setLevel(2, for: "bloating")
                    log.setLevel(index % 2 == 0 ? 2 : 1, for: "tender")
                    log.moods = ["irritable"]
                }
            }
            write(period.daysAgo - 13) { log in if index > 0 { log.setLevel(1, for: "eggwhite"); log.moods = ["energetic"] } }
        }
        for daysAgo in 0...13 {
            write(daysAgo) { log in
                log.waterGlasses = daysAgo == 0 ? 4 : 6 + daysAgo % 3
                log.temperatureC = 36.45 + Double(daysAgo % 4) * 0.06
            }
        }
        for week in 0..<8 { write(week * 7) { $0.weightKg = 58.4 + Double(week) * 0.15 } }
        write(1) { $0.moods = ["happy", "energetic"]; $0.workouts = ["energy-flow"]; $0.note = "Long walk by the river, felt great." }
        write(12) { $0.workouts = ["cramp-relief"] }
    }
}
