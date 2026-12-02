#if DEBUG
import Foundation
import SwiftData

/// Three weeks of plausible drinks for screenshots and demos. Debug builds only; replaces whatever is
/// logged.
enum SampleData {
    private static let days = 21
    private static let sizes = [250, 350, 500, 250, 150, 500, 350]
    /// Share of the goal reached on each past day, newest first, so History looks lived in.
    private static let pastRatios = [
        1.08, 0.72, 1.02, 1.15, 0.9, 1.05, 1.0, 0.55, 1.1, 1.0,
        0.95, 1.2, 0.8, 1.0, 1.04, 0.6, 1.0, 1.1, 0.98, 1.0,
    ]
    private static let todayRatio = 0.45
    private static let firstHour = 7
    private static let firstMinute = 40
    private static let lastHour = 22
    private static let latestTodayHour = 14

    static func load(goalMl: Int, context: ModelContext) {
        for drink in (try? context.fetch(FetchDescriptor<Drink>())) ?? [] {
            context.delete(drink)
        }
        let calendar = Calendar.current
        let today = DayKey.key()
        let nowHour = calendar.component(.hour, from: .now)

        for back in 0..<days {
            let day = DayKey.adding(-back, to: today)
            let ratio = back == 0 ? todayRatio : pastRatios[(back - 1) % pastRatios.count]
            let target = Double(goalMl) * ratio
            let midnight = DayKey.date(for: day)
            let start = calendar.date(bySettingHour: firstHour, minute: firstMinute, second: 0, of: midnight) ?? midnight
            let endHour = back == 0 ? min(nowHour, latestTodayHour) : lastHour
            let spread = Double(max(1, endHour - firstHour)) * 3600
            var poured = 0
            var index = 0
            while Double(poured) < target {
                let amount = sizes[(index + back) % sizes.count]
                let share = min(1, Double(poured + amount) / (target + Double(amount)))
                context.insert(Drink(day: day, amountMl: amount, loggedAt: start.addingTimeInterval(share * spread)))
                poured += amount
                index += 1
            }
            DrinkLog.record(goalMl: goalMl, on: day, context: context)
        }
        try? context.save()
    }
}
#endif
