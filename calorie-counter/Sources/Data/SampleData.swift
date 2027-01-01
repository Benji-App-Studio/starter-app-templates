import Foundation
import SwiftData

/// Four believable weeks that end today after lunch, for screenshots and demos. Debug builds only. The same
/// set comes back every time.
enum SampleData {
    private static let days = 28

    private static let menus: [Meal: [[String]]] = [
        .breakfast: [["oatmeal", "banana", "coffee"], ["egg", "toast", "latte"], ["greek-yogurt", "berries", "granola"]],
        .lunch: [["caesar"], ["sandwich", "apple"], ["burrito"], ["sushi"], ["lentil-soup", "sourdough"]],
        .dinner: [["salmon", "rice", "broccoli"], ["chicken-breast", "sweet-potato", "salad"], ["bolognese"], ["pizza", "beer"]],
        .snack: [["almonds"], ["protein-bar"], ["chocolate"], []],
    ]

    /// Replaces every log with the sample days.
    static func load(into context: ModelContext, today: Int) throws {
        try deleteAll(in: context)
        let noon = Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: .now) ?? .now
        for offset in 0..<days {
            let day = DayKey.shift(today, by: -offset)
            let date = Calendar.current.date(byAdding: .day, value: -offset, to: noon) ?? noon
            for (place, meal) in Meal.allCases.enumerated() where offset > 0 || place < 2 {
                let options = menus[meal] ?? []
                for (index, food) in options[(offset * 7 + place * 3) % options.count].compactMap(FoodCatalog.food(id:)).enumerated() {
                    let servings = offset % 3 == 1 && index == 0 ? 1.5 : 1
                    context.insert(FoodLog(day: day, meal: meal, food: food, servings: servings,
                                           createdAt: date.addingTimeInterval(Double(place * 3600 + index))))
                }
            }
            context.insert(WaterLog(day: day, glasses: offset == 0 ? 3 : 4 + offset % 4))
            if offset % 3 == 1, let activity = Activity.all.first(where: { $0.id == (offset % 2 == 0 ? "walking" : "cycling") }) {
                let minutes = 30 + offset % 4 * 10
                context.insert(ActivityLog(day: day, name: activity.name, minutes: minutes,
                                           calories: activity.calories(minutes: minutes, weightKg: 68), createdAt: date))
            }
            if offset % 7 == 0 {
                context.insert(WeightEntry(date: date, kg: 66.2 + Double(offset / 7) * 0.5))
            }
        }
        try context.save()
    }

    /// Everything the person logged or saved.
    static func deleteAll(in context: ModelContext) throws {
        // Row by row, so that every open list sees it at once.
        for log in try context.fetch(FetchDescriptor<FoodLog>()) { context.delete(log) }
        for water in try context.fetch(FetchDescriptor<WaterLog>()) { context.delete(water) }
        for activity in try context.fetch(FetchDescriptor<ActivityLog>()) { context.delete(activity) }
        for weight in try context.fetch(FetchDescriptor<WeightEntry>()) { context.delete(weight) }
        for food in try context.fetch(FetchDescriptor<SavedFood>()) { context.delete(food) }
        try context.save()
    }
}
