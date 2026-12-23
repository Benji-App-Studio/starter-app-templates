import Foundation
import SwiftData

/// Finds or creates day logs and rewrites the set of period days.
enum DayLogs {
    /// The log for `day`, created if there is none yet.
    static func log(for day: Date, in context: ModelContext) -> DayLog {
        let key = DayKey.of(day)
        var descriptor = FetchDescriptor<DayLog>(predicate: #Predicate { $0.day == key })
        descriptor.fetchLimit = 1
        if let existing = try? context.fetch(descriptor).first {
            return existing
        }
        let log = DayLog(day: key)
        context.insert(log)
        return log
    }

    /// Makes exactly `days` the period days: days no longer in the set lose the flag (and their flow),
    /// new ones gain it. Logs left with nothing on them are deleted.
    static func setPeriodDays(_ days: Set<Date>, in context: ModelContext) {
        let keys = Set(days.map(DayKey.of))
        let current = (try? context.fetch(FetchDescriptor<DayLog>(predicate: #Predicate { $0.isPeriod }))) ?? []
        for log in current where !keys.contains(log.day) {
            log.isPeriod = false
            log.flow = 0
            if log.isEmpty { context.delete(log) }
        }
        for key in keys {
            log(for: key, in: context).isPeriod = true
        }
        try? context.save()
    }

    /// Marks `count` days from `start` as period days, never past `limit`.
    static func markPeriod(from start: Date, count: Int, until limit: Date? = nil, in context: ModelContext) {
        for offset in 0..<max(count, 1) {
            let day = DayKey.add(offset, to: start)
            if let limit, day > DayKey.of(limit) { break }
            log(for: day, in: context).isPeriod = true
        }
        try? context.save()
    }

    /// Ends the running period on `day`: period days after it are cleared.
    static func endPeriod(on day: Date, logs: [DayLog], in context: ModelContext) {
        let key = DayKey.of(day)
        for log in logs where log.isPeriod && log.day > key {
            log.isPeriod = false
            log.flow = 0
            if log.isEmpty { context.delete(log) }
        }
        try? context.save()
    }

    static func deleteAll(in context: ModelContext) {
        try? context.delete(model: DayLog.self)
        try? context.save()
    }
}
