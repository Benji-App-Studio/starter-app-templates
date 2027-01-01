import Foundation

/// Everything the app wants to be notified about. `MainView` builds it from the settings and the log; each
/// change replaces what iOS has waiting.
nonisolated struct ReminderPlan: Equatable, Sendable {
    struct Mealtime: Equatable, Sendable {
        let meal: String
        let minutes: Int
        let body: String
        /// Already in today's log, so today needs no reminder.
        let isDone: Bool
    }

    struct Notice: Equatable, Sendable {
        let id: String
        let title: String
        let body: String
        let date: Date
    }

    let mealtimes: [Mealtime]
    /// When the running fast reaches its hours.
    let fastEnds: Date?
    /// How many days ahead are planned. The plan is made again each time the app opens.
    static let days = 14

    /// The notices after `now`, soonest first.
    func notices(after now: Date, calendar: Calendar = .current) -> [Notice] {
        var notices: [Notice] = []
        let morning = calendar.startOfDay(for: now)
        for offset in 0..<Self.days {
            guard let day = calendar.date(byAdding: .day, value: offset, to: morning) else { continue }
            for time in mealtimes where offset > 0 || !time.isDone {
                // Hour and minute on that day, so the time stays right when the clocks change.
                guard let date = calendar.date(bySettingHour: time.minutes / 60, minute: time.minutes % 60, second: 0, of: day), date > now else { continue }
                notices.append(Notice(id: "\(time.meal)-\(offset)", title: time.meal, body: time.body, date: date))
            }
        }
        if let fastEnds, fastEnds > now {
            notices.append(Notice(id: "fast", title: "Your fast is done", body: "Berry lifts the cover. Eat when you are ready.", date: fastEnds))
        }
        return notices.sorted { $0.date < $1.date }
    }
}

extension ReminderPlan {
    init(reminders: MealReminders, done: Set<Meal>, fastEnds: Date?) {
        self.init(mealtimes: MealReminders.meals.filter { reminders[$0].isOn }.map { meal in
            Mealtime(meal: meal.label, minutes: reminders[meal].minutes, body: meal.reminder, isDone: done.contains(meal))
        }, fastEnds: fastEnds)
    }
}

private extension Meal {
    var reminder: String {
        switch self {
        case .breakfast: "Berry has a new donut for you. What was the first bite?"
        case .lunch: "Log it while you still know what was on the plate."
        case .dinner: "What is left of today's donut? Log your dinner and look."
        case .snack: ""
        }
    }
}
