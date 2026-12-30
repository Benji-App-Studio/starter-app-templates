import Foundation

/// Something to earn. Each one has a badge (`badge-<name>` in the asset catalog), a goal and a way
/// to count toward it. To add one, add a case and its badge.
enum Award: String, CaseIterable, Identifiable {
    case firstWorkout, tenWorkouts, twentyFiveWorkouts, hundredWorkouts
    case threeStreak, sevenStreak, thirtyStreak
    case oneHour, fiveHours
    case early, late, ownWorkout

    var id: String { rawValue }

    var title: String {
        switch self {
        case .firstWorkout: "First one done"
        case .tenWorkouts: "Ten strong"
        case .twentyFiveWorkouts: "Regular"
        case .hundredWorkouts: "One hundred"
        case .threeStreak: "Lit"
        case .sevenStreak: "Hard to stop"
        case .thirtyStreak: "Top of the hill"
        case .oneHour: "First hour"
        case .fiveHours: "Five hours in"
        case .early: "Early start"
        case .late: "Late shift"
        case .ownWorkout: "Your own way"
        }
    }

    /// How to earn it.
    var detail: String {
        switch self {
        case .firstWorkout: "Finish your first workout."
        case .tenWorkouts, .twentyFiveWorkouts, .hundredWorkouts: "Finish \(goal) workouts."
        case .threeStreak, .sevenStreak, .thirtyStreak: "Reach a \(goal) day streak."
        case .oneHour: "Move for an hour in all."
        case .fiveHours: "Move for five hours in all."
        case .early: "Start a workout before 8 in the morning."
        case .late: "Start a workout after 9 in the evening."
        case .ownWorkout: "Finish a workout you made."
        }
    }

    var badge: String {
        switch self {
        case .firstWorkout: "badge-medal"
        case .tenWorkouts: "badge-kettlebell"
        case .twentyFiveWorkouts: "badge-trophy"
        case .hundredWorkouts: "badge-crown"
        case .threeStreak: "badge-streak"
        case .sevenStreak: "badge-shield"
        case .thirtyStreak: "badge-mountain"
        case .oneHour: "badge-stopwatch"
        case .fiveHours: "badge-hourglass"
        case .early: "badge-sunrise"
        case .late: "badge-moon"
        case .ownWorkout: "badge-clipboard"
        }
    }

    var goal: Int {
        switch self {
        case .firstWorkout, .early, .late, .ownWorkout: 1
        case .threeStreak: 3
        case .sevenStreak: 7
        case .tenWorkouts: 10
        case .twentyFiveWorkouts: 25
        case .thirtyStreak: 30
        case .hundredWorkouts: 100
        case .oneHour: 60
        case .fiveHours: 300
        }
    }

    /// How far these workouts have come toward the goal.
    func count(in sessions: [WorkoutSession], bestStreak: Int) -> Int {
        switch self {
        case .firstWorkout, .tenWorkouts, .twentyFiveWorkouts, .hundredWorkouts:
            sessions.count
        case .threeStreak, .sevenStreak, .thirtyStreak:
            bestStreak
        case .oneHour, .fiveHours:
            sessions.reduce(0) { $0 + $1.seconds } / 60
        case .early:
            sessions.count { (4..<8).contains(Calendar.current.component(.hour, from: $0.startedAt)) }
        case .late:
            sessions.count { [21, 22, 23, 0, 1, 2, 3].contains(Calendar.current.component(.hour, from: $0.startedAt)) }
        case .ownWorkout:
            sessions.count { $0.workoutID.hasPrefix(Workout.ownPrefix) }
        }
    }

    /// "4 of 10", or minutes for the time awards.
    func progressText(_ count: Int) -> String {
        let shown = min(count, goal)
        return self == .oneHour || self == .fiveHours ? "\(shown) of \(goal) minutes" : "\(shown) of \(goal)"
    }
}
