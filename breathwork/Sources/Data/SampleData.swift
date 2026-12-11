import Foundation
import SwiftData

/// Three weeks of believable history for screenshots and testing. Debug builds only use it.
enum SampleData {
    static func load(into context: ModelContext, profile: Profile, now: Date = .now) {
        let calendar = Calendar.current
        let picks = ["calm-down", "box-breath", "four-seven-eight", "even-flow", "double-sigh", "morning-rise"]
        // A gap ten days ago, then a run up to today.
        let days = [20, 19, 18, 17, 15, 14, 13, 12, 11, 9, 8, 6, 5, 4, 3, 2, 1, 0]
        for (n, back) in days.enumerated() {
            guard let day = calendar.date(byAdding: .day, value: -back, to: now),
                  let date = calendar.date(bySettingHour: 7 + n % 3 * 6, minute: 10 + n * 7 % 40, second: 0, of: day),
                  date <= now else { continue }
            let id = picks[n % picks.count]
            let title = Catalog.exercise(id)?.name ?? Catalog.routine(id)?.name ?? "Calm Down"
            let minutes = [3, 5, 3, 4, 1, 10][n % 6]
            context.insert(BreathSession(date: date, sourceID: id, title: title, seconds: minutes * 60, breaths: minutes * 6))
        }
        for (back, seconds) in [(20, 5.2), (10, 7.8), (1, 9.6)] {
            if let date = calendar.date(byAdding: .day, value: -back, to: now) {
                context.insert(BreathTest(date: date, seconds: seconds))
            }
        }
        context.insert(Reminder(hour: 8, minute: 0))
        context.insert(Reminder(hour: 21, minute: 30, weekdays: [1, 2, 3, 4, 5], exerciseID: "four-seven-eight", isOn: false))
        if profile.goals.isEmpty { profile.goals = [.stress, .sleep] }
        profile.favorites = ["four-seven-eight", "box-breath", "wind-down"]
        try? context.save()
    }
}
