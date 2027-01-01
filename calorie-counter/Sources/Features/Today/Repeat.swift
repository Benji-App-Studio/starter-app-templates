import Foundation
import SwiftData

/// A food as it was logged before, with its amount, to log it again with one tap.
struct Repeat: Identifiable, Hashable {
    let food: Food
    let servings: Double
    var id: String { food.name }
    var calories: Int { food.calories(for: servings) }

    /// For each meal, everything from the last day in two weeks that had it.
    static func latest(before day: Int, in context: ModelContext) -> [Meal: [Repeat]] {
        let first = DayKey.shift(day, by: -14)
        let descriptor = FetchDescriptor<FoodLog>(predicate: #Predicate { $0.day >= first && $0.day < day }, sortBy: [SortDescriptor(\.createdAt)])
        let logs = (try? context.fetch(descriptor)) ?? []
        return Dictionary(grouping: logs, by: \.meal).mapValues { logs in
            let last = logs.map(\.day).max()
            return logs.filter { $0.day == last }.map { Repeat(food: $0.food, servings: $0.servings) }
        }
    }

    /// Every food logged lately, the newest first, once each, with the amount of the last time.
    static func recent(in context: ModelContext) -> [Repeat] {
        var descriptor = FetchDescriptor<FoodLog>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        descriptor.fetchLimit = 200
        var seen: Set<String> = []
        return ((try? context.fetch(descriptor)) ?? []).filter { seen.insert($0.name).inserted }.prefix(40)
            .map { Repeat(food: $0.food, servings: $0.servings) }
    }
}
