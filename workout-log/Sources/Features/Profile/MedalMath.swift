import Foundation

/// Medals, computed from what's logged. Nothing is stored, so deleting data takes medals with it.
enum MedalMath {
    static func medals(workouts: [Workout], meals: [Meal], weighIns: [BodyWeightEntry], units: WeightUnit) -> [Medal] {
        let finished = workouts.filter { $0.finishedAt != nil }
        let records = finished.reduce(0) { $0 + $1.recordCount }
        let volume = Int(units.fromKilograms(finished.reduce(0) { $0 + $1.volumeKg }).rounded())
        let streak = longestStreak(finished)
        return [
            Medal(id: "first-workout", title: "First rep", detail: "Finish a workout", symbol: "figure.strengthtraining.traditional",
                  progress: finished.count, target: 1),
            Medal(id: "ten-workouts", title: "Regular", detail: "Finish 10 workouts", symbol: "dumbbell.fill",
                  progress: finished.count, target: 10),
            Medal(id: "fifty-workouts", title: "Iron habit", detail: "Finish 50 workouts", symbol: "medal.fill",
                  progress: finished.count, target: 50),
            Medal(id: "first-record", title: "New best", detail: "Set a record", symbol: "trophy.fill",
                  progress: records, target: 1),
            Medal(id: "ten-records", title: "Record breaker", detail: "Set 10 records", symbol: "crown.fill",
                  progress: records, target: 10),
            Medal(id: "streak-7", title: "Week on fire", detail: "Keep a 7-day streak", symbol: "flame.fill",
                  progress: streak, target: 7),
            Medal(id: "streak-30", title: "Unstoppable", detail: "Keep a 30-day streak", symbol: "bolt.fill",
                  progress: streak, target: 30),
            Medal(id: "volume-10k", title: "Ten tonnes", detail: "Lift \(Formats.volume(10_000, units)) \(units.rawValue) in total", symbol: "scalemass.fill",
                  progress: volume, target: Int(units.fromKilograms(10_000).rounded())),
            Medal(id: "volume-100k", title: "Mountain mover", detail: "Lift \(Formats.volume(100_000, units)) \(units.rawValue) in total", symbol: "mountain.2.fill",
                  progress: volume, target: Int(units.fromKilograms(100_000).rounded())),
            Medal(id: "first-meal", title: "Fuelled", detail: "Log a meal", symbol: "fork.knife",
                  progress: meals.count, target: 1),
            Medal(id: "fifty-meals", title: "Meal planner", detail: "Log 50 meals", symbol: "carrot.fill",
                  progress: meals.count, target: 50),
            Medal(id: "weigh-ins", title: "On the scale", detail: "Log 5 weigh-ins", symbol: "chart.line.uptrend.xyaxis",
                  progress: weighIns.count, target: 5)
        ]
    }

    /// The longest run of training ever, counted the same way as the current streak: a run survives up
    /// to `ProgressMath.allowedRest` rest days in a row and spans first to last day.
    static func longestStreak(_ workouts: [Workout], calendar: Calendar = .current) -> Int {
        let days = Set(workouts.map { calendar.startOfDay(for: $0.startedAt) }).sorted()
        guard var runStart = days.first else { return 0 }
        var previous = runStart
        var best = 1
        for day in days.dropFirst() {
            let gap = calendar.dateComponents([.day], from: previous, to: day).day ?? 0
            if gap > ProgressMath.allowedRest + 1 { runStart = day }
            previous = day
            best = max(best, (calendar.dateComponents([.day], from: runStart, to: day).day ?? 0) + 1)
        }
        return best
    }
}
