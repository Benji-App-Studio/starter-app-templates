import Foundation
import SwiftData

/// Finds or makes the `DayLog` for a day, so trackers can write without checking first.
enum DayLogs {
    static func log(for date: Date = .now, in context: ModelContext) -> DayLog {
        let day = FastCalendar.dayNumber(date)
        let descriptor = FetchDescriptor<DayLog>(predicate: #Predicate { $0.day == day })
        if let existing = try? context.fetch(descriptor).first { return existing }
        let log = DayLog(day: day)
        context.insert(log)
        return log
    }

    static func addWater(_ milliliters: Int, in context: ModelContext) {
        let log = log(in: context)
        log.waterMilliliters = max(0, log.waterMilliliters + milliliters)
    }

    static func toggleHabit(_ id: String, in context: ModelContext) {
        let log = log(in: context)
        if log.habits.contains(id) {
            log.habits.removeAll { $0 == id }
        } else {
            log.habits.append(id)
        }
    }
}
