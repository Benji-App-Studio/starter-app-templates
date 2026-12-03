import Foundation
import SwiftData

/// Twelve believable days ending today, for screenshots and demos (development builds only).
/// Today stops after lunch so the ring is part way. The same set comes back every time.
enum SampleData {
    private static let days = 12

    private static let menus: [Meal: [[String]]] = [
        .breakfast: [["oatmeal", "banana", "coffee"], ["egg", "egg", "toast", "latte"], ["greek-yogurt", "berries"]],
        .lunch: [["caesar"], ["sandwich", "apple"], ["burrito"], ["sushi"]],
        .dinner: [["salmon", "rice", "broccoli"], ["chicken-breast", "sweet-potato", "salad"], ["pasta", "olive-oil"], ["pizza", "pizza", "beer"]],
        .snack: [["almonds"], ["protein-bar"], ["chocolate"], []],
    ]

    /// Replaces every log with the sample days: meals, water, a few activities and weekly weigh-ins.
    static func load(into context: ModelContext) throws {
        try deleteAll(in: context)
        let today = DayKey.today
        var stamp = Date.now.addingTimeInterval(-Double(days) * 86_400)

        for offset in stride(from: days - 1, through: 0, by: -1) {
            let day = DayKey.shift(today, by: -offset)
            for meal in Meal.allCases {
                if offset == 0 && (meal == .dinner || meal == .snack) { continue }
                let options = menus[meal] ?? []
                guard !options.isEmpty else { continue }
                let menu = options[(offset * 7 + meal.rawValue.count) % options.count]
                for food in menu.compactMap(FoodCatalog.food) {
                    let servings = food.id == "pizza" || food.id == "egg" ? 1 : (offset % 3 == 1 ? 1.5 : 1)
                    stamp.addTimeInterval(1)
                    context.insert(FoodLog(
                        day: day,
                        meal: meal,
                        name: food.name,
                        servings: servings,
                        calories: Int((Double(food.calories) * servings).rounded()),
                        protein: food.protein * servings,
                        carbs: food.carbs * servings,
                        fat: food.fat * servings,
                        createdAt: stamp
                    ))
                }
            }
        }
        for offset in 0..<days {
            let day = DayKey.shift(today, by: -offset)
            context.insert(WaterLog(day: day, glasses: offset == 0 ? 3 : 4 + offset % 3))
            if offset % 3 == 1 {
                context.insert(ActivityLog(day: day, name: offset % 2 == 0 ? "Walking" : "Cycling", minutes: 30 + offset * 2,
                                           calories: 140 + offset * 10))
            }
        }
        for week in 0..<4 {
            let date = Calendar.current.date(byAdding: .day, value: -week * 4, to: .now) ?? .now
            context.insert(WeightEntry(date: date, kg: 66.2 + Double(week) * 0.6))
        }
        try context.save()
    }

    /// Every food, water, activity and weight entry.
    static func deleteAll(in context: ModelContext) throws {
        try deleteAllLogs(in: context)
        try context.delete(model: WaterLog.self)
        try context.delete(model: ActivityLog.self)
        try context.delete(model: WeightEntry.self)
        try context.save()
    }

    /// Deletes row by row so every `@Query` sees the change.
    static func deleteAllLogs(in context: ModelContext) throws {
        for log in try context.fetch(FetchDescriptor<FoodLog>()) {
            context.delete(log)
        }
        try context.save()
    }
}
