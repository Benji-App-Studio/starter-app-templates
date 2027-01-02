import Foundation
import SwiftData

/// The only place that changes the water of a day.
enum WaterLog {
    static let glass = 250
    static let most = 6000

    static func add(_ milliliters: Int, on day: Int, context: ModelContext) {
        let log = entry(for: day, in: context)
        set(log.waterMilliliters + milliliters, on: day, context: context)
    }

    static func set(_ milliliters: Int, on day: Int, context: ModelContext) {
        let log = entry(for: day, in: context)
        log.waterMilliliters = min(most, max(0, milliliters))
        do { try context.save() } catch { context.rollback() }
    }

    private static func entry(for day: Int, in context: ModelContext) -> DayLog {
        let request = FetchDescriptor<DayLog>(predicate: #Predicate { $0.day == day })
        if let old = try? context.fetch(request).first { return old }
        let log = DayLog(day: day)
        context.insert(log)
        return log
    }
}
