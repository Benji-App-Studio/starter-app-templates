import Foundation
import SwiftData

/// Days in a row with at least one food in the log. Today counts when it has one, and does not break the
/// row while it is still empty.
enum Streak {
    static func count(days: Set<Int>, today: Int) -> Int {
        var day = days.contains(today) ? today : DayKey.shift(today, by: -1)
        var count = 0
        while days.contains(day) {
            count += 1
            day = DayKey.shift(day, by: -1)
        }
        return count
    }

    static func loggedDays(in context: ModelContext) -> Set<Int> {
        var descriptor = FetchDescriptor<FoodLog>()
        descriptor.propertiesToFetch = [\.day]
        return Set(((try? context.fetch(descriptor)) ?? []).map(\.day))
    }
}
