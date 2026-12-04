#if DEBUG
import Foundation
import SwiftData

/// Three weeks of plausible drinks across several beverages, for screenshots and demos. Debug builds
/// only; replaces whatever is logged.
enum SampleData {
    private static let days = 21
    /// Beverage ids and sizes taken in turn through a day.
    private static let rotation: [(String, Int)] = [
        ("water", 300), ("coffee", 200), ("water", 500), ("green-tea", 250), ("juice", 250),
        ("water", 350), ("milk", 200), ("water", 500), ("smoothie", 300), ("water", 250),
    ]
    /// Share of the goal reached on each past day, newest first, so History looks lived in.
    private static let pastRatios = [
        1.08, 0.72, 1.02, 1.15, 0.9, 1.05, 1.0, 0.55, 1.1, 1.0,
        0.95, 1.2, 0.8, 1.0, 1.04, 0.6, 1.0, 1.1, 0.98, 1.0,
    ]
    private static let todayRatio = 0.55
    private static let firstHour = 7
    private static let lastHour = 22
    private static let latestTodayHour = 14

    static func load(goalMl: Int, context: ModelContext) {
        BeverageLibrary.seedIfNeeded(context: context)
        for drink in (try? context.fetch(FetchDescriptor<Drink>())) ?? [] {
            context.delete(drink)
        }
        let beverages = Dictionary(((try? context.fetch(FetchDescriptor<Beverage>())) ?? []).map { ($0.id, $0) },
                                   uniquingKeysWith: { first, _ in first })
        let calendar = Calendar.current
        let today = DayKey.key()
        let nowHour = calendar.component(.hour, from: .now)

        for back in 0..<days {
            let day = DayKey.adding(-back, to: today)
            let ratio = back == 0 ? todayRatio : pastRatios[(back - 1) % pastRatios.count]
            let target = Double(goalMl) * ratio
            let midnight = DayKey.date(for: day)
            let start = calendar.date(bySettingHour: firstHour, minute: 40, second: 0, of: midnight) ?? midnight
            let endHour = back == 0 ? max(firstHour + 1, min(nowHour, latestTodayHour)) : lastHour
            let spread = Double(endHour - firstHour) * 3600
            var hydrated = 0
            var index = back % 3
            while Double(hydrated) < target, index < 40 {
                let (id, amount) = rotation[index % rotation.count]
                let share = min(1, Double(hydrated) / max(target, 1))
                let drink = Drink(day: day, amountMl: amount, loggedAt: start.addingTimeInterval(share * spread), beverage: beverages[id])
                context.insert(drink)
                hydrated += drink.hydrationMl
                index += 1
            }
            DrinkLog.record(goalMl: goalMl, on: day, context: context)
        }
        try? context.save()
    }
}
#endif
