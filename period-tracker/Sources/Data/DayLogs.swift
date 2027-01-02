import Foundation
import SwiftData

/// Every change to the days goes through here.
enum DayLogs {
    static func all(in context: ModelContext) -> [DayLog] { (try? context.fetch(FetchDescriptor<DayLog>())) ?? [] }

    static func find(_ day: Day, in context: ModelContext) -> DayLog? {
        let stamp = day.stamp
        var search = FetchDescriptor<DayLog>(predicate: #Predicate { $0.day == stamp })
        search.fetchLimit = 1
        return try? context.fetch(search).first
    }

    /// Changes one day. A day with nothing on it is not kept.
    static func change(_ day: Day, in context: ModelContext, _ edit: (DayLog) -> Void) {
        let found = find(day, in: context), log = found ?? DayLog(day)
        edit(log)
        if found == nil, !log.isEmpty { context.insert(log) }
        if found != nil, log.isEmpty { context.delete(log) }
        try? context.save()
    }

    /// Makes exactly these the days with bleeding.
    static func setPeriodDays(_ days: Set<Day>, in context: ModelContext) {
        let logs = Dictionary(all(in: context).map { ($0.date, $0) }) { first, _ in first }
        for (day, log) in logs where log.isPeriod && !days.contains(day) { clearPeriod(log, in: context) }
        for day in days { mark(day, logs[day], in: context) }
        try? context.save()
    }

    static func markPeriod(_ days: some Sequence<Day>, in context: ModelContext) {
        for day in days { mark(day, find(day, in: context), in: context) }
        try? context.save()
    }

    static func clearPeriod(_ days: some Sequence<Day>, in context: ModelContext) {
        for day in days { if let log = find(day, in: context) { clearPeriod(log, in: context) } }
        try? context.save()
    }

    static func deleteAll(in context: ModelContext) {
        for log in all(in: context) { context.delete(log) }
        try? context.save()
    }

    private static func mark(_ day: Day, _ log: DayLog?, in context: ModelContext) {
        if let log { log.isPeriod = true; return }
        let new = DayLog(day)
        new.isPeriod = true
        context.insert(new)
    }

    private static func clearPeriod(_ log: DayLog, in context: ModelContext) {
        log.isPeriod = false
        log.flow = 0
        if log.isEmpty { context.delete(log) }
    }
}
