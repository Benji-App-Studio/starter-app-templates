import Foundation

/// The daily, weekly and welcome quests, all derived from logged data. Claiming lives on `AppModel`.
enum QuestMath {
    static func daily(workouts: [Workout], meals: [Meal], now: Date = .now, calendar: Calendar = .current) -> [Quest] {
        let today = workouts.filter { $0.finishedAt != nil && calendar.isDate($0.startedAt, inSameDayAs: now) }
        let mealsToday = meals.filter { calendar.isDate($0.date, inSameDayAs: now) }
        let key = "d-" + dayKey(now, calendar: calendar)
        return [
            Quest(id: key + "-workout", period: .daily, title: "Log a workout", symbol: "dumbbell.fill",
                  progress: today.count, target: 1, coins: 20, xp: 30),
            Quest(id: key + "-sets", period: .daily, title: "Complete 15 sets", symbol: "square.stack.3d.up.fill",
                  progress: today.reduce(0) { $0 + $1.completedSets.count }, target: 15, coins: 15, xp: 20),
            Quest(id: key + "-meals", period: .daily, title: "Log 3 meals", symbol: "fork.knife",
                  progress: mealsToday.count, target: 3, coins: 10, xp: 15)
        ]
    }

    static func weekly(workouts: [Workout], weeklyGoal: Int, now: Date = .now, calendar: Calendar = .current) -> [Quest] {
        guard let week = calendar.dateInterval(of: .weekOfYear, for: now) else { return [] }
        let thisWeek = workouts.filter { $0.finishedAt != nil && week.contains($0.startedAt) }
        let days = Set(thisWeek.map { calendar.startOfDay(for: $0.startedAt) }).count
        let year = calendar.component(.yearForWeekOfYear, from: now)
        let number = calendar.component(.weekOfYear, from: now)
        let key = "w-\(year)-\(number)"
        return [
            Quest(id: key + "-days", period: .weekly, title: "Train \(weeklyGoal) days this week", symbol: "calendar",
                  progress: days, target: weeklyGoal, coins: 60, xp: 100),
            Quest(id: key + "-record", period: .weekly, title: "Set a new record", symbol: "trophy.fill",
                  progress: thisWeek.reduce(0) { $0 + $1.recordCount }, target: 1, coins: 40, xp: 60),
            Quest(id: key + "-volume", period: .weekly, title: "Lift 5,000 kg in total", symbol: "scalemass.fill",
                  progress: Int(thisWeek.reduce(0) { $0 + $1.volumeKg }), target: 5_000, coins: 50, xp: 80)
        ]
    }

    /// The Getting Started checklist on Home.
    static func welcome(workouts: [Workout], meals: [Meal], remindersOn: Bool, avatarPicked: Bool) -> [Quest] {
        [
            Quest(id: "welcome-onboarding", period: .welcome, title: "Complete onboarding", symbol: "person.fill.checkmark",
                  progress: 1, target: 1, coins: 0, xp: 0),
            Quest(id: "welcome-reminders", period: .welcome, title: "Turn on workout reminders", symbol: "bell.fill",
                  progress: remindersOn ? 1 : 0, target: 1, coins: 0, xp: 0),
            Quest(id: "welcome-avatar", period: .welcome, title: "Pick your avatar", symbol: "face.smiling.inverse",
                  progress: avatarPicked ? 1 : 0, target: 1, coins: 0, xp: 0),
            Quest(id: "welcome-meal", period: .welcome, title: "Log your first meal", symbol: "fork.knife",
                  progress: meals.isEmpty ? 0 : 1, target: 1, coins: 0, xp: 0),
            Quest(id: "welcome-workout", period: .welcome, title: "Finish your first workout", symbol: "dumbbell.fill",
                  progress: workouts.contains { $0.finishedAt != nil } ? 1 : 0, target: 1, coins: 0, xp: 0)
        ]
    }

    /// Reward for finishing every welcome step, claimed once as `welcomeRewardID`.
    static let welcomeRewardID = "welcome-reward"
    static let welcomeCoins = 100
    static let welcomeXP = 150

    private static func dayKey(_ date: Date, calendar: Calendar) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return "\(parts.year ?? 0)-\(parts.month ?? 0)-\(parts.day ?? 0)"
    }
}
